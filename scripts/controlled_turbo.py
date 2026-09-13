#!/usr/bin/env python3
"""Controlled 30x/38x Broadwell-EP experiment, one CPU2 worker, no persistence."""
import argparse
import contextlib
import fcntl
import signal
import subprocess
import sys
import uuid
import math
import os
import json
import time
from pathlib import Path
from collections import Counter


class Journal:
    """Exclusive JSONL; every record and initial directory entry are fsynced."""
    def __init__(self, path):
        self.path = Path(path)
        fd = os.open(self.path, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_CLOEXEC, 0o600)
        self.file = os.fdopen(fd, 'w', encoding='utf-8')
        try:
            parent = os.open(self.path.parent, os.O_RDONLY | os.O_DIRECTORY)
            try:
                os.fsync(parent)
            finally:
                os.close(parent)
        except BaseException:
            self.file.close()
            raise

    def log(self, event, **fields):
        record = {'event': event, 'wall_time': time.time(), 'monotonic': time.monotonic(), **fields}
        self.file.write(json.dumps(record, sort_keys=True, allow_nan=False) + '\n')
        self.file.flush()
        os.fsync(self.file.fileno())

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        self.file.close()


class MSR:
    """CPU0 package MSRs only. Opening this adapter requires --execute."""
    READABLE = {0xCE, 0x194, 0x1AC, 0x1AD, 0x1AE, 0x1A2, 0x1B1, 0x690}
    ALLOWED_WRITES = {0x1AC: {0, 1 << 63},
                      0x1AD: {0x2020202020212323} | {int.from_bytes(bytes([r])*8, "little") for r in (30, 34, 35, 36, 38)},
                      0x1AE: {0x2020202020202020} | {0x2020000000000000 | int.from_bytes(bytes([r])*6, "little") for r in (30, 34, 35, 36, 38)}}

    def __init__(self):
        self.fd = os.open('/dev/cpu/0/msr', os.O_RDWR | os.O_CLOEXEC)

    def read(self, address):
        if address not in self.READABLE:
            raise Abort(f'Read outside allowlist: {address:#x}')
        data = os.pread(self.fd, 8, address)
        if len(data) != 8:
            raise OSError(f'Short MSR read {address:#x}')
        return int.from_bytes(data, 'little')

    def write(self, address, value):
        if value not in self.ALLOWED_WRITES.get(address, set()):
            raise Abort(f'Write outside address/value allowlist: {address:#x}={value:#x}')
        if os.pwrite(self.fd, value.to_bytes(8, 'little'), address) != 8:
            raise OSError(f'Short MSR write {address:#x}')

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        os.close(self.fd)


# Intel SDM rev071 Table2-36, printed2-254..257: package clipping status.
CLIPPING = {0:'external_prochot', 1:'thermal', 2:'power_budget', 3:'platform_config',
            5:'autonomous_utilization', 6:'vr_thermal', 8:'electrical_design',
            10:'multi_core_turbo', 13:'below_p1', 14:'below_max_n_core_turbo',
            15:'below_os_request'}

def clipping_names(value):
    return [name for bit,name in CLIPPING.items() if value & (1 << bit)]

def worker_request():
    fd = os.open('/dev/cpu/2/msr', os.O_RDONLY | os.O_CLOEXEC)
    try:
        data = os.pread(fd, 8, 0x199)
        if len(data) != 8:
            raise OSError('Short CPU2 IA32_PERF_CTL read')
        value = int.from_bytes(data, 'little')
        return {'worker_request_ratio': (value >> 8) & 255,
                'worker_perf_ctl_raw': f'0x{value:016x}'}
    finally:
        os.close(fd)

def clock_evidence(path, phase):
    import statistics
    points = []
    header = None
    for line in Path(path).read_text().splitlines():
        cells = line.split('\t')
        if cells[0] == 'Time_Of_Day_Seconds':
            header = cells
            continue
        if header is None or len(cells) < 4:
            continue
        try:
            row = dict(zip(header, cells))
            when, busy, mhz = float(row['Time_Of_Day_Seconds']), float(row['Busy%']), float(row['Bzy_MHz'])
            if (row['CPU'] == '2' and busy >= 80 and
                    phase['window_start'] + 1.0 <= when <= phase['window_end'] - .1 and
                    math.isfinite(mhz) and mhz > 0):
                points.append({'epoch':when, 'busy_pct':busy, 'mhz':mhz})
        except (KeyError, ValueError):
            continue
    values = [p['mhz'] for p in points]
    return {'count':len(values), 'median_mhz':statistics.median(values) if values else None,
            'min_mhz':min(values) if values else None, 'max_mhz':max(values) if values else None,
            'samples':points}


class LinuxSensors:
    def __init__(self, msr, topology, sysroot=Path('/sys'), *, package_decoder=None):
        self.msr = msr
        self.package_decoder = decode_package if package_decoder is None else package_decoder
        self.temps = {}
        hwmons = [p for p in (sysroot / 'class/hwmon').glob('hwmon*')
                  if (p / 'name').read_text().strip() == 'coretemp']
        if len(hwmons) != 1:
            raise Abort('Expected exactly one coretemp device')
        self.crits = []
        for label_path in hwmons[0].glob('temp*_label'):
            label = label_path.read_text().strip()
            stem = label_path.name.removesuffix('_label')
            if label in self.temps:
                raise Abort('Duplicate coretemp sensor label')
            self.temps[label] = label_path.with_name(stem + '_input')
            self.crits.append(label_path.with_name(stem + '_crit'))
        if len(self.temps) != 15 or 'Package id 0' not in self.temps or sum(k.startswith('Core ') for k in self.temps) != 14:
            raise Abort('Expected package0 and 14 core temperature sensors')
        if any(int(p.read_text()) != 103000 for p in self.crits):
            raise Abort('coretemp Tjmax differs from 103C')
        self.tjmax = (msr.read(0x1A2) >> 16) & 0xff
        if self.tjmax != 103:
            raise Abort('MSR Tjmax differs from 103C')
        base = sysroot / 'devices/system/cpu'
        self.counters = {'package0': base / 'cpu0/thermal_throttle/package_throttle_count'}
        representatives = {}
        for cpu, core in sorted(topology.items()):
            representatives.setdefault(core, cpu)
        for core, cpu in representatives.items():
            self.counters[f'core{core}'] = base / f'cpu{cpu}/thermal_throttle/core_throttle_count'

    def read(self):
        # coretemp can cache for ~1s: also sample fresh package DTS every poll.
        status = self.msr.read(0x1B1)
        temperature, active = self.package_decoder(status, self.tjmax)
        temps = {label: int(path.read_text()) / 1000 for label, path in self.temps.items()}
        temps['package_dts'] = temperature
        clipping = self.msr.read(0x690)
        return {'temps_c': temps, 'counters': {k: int(p.read_text()) for k, p in self.counters.items()},
                'active_thermal': active, 'package_thermal_raw': f'0x{status:016x}',
                'package_limit_raw': f'0x{clipping:016x}', 'package_limit_active': clipping & 0xffff,
                'package_limit_names': clipping_names(clipping), **worker_request()}



def validate_cpu(records, online):
    try:
        topology = {}
        for record in records:
            fixed = {'vendor_id': 'GenuineIntel', 'cpu family': '6', 'model': '79',
                     'stepping': '1', 'physical id': '0', 'cpu cores': '14', 'siblings': '28'}
            if any(record[k] != v for k, v in fixed.items()):
                raise Abort('CPU identity/topology mismatch')
            if 'Xeon(R) CPU E5-2690 v4' not in record['model name'] or int(record['microcode'], 16) != 0xb000040:
                raise Abort('CPU model name/microcode mismatch')
            topology[int(record['processor'])] = int(record['core id'])
        if len(records) != 28 or len(topology) != 28 or set(topology) != online or 0 not in online:
            raise Abort('Expected 28 online logical CPUs including CPU0')
        counts = Counter(topology.values())
        if len(counts) != 14 or set(counts.values()) != {2}:
            raise Abort('Expected 14 physical cores / SMT2')
        return topology
    except (KeyError, ValueError, TypeError) as exc:
        raise Abort(f'Invalid CPU identity: {exc}') from exc


def decode_package(status, tjmax):
    # Conservative HOST-SPECIFIC observation check retained for this harness.
    # SDM071 reserves package MSR0x1B1 bits63:23: bit31 is NOT an architectural
    # Reading Valid flag here. The real valid bit31 belongs to core0x19C;
    # diagnostic_probe additionally samples that register on the worker.
    if not status & (1 << 31) or tjmax != 103:
        raise Abort('Package observation differs from reviewed host or Tjmax changed')
    temperature = tjmax - ((status >> 16) & 0x7f)
    if not 0 <= temperature <= tjmax:
        raise Abort('Package DTS out of range')
    return temperature, bool(status & 1)


class Monitor:
    def __init__(self, sensor, journal, deadline, clock=time.monotonic):
        self.sensor, self.journal, self.deadline, self.clock = sensor, journal, deadline, clock
        self.previous = None
        self.last_sample = None
        self.active = False
        self.phase = 'preflight'
        self.on_trip = lambda: None

    def check(self, initial=False):
        now = self.clock()
        if now >= self.deadline:
            raise Abort('60-second experiment deadline expired')
        if self.active and self.last_sample is not None and now - self.last_sample > 0.1:
            raise Abort('Safety telemetry sampling gap exceeded 100 ms')
        try:
            sample = self.sensor.read()
            temps, counters = sample['temps_c'], sample['counters']
            if not temps or any(not isinstance(v, (int, float)) or not math.isfinite(v) or not 0 <= v <= 103 for v in temps.values()):
                raise Abort('Invalid temperatures')
            if not counters or any(type(v) is not int or v < 0 for v in counters.values()):
                raise Abort('Invalid throttle counters')
            reason = None
            if max(temps.values()) >= (90 if initial else 98):
                reason = 'Initial temperature must be <90C' if initial else '98C cutoff reached'
            if sample['active_thermal']:
                reason = 'Active package thermal throttling'
            if self.previous is not None and counters != self.previous:
                reason = 'Throttle counter increase/reset/topology change'
            if reason:
                self.on_trip()  # stop owned workload before durable logging can stall
                self.journal.log('abort_sample', phase=self.phase, reason=reason, **sample)
                raise Abort(reason)
            self.previous = counters.copy()
            self.last_sample = now
            self.journal.log('telemetry', phase=self.phase, **sample)
            if self.clock() >= self.deadline or (self.active and self.clock() - now > 0.1):
                raise Abort('Telemetry read/journal exceeded safety time budget')
            return sample
        except (OSError, ValueError, KeyError, TypeError) as exc:
            raise Abort(f'Telemetry read failure: {exc}') from exc


EXPECTED = {0xCE: 0xa0080c3bf2811a00, 0x194: 0, 0x1AC: 0,
            0x1AD: 0x2020202020212323, 0x1AE: 0x2020202020202020}
TABLES = (0x1AD, 0x1AE)
WRITABLE = (0x1AC, *TABLES)


class Abort(RuntimeError):
    pass


class RestoreFailure(RuntimeError):
    pass


def raw(values):
    return {hex(k): f'0x{v:016x}' for k, v in values.items()}


def snapshot(msr):
    return {address: msr.read(address) for address in EXPECTED}


def checked_write(msr, address, value, journal=None):
    msr.write(address, value)
    observed = msr.read(address)
    if journal is not None:
        journal.log('write_readback', address=hex(address), requested=f'0x{value:016x}', observed=f'0x{observed:016x}')
    if observed != value:
        raise Abort(f'MSR {address:#x} readback mismatch: {observed:#x} != {value:#x}')


def _restore(msr, original, journal):
    # Never rewrite tables while an override might still be active.
    errors = []
    disabled = False
    try:
        checked_write(msr, 0x1AC, original[0x1AC])
        disabled = True
    except BaseException as exc:
        errors.append(f'disable override: {exc!r}')
    if disabled:
        for address in TABLES:
            try:
                checked_write(msr, address, original[address])
            except BaseException as exc:
                errors.append(f'restore {address:#x}: {exc!r}')
    after = {}
    for address in EXPECTED:
        try:
            after[address] = msr.read(address)
        except BaseException as exc:
            errors.append(f'verify {address:#x}: {exc!r}')
    if after != original:
        errors.append('Original snapshot was not restored')
    try:
        journal.log('restore_failed' if errors else 'restored', raw=raw(after), errors=errors)
    except BaseException as exc:
        errors.append(f'restore journal: {exc!r}')
    if errors:
        raise RestoreFailure('; '.join(errors))


def run_override(msr, journal, guard, workload, ratio=38, *, expected=None):
    # Explicit caller snapshot; the default legacy gate remains unchanged.
    expected = EXPECTED if expected is None else expected
    if type(ratio) is not int or ratio not in (30, 34, 35, 36, 38):
        raise Abort("Only reviewed ratios 30, 34, 35, 36, 38 are permitted")
    original = snapshot(msr)
    if original != expected:
        raise Abort('Initial MSRs/capabilities differ from the reviewed snapshot')
    guard()
    journal.log('originals', ratio=ratio, raw=raw(original))
    candidate = {0x1AD: int.from_bytes(bytes([ratio]) * 8, 'little'),
                 0x1AE: (original[0x1AE] & 0xffff000000000000) |
                         int.from_bytes(bytes([ratio]) * 6, 'little')}
    try:
        for address, value in candidate.items():
            checked_write(msr, address, value, journal)
        staged = snapshot(msr)
        journal.log('staged', raw=raw(staged))
        if staged != {**original, **candidate}:
            raise Abort('Staged table or semaphore mismatch')
        guard()
        checked_write(msr, 0x1AC, 1 << 63, journal)
        activated = snapshot(msr)
        journal.log('activated', raw=raw(activated), note='Readback is not effective-clock evidence')
        if activated != {**original, **candidate, 0x1AC: 1 << 63}:
            raise Abort('Activated snapshot mismatch')
        workload()
    finally:
        restore(msr, original, journal)


SIGNALS = {signal.SIGINT, signal.SIGTERM, signal.SIGALRM}
TURBOSTAT = ['/usr/bin/stdbuf', '-oL', '-eL', '/usr/bin/turbostat', '--quiet', '--interval', '0.5', '--num_iterations', '120',
             '--show', 'CPU,Busy%,Bzy_MHz,CoreTmp,PkgTmp,PkgWatt,Time_Of_Day_Seconds']
LIMITATIONS = ('SIGKILL, hard hang, power loss or blocked kernel/filesystem I/O can defeat software rollback. '
               'No independent hardware watchdog. Native stress timeout plus finally/SIGINT/SIGTERM/SIGALRM60s only. '
               'This is not a real-time system: requested sampling is 50ms; detected gaps >100ms abort. '
               'MSR writes may taint the kernel CPU_OUT_OF_SPEC; rollback does not undo kernel taint. '
               'Readback is not effective-clock proof. This controls all enabled active-count bins, '
               'but does not disable other hardware limits or prove unrestricted multiplier unlock.')


@contextlib.contextmanager
def block_signals():
    previous = signal.pthread_sigmask(signal.SIG_BLOCK, SIGNALS)
    try:
        yield
    finally:
        signal.pthread_sigmask(signal.SIG_SETMASK, previous)


def restore(msr, original, journal):
    # Pending SIGALRM/SIGTERM cannot interrupt the restore order/readback.
    with block_signals():
        _restore(msr, original, journal)


def unblock_child_signals():
    # Child-only preexec hook: this standalone controller is single-threaded.
    # restore_signals=True resets dispositions, NOT an inherited pthread mask.
    signal.pthread_sigmask(signal.SIG_UNBLOCK, SIGNALS)


class ProcessPool:
    """No global pkill; only process groups created here, with own sessions."""
    def __init__(self, turbo_output, stress_output):
        self.turbo_output, self.stress_output = turbo_output, stress_output
        self.jobs = []
        self.collector = None
        self.workload = None

    def _spawn(self, argv, output):
        with block_signals():
            job = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=output,
                                   stderr=subprocess.STDOUT, start_new_session=True, close_fds=True,
                                   restore_signals=True, preexec_fn=unblock_child_signals)
            self.jobs.append(job)
        return job

    def start_collector(self):
        self.collector = self._spawn(TURBOSTAT, self.turbo_output)

    def start_stress(self, workers, seconds):
        if workers != 1 or seconds not in (3, 5):
            raise Abort('Only one CPU worker and reviewed 3s/5s durations are permitted')
        with block_signals():
            self.workload = self._spawn(['/usr/bin/taskset', '-c', '2', '/usr/bin/stress',
                                         '--cpu', '1', '--timeout', f'{seconds}s'], self.stress_output)
        return self.workload

    def stop(self, job):
        if not any(item is job for item in self.jobs):
            raise Abort('Refusing to signal an unowned process')
        with block_signals():
            try:
                os.killpg(job.pid, signal.SIGTERM)
            except ProcessLookupError:
                pass
            try:
                job.wait(timeout=.2)
            except subprocess.TimeoutExpired:
                pass
            # Kill remaining descendants even if the session leader exited first.
            try:
                os.killpg(job.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            job.wait(timeout=.5)
            self.jobs.remove(job)
            if job is self.workload:
                self.workload = None

    def trip(self):
        if self.workload is not None:
            self.stop(self.workload)

    def close(self):
        errors = []
        for job in reversed(self.jobs.copy()):
            try:
                self.stop(job)
            except BaseException as exc:
                errors.append(repr(exc))
        if errors:
            raise Abort('Owned-process cleanup failed: ' + '; '.join(errors))


def run_experiment(msr, journal, monitor, pool, identity_check, clock=time.monotonic,
                   sleep=time.sleep, wall_clock=time.time, evidence_reader=None, candidates=(38,)):
    if candidates not in ((38,), (34, 35, 36)):
        raise Abort("Only reviewed candidate sequences (38,) or (34, 35, 36) are permitted")
    return _run_experiment(msr, journal, monitor, pool, identity_check, clock, sleep,
                           wall_clock, evidence_reader, candidates, EXPECTED, run_override)


def _run_experiment(msr, journal, monitor, pool, identity_check, clock, sleep,
                    wall_clock, evidence_reader, candidates, expected, override_runner):
    """Shared mechanics, not a CLI: callers must impose their own fixed gates."""
    if evidence_reader is None:
        evidence_reader = lambda phase: clock_evidence(pool.turbo_output.name, phase)

    def guard(initial=False):
        sample = monitor.check(initial=initial)
        if pool.collector is not None and pool.collector.poll() is not None:
            raise Abort('turbostat exited; refusing unmeasured stress')
        return sample

    identity_check()
    if snapshot(msr) != expected:
        raise Abort('Stock snapshot mismatch before baseline')
    monitor.check(initial=True)
    journal.log('initial_snapshot', raw=raw(snapshot(msr)))
    pool.start_collector()
    warmup = clock() + .6
    while clock() < warmup:
        guard(); sleep(.05)

    def cooldown():
        monitor.phase = 'cooldown'
        until = clock() + 8
        while True:
            sample = guard()
            if max(sample['temps_c'].values()) < 80:
                return
            if clock() >= until:
                raise Abort('Could not cool below80C between stages')
            sleep(.05)

    def phase(name, seconds):
        identity_check()
        monitor.phase = name
        guard(initial=True)
        window_start = wall_clock()
        journal.log('phase_start', phase=name, workers=1, affinity_cpu=2, seconds=seconds,
                    window_start=window_start)
        job = None
        stopped = False
        completed = False
        requests = []
        limit_masks = []
        old_trip = monitor.on_trip
        def trip():
            nonlocal stopped
            if job is not None and not stopped:
                pool.stop(job); stopped = True
        try:
            with block_signals():
                job = pool.start_stress(1, seconds)
                started = clock()
            monitor.active = True
            monitor.on_trip = trip
            while True:
                sample = guard()
                requests.append(sample.get('worker_request_ratio'))
                limit_masks.append(sample.get('package_limit_active'))
                result = job.poll()
                elapsed = clock() - started
                if result is not None:
                    if result != 0 or elapsed < seconds - .25:
                        raise Abort(f'{name}: invalid stress exit {result} after {elapsed}s')
                    completed = True
                    break
                if elapsed > seconds + .5:
                    raise Abort(f'{name}: stress timeout grace exceeded')
                sleep(.05)
        finally:
            window_end = wall_clock()
            with block_signals():
                try:
                    if job is not None and not stopped:
                        pool.stop(job)
                finally:
                    monitor.active = False
                    monitor.on_trip = old_trip
            journal.log('phase_end', phase=name, completed=completed, window_end=window_end)
        record = {'phase': name, 'window_start': window_start, 'window_end': window_end,
                  'requested_ratios': requests, 'package_limit_masks': limit_masks}
        measured = evidence_reader(record)
        journal.log('clock_evidence', phase=name, **measured)
        if measured['count'] < 3:
            raise Abort('Insufficient effective-clock samples for ' + name)
        record['clock'] = measured
        return record

    phase('stock_before_1', 3)
    cooldown()
    control = []
    override_runner(msr, journal, lambda: guard(initial=True),
                 lambda: control.append(phase('control30_1', 5)), ratio=30)
    data = control[0]['clock']
    obeyed = (data['count'] >= 3 and 2950 <= data['median_mhz'] <= 3050 and
              data['min_mhz'] >= 2900 and data['max_mhz'] <= 3100 and
              any(isinstance(r, int) and r > 30 for r in control[0]['requested_ratios']))
    journal.log('control_gate', passed=obeyed, evidence=data,
                note='Requires effective3000MHz despite software requesting >30x')
    if not obeyed:
        raise Abort('30x control not demonstrated; restored stock; candidates NOT attempted')
    cooldown()
    for ratio in candidates:
        override_runner(msr, journal, lambda: guard(initial=True),
                     lambda: phase(f'candidate{ratio}_1', 5), ratio=ratio)
        cooldown()
    phase('stock_after_1', 3)
    monitor.phase = 'post_restore'
    guard()
    journal.log('completed', interpretation='Evaluate real clocks and clipping reasons; not register echo.')


def read_identity():
    records = []
    for block in Path('/proc/cpuinfo').read_text().strip().split('\n\n'):
        records.append({k.strip(): v.strip() for line in block.splitlines() if ':' in line
                        for k, v in [line.split(':', 1)]})
    online = set()
    for part in Path('/sys/devices/system/cpu/online').read_text().strip().split(','):
        bounds = [int(n) for n in part.split('-')]
        online.update(range(bounds[0], bounds[-1] + 1))
    topology = validate_cpu(records, online)
    if topology.get(2) != 2 or {cpu for cpu, core in topology.items() if core == 2} != {2, 16}:
        raise Abort('Reviewed CPU2/core2/SMT sibling16 topology changed')
    if 2 not in os.sched_getaffinity(0):
        raise Abort('CPU2 is outside the caller affinity/cpuset; refusing to expand it')
    return topology


@contextlib.contextmanager
def runtime_signals():
    def interrupted(number, frame):
        raise Abort(f'Interrupted by {signal.Signals(number).name}')
    previous = {sig: signal.getsignal(sig) for sig in SIGNALS}
    try:
        for sig in SIGNALS:
            signal.signal(sig, interrupted)
        signal.setitimer(signal.ITIMER_REAL, 60)
        yield
    finally:
        signal.setitimer(signal.ITIMER_REAL, 0)
        for sig, handler in previous.items():
            signal.signal(sig, handler)


def dry_plan(candidates=(38,)):
    return {'mode':'dry-run', 'hardware_access':False, 'ratios':[30,*candidates],
            'worker_count':1, 'affinity_cpu':2, 'require_30x_control_before_38x':True,
            'phases':['stock_before_1:3s','control30_1:5s',
                      *[f'candidate{r}_1:5s' for r in candidates], 'stock_after_1:3s'],
            'expected_msrs':raw(EXPECTED),
            'write_allowlist':{hex(k):[hex(v) for v in sorted(vs)] for k,vs in MSR.ALLOWED_WRITES.items()},
            'scope':'Equal limits for active-core counts1..14; fields15..16 preserved. ONE worker only.',
            'unchanged':['voltage','BCLK','BIOS','power limits','protections','governor','online CPUs','0x1AF','PERF_CTL'],
            'diagnostics':'Read-only CPU2 PERF_CTL0x199 and package clipping0x690; no log-bit clearing.',
            'control_gate':'At least3 settled samples near3000MHz while software requests >30x, else no candidate.',
            'turbostat_command':TURBOSTAT, 'start_temperature':'<90C', 'stop_temperature':'>=98C',
            'between_phases':'cool below80C, at most8s per cooldown',
            'poll_seconds':.05, 'maximum_detected_poll_gap_seconds':.1, 'deadline_seconds':60,
            'rollback_order':['disable0x1AC and verify','restore0x1AD and0x1AE','verify original snapshot'],
            'limitations':LIMITATIONS}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, epilog=LIMITATIONS)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--dry-run', action='store_true', help='Default: print plan; no MSR/sysfs reads or stress')
    modes.add_argument('--execute', action='store_true', help='Explicit live MSR writes and one pinned CPU worker; requires root')
    parser.add_argument('--journal', type=Path, help='New JSONL path; existing files are never overwritten')
    parser.add_argument('--boundary', action='store_true', help='Reviewed 34x/35x/36x sequence after 30x control; still ONE worker')
    args = parser.parse_args(argv)
    candidates = (34, 35, 36) if args.boundary else (38,)
    if not args.execute:
        print(json.dumps(dry_plan(candidates), indent=2))
        return 0
    if os.geteuid() != 0:
        print('ERROR: --execute requires authenticated root; no automatic sudo/module loading.', file=sys.stderr)
        return 2
    path = args.journal or Path(__file__).resolve().parent / f'controlled-turbo-{uuid.uuid4().hex}.jsonl'
    print(f'Journal: {path}\nWARNING: {LIMITATIONS}', file=sys.stderr, flush=True)
    status = 2
    try:
        with Journal(path) as journal:
            journal.log('start', plan=dry_plan(candidates), execution=True)
            try:
                with runtime_signals(), contextlib.ExitStack() as stack:
                    lockfd = os.open('/run/lock/xeon-override-stress38.lock', os.O_CREAT | os.O_RDWR | os.O_CLOEXEC | os.O_NOFOLLOW, 0o600)
                    stack.callback(os.close, lockfd)
                    fcntl.flock(lockfd, fcntl.LOCK_EX | fcntl.LOCK_NB)
                    topology = read_identity()
                    for executable in ('/usr/bin/stress', '/usr/bin/taskset', '/usr/bin/turbostat', '/usr/bin/stdbuf'):
                        if not os.access(executable, os.X_OK):
                            raise Abort(f'Missing executable: {executable}')
                    turbo = stack.enter_context(open(str(path) + '.turbostat.log', 'x'))
                    stress = stack.enter_context(open(str(path) + '.stress.log', 'x'))
                    msr = stack.enter_context(MSR())
                    sensors = LinuxSensors(msr, topology)
                    monitor = Monitor(sensors, journal, time.monotonic() + 60)
                    pool = ProcessPool(turbo, stress)
                    # LIFO: stop/reap collector before closing MSR or log descriptors.
                    stack.callback(pool.close)
                    def identity_check():
                        if read_identity() != topology:
                            raise Abort('CPU topology changed during experiment')
                    run_experiment(msr, journal, monitor, pool, identity_check, candidates=candidates)
                    status = 0
            except RestoreFailure as exc:
                status = 3
                journal.log('fatal_restore_failure', error=repr(exc))
                print(f'FATAL: restoration NOT verified: {exc}', file=sys.stderr)
            except BaseException as exc:
                status = 2
                journal.log('abort', error=repr(exc))
                print(f'ABORT: {exc}', file=sys.stderr)
            journal.log('exit', status=status)
    except BaseException as exc:
        print(f'ERROR: {exc!r}; review durable journal and restoration state.', file=sys.stderr)
        return status if status == 3 else 2
    return status


if __name__ == '__main__':
    sys.exit(main())


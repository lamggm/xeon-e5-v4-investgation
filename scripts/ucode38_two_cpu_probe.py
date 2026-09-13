#!/usr/bin/env python3
"""Exact ucode38 window: CPUs0/2 online, stock->30x->35x->36x->stock.

One checked scalar worker on CPU2. Hotplug and ratio state are restored and
independently audited. No mailbox, policy, voltage, BCLK or firmware writes.
"""
import json
import os
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True

import controlled_turbo as h
import diagnostic_probe as d
import ucode38_ratio_probe as u
from mailbox_get01 import read_host_identity_ucode38
from safety_state import RecoveryState

SYS = Path('/sys/devices/system/cpu')
KEEP = {0, 2}
FULL = set(range(28))


def cpu_set(text):
    result = set()
    for piece in text.strip().split(','):
        if not piece:
            continue
        bounds = piece.split('-')
        if len(bounds) not in (1, 2):
            raise h.Abort('Malformed CPU list')
        first, last = int(bounds[0]), int(bounds[-1])
        if first < 0 or last < first:
            raise h.Abort('Malformed CPU list')
        result.update(range(first, last + 1))
    return result


class Backend:
    def online(self):
        return cpu_set((SYS / 'online').read_text())

    def settings(self):
        values = {}
        for cpu in sorted(self.online()):
            root = SYS / f'cpu{cpu}'
            for part in ('power/energy_perf_bias', 'cpufreq/scaling_governor',
                         'cpufreq/scaling_min_freq', 'cpufreq/scaling_max_freq'):
                path = root / part
                values[str(path)] = path.read_text().strip()
        return values

    def set_online(self, cpu, state):
        if type(cpu) is not int or cpu not in set(range(1, 28)) or (not state and cpu in KEEP):
            raise h.Abort('Hotplug CPU outside exact allowlist')
        (SYS / f'cpu{cpu}/online').write_text('1\n' if state else '0\n')

    def restore_settings(self, saved):
        current = self.settings()
        if set(current) != set(saved):
            raise h.RestoreFailure('Policy path set changed after CPU restoration')
        for path, original in saved.items():
            if current[path] != original:
                Path(path).write_text(original + '\n')
        if self.settings() != saved:
            raise h.RestoreFailure('CPU policies did not restore')


@h.contextlib.contextmanager
def offline_window(backend, journal, clock=time.monotonic, preflight=None, *, recovery):
    original = backend.online()
    if original != FULL:
        raise h.Abort('Expected all CPUs0-27 online before reduced window')
    settings = backend.settings()
    journal.log('hotplug_original', online=sorted(original), settings=settings,
                keep=sorted(KEEP))
    if preflight is not None:
        # Deliberately after policy inventory and immediately before mutations.
        preflight(journal)
    started = clock()
    body_error = None
    try:
        for cpu in sorted(original - KEEP, reverse=True):
            journal.log('hotplug_intent', cpu=cpu, online=False)
            with h.block_signals():
                backend.set_online(cpu, False)
                if cpu in backend.online():
                    raise h.Abort(f'CPU{cpu} remained online')
        if backend.online() != KEEP:
            raise h.Abort('Unexpected online mask after reduction')
        journal.log('hotplug_reduced', online=sorted(backend.online()))
        yield
    except BaseException as exc:
        body_error = exc
        raise
    finally:
        errors = []
        pending_signal = None
        previous_mask = h.signal.pthread_sigmask(h.signal.SIG_BLOCK, h.SIGNALS)
        try:
            recovery.require_safe(journal, body_error)
            for cpu in sorted(original):
                try:
                    if cpu not in backend.online():
                        backend.set_online(cpu, True)
                except BaseException as exc:
                    errors.append(f'cpu{cpu}: {exc!r}')
            try:
                backend.restore_settings(settings)
                recovery.policies_restored = True
            except BaseException as exc:
                errors.append(f'policies: {exc!r}')
            try:
                online = backend.online()
                if online != original:
                    errors.append(f'online mismatch: {sorted(online)}')
                recovery.topology_restored = online == original
            except BaseException as exc:
                online = set()
                errors.append(f'online audit: {exc!r}')
            elapsed = clock() - started
            if elapsed > 60:
                errors.append(f'reduced/restoration window exceeded 60s: {elapsed:.6f}')
            try:
                journal.log('hotplug_restored', online=sorted(online), errors=errors,
                            seconds=elapsed, recovery=recovery.report())
            except BaseException as exc:
                errors.append(f'hotplug journal: {exc!r}')
        finally:
            try:
                h.signal.pthread_sigmask(h.signal.SIG_SETMASK, previous_mask)
            except BaseException as exc:
                pending_signal = exc
        if errors:
            raise h.RestoreFailure('; '.join(errors) +
                                   (f'; pending signal: {pending_signal!r}' if pending_signal else '') +
                                   (f'; original error: {body_error!r}' if body_error else ''))
        if pending_signal is not None:
            raise pending_signal


def affinity_preflight(journal):
    stranded = []
    threads = 0
    for path in Path('/proc').glob('[0-9]*/task/[0-9]*/status'):
        try:
            fields = {line.split(':', 1)[0]: line.split(':', 1)[1].strip()
                      for line in path.read_text().splitlines() if ':' in line}
            if fields.get('State', '').startswith('Z'):
                continue
            tid = int(path.parent.name)
            try:
                stat = (Path('/proc') / str(tid) / 'stat').read_text()
                # /proc/TID/stat field9 is task flags; PF_KTHREAD=0x00200000.
                # Split after the final ')' because comm may contain spaces/parens.
                flags = int(stat.rsplit(')', 1)[1].split()[6])
            except FileNotFoundError:
                continue
            except PermissionError as exc:
                raise h.Abort(f'Cannot classify task: TID {tid}') from exc
            except (ValueError, IndexError) as exc:
                raise h.Abort(f'Malformed task stat: TID {tid}') from exc
            if flags & 0x00200000:
                continue
            affinity = os.sched_getaffinity(tid)
            threads += 1
            if not affinity & KEEP:
                stranded.append({'tid': tid, 'name': fields.get('Name'),
                                 'affinity': sorted(affinity)})
        except (FileNotFoundError, ProcessLookupError):
            continue
        except PermissionError as exc:
            raise h.Abort(f'Cannot inspect task affinity: {path}') from exc
    for path in Path('/sys/fs/cgroup').rglob('cpuset.cpus'):
        try:
            configured = path.read_text().strip()
        except FileNotFoundError:
            continue
        except PermissionError as exc:
            raise h.Abort(f'Cannot inspect cpuset: {path}') from exc
        if configured and not cpu_set(configured) & KEEP:
            stranded.append({'cpuset': str(path), 'configured': configured})
    journal.log('affinity_preflight', userspace_threads=threads, stranded=stranded)
    if stranded:
        raise h.Abort('Affinities/cpusets would be stranded by CPUs0/2 window')


def reduced_identity(full_identity):
    if cpu_set((SYS / 'online').read_text()) != KEEP:
        raise h.Abort('Online mask changed during reduced window')
    records = [{k.strip(): v.strip() for line in block.splitlines() if ':' in line
                for k, v in [line.split(':', 1)]}
               for block in Path('/proc/cpuinfo').read_text().strip().split('\n\n')]
    topology = {}
    # Linux proc.c reports online package siblings and booted_cores;
    # remove_siblinginfo() reduces both during hotplug. They are not
    # immutable physical SKU capacities in this reduced window.
    fixed = {'vendor_id': 'GenuineIntel', 'cpu family': '6', 'model': '79',
             'stepping': '1', 'physical id': '0', 'cpu cores': '2', 'siblings': '2'}
    try:
        for record in records:
            mismatch = {k: {'expected': value, 'observed': record.get(k)}
                        for k, value in fixed.items() if record.get(k) != value}
            if mismatch:
                raise h.Abort(f'Reduced CPU identity mismatch: {mismatch!r}')
            if ('Xeon(R) CPU E5-2690 v4' not in record['model name'] or
                    int(record['microcode'], 16) != 0x0b000038):
                raise h.Abort('Reduced window requires microcode 0x0b000038')
            topology[int(record['processor'])] = int(record['core id'])
    except (KeyError, ValueError, TypeError) as exc:
        raise h.Abort(f'Invalid reduced CPU identity: {exc}') from exc
    expected = {cpu: full_identity['topology'][cpu] for cpu in KEEP}
    if topology != expected or expected != {0: 0, 2: 2}:
        raise h.Abort(f'Reduced topology mismatch: {topology!r}')
    if Path('/proc/cmdline').read_text().strip() != full_identity['cmdline']:
        raise h.Abort('Kernel command line changed')
    if Path('/proc/sys/kernel/random/boot_id').read_text().strip() != full_identity['boot_id']:
        raise h.Abort('Boot identity changed')
    return topology


class ReducedSensors(d.DiagnosticSensors):
    def __init__(self, msr):
        self.msr = msr
        self.package_decoder = u.decode_package
        self.tjmax = (msr.read(0x1A2) >> 16) & 0xff
        if self.tjmax != 103:
            raise h.Abort('Tjmax changed')
        self.temps = {}
        self.crits = []
        inventory = {}
        for hw in Path('/sys/class/hwmon').glob('hwmon*'):
            try:
                if (hw / 'name').read_text().strip() != 'coretemp':
                    continue
            except OSError:
                continue
            for label_path in hw.glob('temp*_label'):
                label = label_path.read_text().strip()
                stem = label_path.name.removesuffix('_label')
                inventory[label] = str(label_path)
                if label in {'Package id 0', 'Core 0', 'Core 2'}:
                    self.temps[label] = label_path.with_name(stem + '_input')
                    self.crits.append(label_path.with_name(stem + '_crit'))
        if set(self.temps) != {'Package id 0', 'Core 0', 'Core 2'}:
            raise h.Abort(f'Unexpected retained thermal sensors: {inventory}')
        if any(int(path.read_text()) != 103000 for path in self.crits):
            raise h.Abort('coretemp Tjmax differs from 103C')
        self.counters = {
            'package0': SYS / 'cpu0/thermal_throttle/package_throttle_count',
            'core0': SYS / 'cpu0/thermal_throttle/core_throttle_count',
            'core2': SYS / 'cpu2/thermal_throttle/core_throttle_count',
        }
        self.inventory = inventory


def dry_plan():
    plan = u.dry_plan()
    plan.update({
        'hotplug': True,
        'keep_online': [0, 2],
        'online_during_window': 'exactly logical CPUs0 and2 (two physical cores, SMT siblings offline)',
        'hotplug_deadline_seconds': 60,
        'restoration_audit': ['all CPUs0-27 online', 'all snapshotted CPU policies',
                              'original process affinity', 'exact full boot/topology identity',
                              'ratio/control/power snapshots'],
    })
    plan['unchanged'] = [x for x in plan['unchanged'] if x != 'online CPUs']
    return plan


def cleanup_before_reactivation(pool, msr, initial_msr, journal, original_error):
    """Stop owned children, then restore/verify ratios while CPUs remain offline."""
    errors = []
    pending_signal = None
    previous_mask = h.signal.pthread_sigmask(h.signal.SIG_BLOCK, h.SIGNALS)
    try:
        try:
            pool.close()
        except BaseException as exc:
            errors.append(f'owned-process cleanup: {exc!r}')
            try:
                pool.close()
            except BaseException as retry:
                errors.append(f'owned-process cleanup retry: {retry!r}')
        try:
            observed = h.snapshot(msr)
            if observed != initial_msr:
                h.restore(msr, initial_msr, journal)
            final = h.snapshot(msr)
            if final != initial_msr:
                errors.append(f'ratio snapshot mismatch: {h.raw(final)}')
        except BaseException as exc:
            errors.append(f'ratio restore/audit: {exc!r}')
        try:
            journal.log('pre_reactivation_ratio_verified', passed=not errors,
                        raw=h.raw(h.snapshot(msr)), errors=errors,
                        original_error=repr(original_error))
        except BaseException as exc:
            errors.append(f'pre-reactivation journal/audit: {exc!r}')
    finally:
        try:
            h.signal.pthread_sigmask(h.signal.SIG_SETMASK, previous_mask)
        except BaseException as exc:
            pending_signal = exc
    if errors:
        raise h.RestoreFailure('; '.join(errors) +
                               (f'; pending signal: {pending_signal!r}' if pending_signal else '') +
                               (f'; original error: {original_error!r}' if original_error else ''))
    if pending_signal is not None:
        raise pending_signal


def full_audit(backend, msr, identity_before, initial_msr, extra_before,
               settings_before, original_affinity):
    """Run every read independently and log exactly the snapshots validated."""
    errors = []
    observed = {}
    checks = (
        ('online', lambda: sorted(backend.online()), list(range(28))),
        ('affinity', lambda: sorted(os.sched_getaffinity(0)), sorted(original_affinity)),
        ('identity', read_host_identity_ucode38, identity_before),
        ('ratios', lambda: h.snapshot(msr), initial_msr),
        ('extra', lambda: d.extra_snapshot(msr), extra_before),
        ('cpu_settings', backend.settings, settings_before),
    )
    for name, reader, expected in checks:
        try:
            value = reader()
            observed[name] = h.raw(value) if name == 'ratios' else value
            if value != expected:
                errors.append(f'{name} mismatch')
        except BaseException as exc:
            observed[name] = {'read_error': repr(exc)}
            errors.append(f'{name} read failure: {exc!r}')
    return observed, errors


def execute_live(args, journal, original_affinity):
    backend = Backend()
    with h.runtime_signals(), h.contextlib.ExitStack() as stack:
        with h.block_signals():
            lockfd = h.os.open('/run/lock/xeon-override-stress38.lock',
                               h.os.O_RDONLY | h.os.O_CLOEXEC | h.os.O_NOFOLLOW)
            stack.callback(h.os.close, lockfd)
            h.fcntl.flock(lockfd, h.fcntl.LOCK_EX | h.fcntl.LOCK_NB)
        identity_before = read_host_identity_ucode38()
        journal.log('identity_before', **identity_before, worker_hashes=u.verify_worker())
        for executable in ('/usr/bin/taskset', '/usr/bin/turbostat', '/usr/bin/stdbuf',
                           str(d.ROOT / 'verified_worker')):
            if not h.os.access(executable, h.os.X_OK):
                raise h.Abort('Missing executable: ' + executable)
        with h.block_signals():
            msr = stack.enter_context(u.MSR())
        initial_msr = h.snapshot(msr)
        if initial_msr != u.EXPECTED:
            raise h.Abort('Exact microcode38 stock snapshot mismatch')
        extra_before = d.extra_snapshot(msr)
        settings_before = backend.settings()
        journal.log('extra_before', **extra_before, cpu_settings=settings_before,
                    ratio_snapshot=h.raw(initial_msr))
        full_sensor = u.Sensors(msr, identity_before['topology'])
        h.Monitor(full_sensor, journal, time.monotonic() + 60).check(initial=True)

        window_error = None
        recovery = RecoveryState(initial_msr, lambda: h.snapshot(msr))
        try:
            with offline_window(backend, journal, preflight=affinity_preflight, recovery=recovery):
                os.sched_setaffinity(0, {0})
                reduced_identity(identity_before)
                sensor = ReducedSensors(msr)
                monitor = h.Monitor(sensor, journal, time.monotonic() + 60)
                baseline = monitor.check(initial=True)
                journal.log('reduced_baseline', sample=baseline, inventory=sensor.inventory)
                turbo = stack.enter_context(open(str(args.journal) + '.turbostat.log', 'x'))
                worker = stack.enter_context(open(str(args.journal) + '.worker.log', 'x'))
                pool = u.Pool(turbo, worker, journal)
                recovery.pool = pool
                body_error = None
                try:
                    def identity_check():
                        reduced_identity(identity_before)
                    def evidence(phase):
                        pool.verify_result()
                        return h.clock_evidence(turbo.name, phase)
                    u.run_experiment(msr, journal, monitor, pool, identity_check,
                                     evidence_reader=evidence)
                except BaseException as exc:
                    body_error = exc
                finally:
                    cleanup_before_reactivation(pool, msr, initial_msr, journal, body_error)
                if body_error is not None:
                    raise body_error
        except BaseException as exc:
            window_error = exc

        affinity_error = None
        try:
            with h.block_signals():
                os.sched_setaffinity(0, original_affinity)
        except BaseException as exc:
            affinity_error = exc

        observed, audit_errors = full_audit(
            backend, msr, identity_before, initial_msr, extra_before,
            settings_before, original_affinity)
        if affinity_error is not None:
            audit_errors.insert(0, f'affinity restoration: {affinity_error!r}')
        recovery.affinity_restored = observed.get('affinity') == sorted(original_affinity)
        recovery.topology_restored = observed.get('online') == sorted(FULL)
        recovery.policies_restored = observed.get('cpu_settings') == settings_before
        recovery.ratios_verified = observed.get('ratios') == h.raw(initial_msr)
        recovery.independent_read_complete = 'read_error' not in observed.get('ratios', {'read_error': None})
        recovery.finish(audit_errors)
        try:
            journal.log('final_audit', passed=not audit_errors, errors=audit_errors,
                        observed=observed, original_error=repr(window_error),
                        recovery=recovery.report())
        except BaseException as exc:
            if recovery.state != 'RESTORED_VERIFIED':
                raise h.RestoreFailure('; '.join(audit_errors) +
                    f'; final audit journal: {exc!r}; original error: {window_error!r}') from exc
            raise h.Abort('Experiment failed; restoration independently verified; ' +
                          f'final audit journal: {exc!r}; original error: {window_error!r}') from exc
        if audit_errors:
            raise h.RestoreFailure('; '.join(audit_errors) +
                                   (f'; original error: {window_error!r}' if window_error else ''))
        if window_error is not None:
            if isinstance(window_error, h.RestoreFailure) and recovery.state == 'RESTORED_VERIFIED':
                raise h.Abort('Experiment failed; restoration independently verified: ' + repr(window_error)) from window_error
            raise window_error


def main(argv=None):
    parser = h.argparse.ArgumentParser(description=__doc__, epilog=h.LIMITATIONS,
                                       allow_abbrev=False)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--dry-run', action='store_true')
    modes.add_argument('--execute', action='store_true')
    parser.add_argument('--authorized-hotplug', action='store_true')
    parser.add_argument('--journal', type=Path, help='NEW JSONL in an existing directory')
    args = parser.parse_args(argv)
    if not args.execute:
        print(json.dumps(dry_plan(), indent=2))
        return 0
    if not args.authorized_hotplug:
        parser.error('--execute requires --authorized-hotplug')
    if args.journal is None:
        parser.error('--execute requires NEW --journal')
    if os.geteuid() != 0:
        print('Authenticated root required; no automatic sudo or module loading', file=sys.stderr)
        return 2
    if os.path.lexists(args.journal) or not args.journal.parent.is_dir():
        print('ERROR: requires NEW journal in an existing directory', file=sys.stderr)
        return 2

    print('WARNING: host-wide CPU hotplug. ' + h.LIMITATIONS, file=sys.stderr, flush=True)
    status = 2
    original_affinity = os.sched_getaffinity(0)
    try:
        with h.Journal(args.journal) as journal:
            journal.log('start', plan=dry_plan(), execution=True)
            try:
                execute_live(args, journal, original_affinity)
                status = 0
            except h.RestoreFailure as exc:
                status = 3
                journal.log('fatal_restore_failure', error=repr(exc))
                print('FATAL: restoration NOT verified: ' + str(exc), file=sys.stderr)
            except BaseException as exc:
                status = 2
                journal.log('abort', error=repr(exc))
                print('ABORT: ' + str(exc), file=sys.stderr)
            try:
                os.sched_setaffinity(0, original_affinity)
            except BaseException as exc:
                status = 3
                journal.log('fatal_affinity_restore_failure', error=repr(exc))
                print('FATAL: affinity restoration failed: ' + repr(exc), file=sys.stderr)
            journal.log('exit', status=status)
    except BaseException as exc:
        status = 3
        print('FATAL: journal/setup/cleanup failure: ' + repr(exc), file=sys.stderr)
    print(json.dumps({'status': status, 'journal': str(args.journal)}))
    return status


if __name__ == '__main__':
    raise SystemExit(main())

#!/usr/bin/env python3
"""Bounded one-worker diagnostic probe. No voltage/power/protection changes."""
import json
import math
from pathlib import Path
import controlled_turbo as h

ROOT = Path(__file__).resolve().parent

class VerifiedPool(h.ProcessPool):
    def __init__(self, turbo_output, stress_output, kind, journal):
        super().__init__(turbo_output, stress_output)
        if kind not in ('scalar', 'sse2'):
            raise h.Abort('Unreviewed workload')
        self.kind, self.journal = kind, journal
        self.offset, self.seconds = 0, None

    def start_stress(self, workers, seconds):
        if workers != 1 or seconds not in (3, 5):
            raise h.Abort('Only one CPU2 worker for 3s/5s')
        self.stress_output.flush()
        self.offset = Path(self.stress_output.name).stat().st_size
        self.seconds = seconds
        with h.block_signals():
            self.workload = self._spawn(['/usr/bin/taskset', '-c', '2',
                str(ROOT/'verified_worker'), self.kind, str(seconds)], self.stress_output)
        return self.workload

    def verify_result(self):
        try:
            record = json.loads(Path(self.stress_output.name).read_text()[self.offset:])
            elapsed = record['elapsed']
            valid = (record['verified'] is True and record['kind'] == self.kind and
                type(record['blocks']) is int and record['blocks'] > 0 and
                record['affinity'] == [2] and math.isfinite(elapsed) and
                self.seconds - .1 <= elapsed <= self.seconds + .5 and
                record['result'] == (4142101520 if self.kind == 'scalar' else 1.0))
        except (OSError, ValueError, KeyError, TypeError) as exc:
            raise h.Abort(f'Invalid checked-workload result: {exc}') from exc
        if not valid:
            raise h.Abort('Workload correctness/identity/duration verification failed')
        self.journal.log('verified_workload', **record)
        return record


def policy_snapshot(base=Path('/sys/devices/system/cpu')):
    paths = sorted(base.glob('cpu[0-9]*/power/energy_perf_bias'))
    paths.append(base/'cpu2/cpufreq/scaling_governor')
    return {str(p): p.read_text().strip() for p in paths}


@h.contextlib.contextmanager
def policy(mode, journal, base=Path('/sys/devices/system/cpu')):
    if mode not in ('none', 'epb', 'performance'):
        raise h.Abort('Unreviewed policy')
    original = policy_snapshot(base)
    journal.log('policy_originals', mode=mode, values=original)
    if mode == 'none':
        yield
        if policy_snapshot(base) != original:
            raise h.Abort('Policy changed externally during no-change reference')
        journal.log('policy_unchanged', values=original)
        return
    leaf, target, expected = ('power/energy_perf_bias', '0', '6') if mode == 'epb' else (
        'cpufreq/scaling_governor', 'performance', 'schedutil')
    path = base/'cpu2'/leaf
    if original[str(path)] != expected:
        raise h.Abort('Initial policy differs from reviewed state')
    journal.log('policy_write_intent', path=str(path), value=target)
    try:
        with h.block_signals():
            path.write_text(target+'\n')
            observed = policy_snapshot(base)
            if observed[str(path)] != target:
                raise h.Abort('Policy readback mismatch')
            permitted = {str(path)}
            if mode == 'epb': permitted.add(str(base/'cpu16'/leaf))
            if any(v != original[p] for p,v in observed.items() if p not in permitted):
                raise h.Abort('Policy write affected an unreviewed CPU')
            journal.log('policy_applied', mode=mode, values=observed)
        yield
    finally:
        with h.block_signals():
            try:
                path.write_text(original[str(path)]+'\n')
                restored = policy_snapshot(base)
                if restored != original:
                    raise h.RestoreFailure('Policy original snapshot not restored')
                journal.log('policy_restored', values=restored)
            except Exception as exc:
                raise h.RestoreFailure(f'Policy restoration failed: {exc}') from exc


class DiagnosticMSR(h.MSR):
    READABLE = h.MSR.READABLE | {0x606, 0x610, 0x614}


def read_worker_diagnostics():
    fd = h.os.open('/dev/cpu/2/msr', h.os.O_RDONLY | h.os.O_CLOEXEC)
    try:
        result = {}
        for address, name in ((0x19C, 'worker_thermal_raw'), (0x198, 'worker_perf_status_raw')):
            data = h.os.pread(fd, 8, address)
            if len(data) != 8:
                raise OSError('Short worker diagnostic MSR read')
            result[name] = hex(int.from_bytes(data, 'little'))
        return result
    finally:
        h.os.close(fd)


class DiagnosticSensors(h.LinuxSensors):
    def read(self):
        sample = super().read()
        extra = read_worker_diagnostics()
        status = int(extra['worker_thermal_raw'], 16)
        if not status & (1 << 31):
            raise h.Abort('Invalid worker thermal DTS')
        sample['temps_c']['worker_dts'] = 103 - ((status >> 16) & 127)
        sample['active_thermal'] = sample['active_thermal'] or bool(status & 1)
        return {**sample, **extra}


def extra_snapshot(msr):
    return {'msrs': h.raw({a:msr.read(a) for a in (0x606, 0x610, 0x614)}),
            'policies': policy_snapshot(),
            'powercap': {str(p):p.read_text().strip() for p in Path('/sys/class/powercap/intel-rapl:0').glob('*')
                         if p.is_file() and p.name.startswith(('constraint_', 'enabled', 'name'))}}


def main(argv=None):
    import hashlib
    parser = h.argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--execute', action='store_true')
    modes.add_argument('--dry-run', action='store_true')
    parser.add_argument('--workload', choices=('scalar','sse2'), default='scalar')
    parser.add_argument('--policy', choices=('none','epb','performance'), default='none')
    parser.add_argument('--journal', type=Path)
    args = parser.parse_args(argv)
    plan = {**h.dry_plan((34,35,36)), 'workload':args.workload, 'policy':args.policy,
            'policy_scope':'CPU2 only (EPB may be shared with SMT sibling16); journaled and restored',
            'verified_workload':True,
            'extra_read_only_msrs':['package 0x606','package 0x610','package 0x614','CPU2 0x19C','CPU2 0x198']}
    plan['unchanged'] = [x for x in plan['unchanged'] if not (x == 'governor' and args.policy == 'performance')]
    if not args.execute:
        print(json.dumps(plan, indent=2))
        return 0
    if h.os.geteuid() != 0:
        print('Authenticated root required for --execute', file=h.sys.stderr)
        return 2
    if args.journal is None:
        parser.error('--execute requires a NEW --journal path')
    print('WARNING: '+h.LIMITATIONS, file=h.sys.stderr, flush=True)
    status = 2
    try:
        with h.Journal(args.journal) as journal:
            journal.log('start', plan=plan, execution=True,
                        worker_sha256=hashlib.sha256((ROOT/'verified_worker').read_bytes()).hexdigest())
            try:
                with h.runtime_signals(), h.contextlib.ExitStack() as stack:
                    fd = h.os.open('/run/lock/xeon-override-stress38.lock',
                        h.os.O_CREAT | h.os.O_RDWR | h.os.O_CLOEXEC | h.os.O_NOFOLLOW, 0o600)
                    stack.callback(h.os.close, fd)
                    h.fcntl.flock(fd, h.fcntl.LOCK_EX | h.fcntl.LOCK_NB)
                    topology = h.read_identity()
                    msr = stack.enter_context(DiagnosticMSR())
                    if h.snapshot(msr) != h.EXPECTED:
                        raise h.Abort('Initial stock mismatch')
                    before = extra_snapshot(msr)
                    journal.log('extra_before', **before)
                    sensor = DiagnosticSensors(msr, topology)
                    monitor = h.Monitor(sensor, journal, h.time.monotonic()+60)
                    monitor.check(initial=True)
                    turbo = stack.enter_context(open(str(args.journal)+'.turbostat.log', 'x'))
                    output = stack.enter_context(open(str(args.journal)+'.worker.log', 'x'))
                    pool = VerifiedPool(turbo, output, args.workload, journal)
                    stack.callback(pool.close)
                    def identity():
                        if h.read_identity() != topology: raise h.Abort('Topology changed')
                    def evidence(phase):
                        pool.verify_result()
                        return h.clock_evidence(turbo.name, phase)
                    with policy(args.policy, journal):
                        h.run_experiment(msr, journal, monitor, pool, identity,
                            evidence_reader=evidence, candidates=(34,35,36))
                    after = extra_snapshot(msr)
                    journal.log('extra_after', **after)
                    if after != before or h.snapshot(msr) != h.EXPECTED:
                        raise h.RestoreFailure('Independent full snapshot mismatch')
                    status = 0
            except h.RestoreFailure as exc:
                journal.log('fatal_restore_failure', error=repr(exc)); status = 3
            except BaseException as exc:
                journal.log('abort', error=repr(exc)); status = 2
            journal.log('exit', status=status)
    except BaseException as exc:
        print(repr(exc), file=h.sys.stderr)
    return status


if __name__ == '__main__':
    raise SystemExit(main())

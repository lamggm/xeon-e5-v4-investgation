#!/usr/bin/env python3
"""Separate exact microcode38 probe: stock -> 30 control -> 35 -> 36 -> stock.
One CPU2 scalar checked worker; all active-count bins1..14; no policy changes.
"""
import sys
sys.dont_write_bytecode = True
import json
from pathlib import Path
import controlled_turbo as h
import diagnostic_probe as d
from mailbox_get01 import read_host_identity_ucode38 as read_identity

EXPECTED = {**h.EXPECTED, 0xCE: 0x20080c3bf2811a00}


class MSR(d.DiagnosticMSR):
    # Deliberately narrower than legacy: no 34x/38x and no other writes.
    ALLOWED_WRITES = {
        0x1AC: {0, 1 << 63},
        0x1AD: {EXPECTED[0x1AD]} | {int.from_bytes(bytes([r])*8, 'little') for r in (30, 35, 36)},
        0x1AE: {EXPECTED[0x1AE]} | {0x2020000000000000 | int.from_bytes(bytes([r])*6, 'little') for r in (30, 35, 36)}}


def dry_plan():
    plan = {**h.dry_plan((35, 36)), 'expected_msrs': h.raw(EXPECTED),
            'microcode': '0x0b000038', 'identity': 'Exact diagnostic boot, DMI, full sparse topology',
            'workload': 'scalar', 'verified_workload': True, 'policy': 'none',
            'mailbox_access': False, 'hotplug': False,
            'write_allowlist': {hex(a): [hex(v) for v in sorted(vs)] for a, vs in MSR.ALLOWED_WRITES.items()},
            'require_30x_control_before_candidates': True}
    del plan['require_30x_control_before_38x']
    return plan


def verify_worker():
    import hashlib
    expected = {'binary_sha256': 'dbadaa9642afd30167b8badb6e8b084603dbd4dce692ea6f7156fd15a629e6f2',
                'source_sha256': '15130d91bbf529a2705457eac5009b43f8473dd1f44023d7e07c61c6b743a246'}
    observed = {key: hashlib.sha256((d.ROOT/name).read_bytes()).hexdigest()
                for key, name in [('binary_sha256', 'verified_worker'), ('source_sha256', 'verified_worker.c')]}
    if observed != expected:
        raise h.Abort('Reviewed scalar worker source/binary SHA256 mismatch')
    return observed


class Pool(d.VerifiedPool):
    def __init__(self, turbo_output, stress_output, journal):
        super().__init__(turbo_output, stress_output, 'scalar', journal)

    def start_stress(self, workers, seconds):
        verify_worker()
        return super().start_stress(workers, seconds)


def decode_package(status, tjmax):
    # SDM071 0x1B1[22:16] DTS, [63:23] reserved (including bit31).
    # Only used after the exact 06_4F identity gate. Core0x19C validity remains
    # mandatory in DiagnosticSensors. Zero DTS is 103C and trips the monitor.
    temperature = tjmax - ((status >> 16) & 127)
    if tjmax != 103 or not 0 <= temperature <= tjmax:
        raise h.Abort('Package DTS out of range or Tjmax changed')
    return temperature, bool(status & 1)


class Sensors(d.DiagnosticSensors):
    def __init__(self, msr, topology, sysroot=Path('/sys')):
        super().__init__(msr, topology, sysroot, package_decoder=decode_package)


def run_override(msr, journal, guard, workload, ratio):
    if type(ratio) is not int or ratio not in (30, 35, 36):
        raise h.Abort('Only fixed reviewed ratios 30, 35, 36')
    return h.run_override(msr, journal, guard, workload, ratio, expected=EXPECTED)


def run_experiment(msr, journal, monitor, pool, identity_check, clock=h.time.monotonic,
                   sleep=h.time.sleep, wall_clock=h.time.time, evidence_reader=None):
    def checked_override(msr, journal, guard, workload, ratio):
        def checked_guard():
            identity_check()
            guard()
        return run_override(msr, journal, checked_guard, workload, ratio)
    return h._run_experiment(msr, journal, monitor, pool, identity_check, clock, sleep,
                            wall_clock, evidence_reader, (35, 36), EXPECTED, checked_override)


def main(argv=None):
    parser = h.argparse.ArgumentParser(description=__doc__, epilog=h.LIMITATIONS, allow_abbrev=False)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--dry-run', action='store_true')
    modes.add_argument('--execute', action='store_true')
    parser.add_argument('--journal', type=Path, help='NEW JSONL in an existing directory')
    args = parser.parse_args(argv)
    if not args.execute:
        print(json.dumps(dry_plan(), indent=2))
        return 0
    if args.journal is None:
        parser.error('--execute requires NEW --journal')
    if h.os.geteuid() != 0:
        print('Authenticated root required; no automatic sudo or module loading', file=sys.stderr)
        return 2
    print('WARNING: '+h.LIMITATIONS, file=sys.stderr, flush=True)
    status = 2
    try:
        if h.os.path.lexists(args.journal) or not args.journal.parent.is_dir():
            raise h.Abort('Requires NEW journal in an existing directory')
        with h.Journal(args.journal) as journal:
            journal.log('start', plan=dry_plan(), execution=True)
            try:
                with h.runtime_signals(), h.contextlib.ExitStack() as stack:
                    with h.block_signals():
                        fd = h.os.open('/run/lock/xeon-override-stress38.lock',
                                       h.os.O_RDONLY | h.os.O_CLOEXEC | h.os.O_NOFOLLOW)
                        stack.callback(h.os.close, fd)
                        h.fcntl.flock(fd, h.fcntl.LOCK_EX | h.fcntl.LOCK_NB)
                    identity_before = read_identity()
                    journal.log('identity', **identity_before, worker_hashes=verify_worker())
                    for executable in ('/usr/bin/taskset', '/usr/bin/turbostat', '/usr/bin/stdbuf', str(d.ROOT/'verified_worker')):
                        if not h.os.access(executable, h.os.X_OK):
                            raise h.Abort('Missing executable: '+executable)
                    with h.block_signals():
                        msr = stack.enter_context(MSR())
                    if h.snapshot(msr) != EXPECTED:
                        raise h.Abort('Exact microcode38 stock snapshot mismatch')
                    before = d.extra_snapshot(msr)
                    journal.log('extra_before', **before)
                    sensor = Sensors(msr, identity_before['topology'])
                    monitor = h.Monitor(sensor, journal, h.time.monotonic()+60)
                    monitor.check(initial=True)
                    turbo = stack.enter_context(open(str(args.journal)+'.turbostat.log', 'x'))
                    output = stack.enter_context(open(str(args.journal)+'.worker.log', 'x'))
                    pool = Pool(turbo, output, journal)
                    stack.callback(pool.close)
                    def identity():
                        if read_identity() != identity_before:
                            raise h.Abort('Microcode/boot/DMI/topology identity changed')
                    def evidence(phase):
                        pool.verify_result()
                        return h.clock_evidence(turbo.name, phase)
                    try:
                        run_experiment(msr, journal, monitor, pool, identity, evidence_reader=evidence)
                    finally:
                        pending_error = sys.exc_info()[1]
                        # Every override has its own journaled finally rollback. This
                        # independent readback also runs after workload/signal aborts.
                        with h.block_signals():
                            try:
                                pool.close()
                            finally:
                                try:
                                    restored = h.snapshot(msr)
                                    after = d.extra_snapshot(msr)
                                    journal.log('extra_after', **after, ratio_snapshot=h.raw(restored))
                                    if after != before or restored != EXPECTED:
                                        raise h.RestoreFailure('Independent full snapshot mismatch')
                                    identity()
                                    journal.log('final_verified', raw=h.raw(restored), policy='none')
                                except BaseException as exc:
                                    raise h.RestoreFailure('Independent final verification failed: '+repr(exc)+
                                        '; original experiment error: '+repr(pending_error)) from exc
                    status = 0
            except h.RestoreFailure as exc:
                status = 3
                journal.log('fatal_restore_failure', error=repr(exc))
                print('FATAL: restoration NOT verified: '+str(exc), file=sys.stderr)
            except BaseException as exc:
                status = 2
                journal.log('abort', error=repr(exc))
                print('ABORT: '+str(exc), file=sys.stderr)
            journal.log('exit', status=status)
    except BaseException as exc:
        print('ERROR: '+repr(exc)+'; review durable journal and restoration state', file=sys.stderr)
        return 3 if status == 3 else 2
    return status


if __name__ == '__main__':
    raise SystemExit(main())

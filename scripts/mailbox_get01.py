#!/usr/bin/env python3
"""Reviewed OcInit GET0x01/domain0 preparation; NOT an unlock or voltage tool.
Read semantics still require WRMSR. No SET, fallback, mailbox restore or replay.
Hardware GET01 requires separate explicit review and authorization.
Offline provenance: sources/ocinit-static-audit.md, OcInit 9728 bytes,
SHA256 e2acf6f50a115a4f3855ad4da21f5af8d7481e776d03ffe94f9a1524323b24e4.
This probe does not read or modify IntelSetup/NVRAM and does not execute firmware.
"""
import sys
# Even refusal must not create collaborator __pycache__ files when run without -B.
sys.dont_write_bytecode = True
import argparse
import json
from pathlib import Path
import os
from controlled_turbo import Abort
import controlled_turbo as h

REQUEST = 0x8000000100000000


class Mailbox:
    """Fixed CPU/address transport with a consumed-before-syscall write budget."""
    def __init__(self):
        self.attempted = False
        self.fd = os.open('/dev/cpu/2/msr', os.O_RDWR | os.O_CLOEXEC)

    def read(self):
        data = os.pread(self.fd, 8, 0x150)
        if len(data) != 8:
            raise OSError('Short mailbox read; no retry')
        return int.from_bytes(data, 'little')

    def write(self, value):
        if type(value) is not int or value != 0x8000000100000000:
            raise Abort('Only exact GET01/domain0/data0 request allowed')
        if self.attempted:
            raise Abort('Submission budget consumed; no retry or replay')
        self.attempted = True
        if os.pwrite(self.fd, value.to_bytes(8, 'little'), 0x150) != 8:
            raise OSError('Short mailbox write; outcome uncertain; no retry')

    def close(self):
        os.close(self.fd)


def dry_plan():
    return {'mode': 'dry-run', 'hardware_access': False, 'cpu': 2, 'msr': '0x150',
            'request': f'0x{REQUEST:016x}', 'domain': 0, 'max_submissions': 1,
            'max_response_reads': 2, 'restore_mailbox': False,
            'preflight_read': True, 'requires_wrmsr': True, 'voltage_changes': False,
            'set_or_fallback': False, 'authorization': '--execute requires --authorized-get01',
            'shared_lock_must_already_exist': True, 'runtime_alarm_seconds': 60,
            'decode_note': 'Bit8 is the gate OcInit tests, not verified unlock; '
                           'bits7:0 and flags9/10 are raw fields, not verified capabilities.',
            'limitations': 'The shared userspace lock cannot exclude firmware/kernel concurrency. '
                           'WRMSR can produce kernel taint CPU_OUT_OF_SPEC. '
                           'Two response reads bound polling, not blocked syscall duration; '
                           'the 60s signal alarm cannot guarantee recovery from SIGKILL, hard hang, '
                           'power loss or blocked kernel/filesystem I/O. No hardware watchdog. '
                           'No mailbox rollback/replay, even after uncertain write completion. '
                           'Successful synthetic tests are not live GET01 evidence.'}


def query(io, journal):
    initial = io.read()
    journal.log('mailbox_initial', raw=f'0x{initial:016x}',
                note='Residual transport state, not capabilities')
    if initial & (1 << 63):
        result = {'success': False, 'submitted': False, 'reason': 'busy_before_submit'}
        journal.log('mailbox_result', **result)
        return result
    journal.log('mailbox_intent', cpu=2, msr='0x150', request=f'0x{REQUEST:016x}',
                max_submissions=1, note='No restore or replay')
    io.write(REQUEST)
    responses = []
    for _ in range(2):
        response = io.read()
        responses.append(f'0x{response:016x}')
        if not response & (1 << 63):
            break
    else:
        result = {'success': False, 'submitted': True, 'reason': 'busy_after_two_reads',
                  'responses': responses}
        journal.log('mailbox_result', **result)
        return result
    completion = (response >> 32) & 255
    if completion:
        result = {'success': False, 'submitted': True, 'reason': 'nonzero_completion',
                  'completion_code': completion, 'raw_response': f'0x{response:016x}',
                  'responses': responses,
                  'interpretation': 'Error only; no generation-specific status name assumed.'}
        journal.log('mailbox_result', **result)
        return result
    payload = response & 0xFFFFFFFF
    result = {'success': True, 'submitted': True, 'completion_code': 0, 'responses': responses,
              'raw_response': f'0x{response:016x}', 'raw_payload': f'0x{payload:08x}',
              'payload_bits7_0_raw': payload & 255,
              'bit8_ocinit_gate': bool(payload & (1 << 8)),
              'bit9_raw_flag': bool(payload & (1 << 9)),
              'bit10_raw_flag': bool(payload & (1 << 10)),
              'interpretation': 'Bit8 is the gate OcInit tests, not verified unlock; '
                                'bits7:0 and flags9/10 retained without capability claims.'}
    journal.log('mailbox_result', **result)
    return result


def read_host_identity():
    # Reuse only the strict read-only CPU/microcode/topology/affinity validator.
    topology = h.read_identity()
    expected = {'board_vendor': 'INTEL', 'board_name': 'X99-P4', 'board_version': 'V8.2',
                'bios_version': '5.11', 'bios_date': '02/19/2025'}
    dmi = {name: (Path('/sys/class/dmi/id') / name).read_text().strip()
           for name in expected}
    if dmi != expected:
        raise Abort('Reviewed board/BIOS identity mismatch')
    return {'topology': topology, 'dmi': dmi}


def read_host_identity_ucode38():
    """Separate exact firmware-revision gate; legacy ratio validators stay intact."""
    try:
        cmdline = Path('/proc/cmdline').read_text().strip()
        if 'dis_ucode_ldr' not in cmdline.split():
            raise Abort('Requires reviewed diagnostic boot parameter')
        records = [{k.strip(): v.strip() for line in block.splitlines() if ':' in line
                    for k, v in [line.split(':', 1)]}
                   for block in Path('/proc/cpuinfo').read_text().strip().split('\n\n')]
        topology = {}
        fixed = {'vendor_id': 'GenuineIntel', 'cpu family': '6', 'model': '79',
                 'stepping': '1', 'physical id': '0', 'cpu cores': '14', 'siblings': '28'}
        for record in records:
            if any(record[k] != v for k, v in fixed.items()):
                raise Abort('CPU identity/topology mismatch')
            if ('Xeon(R) CPU E5-2690 v4' not in record['model name'] or
                    int(record['microcode'], 16) != 0x0b000038):
                raise Abort('Requires exact firmware microcode 0x0b000038 on every CPU')
            topology[int(record['processor'])] = int(record['core id'])
        # Core IDs are sparse on this SKU, confirmed in both boot journals.
        cores = (0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14)
        if len(records) != 28 or topology != {i: cores[i % 14] for i in range(28)}:
            raise Abort('Reviewed full CPU topology changed')
        if Path('/sys/devices/system/cpu/online').read_text().strip() != '0-27':
            raise Abort('Requires all 28 logical CPUs online')
        if 2 not in os.sched_getaffinity(0):
            raise Abort('CPU2 outside caller affinity/cpuset')
        expected = {'board_vendor': 'INTEL', 'board_name': 'X99-P4', 'board_version': 'V8.2',
                    'bios_version': '5.11', 'bios_date': '02/19/2025'}
        dmi = {name: (Path('/sys/class/dmi/id') / name).read_text().strip() for name in expected}
        if dmi != expected:
            raise Abort('Reviewed board/BIOS identity mismatch')
        return {'topology': topology, 'dmi': dmi, 'microcode': '0x0b000038',
                'cmdline': cmdline,
                'boot_id': Path('/proc/sys/kernel/random/boot_id').read_text().strip()}
    except (KeyError, ValueError, TypeError) as exc:
        raise Abort(f'Invalid firmware-boot identity: {exc}') from exc


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--dry-run', action='store_true')
    modes.add_argument('--execute', action='store_true')
    parser.add_argument('--authorized-get01', action='store_true',
                        help='Attest separate explicit authorization of this exact GET01')
    parser.add_argument('--journal', type=Path, help='NEW journal in existing directory')
    parser.add_argument('--firmware-microcode38', action='store_true',
                        help='Select separate exact 0x0b000038 diagnostic boot validator')
    args = parser.parse_args(argv)
    identity_reader = read_host_identity_ucode38 if args.firmware_microcode38 else read_host_identity
    if args.execute and not args.authorized_get01:
        parser.error('--execute requires --authorized-get01')
    if args.execute:
        if args.journal is None:
            parser.error('--execute requires NEW --journal')
        if os.geteuid() != 0:
            print('ERROR: --execute requires root; no automatic sudo or module loading', file=sys.stderr)
            return 2
        status = 2
        try:
            # lexists rejects dangling symlinks too; Journal's O_EXCL is authoritative
            # against a race after this read-only refusal check.
            if os.path.lexists(args.journal) or not args.journal.parent.is_dir():
                raise Abort('Requires NEW journal in an existing directory')
            identity = identity_reader()
            with h.runtime_signals():
                stack = h.contextlib.ExitStack()
                journal = None
                try:
                    # Existing shared lock only: refusal must not create a lock file.
                    with h.block_signals():
                        lock = os.open('/run/lock/xeon-override-stress38.lock',
                                       os.O_RDONLY | os.O_CLOEXEC | os.O_NOFOLLOW)
                        stack.callback(os.close, lock)
                        h.fcntl.flock(lock, h.fcntl.LOCK_EX | h.fcntl.LOCK_NB)
                        journal = stack.enter_context(h.Journal(args.journal))
                    journal.log('start', plan=dry_plan(), identity=identity, execution=True)
                    with h.block_signals():
                        io = Mailbox()
                        stack.callback(io.close)
                    result = query(io, journal)
                    if identity_reader() != identity:
                        raise Abort('Host identity changed during mailbox query')
                    status = 0 if result['success'] else 2
                    journal.log('exit', status=status)
                except BaseException as exc:
                    if journal is not None:
                        journal.log('abort', error=repr(exc),
                                    note='Submission may have occurred; no restore, replay or retry')
                    raise
                finally:
                    # Mask handled signals through all descriptor/journal cleanup.
                    with h.block_signals():
                        stack.close()
            print(json.dumps(result, indent=2))
            return status
        except BaseException as exc:
            print(f'ERROR: {exc!r}; no retry or mailbox restore attempted', file=sys.stderr)
            return 2
    print(json.dumps(dry_plan(), indent=2))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())

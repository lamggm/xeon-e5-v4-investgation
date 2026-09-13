"""Synthetic fixtures only; no hardware reads or writes."""
import contextlib
import copy
import io
from pathlib import Path
from unittest import mock
import unittest
import mailbox_get01 as m
import checks_mailbox_get01 as baseline


class FirmwareIdentityTests(unittest.TestCase):
    def fixture(self):
        records = [dict(vendor_id='GenuineIntel', microcode='0xb000038', **{
            'cpu family': '6', 'model': '79', 'stepping': '1', 'physical id': '0',
            'cpu cores': '14', 'siblings': '28', 'model name': 'Intel(R) Xeon(R) CPU E5-2690 v4 @ 2.60GHz',
            'processor': str(i), 'core id': str((0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14)[i % 14])}) for i in range(28)]
        files = {'/proc/cmdline': 'root=synthetic dis_ucode_ldr',
                 '/proc/sys/kernel/random/boot_id': 'synthetic-boot',
                 '/sys/devices/system/cpu/online': '0-27'}
        for k, v in dict(board_vendor='INTEL', board_name='X99-P4', board_version='V8.2',
                         bios_version='5.11', bios_date='02/19/2025').items():
            files['/sys/class/dmi/id/' + k] = v
        return records, files

    def read(self, records, files, affinity=None):
        self.assertTrue(callable(getattr(m, 'read_host_identity_ucode38', None)),
                        'Missing separate firmware-microcode validator')
        files = dict(files)
        files['/proc/cpuinfo'] = '\n\n'.join('\n'.join(f'{k}: {v}' for k, v in r.items()) for r in records)
        with mock.patch.object(Path, 'read_text', autospec=True, side_effect=lambda p: files[str(p)]), \
             mock.patch.object(m.os, 'sched_getaffinity', return_value=set(range(28)) if affinity is None else affinity), \
             mock.patch.object(m.os, 'open', side_effect=AssertionError('Unexpected device access')):
            return m.read_host_identity_ucode38()

    def test_separate_validator_accepts_exact_firmware_identity_and_records_revision(self):
        result = self.read(*self.fixture())
        self.assertEqual(result['microcode'], '0x0b000038')
        self.assertEqual(result['topology'], {i: (0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14)[i % 14] for i in range(28)})
        self.assertEqual(result['boot_id'], 'synthetic-boot')

    def test_rejects_mixed_wrong_missing_microcode_and_cpu_fields(self):
        records, files = self.fixture()
        for key in records[0]:
            for value in ('changed', None):
                changed = copy.deepcopy(records)
                if value is None:
                    del changed[0][key]
                else:
                    changed[0][key] = value
                with self.subTest(key=key, value=value), self.assertRaises(m.Abort):
                    self.read(changed, files)
        for revision in ('0xb000040', '0xb000037'):
            changed = copy.deepcopy(records)
            changed[7]['microcode'] = revision
            with self.assertRaises(m.Abort):
                self.read(changed, files)

    def test_rejects_topology_boot_board_and_affinity_mismatch(self):
        records, files = self.fixture()
        variants = [('root=synthetic', '/proc/cmdline'),
                    ('xdis_ucode_ldr', '/proc/cmdline'),
                    ('0-26', '/sys/devices/system/cpu/online')]
        variants += [('changed', k) for k in files if '/dmi/' in k]
        for value, key in variants:
            altered = dict(files, **{key: value})
            with self.subTest(key=key), self.assertRaises(m.Abort):
                self.read(records, altered)
        with self.assertRaises(m.Abort):
            self.read(records[:-1], files)
        with self.assertRaises(m.Abort):
            self.read(records, files, {0})
        changed = copy.deepcopy(records)
        changed[2]['core id'], changed[3]['core id'] = '3', '2'
        with self.assertRaises(m.Abort):
            self.read(changed, files)

    def test_legacy_validator_still_rejects_firmware_revision(self):
        records, _ = self.fixture()
        with self.assertRaises(m.Abort):
            m.h.validate_cpu(records, set(range(28)))
        for record in records:
            record['microcode'] = '0xb000040'
        self.assertEqual(len(m.h.validate_cpu(records, set(range(28)))), 28)

    def test_explicit_profile_selects_new_validator_before_and_after_single_query(self):
        helper = baseline.MailboxTests()
        with helper.execution_fixture() as env, mock.patch.object(m, 'read_host_identity_ucode38',
                create=True, return_value={'synthetic_ucode38': True}) as firmware:
            try:
                status = m.main(['--execute', '--authorized-get01', '--firmware-microcode38',
                                 '--journal', '/synthetic/new.jsonl'])
            except SystemExit as exc:
                status = exc.code
            self.assertEqual(status, 0, env['stderr'].getvalue())
            self.assertEqual(firmware.call_count, 2)
            env['identity'].assert_not_called()
            env['write'].assert_called_once_with(901, bytes.fromhex('0000000001000080'), 0x150)


if __name__ == '__main__':
    unittest.main()

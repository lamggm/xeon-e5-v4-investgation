"""Synthetic checks for exact ucode38 CPUs0/2 controller; no hardware writes."""
import contextlib
import copy
import io
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import controlled_turbo as h
from checks_controlled_turbo import FakeMSR, Journal
import ucode38_two_cpu_probe as p
from safety_state import RecoveryState

ORIGINAL = copy.deepcopy(p.u.EXPECTED)


class Backend:
    def __init__(self):
        self.cpus = set(range(28))
        self.config = {'all_cpu_policies': 'original'}
        self.writes = []
    def online(self):
        return self.cpus.copy()
    def settings(self):
        return self.config.copy()
    def set_online(self, cpu, state):
        self.writes.append((cpu, state))
        if state:
            self.cpus.add(cpu)
        else:
            self.cpus.remove(cpu)
    def restore_settings(self, saved):
        self.config = saved.copy()


class Checks(unittest.TestCase):
    def test_dry_plan_and_cli_are_fixed_and_passive(self):
        with mock.patch.object(p, 'execute_live', side_effect=AssertionError('live path')), \
             mock.patch.object(h.os, 'open', side_effect=AssertionError('device/lock')), \
             mock.patch('sys.stdout', new_callable=io.StringIO) as out:
            self.assertEqual(p.main([]), 0)
        plan = json.loads(out.getvalue())
        self.assertEqual(plan['ratios'], [30, 35, 36])
        self.assertEqual(plan['keep_online'], [0, 2])
        self.assertTrue(plan['hotplug'])
        self.assertFalse(plan['mailbox_access'])
        self.assertEqual(plan['worker_count'], 1)
        with mock.patch('sys.stderr', new_callable=io.StringIO):
            for args in (['--execute'], ['--execute', '--authorized-hotplug'],
                         ['--exec'], ['--ratio', '38'], ['--boundary']):
                with self.subTest(args=args), self.assertRaises(SystemExit):
                    p.main(args)

    def test_hotplug_normal_body_failure_and_partial_failure_restore_all(self):
        for mode in ('ok', 'body', 'partial'):
            backend, journal = Backend(), Journal()
            original_write = backend.set_online
            failed = []
            def write(cpu, state):
                original_write(cpu, state)
                if mode == 'partial' and not state and not failed:
                    failed.append(True)
                    raise OSError('synthetic failure after offline write')
            backend.set_online = write
            def run():
                with p.offline_window(backend, journal, clock=lambda: 1,
                                      recovery=RecoveryState(ORIGINAL, lambda: ORIGINAL.copy())):
                    self.assertEqual(backend.online(), {0, 2})
                    backend.config = {'changed': 'synthetic'}
                    if mode == 'body':
                        raise h.Abort('synthetic body abort')
            if mode == 'ok':
                run()
            else:
                with self.assertRaises((h.Abort, OSError)):
                    run()
            self.assertEqual(backend.online(), set(range(28)))
            self.assertEqual(backend.settings(), {'all_cpu_policies': 'original'})
            self.assertFalse(any(cpu in p.KEEP and not state for cpu, state in backend.writes))
            self.assertIn('hotplug_restored', [e['event'] for e in journal.events])
        backend, order = Backend(), []
        original_write = backend.set_online
        def preflight(journal):
            order.append(('preflight', backend.online()))
        def ordered_write(cpu, state):
            order.append(('write', cpu, state))
            original_write(cpu, state)
        backend.set_online = ordered_write
        with p.offline_window(backend, Journal(), clock=lambda: 1, preflight=preflight,
                              recovery=RecoveryState(ORIGINAL, lambda: ORIGINAL.copy())):
            pass
        self.assertEqual(order[0], ('preflight', set(range(28))))
        self.assertEqual(order[1][0], 'write')

    def test_cleanup_restores_ratio_even_when_pool_cleanup_fails(self):
        for pool_fails in (False, True):
            msr, journal = FakeMSR(), Journal()
            msr.values = ORIGINAL.copy()
            msr.values[0x1AC] = 1 << 63
            msr.values[0x1AD] = int.from_bytes(bytes([36]) * 8, 'little')
            msr.values[0x1AE] = 0x2020000000000000 | int.from_bytes(bytes([36]) * 6, 'little')
            class Pool:
                calls = 0
                def close(self):
                    self.calls += 1
                    if pool_fails:
                        raise h.Abort('synthetic cleanup failure')
            pool = Pool()
            if pool_fails:
                with self.assertRaises(h.RestoreFailure):
                    p.cleanup_before_reactivation(pool, msr, ORIGINAL, journal, h.Abort('body'))
                self.assertEqual(pool.calls, 2)
            else:
                p.cleanup_before_reactivation(pool, msr, ORIGINAL, journal, None)
            self.assertEqual(msr.values, ORIGINAL)
            self.assertEqual(msr.writes[-3:], [(a, ORIGINAL[a]) for a in (0x1AC, 0x1AD, 0x1AE)])

    def test_preflight_distinguishes_kernel_and_fails_closed_for_userspace(self):
        user_status = Path('/proc/100/task/101/status')
        kernel_status = Path('/proc/200/task/201/status')
        def text(path, *args, **kwargs):
            s = str(path)
            if s.endswith('/status'):
                return 'Name:\ttest\nState:\tS (sleeping)\n'
            if s == '/proc/101/stat':
                return '101 (empty cmdline user) S 1 1 1 0 0 0\n'
            if s == '/proc/201/stat':
                return '201 (kworker) S 1 1 1 0 0 2097152\n'
            raise AssertionError(s)
        with mock.patch.object(Path, 'glob', return_value=[kernel_status]), \
             mock.patch.object(Path, 'rglob', return_value=[]), \
             mock.patch.object(Path, 'read_text', autospec=True, side_effect=text), \
             mock.patch.object(os, 'sched_getaffinity', side_effect=AssertionError('kernel skipped')):
            p.affinity_preflight(Journal())
        with mock.patch.object(Path, 'glob', return_value=[user_status]), \
             mock.patch.object(Path, 'rglob', return_value=[]), \
             mock.patch.object(Path, 'read_text', autospec=True, side_effect=text), \
             mock.patch.object(os, 'sched_getaffinity', return_value={3}):
            with self.assertRaisesRegex(h.Abort, 'stranded'):
                p.affinity_preflight(Journal())
        def denied(path, *args, **kwargs):
            if str(path).endswith('/status'):
                return 'Name:\ttest\nState:\tS (sleeping)\n'
            raise PermissionError('synthetic')
        with mock.patch.object(Path, 'glob', return_value=[user_status]), \
             mock.patch.object(Path, 'rglob', return_value=[]), \
             mock.patch.object(Path, 'read_text', autospec=True, side_effect=denied):
            with self.assertRaisesRegex(h.Abort, 'Cannot classify'):
                p.affinity_preflight(Journal())

    def test_full_audit_runs_all_checks_after_independent_read_failure(self):
        backend, msr = Backend(), FakeMSR()
        msr.values = ORIGINAL.copy()
        identity = {'exact': True}
        extra = {'policy': 'same'}
        with mock.patch.object(p, 'read_host_identity_ucode38', side_effect=OSError('identity read')), \
             mock.patch.object(p.d, 'extra_snapshot', return_value=extra), \
             mock.patch.object(os, 'sched_getaffinity', return_value={0, 2}):
            observed, errors = p.full_audit(backend, msr, identity, ORIGINAL, extra,
                                            backend.settings(), {0, 2})
        self.assertIn('identity read failure', ' '.join(errors))
        self.assertEqual(observed['ratios'], h.raw(ORIGINAL))
        self.assertEqual(observed['cpu_settings'], backend.settings())
        self.assertEqual(observed['online'], list(range(28)))

    def test_real_main_journals_status_after_execute_cleanup(self):
        with tempfile.TemporaryDirectory() as tmp:
            journal = Path(tmp) / 'run.jsonl'
            order = []
            def execute(args, writer, affinity):
                order.append('execute')
            with mock.patch.object(os, 'geteuid', return_value=0), \
                 mock.patch.object(os, 'sched_getaffinity', return_value={0, 2}), \
                 mock.patch.object(os, 'sched_setaffinity', side_effect=lambda *a: order.append('affinity')), \
                 mock.patch.object(p, 'execute_live', autospec=True, side_effect=execute), \
                 contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                result = p.main(['--execute', '--authorized-hotplug', '--journal', str(journal)])
            self.assertEqual(result, 0)
            events = [json.loads(line) for line in journal.read_text().splitlines()]
            self.assertEqual(events[-1]['event'], 'exit')
            self.assertEqual(events[-1]['status'], 0)
            self.assertEqual(order, ['execute', 'affinity'])


    def test_reduced_identity_uses_online_counts_without_weakening_identity(self):
        # SYNTHETIC fixture derived from Linux proc.c/remove_siblinginfo,
        # not represented as a captured hardware response.
        identity = {'topology': {0: 0, 2: 2}, 'cmdline': 'synthetic boot', 'boot_id': 'synthetic-id'}
        original = [dict(processor=str(cpu), vendor_id='GenuineIntel',
                        **{'cpu family': '6', 'model': '79', 'stepping': '1',
                           'physical id': '0', 'cpu cores': '2', 'siblings': '2',
                           'core id': str(cpu), 'model name': 'Intel(R) Xeon(R) CPU E5-2690 v4',
                           'microcode': '0xb000038'}) for cpu in (0, 2)]
        def run(records):
            cpuinfo = '\n\n'.join('\n'.join(f'{k}: {v}' for k, v in r.items()) for r in records)
            text = {str(p.SYS/'online'): '0,2', '/proc/cpuinfo': cpuinfo,
                    '/proc/cmdline': identity['cmdline'],
                    '/proc/sys/kernel/random/boot_id': identity['boot_id']}
            with mock.patch.object(Path, 'read_text', autospec=True,
                                   side_effect=lambda path, *a, **k: text[str(path)]):
                return p.reduced_identity(identity)
        self.assertEqual(run(original), {0: 0, 2: 2})
        for field, wrong in (('cpu cores', '14'), ('siblings', '28'),
                             ('model', '78'), ('microcode', '0xb000040'),
                             ('core id', '3'), ('physical id', '1')):
            bad = copy.deepcopy(original)
            bad[0][field] = wrong
            with self.subTest(field=field), self.assertRaises(h.Abort):
                run(bad)

if __name__ == '__main__':
    unittest.main(verbosity=2)

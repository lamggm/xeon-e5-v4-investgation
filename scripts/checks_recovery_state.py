"""Synthetic end-to-end recovery tests. No device access or hardware workloads."""
import contextlib
import io
import importlib
import os
import signal
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import controlled_turbo as h
import ucode38_two_cpu_probe as p
from checks_controlled_turbo import FakeMSR, Journal
from checks_ucode38_two_cpu import Backend
from safety_state import RecoveryState


class RecoveryTests(unittest.TestCase):
    def test_certainty_is_refreshed_and_never_replays_configuration(self):
        msr = FakeMSR()
        recovery = RecoveryState(h.EXPECTED, lambda: h.snapshot(msr))
        self.assertFalse(recovery.safe_to_reactivate)
        recovery.require_safe(Journal())
        recovery.require_safe(Journal())
        self.assertEqual(recovery.state, 'CLOCK_RESTORED_VERIFIED')
        self.assertEqual(msr.writes, [])
        msr.values[0x1AC] = 1 << 63
        with self.assertRaises(h.RestoreFailure): recovery.require_safe(Journal())
        self.assertFalse(recovery.safe_to_reactivate, 'old successful audit must not be reused')
        self.assertEqual(msr.writes, [], 'certainty verifier is read-only, not register replay')

    def test_both_hotplug_entrypoints_are_passive_by_default(self):
        import two_core_probe as legacy
        with contextlib.ExitStack() as stack:
            for target, attribute in ((os, 'open'), (os, 'sched_setaffinity'),
                                      (Path, 'open'), (Path, 'read_text'), (Path, 'write_text'),
                                      (h.subprocess, 'Popen'), (h.subprocess, 'run')):
                stack.enter_context(mock.patch.object(target, attribute, side_effect=AssertionError('I/O or process access')))
            stack.enter_context(mock.patch('builtins.open', side_effect=AssertionError('file access')))
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(p.main(['--dry-run']), 0)
                self.assertEqual(legacy.main([]), 0)

    def test_safety_suite_import_and_execution_restore_legacy_module(self):
        import checks_stress38 as legacy
        original = legacy.h
        try:
            safety = importlib.import_module('checks_controlled_safety')
            importlib.reload(safety)
            self.assertIs(legacy.h, original, 'test collection contaminated legacy.h')
            suite = unittest.defaultTestLoader.loadTestsFromModule(safety)
            self.assertGreater(suite.countTestCases(), 0, 'discovery silently skipped safety checks')
            result = unittest.TextTestRunner(stream=io.StringIO()).run(suite)
            self.assertTrue(result.wasSuccessful())
            self.assertIs(legacy.h, original, 'test execution contaminated legacy.h')
        finally:
            legacy.h = original

    def run_outer(self, fault=None, seam=None, signum=None, via_main=False):
        """Real execute_live -> run_experiment -> run_override -> restore/hotplug."""
        backend, msr, journal = Backend(), FakeMSR(), Journal()
        msr.values = p.u.EXPECTED.copy()
        original = msr.values.copy()
        online_write = backend.set_online
        def set_online(cpu, state):
            if fault == 'topology' and state and cpu == 1:
                raise OSError('synthetic re-online failure')
            if state:
                self.assertEqual(msr.values, original, 'CPUs reactivated before ratio restoration')
            online_write(cpu, state)
        backend.set_online = set_online
        if fault == 'policy':
            def restore_settings(saved):
                backend.config = {'wrong': 'policy'}
                raise OSError('synthetic policy restore failure')
            backend.restore_settings = restore_settings
        now = [0.0]
        phases = []
        triggered = []
        write = msr.write
        def injected_write(address, value):
            if fault == 'disable' and address == 0x1AC and value == 0 and msr.values[address]:
                raise OSError('synthetic persistent disable failure')
            write(address, value)
            if not triggered and address == seam and value != original[address] and fault == 'partial':
                triggered.append(True)
                raise OSError('synthetic partial write')
            if not triggered and fault == 'signal' and (
                    (seam == 'mutation' and value != original[address]) or
                    (seam == 'restore' and address == 0x1AC and value == 0)):
                triggered.append(True)
                os.kill(os.getpid(), signum)
            if fault == 'restore_table' and address == seam and value == original[address]:
                msr.values[address] ^= 1
                raise OSError('synthetic incomplete table restore')
        msr.write = injected_write
        read = msr.read
        def injected_read(address):
            if fault == 'readback' and address == seam and msr.writes and not triggered:
                triggered.append(True)
                raise OSError('synthetic applied readback unavailable')
            if fault == 'independent_read' and pool.closed:
                raise OSError('synthetic independent audit unavailable')
            return read(address)
        msr.read = injected_read
        log = journal.log
        def injected_log(event, **data):
            log(event, **data)
            if (fault == 'log' or fault == 'disable') and event in (seam if isinstance(seam, tuple) else (seam,)):
                triggered.append(True)
                raise OSError('synthetic disk full: ' + event)
        journal.log = injected_log
        class Sensor:
            inventory = {}
            def read(self):
                return {'temps_c': {'package': 65}, 'counters': {'package': 0},
                        'active_thermal': False, 'worker_request_ratio': 35,
                        'package_limit_active': 0}
        class Job:
            def __init__(self, end): self.end = end
            def poll(self): return 0 if now[0] >= self.end else None
        class Pool:
            collector = None
            def __init__(self): self.jobs = []; self.closed = False
            def start_collector(self):
                if fault == 'collector': raise h.Abort('synthetic collector failure')
                self.collector = Job(60)
            def start_stress(self, workers, seconds):
                phases.append(msr.values[0x1AD])
                if fault == 'worker' and len(phases) == 2:
                    raise h.Abort('synthetic worker failure')
                job = Job(now[0] + seconds); self.jobs.append(job); return job
            def stop(self, job): self.jobs.remove(job)
            def close(self):
                self.jobs.clear(); self.closed = True
                if fault == 'pool': raise h.Abort('synthetic owned cleanup unavailable')
            def verify_result(self): pass
        pool = Pool()
        real_experiment = p.u.run_experiment
        def experiment(*args, **kwargs):
            kwargs.update(clock=lambda: now[0], sleep=lambda dt: now.__setitem__(0, now[0]+dt),
                          wall_clock=lambda: now[0])
            return real_experiment(*args, **kwargs)
        identity = {'topology': {cpu: cpu if cpu < 7 else cpu+1 for cpu in range(14)}}
        with tempfile.TemporaryDirectory() as tmp, contextlib.ExitStack() as stack:
            lock = Path(tmp)/'lock'; lock.touch()
            real_open = os.open
            def opened(path, flags, *a, **kw):
                if str(path) == '/run/lock/xeon-override-stress38.lock': path = lock
                elif str(path).startswith(('/dev/', '/sys/')): raise AssertionError('device access')
                return real_open(path, flags, *a, **kw)
            patches = [
                mock.patch.object(p, 'Backend', autospec=True, return_value=backend),
                mock.patch.object(p, 'read_host_identity_ucode38', autospec=True, return_value=identity),
                mock.patch.object(p, 'affinity_preflight', autospec=True),
                mock.patch.object(p, 'reduced_identity', autospec=True),
                mock.patch.object(p, 'ReducedSensors', autospec=True, return_value=Sensor()),
                mock.patch.object(p.u, 'Sensors', autospec=True, return_value=Sensor()),
                mock.patch.object(p.u, 'MSR', autospec=True, return_value=contextlib.nullcontext(msr)),
                mock.patch.object(p.u, 'verify_worker', autospec=True, return_value={}),
                mock.patch.object(p.u, 'Pool', autospec=True, return_value=pool),
                mock.patch.object(p.u, 'run_experiment', autospec=True, side_effect=experiment),
                mock.patch.object(p.d, 'extra_snapshot', autospec=True, return_value={}),
                mock.patch.object(h, 'clock_evidence', autospec=True,
                                  return_value={'count': 6, 'median_mhz': 3000, 'min_mhz': 3000, 'max_mhz': 3000}),
                mock.patch.object(os, 'open', side_effect=opened),
                mock.patch.object(os, 'access', return_value=True),
                mock.patch.object(os, 'sched_setaffinity'),
                mock.patch.object(os, 'sched_getaffinity', return_value={0} if fault == 'affinity' else set(range(28))),
            ]
            for patch in patches: stack.enter_context(patch)
            if via_main:
                stack.enter_context(mock.patch.object(os, 'geteuid', return_value=0))
                stack.enter_context(mock.patch.object(h, 'Journal', autospec=True,
                                                     return_value=contextlib.nullcontext(journal)))
            error = None
            try:
                if via_main:
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                        error = p.main(['--execute', '--authorized-hotplug', '--journal', str(Path(tmp)/'journal')])
                else:
                    p.execute_live(type('Args', (), {'journal': Path(tmp)/'journal'})(), journal, set(range(28)))
            except BaseException as exc:
                error = exc
        return backend, msr, journal, pool, phases, error

    def test_real_inner_disable_failure_must_not_reonline_from_outer_entry(self):
        backend, msr, journal, pool, phases, error = self.run_outer('disable')
        self.assertIsInstance(error, h.RestoreFailure)
        self.assertEqual(msr.values[0x1AC], 1 << 63, 'real inner restore must fail')
        self.assertTrue(pool.closed)
        self.assertEqual(len(phases), 2, 'no raised candidate after failed lower restoration')
        self.assertEqual(backend.online(), p.KEEP, 'unsafe re-online after uncertain ratio restoration')
        self.assertFalse(any(state for _, state in backend.writes))

    def test_uncertain_recovery_preserves_original_ratio_failure_even_with_log_failure(self):
        for seam in (None, 'recovery_uncertain', 'final_audit'):
            with self.subTest(seam=seam):
                backend, msr, journal, pool, phases, error = self.run_outer('disable', seam)
                self.assertIsInstance(error, h.RestoreFailure)
                self.assertIn('synthetic persistent disable failure', str(error))
                self.assertEqual(backend.online(), p.KEEP)

    def test_clock_checkpoint_is_not_whole_system_restored(self):
        for fault, failed_field in ((None, None), ('policy', 'policies_restored'),
                                    ('topology', 'topology_restored'), ('affinity', 'affinity_restored')):
            with self.subTest(fault=fault):
                backend, msr, journal, pool, phases, error = self.run_outer(fault)
                hotplug = [e for e in journal.events if e['event'] == 'hotplug_restored'][-1]
                self.assertEqual(hotplug['recovery']['state'], 'CLOCK_RESTORED_VERIFIED')
                audit = [e for e in journal.events if e['event'] == 'final_audit'][-1]
                self.assertEqual(audit['recovery']['state'], 'FAILED_UNCERTAIN' if fault else 'RESTORED_VERIFIED')
                if fault:
                    self.assertIsInstance(error, h.RestoreFailure)
                    self.assertFalse(audit['recovery'][failed_field])

    def test_final_audit_reports_clock_topology_policy_and_affinity_separately(self):
        backend, msr, journal, pool, phases, error = self.run_outer()
        self.assertIsNone(error)
        audit = [e for e in journal.events if e['event'] == 'final_audit'][-1]
        self.assertIn('recovery', audit)
        for field in ('owned_stopped', 'ratios_verified', 'independent_read_complete',
                      'topology_restored', 'policies_restored', 'affinity_restored'):
            self.assertTrue(audit['recovery'][field], field)

    def test_verified_hardware_with_failed_log_is_not_reported_as_uncertain(self):
        for seam in ('restored', 'pre_reactivation_ratio_verified', 'hotplug_restored'):
            with self.subTest(seam=seam):
                backend, msr, journal, pool, phases, error = self.run_outer('log', seam)
                self.assertIsNotNone(error)
                self.assertNotIsInstance(error, h.RestoreFailure)
                self.assertIn('restoration independently verified', str(error))
                self.assertEqual(journal.events[-1]['recovery']['state'], 'RESTORED_VERIFIED')
        backend, msr, journal, status = self.run_legacy('restore_log')
        self.assertEqual(status, 2, 'failed evidence is an abort, not uncertain hardware')

    def test_two_failed_journals_after_verified_recovery_abort_both_entrypoints(self):
        for entrypoint, events in (
                ('ucode38', ('hotplug_restored', 'final_audit')),
                ('legacy', ('hotplug_restored', 'final_audit')),
                ('legacy', ('restored', 'final_audit'))):
            with self.subTest(entrypoint=entrypoint, events=events):
                if entrypoint == 'ucode38':
                    backend, msr, journal, pool, phases, status = self.run_outer('log', events, via_main=True)
                    expected = p.u.EXPECTED
                    self.assertTrue(pool.closed)
                else:
                    backend, msr, journal, status = self.run_legacy(None, log_events=events)
                    expected = h.EXPECTED
                audit = [e for e in journal.events if e['event'] == 'final_audit'][-1]
                self.assertTrue(audit['passed'])
                self.assertEqual(audit['recovery']['state'], 'RESTORED_VERIFIED')
                self.assertEqual(audit['recovery']['errors'], [])
                for field in ('owned_stopped', 'ratios_verified', 'independent_read_complete',
                              'topology_restored', 'policies_restored', 'affinity_restored'):
                    self.assertTrue(audit['recovery'][field], field)
                self.assertEqual(msr.values, expected)
                self.assertEqual(backend.online(), set(range(28)))
                self.assertEqual(backend.settings(), {'all_cpu_policies': 'original'})
                self.assertEqual(status, 2, 'verified restoration with failed evidence must abort, not report uncertainty')
                abort = [e for e in journal.events if e['event'] == 'abort'][-1]
                self.assertIn('restoration independently verified', abort['error'])
                for event in events:
                    self.assertIn('synthetic disk full: ' + event, abort['error'])
                self.assertFalse(any(e['event'] in ('restore_failure', 'fatal_restore_failure') for e in journal.events))
                self.assertEqual(journal.events[-1]['status'], 2)

    def test_failed_final_log_cannot_hide_uncertain_hardware(self):
        backend, msr, journal, pool, phases, error = self.run_outer('disable', 'final_audit')
        self.assertEqual(backend.online(), p.KEEP)
        self.assertIsInstance(error, h.RestoreFailure, 'journal error hid uncertain hardware')
        self.assertIn('CPU reactivation withheld', str(error))
        self.assertIn('synthetic disk full', str(error))

    def test_verified_restoration_and_no_mutation_allow_topology_restore(self):
        for fault, seam in ((None, None), ('collector', None), ('worker', None),
                            ('log', 'originals'), ('log', 'restored'),
                            ('log', 'pre_reactivation_ratio_verified'), ('log', 'hotplug_restored')):
            with self.subTest(fault=fault, seam=seam):
                backend, msr, journal, pool, phases, error = self.run_outer(fault, seam)
                self.assertEqual(msr.values, p.u.EXPECTED)
                self.assertEqual(backend.online(), set(range(28)))
                self.assertEqual(backend.settings(), {'all_cpu_policies': 'original'})
                if fault is None: self.assertIsNone(error)
                else: self.assertIsNotNone(error)
                if fault == 'collector' or seam == 'originals': self.assertEqual(msr.writes, [])
                recovered = [e for e in journal.events if e['event'] == 'hotplug_restored'][-1]
                self.assertTrue(recovered['recovery']['ratios_verified'])
                self.assertTrue(recovered['recovery']['owned_stopped'])

    def test_partial_apply_and_failed_readback_restore_before_reonline(self):
        for fault in ('partial', 'readback'):
            for address in (0x1AD, 0x1AE, 0x1AC):
                with self.subTest(fault=fault, address=address):
                    backend, msr, journal, pool, phases, error = self.run_outer(fault, address)
                    self.assertIsNotNone(error)
                    self.assertEqual(msr.values, p.u.EXPECTED)
                    self.assertEqual(backend.online(), set(range(28)))
                    self.assertLessEqual(len(phases), 1)

    def test_failed_table_restore_independent_audit_or_owned_cleanup_withholds_online(self):
        for fault, seam in (('restore_table', 0x1AD), ('restore_table', 0x1AE),
                            ('independent_read', None), ('pool', None)):
            with self.subTest(fault=fault, seam=seam):
                backend, msr, journal, pool, phases, error = self.run_outer(fault, seam)
                self.assertIsInstance(error, h.RestoreFailure)
                self.assertEqual(backend.online(), p.KEEP)
                self.assertFalse(any(state for _, state in backend.writes))
                self.assertIn('recovery_uncertain', [e['event'] for e in journal.events])

    def test_handled_signals_during_mutation_and_restore_defer_reonline_until_verified(self):
        for signum in (signal.SIGINT, signal.SIGTERM, signal.SIGALRM):
            for seam in ('mutation', 'restore'):
                with self.subTest(signum=signum, seam=seam):
                    backend, msr, journal, pool, phases, error = self.run_outer('signal', seam, signum)
                    self.assertIsNotNone(error)
                    self.assertIn(signal.Signals(signum).name, str(error))
                    self.assertEqual(msr.values, p.u.EXPECTED)
                    self.assertEqual(backend.online(), set(range(28)))
                    self.assertTrue(pool.closed)
                    self.assertLessEqual(len(phases), 2)

    def test_pending_signal_cannot_replace_uncertain_recovery_failure(self):
        import two_core_probe as legacy
        for controller in (p, legacy):
            for signum in (signal.SIGINT, signal.SIGTERM, signal.SIGALRM):
                backend, journal = Backend(), Journal()
                def read():
                    os.kill(os.getpid(), signum)
                    raise OSError('synthetic independent recovery read failed')
                recovery = RecoveryState(h.EXPECTED, read)
                with self.subTest(controller=controller.__name__, signal=signum), h.runtime_signals():
                    error = None
                    try:
                        with controller.offline_window(backend, journal, recovery=recovery):
                            pass
                    except BaseException as exc:
                        error = exc
                    self.assertIsInstance(error, h.RestoreFailure)
                self.assertEqual(backend.online(), controller.KEEP)
                self.assertFalse(any(state for _, state in backend.writes))

    def run_legacy(self, fault='disable', log_events=()):
        import two_core_probe as legacy
        backend, msr, journal = Backend(), FakeMSR(), Journal()
        if fault == 'restore_log' or log_events:
            log = journal.log
            def failed_log(event, **data):
                log(event, **data)
                if event in log_events or (fault == 'restore_log' and event == 'restored'):
                    raise OSError('synthetic disk full: ' + event)
            journal.log = failed_log
        online_write = backend.set_online
        def set_online(cpu, state):
            if fault == 'topology' and state and cpu == 1:
                raise OSError('synthetic re-online failure')
            online_write(cpu, state)
        backend.set_online = set_online
        if fault == 'policy':
            def restore_settings(saved):
                backend.config = {'wrong': 'policy'}
                raise OSError('synthetic policy restore failure')
            backend.restore_settings = restore_settings
        write = msr.write
        def fail_disable(address, value):
            if fault == 'disable' and address == 0x1AC and value == 0 and msr.values[address]:
                raise OSError('synthetic persistent disable failure')
            write(address, value)
        msr.write = fail_disable
        def experiment(msr, journal, monitor, pool, identity_check, **kwargs):
            return h.run_override(msr, journal, lambda: None, lambda: None, ratio=30)
        topology = {cpu: (cpu % 14) + (cpu % 14 >= 7) for cpu in range(28)}
        with tempfile.TemporaryDirectory() as tmp, contextlib.ExitStack() as stack:
            real_open = os.open
            def opened(path, flags, *a, **kw):
                if str(path) == '/run/lock/xeon-override-stress38.lock': path = Path(tmp)/'lock'
                elif str(path).startswith(('/dev/', '/sys/')): raise AssertionError('device access')
                return real_open(path, flags, *a, **kw)
            for patch in (
                mock.patch.object(legacy, 'Backend', autospec=True, return_value=backend),
                mock.patch.object(legacy, 'affinity_preflight', autospec=True),
                mock.patch.object(legacy, 'reduced_identity', autospec=True),
                mock.patch.object(legacy, 'TwoCoreSensors', autospec=True),
                mock.patch.object(legacy.d, 'DiagnosticMSR', autospec=True, return_value=contextlib.nullcontext(msr)),
                mock.patch.object(legacy.d, 'DiagnosticSensors', autospec=True),
                mock.patch.object(legacy.d, 'extra_snapshot', autospec=True, return_value={}),
                mock.patch.object(legacy.d, 'VerifiedPool', autospec=True),
                mock.patch.object(h, 'read_identity', autospec=True, return_value=topology),
                mock.patch.object(h, 'Monitor', autospec=True),
                mock.patch.object(h, 'Journal', autospec=True, return_value=contextlib.nullcontext(journal)),
                mock.patch.object(h, 'run_experiment', autospec=True, side_effect=experiment),
                mock.patch.object(os, 'open', side_effect=opened),
                mock.patch.object(os, 'geteuid', return_value=0),
                mock.patch.object(os, 'sched_setaffinity'),
                mock.patch.object(os, 'sched_getaffinity', side_effect=[set(range(28))] + [{0} if fault == 'affinity' else set(range(28))] * 10),
            ): stack.enter_context(patch)
            legacy.TwoCoreSensors.return_value.read.return_value = {}
            legacy.TwoCoreSensors.return_value.inventory = {}
            with contextlib.redirect_stdout(io.StringIO()):
                status = legacy.main(['--execute', '--authorized-hotplug', '--journal', str(Path(tmp)/'journal')])
        return backend, msr, journal, status

    def test_legacy_main_also_withholds_online_after_real_restore_failure(self):
        import two_core_probe as legacy
        backend, msr, journal, status = self.run_legacy()
        self.assertEqual(status, 3)
        self.assertEqual(msr.values[0x1AC], 1 << 63)
        self.assertEqual(backend.online(), legacy.KEEP, 'legacy entrypoint bypassed recovery certainty')
        self.assertFalse(any(state for _, state in backend.writes))
        failures = [e for e in journal.events if e['event'] == 'restore_failure']
        self.assertIn('synthetic persistent disable failure', failures[-1]['error'])


    def test_legacy_entrypoint_finishes_or_fails_each_recovery_postcondition(self):
        for fault, failed_field in ((None, None), ('disable', 'ratios_verified'),
                                    ('policy', 'policies_restored'), ('topology', 'topology_restored'),
                                    ('affinity', 'affinity_restored')):
            with self.subTest(fault=fault):
                backend, msr, journal, status = self.run_legacy(fault)
                audits = [e for e in journal.events if e['event'] == 'final_audit']
                self.assertTrue(audits, 'legacy entrypoint did not finalize recovery state')
                recovery = audits[-1]['recovery']
                self.assertEqual(recovery['state'], 'FAILED_UNCERTAIN' if fault else 'RESTORED_VERIFIED')
                self.assertEqual(status, 3 if fault else 0)
                if fault: self.assertFalse(recovery[failed_field])


if __name__ == '__main__':
    unittest.main(verbosity=2)

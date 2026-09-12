#!/usr/bin/env python3
"""Synthetic software fixtures ONLY; never hardware/MSR access or real stress.
Latest scope: ONE worker pinned to CPU2; only the 1C ratio bin changes.
"""
import importlib.util
import io
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest import mock
ROOT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('harness', ROOT / 'override_stress38.py')
h = importlib.util.module_from_spec(spec)
spec.loader.exec_module(h)
ORIGINAL = {0xCE: 0xa0080c3bf2811a00, 0x194: 0, 0x1AC: 0,
            0x1AD: 0x2020202020212323, 0x1AE: 0x2020202020202020}

class FakeMSR:
    def __init__(self):
        self.values, self.writes = ORIGINAL.copy(), []
    def read(self, address):
        return self.values[address]
    def write(self, address, value):
        self.writes.append((address, value))
        self.values[address] = value

class MemoryJournal:
    def __init__(self):
        self.events = []
    def log(self, event, **fields):
        self.events.append({'event': event, **fields})

class TransactionTests(unittest.TestCase):
    def assert_restored(self, msr):
        self.assertEqual(msr.values, ORIGINAL)
        self.assertEqual(msr.writes[-2:], [(0x1AC, 0), (0x1AD, ORIGINAL[0x1AD])])
    def test_accepted_override_then_ordered_restore(self):
        msr, journal, seen = FakeMSR(), MemoryJournal(), []
        h.run_override(msr, journal, lambda: None, lambda: seen.append(msr.values.copy()))
        self.assertEqual(seen[0][0x1AC], 1 << 63)
        self.assertEqual(seen[0][0x1AD], 0x2020202020212326)
        self.assertEqual(seen[0][0x1AE], 0x2020202020202020)
        self.assert_restored(msr)
        self.assertEqual(journal.events[0]['event'], 'originals')
        self.assertIn('restored', [e['event'] for e in journal.events])
    def test_failures_restore_without_activation_retry(self):
        for mode in ('ignored', 'writeerror', 'activationerror', 'workloadexception'):
            with self.subTest(mode=mode):
                msr, journal = FakeMSR(), MemoryJournal()
                write, failed = msr.write, False
                def faulty(address, value):
                    nonlocal failed
                    trigger = value == (1 << 63) if mode == 'activationerror' else address == 0x1AD and value != ORIGINAL[address]
                    if trigger and not failed and mode != 'workloadexception':
                        failed = True
                        if mode == 'ignored':
                            msr.writes.append((address, value))
                            return
                        write(address, value)
                        raise OSError('synthetic write failure')
                    write(address, value)
                msr.write = faulty
                def workload():
                    if mode == 'workloadexception':
                        raise ValueError('synthetic workload failure')
                    self.fail('invalid candidate must not run workload')
                with self.assertRaises((h.Abort, OSError, ValueError)):
                    h.run_override(msr, journal, lambda: None, workload)
                self.assert_restored(msr)
                self.assertLessEqual(msr.writes.count((0x1AC, 1 << 63)), 1)
    def test_initial_mismatch_or_guard_failure_never_writes(self):
        for address in ORIGINAL:
            msr = FakeMSR()
            msr.values[address] ^= 1
            with self.assertRaises(h.Abort):
                h.run_override(msr, MemoryJournal(), lambda: None, lambda: None)
            self.assertEqual(msr.writes, [])
        msr = FakeMSR()
        def fail():
            raise h.Abort('synthetic guard')
        with self.assertRaises(h.Abort):
            h.run_override(msr, MemoryJournal(), fail, lambda: None)
        self.assertEqual(msr.writes, [])
    def test_journal_failure_before_mutation_never_writes(self):
        class BrokenJournal:
            def log(self, *args, **kwargs):
                raise OSError('synthetic fsync failure')
        msr = FakeMSR()
        with self.assertRaises(OSError):
            h.run_override(msr, BrokenJournal(), lambda: None, lambda: None)
        self.assertEqual(msr.writes, [])
    def test_restore_failure_loud(self):
        msr, journal = FakeMSR(), MemoryJournal()
        write = msr.write
        def faulty(address, value):
            if address == 0x1AD and value == ORIGINAL[address]:
                raise OSError('synthetic restore failure')
            write(address, value)
        msr.write = faulty
        with self.assertRaises(h.RestoreFailure):
            h.run_override(msr, journal, lambda: None, lambda: None)
        self.assertEqual(msr.values[0x1AC], 0)
        self.assertEqual(msr.values[0x1AE], ORIGINAL[0x1AE])
        self.assertIn('restore_failed', [e['event'] for e in journal.events])
    def test_disable_failure_prevents_table_restore_under_override(self):
        msr = FakeMSR()
        write = msr.write
        def faulty(address, value):
            if address == 0x1AC and value == 0:
                raise OSError('synthetic disable failure')
            write(address, value)
        msr.write = faulty
        with self.assertRaises(h.RestoreFailure):
            h.run_override(msr, MemoryJournal(), lambda: None, lambda: None)
        self.assertNotIn((0x1AD, ORIGINAL[0x1AD]), msr.writes)

def cpu_records():
    return [{'processor': str(cpu), 'vendor_id': 'GenuineIntel', 'cpu family': '6',
             'model': '79', 'stepping': '1', 'microcode': '0xb000040',
             'model name': 'Intel(R) Xeon(R) CPU E5-2690 v4 @ 2.60GHz',
             'physical id': '0', 'core id': str(cpu % 14), 'cpu cores': '14', 'siblings': '28'} for cpu in range(28)]

class GuardTests(unittest.TestCase):
    def test_thermal_guard_boundaries_history_and_deadline(self):
        clock = [0.0]
        sample = {'temps_c': {'package': 69.0}, 'counters': {'package0': 9, 'core0': 2}, 'active_thermal': False}
        class Sensor:
            def read(self):
                return {k: v.copy() if isinstance(v, dict) else v for k, v in sample.items()}
        monitor = h.Monitor(Sensor(), MemoryJournal(), deadline=60, clock=lambda: clock[0])
        monitor.check(initial=True)
        sample['temps_c']['package'] = 97.9
        clock[0] += .05
        monitor.check()
        for changes in ({'temps_c': {'package': 98}}, {'temps_c': {'package': float('nan')}},
                        {'temps_c': {}}, {'active_thermal': True},
                        {'counters': {'package0': 10, 'core0': 2}}, {'counters': {'package0': 0, 'core0': 2}}):
            saved = sample.copy()
            sample.update(changes)
            with self.assertRaises(h.Abort):
                monitor.check()
            sample.clear()
            sample.update(saved)
        sample['temps_c']['package'] = 90
        with self.assertRaises(h.Abort):
            monitor.check(initial=True)
        sample['temps_c']['package'] = 69
        clock[0] = 60
        with self.assertRaises(h.Abort):
            monitor.check()
    def test_decode_package_thermal_invalid_and_active(self):
        self.assertEqual(h.decode_package((1 << 31) | (34 << 16), 103), (69, False))
        self.assertEqual(h.decode_package((1 << 31) | (5 << 16) | 1, 103), (98, True))
        with self.assertRaises(h.Abort):
            h.decode_package(0, 103)
    def test_cpu_guard_exact_identity_and_topology(self):
        records = cpu_records()
        self.assertEqual(h.validate_cpu(records, set(range(28))), {i: i % 14 for i in range(28)})
        for field, value in [('model', '63'), ('stepping', '2'), ('microcode', '0x1'),
                             ('physical id', '1'), ('model name', 'other'), ('cpu cores', '12')]:
            changed = [r.copy() for r in records]
            changed[0][field] = value
            with self.assertRaises(h.Abort):
                h.validate_cpu(changed, set(range(28)))
        with self.assertRaises(h.Abort):
            h.validate_cpu(records, {0})

class IOTests(unittest.TestCase):
    def test_durable_journal_exclusive_and_originals_before_write(self):
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / 'synthetic.jsonl'
            with h.Journal(path) as journal:
                msr, write = FakeMSR(), None
                write = msr.write
                def audited(address, value):
                    events = [json.loads(line) for line in path.read_text().splitlines()]
                    self.assertTrue(any(e['event'] == 'originals' for e in events))
                    write(address, value)
                msr.write = audited
                with mock.patch.object(h.os, 'fsync', wraps=os.fsync) as fsync:
                    h.run_override(msr, journal, lambda: None, lambda: None)
                    self.assertGreaterEqual(fsync.call_count, 4)
            events = [json.loads(line) for line in path.read_text().splitlines()]
            self.assertTrue(all('wall_time' in e and 'monotonic' in e for e in events))
            with self.assertRaises(FileExistsError):
                h.Journal(path)
    def test_real_msr_adapter_allowlist_and_short_io_synthetic(self):
        with mock.patch.object(h.os, 'open', return_value=111) as opened, mock.patch.object(h.os, 'close'), mock.patch.object(h.os, 'pread', return_value=bytes(8)) as read, mock.patch.object(h.os, 'pwrite', return_value=8) as write:
            with h.MSR() as msr:
                self.assertEqual(msr.read(0x1AC), 0)
                msr.write(0x1AC, 0)
                for address in (0x1AE, 0x1AF, 0x199, 0x610, 0xCE):
                    with self.assertRaises(h.Abort):
                        msr.write(address, 0)
                for address, value in ((0x1AC, 1), (0x1AD, 0)):
                    with self.assertRaises(h.Abort):
                        msr.write(address, value)
                write.return_value = 4
                with self.assertRaises(OSError):
                    msr.write(0x1AC, 0)
                read.return_value = b'bad'
                with self.assertRaises(OSError):
                    msr.read(0x1AC)
                self.assertEqual(opened.call_args.args[0], '/dev/cpu/0/msr')
    def test_linux_sensor_deduplicates_package_and_validates_tjmax(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            hw = root / 'class/hwmon/hwmon0'
            hw.mkdir(parents=True)
            (hw / 'name').write_text('coretemp\n')
            for n in range(15):
                (hw / f'temp{n+1}_label').write_text('Package id 0' if n == 0 else f'Core {n-1}')
                (hw / f'temp{n+1}_input').write_text('69000')
                (hw / f'temp{n+1}_crit').write_text('103000')
            topology = {i: i % 14 for i in range(28)}
            for cpu in topology:
                p = root / f'devices/system/cpu/cpu{cpu}/thermal_throttle'
                p.mkdir(parents=True)
                (p / 'core_throttle_count').write_text('4')
                (p / 'package_throttle_count').write_text('9')
            msr = FakeMSR()
            msr.values.update({0x1A2: 103 << 16, 0x1B1: (1 << 31) | (34 << 16)})
            sample = h.LinuxSensors(msr, topology, root).read()
            self.assertEqual(len(sample['counters']), 15)
            self.assertEqual(sample['counters']['package0'], 9)
            self.assertEqual(sample['temps_c']['package_dts'], 69)
            sensor = h.LinuxSensors(msr, topology, root)
            (hw / 'temp1_input').unlink()
            with self.assertRaises(OSError):
                sensor.read()

class RuntimeTests(unittest.TestCase):
    def test_cutoff_preserves_abort_sample_before_raising(self):
        journal = MemoryJournal()
        class Sensor:
            def read(self):
                return {'temps_c': {'package': 98}, 'counters': {'package0': 9}, 'active_thermal': False}
        monitor = h.Monitor(Sensor(), journal, 60, clock=lambda: 0)
        with self.assertRaises(h.Abort):
            monitor.check()
        self.assertTrue(any(e['event'] == 'abort_sample' and e['temps_c']['package'] == 98 for e in journal.events))
    def test_full_experiment_progression_and_failure_stops_later_phases(self):
        self.assertTrue(hasattr(h, 'run_experiment'), 'missing bounded experiment runner')
        for failing_stage in (None, 'stock_1', 'override38_1', 'thermal'):
            with self.subTest(stage=failing_stage):
                clock, journal, msr = [0.0], MemoryJournal(), FakeMSR()
                class Sensor:
                    def read(self):
                        temp = 98 if failing_stage == 'thermal' and clock[0] > 5 else 69
                        return {'temps_c': {'package': temp}, 'counters': {'package0': 9}, 'active_thermal': False}
                monitor = h.Monitor(Sensor(), journal, 60, clock=lambda: clock[0])
                class Job:
                    def __init__(self, end, code=0):
                        self.end, self.code = end, code
                    def poll(self):
                        return self.code if clock[0] >= self.end else None
                class Pool:
                    def __init__(self):
                        self.collector = None
                        self.jobs, self.started, self.stopped = [], [], []
                    def start_collector(self):
                        self.collector = Job(60)
                    def start_stress(self, workers, seconds):
                        phase = monitor.phase
                        self.started.append(phase)
                        job = Job(clock[0] + seconds, 1 if phase == failing_stage else 0)
                        self.jobs.append(job)
                        return job
                    def stop(self, job):
                        self.stopped.append(job)
                        self.jobs.remove(job)
                pool = Pool()
                def sleep(seconds):
                    clock[0] += seconds
                def run():
                    h.run_experiment(msr, journal, monitor, pool, lambda: None, clock=lambda: clock[0], sleep=sleep)
                if failing_stage:
                    with self.assertRaises(h.Abort):
                        run()
                    self.assertNotIn('override38_14', pool.started)
                else:
                    run()
                    self.assertEqual(pool.started, ['stock_1', 'override38_1'])
                self.assertEqual(msr.values, ORIGINAL)
                if failing_stage == 'stock_1':
                    self.assertEqual(msr.writes, [])
                    self.assertEqual(pool.started, ['stock_1'])
                if failing_stage == 'thermal':
                    self.assertIn('abort_sample', [e['event'] for e in journal.events])
                self.assertEqual(pool.jobs, [])
                self.assertLess(clock[0], 60)
                self.assertTrue(all(e.get('workers', 1) == 1 for e in journal.events))
    def test_owned_process_pool_cleanup_never_targets_unowned_pid(self):
        self.assertTrue(hasattr(h, 'ProcessPool'), 'missing owned-process cleanup')
        fake = mock.Mock(pid=54321)
        fake.wait.side_effect = [subprocess.TimeoutExpired('synthetic', .2), 0]
        fake.poll.return_value = None
        with mock.patch.object(h.subprocess, 'Popen', return_value=fake) as spawn, mock.patch.object(h.os, 'killpg') as kill:
            pool = h.ProcessPool(io.StringIO(), io.StringIO())
            job = pool.start_stress(1, 5)
            self.assertTrue(spawn.call_args.kwargs['start_new_session'])
            self.assertEqual(spawn.call_args.args[0], ['/usr/bin/taskset', '-c', '2', '/usr/bin/stress', '--cpu', '1', '--timeout', '5s'])
            with self.assertRaises(h.Abort):
                pool.stop(mock.Mock(pid=99999))
            pool.stop(job)
            self.assertEqual({call.args[0] for call in kill.call_args_list}, {54321})
            self.assertEqual(pool.jobs, [])
            self.assertGreaterEqual(fake.wait.call_count, 2)
    def test_default_dry_run_never_opens_msr_or_launches_workload(self):
        self.assertTrue(hasattr(h, 'main'), 'missing safe CLI')
        with mock.patch.object(h, 'MSR', side_effect=AssertionError('forbidden MSR access')), mock.patch.object(h.subprocess, 'Popen', side_effect=AssertionError('forbidden process')), mock.patch('sys.stdout', new_callable=io.StringIO) as output:
            self.assertEqual(h.main([]), 0)
            plan = json.loads(output.getvalue())
            self.assertEqual(plan['mode'], 'dry-run')
            self.assertFalse(plan['hardware_access'])
            self.assertIn('SIGKILL', plan['limitations'])

class FinalSafetyTests(unittest.TestCase):
    def test_real_benign_child_does_not_inherit_blocked_signals(self):
        import sys
        with tempfile.TemporaryFile(mode='w+') as output:
            pool = h.ProcessPool(output, output)
            try:
                job = pool._spawn([sys.executable, '-c',
                    'import signal,json; print(json.dumps([int(s) for s in signal.pthread_sigmask(signal.SIG_BLOCK, set())]))'], output)
                self.assertEqual(job.wait(timeout=3), 0)
                output.seek(0)
                blocked = set(json.loads(output.read()))
                self.assertTrue(blocked.isdisjoint({int(s) for s in h.SIGNALS}), f'Child inherited blocked signals: {blocked}')
            finally:
                pool.close()

    def test_ignored_candidate_has_raw_readback_evidence(self):
        msr, journal = FakeMSR(), MemoryJournal()
        write = msr.write
        def ignored(address, value):
            if address == 0x1AD and value != ORIGINAL[address]:
                msr.writes.append((address, value))
            else:
                write(address, value)
        msr.write = ignored
        with self.assertRaises(h.Abort):
            h.run_override(msr, journal, lambda: None, lambda: self.fail('workload forbidden'))
        self.assertTrue(any(e['event'] == 'write_readback' and e['observed'] == '0x2020202020212323' for e in journal.events))

    def test_sigalrm_during_restore_is_deferred_until_verified(self):
        msr, journal = FakeMSR(), MemoryJournal()
        write = msr.write
        def interrupted(address, value):
            write(address, value)
            if address == 0x1AC and value == 0:
                h.signal.raise_signal(h.signal.SIGALRM)
        msr.write = interrupted
        with h.runtime_signals(), self.assertRaises(h.Abort):
            h.run_override(msr, journal, lambda: None, lambda: None)
        self.assertEqual(msr.values, ORIGINAL)
        self.assertIn('restored', [e['event'] for e in journal.events])

    def test_sampling_gap_and_sensor_failure_abort(self):
        now = [0.0]
        sensor = mock.Mock()
        sensor.read.return_value = {'temps_c': {'package': 69}, 'counters': {'package0': 9}, 'active_thermal': False}
        monitor = h.Monitor(sensor, MemoryJournal(), 60, clock=lambda: now[0])
        monitor.check(initial=True)
        monitor.active = True
        now[0] = .101
        with self.assertRaises(h.Abort):
            monitor.check()
        monitor.active = False
        sensor.read.side_effect = OSError('synthetic sensor unavailable')
        with self.assertRaises(h.Abort):
            monitor.check()

    def test_worker_escalation_is_forbidden(self):
        with mock.patch.object(h.subprocess, 'Popen', side_effect=AssertionError('must not spawn')):
            pool = h.ProcessPool(io.StringIO(), io.StringIO())
            for workers, seconds in ((4, 3), (14, 5), (1, 30)):
                with self.assertRaises(h.Abort):
                    pool.start_stress(workers, seconds)

    def test_execute_as_nonroot_refuses_without_msr(self):
        with mock.patch.object(h.os, 'geteuid', return_value=1000), mock.patch.object(h, 'MSR', side_effect=AssertionError('forbidden')), mock.patch('sys.stderr', new_callable=io.StringIO):
            self.assertEqual(h.main(['--execute']), 2)

if __name__ == '__main__':
    unittest.main(verbosity=2)

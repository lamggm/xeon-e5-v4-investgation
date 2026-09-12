"""Synthetic boundary experiment tests. Never opens hardware or runs CPU stress."""
import inspect
import unittest
import controlled_turbo as h
from checks_controlled_turbo import FakeMSR, Journal, ORIGINAL


class BoundaryChecks(unittest.TestCase):
    def test_boundary_sequence_gates_candidates_and_restores_each_step(self):
        self.assertIn('candidates', inspect.signature(h.run_experiment).parameters,
                      'Missing bounded candidate sequence support')
        for bad_control, fail_phase in ((False, None), (True, None), (False, 'candidate35_1')):
            with self.subTest(bad_control=bad_control, fail_phase=fail_phase):
                now, journal, io = [0.0], Journal(), FakeMSR()
                class Sensor:
                    def read(self):
                        return {'temps_c': {'package': 65}, 'counters': {'package0': 9},
                                'active_thermal': False, 'worker_request_ratio': 35,
                                'package_limit_active': 0}
                monitor = h.Monitor(Sensor(), journal, 60, clock=lambda: now[0])
                class Job:
                    def __init__(self, end): self.end = end
                    def poll(self): return 0 if now[0] >= self.end else None
                class Pool:
                    collector = None
                    def __init__(self): self.started, self.jobs = [], []
                    def start_collector(self): self.collector = Job(60)
                    def start_stress(self, workers, seconds):
                        self.started.append((monitor.phase, workers, io.values.copy()))
                        job = Job(now[0] + seconds); self.jobs.append(job); return job
                    def stop(self, job): self.jobs.remove(job)
                pool = Pool()
                def evidence(phase):
                    if phase['phase'] == fail_phase:
                        raise h.Abort('Synthetic missing measurement')
                    mhz = 3200 if bad_control else 3000
                    return {'count': 6, 'median_mhz': mhz, 'min_mhz': mhz, 'max_mhz': mhz}
                def sleep(seconds): now[0] += seconds
                def run():
                    return h.run_experiment(io, journal, monitor, pool, lambda: None,
                        clock=lambda: now[0], sleep=sleep, wall_clock=lambda: now[0],
                        evidence_reader=evidence, candidates=(34, 35, 36))
                if bad_control or fail_phase:
                    with self.assertRaises(h.Abort): run()
                else:
                    run()
                names = [p[0] for p in pool.started]
                expected = ['stock_before_1', 'control30_1']
                if not bad_control:
                    expected += ['candidate34_1', 'candidate35_1']
                    if not fail_phase: expected += ['candidate36_1', 'stock_after_1']
                self.assertEqual(names, expected)
                for name, workers, state in pool.started:
                    self.assertEqual(workers, 1)
                    if name.startswith('stock'):
                        self.assertEqual(state, ORIGINAL)
                    else:
                        ratio = 30 if name.startswith('control') else int(name[9:11])
                        self.assertEqual(state[0x1AC], 1 << 63)
                        self.assertEqual(state[0x1AD], int.from_bytes(bytes([ratio])*8, 'little'))
                        self.assertEqual(state[0x1AE] >> 48, ORIGINAL[0x1AE] >> 48)
                self.assertEqual(io.values, ORIGINAL)
                self.assertEqual(pool.jobs, [])
                for event in journal.events:
                    if event['event'] == 'originals': self.assertEqual(event['raw'], h.raw(ORIGINAL))

    def test_boundary_cli_dry_run_and_exact_write_allowlist(self):
        import io, json
        from unittest import mock
        with mock.patch.object(h.MSR, '__init__', side_effect=AssertionError('No hardware')), \
                mock.patch.object(h.ProcessPool, '_spawn', side_effect=AssertionError('No stress')), \
                mock.patch('sys.stdout', new_callable=io.StringIO) as output:
            self.assertEqual(h.main(['--boundary', '--dry-run']), 0)
            plan = json.loads(output.getvalue())
        self.assertEqual(plan['ratios'], [30, 34, 35, 36])
        self.assertEqual(plan['phases'], ['stock_before_1:3s', 'control30_1:5s',
            'candidate34_1:5s', 'candidate35_1:5s', 'candidate36_1:5s', 'stock_after_1:3s'])
        self.assertEqual(plan['deadline_seconds'], 60)
        self.assertEqual(plan['worker_count'], 1)
        self.assertEqual(set(h.MSR.ALLOWED_WRITES), {0x1AC, 0x1AD, 0x1AE})
        for ratio in (30, 34, 35, 36, 38):
            lo = int.from_bytes(bytes([ratio])*8, 'little')
            hi = (ORIGINAL[0x1AE] & 0xffff000000000000) | int.from_bytes(bytes([ratio])*6, 'little')
            self.assertIn(lo, h.MSR.ALLOWED_WRITES[0x1AD])
            self.assertIn(hi, h.MSR.ALLOWED_WRITES[0x1AE])
            for address in (0x1AD, 0x1AE, 0x1AC):
                msr = FakeMSR(); write = msr.write; failed = [False]
                def fail(a, v):
                    write(a, v)
                    if a == address and v != ORIGINAL[a] and not failed[0]:
                        failed[0] = True
                        raise OSError('Synthetic partial write')
                msr.write = fail
                with self.assertRaises(OSError):
                    h.run_override(msr, Journal(), lambda: None, lambda: None, ratio=ratio)
                self.assertEqual(msr.values, ORIGINAL)
        for candidates in ((40,), (), (36, 35, 34), (34, 35, 36, 38)):
            msr = FakeMSR()
            with self.assertRaises(h.Abort):
                h.run_experiment(msr, Journal(), None, None, lambda: None, candidates=candidates)
            self.assertEqual(msr.writes, [])


if __name__ == '__main__': unittest.main(verbosity=2)

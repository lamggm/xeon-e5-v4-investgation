"""Synthetic integration and restoration tests for the diagnostic probe."""
import importlib
import io
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock
import controlled_turbo as h
from checks_controlled_turbo import Journal

class DiagnosticTests(unittest.TestCase):
    def load(self):
        self.assertTrue((Path(__file__).parent/'diagnostic_probe.py').exists(), 'Missing diagnostic probe')
        return importlib.import_module('diagnostic_probe')

    def test_checked_pool_requires_matching_verified_result(self):
        d = self.load()
        class Job: pid=123
        for valid in (True, False):
            with tempfile.NamedTemporaryFile(mode='w+') as output:
                pool = d.VerifiedPool(io.StringIO(), output, 'scalar', Journal())
                job = Job()
                with mock.patch.object(pool, '_spawn', return_value=job) as spawn:
                    pool.start_stress(1, 5)
                    self.assertEqual(spawn.call_args.args[0][0:3], ['/usr/bin/taskset', '-c', '2'])
                    output.write(json.dumps({'kind':'scalar', 'verified':valid, 'blocks':3,
                        'elapsed':5.0, 'affinity':[2], 'result':4142101520})+'\n'); output.flush()
                    if valid: pool.verify_result()
                    else:
                        with self.assertRaises(h.Abort): pool.verify_result()
                with mock.patch.object(pool, '_spawn', side_effect=AssertionError('No spawn')):
                    with self.assertRaises(h.Abort): pool.start_stress(2, 5)
        with tempfile.NamedTemporaryFile(mode='w+') as output:
            pool = d.VerifiedPool(io.StringIO(), output, 'scalar', Journal())
            with mock.patch.object(pool, '_spawn', return_value=Job()): pool.start_stress(1, 3)
            with self.assertRaises(h.Abort): pool.verify_result()

    def test_policy_change_is_scoped_and_restored_after_failure(self):
        d = self.load()
        self.assertTrue(hasattr(d, 'policy'), 'Missing journaled reversible policy context')
        for mode, leaf, target in (('epb', 'power/energy_perf_bias', '0'),
                                   ('performance', 'cpufreq/scaling_governor', 'performance')):
            with tempfile.TemporaryDirectory() as tmp:
                base = Path(tmp)
                for cpu in (0, 2, 16):
                    p = base/f'cpu{cpu}/power/energy_perf_bias'; p.parent.mkdir(parents=True); p.write_text('6')
                p = base/'cpu2/cpufreq/scaling_governor'; p.parent.mkdir(parents=True); p.write_text('schedutil')
                original = {p: p.read_text() for p in base.rglob('*') if p.is_file()}
                journal = Journal()
                with self.assertRaisesRegex(ValueError, 'synthetic'):
                    with d.policy(mode, journal, base):
                        self.assertEqual((base/'cpu2'/leaf).read_text().strip(), target)
                        self.assertEqual((base/'cpu0/power/energy_perf_bias').read_text(), '6')
                        raise ValueError('synthetic failure during experiment')
                self.assertEqual({p:p.read_text().strip() for p in original}, original)
                self.assertIn('policy_restored', [e['event'] for e in journal.events])
                # A write which changes state and then reports failure must still restore.
                write = Path.write_text; once = [False]
                def partial(path, value, *a, **kw):
                    result = write(path, value, *a, **kw)
                    if str(path).endswith(leaf) and value.strip() == target and not once[0]:
                        once[0] = True; raise OSError('synthetic partial sysfs write')
                    return result
                with mock.patch.object(Path, 'write_text', partial), self.assertRaises(OSError):
                    with d.policy(mode, journal, base): self.fail('must not enter')
                self.assertEqual({p:p.read_text().strip() for p in original}, original)

    def test_cli_is_dry_by_default_and_worker_thermal_trip_is_observed(self):
        d = self.load()
        self.assertTrue(hasattr(d, 'main'), 'Missing safe diagnostic entry point')
        with mock.patch.object(h.MSR, '__init__', side_effect=AssertionError('No MSR')), \
                mock.patch.object(d, 'policy_snapshot', side_effect=AssertionError('No sysfs')), \
                mock.patch('sys.stdout', new_callable=io.StringIO) as output:
            self.assertEqual(d.main([]), 0)
            plan = json.loads(output.getvalue())
        self.assertFalse(plan['hardware_access'])
        self.assertEqual(plan['policy'], 'none')
        self.assertEqual(plan['ratios'], [30, 34, 35, 36])
        self.assertEqual(plan['worker_count'], 1)
        with mock.patch.object(h.os, 'geteuid', return_value=1000):
            self.assertEqual(d.main(['--execute','--journal','/not-created']), 2)
        sensor = object.__new__(d.DiagnosticSensors)
        sample = {'active_thermal':False, 'temps_c':{'package':55}, 'counters':{'package0':0}}
        with mock.patch.object(h.LinuxSensors, 'read', return_value=sample), \
                mock.patch.object(d, 'read_worker_diagnostics', return_value={'worker_thermal_raw':hex((1<<31)|1)}):
            self.assertTrue(sensor.read()['active_thermal'])

    def test_execute_failure_restores_policy_at_real_entry_point(self):
        d = self.load()
        from checks_controlled_turbo import FakeMSR
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)/'cpu'; journal_path = Path(tmp)/'run.jsonl'
            for cpu in (2,16):
                p=base/f'cpu{cpu}/power/energy_perf_bias';p.parent.mkdir(parents=True);p.write_text('6')
            gov=base/'cpu2/cpufreq/scaling_governor';gov.parent.mkdir(parents=True);gov.write_text('schedutil')
            real_policy=d.policy; real_open=h.os.open
            def redirected_open(path, *a, **kw):
                if str(path) == '/run/lock/xeon-override-stress38.lock': path=Path(tmp)/'lock'
                return real_open(path,*a,**kw)
            def fail(*args, **kwargs):
                self.assertEqual(gov.read_text().strip(),'performance')
                self.assertEqual(kwargs['candidates'],(34,35,36))
                raise h.Abort('Synthetic failure at live runner seam')
            with mock.patch.object(h.os,'geteuid',return_value=0), \
                    mock.patch.object(h.os,'open',side_effect=redirected_open), \
                    mock.patch.object(h,'read_identity',return_value={2:2,16:2}), \
                    mock.patch.object(d,'DiagnosticMSR',return_value=h.contextlib.nullcontext(FakeMSR())), \
                    mock.patch.object(d,'extra_snapshot',return_value={}), \
                    mock.patch.object(d,'DiagnosticSensors'), mock.patch.object(h,'Monitor'), \
                    mock.patch.object(d,'VerifiedPool'), \
                    mock.patch.object(d,'policy',side_effect=lambda mode,journal:real_policy(mode,journal,base)), \
                    mock.patch.object(h,'run_experiment',side_effect=fail), \
                    mock.patch('sys.stderr',new_callable=io.StringIO):
                self.assertEqual(d.main(['--execute','--policy','performance','--journal',str(journal_path)]),2)
            self.assertEqual(gov.read_text().strip(),'schedutil')
            events=[json.loads(line) for line in journal_path.read_text().splitlines()]
            self.assertIn('policy_restored',[e['event'] for e in events])
            self.assertEqual(events[-1]['status'],2)

if __name__ == '__main__': unittest.main(verbosity=2)

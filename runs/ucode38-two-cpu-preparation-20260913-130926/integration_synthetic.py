"""Synthetic execution-glue tests. No device, hotplug or workload execution."""
import contextlib
import copy
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest import mock
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts'))
import ucode38_two_cpu_probe as p
from checks_ucode38_two_cpu import Backend
from checks_controlled_turbo import FakeMSR, Journal

class Device(FakeMSR):
    def __enter__(self): return self
    def __exit__(self, *args): pass

class Integration(unittest.TestCase):
    def test_success_runs_real_window_and_final_audit(self): self.exercise(False)
    def test_workload_abort_restores_before_final_audit(self): self.exercise(True)
    def exercise(self, abort):
        backend, msr, journal = Backend(), Device(), Journal()
        msr.values = copy.deepcopy(p.u.EXPECTED)
        affinity = [set(range(28))]
        order = []
        class Pool:
            def __init__(self, *args): pass
            def close(self):
                order.append(('cleanup', backend.online(), p.h.snapshot(msr)))
        def reduced(identity):
            self.assertEqual(backend.online(), {0, 2})
            return {0: 0, 2: 2}
        def experiment(device, writer, monitor, pool, identity, evidence_reader=None):
            identity()
            self.assertEqual(affinity[0], {0})
            def load():
                self.assertEqual(backend.online(), {0, 2})
                if abort: raise p.h.Abort('SYNTHETIC workload failure')
            p.u.run_override(device, writer, lambda: None, load, 36)
        def preflight(writer):
            self.assertEqual(backend.online(), set(range(28)))
            writer.log('synthetic_affinity_preflight')
        with tempfile.TemporaryDirectory() as tmp, contextlib.ExitStack() as stack:
            args = types.SimpleNamespace(journal=Path(tmp)/'synthetic.jsonl')
            patches = [
                mock.patch.object(p, 'Backend', return_value=backend),
                mock.patch.object(p, 'read_host_identity_ucode38', return_value={'topology': {}, 'synthetic': True}),
                mock.patch.object(p.u, 'verify_worker', return_value={'synthetic': True}),
                mock.patch.object(p.u, 'MSR', return_value=msr),
                mock.patch.object(p.u, 'Sensors'),
                mock.patch.object(p, 'ReducedSensors', return_value=types.SimpleNamespace(inventory={'synthetic': True})),
                mock.patch.object(p.h, 'Monitor'),
                mock.patch.object(p.d, 'extra_snapshot', return_value={'synthetic': 'unchanged'}),
                mock.patch.object(p, 'reduced_identity', autospec=True, side_effect=reduced),
                mock.patch.object(p, 'affinity_preflight', autospec=True, side_effect=preflight),
                mock.patch.object(p.u, 'Pool', Pool),
                mock.patch.object(p.u, 'run_experiment', autospec=True, side_effect=experiment),
                mock.patch.object(p.h.os, 'open', return_value=12345),
                mock.patch.object(p.h.os, 'close'),
                mock.patch.object(p.h.os, 'access', return_value=True),
                mock.patch.object(p.h.fcntl, 'flock'),
                mock.patch.object(p.os, 'sched_getaffinity', side_effect=lambda pid: affinity[0].copy()),
                mock.patch.object(p.os, 'sched_setaffinity', side_effect=lambda pid, cpus: affinity.__setitem__(0, set(cpus))),
            ]
            for patch in patches: stack.enter_context(patch)
            if abort:
                with self.assertRaisesRegex(p.h.Abort, 'SYNTHETIC workload failure'):
                    p.execute_live(args, journal, set(range(28)))
            else:
                p.execute_live(args, journal, set(range(28)))
        self.assertEqual(msr.values, p.u.EXPECTED)
        self.assertEqual(backend.online(), set(range(28)))
        self.assertEqual(affinity[0], set(range(28)))
        self.assertTrue(order)
        self.assertTrue(all(cpus == {0, 2} and snapshot == p.u.EXPECTED for _, cpus, snapshot in order))
        events = [event['event'] for event in journal.events]
        self.assertLess(events.index('pre_reactivation_ratio_verified'), events.index('hotplug_restored'))
        self.assertLess(events.index('hotplug_restored'), events.index('final_audit'))
        self.assertTrue(journal.events[-1]['passed'])

if __name__ == '__main__': unittest.main(verbosity=2)

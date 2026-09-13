"""Synthetic hotplug transaction tests; never offlines real CPUs."""
import importlib
import unittest
from pathlib import Path
from checks_controlled_turbo import Journal
import controlled_turbo as h
from safety_state import RecoveryState

class HotplugTests(unittest.TestCase):
    def load(self):
        self.assertTrue((Path(__file__).parent/'two_core_probe.py').exists(), 'Missing bounded hotplug controller')
        return importlib.import_module('two_core_probe')

    def test_full_and_partial_windows_restore_every_cpu_and_setting(self):
        m=self.load()
        class Backend:
            def __init__(self):self.cpus=set(range(28));self.config={'governor':'schedutil'};self.writes=[]
            def online(self):return self.cpus.copy()
            def settings(self):return self.config.copy()
            def set_online(self,cpu,state):
                self.writes.append((cpu,state))
                if state:self.cpus.add(cpu)
                else:self.cpus.remove(cpu)
            def restore_settings(self,config):self.config=config.copy()
        for fail in (None,'work','partial'):
            b=Backend();j=Journal();write=b.set_online;failed=[False]
            def partial(cpu,state):
                write(cpu,state)
                if fail=='partial' and not state and not failed[0]:
                    failed[0]=True;raise OSError('synthetic failure AFTER hotplug')
            b.set_online=partial
            def run():
                with m.offline_window(b,j,recovery=RecoveryState(h.EXPECTED, lambda: h.EXPECTED.copy())):
                    self.assertEqual(b.online(),{0,2,14,16})
                    b.config={'governor':'powersave'}
                    if fail=='work':raise h.Abort('synthetic workload failure')
            if fail:
                with self.assertRaises((h.Abort,OSError)):run()
            else:run()
            self.assertEqual(b.online(),set(range(28)))
            self.assertEqual(b.settings(),{'governor':'schedutil'})
            self.assertFalse(any(cpu in {0,2,14,16} and not state for cpu,state in b.writes))
            self.assertIn('hotplug_restored',[e['event'] for e in j.events])
        b=Backend();b.cpus.remove(7)
        with self.assertRaises(h.Abort):
            with m.offline_window(b,Journal(),recovery=RecoveryState(h.EXPECTED, lambda: h.EXPECTED.copy())):self.fail('must not enter')
        self.assertEqual(b.writes,[])

    def test_entry_point_and_abort_restore_use_real_signatures_without_hardware(self):
        from unittest import mock
        import tempfile,os,contextlib,io
        from checks_controlled_turbo import FakeMSR
        m=self.load();original={cpu:cpu%14 for cpu in range(28)}
        for fail in (False,True):
            with tempfile.TemporaryDirectory() as tmp:
                class Backend:
                    def __init__(self):self.cpus=set(range(28))
                    def online(self):return self.cpus.copy()
                    def settings(self):return {'test':'original'}
                    def restore_settings(self,s):self.assertion=s
                    def set_online(self,cpu,state):
                        if state:self.cpus.add(cpu)
                        else:self.cpus.remove(cpu)
                backend=Backend();open_real=os.open
                def redirected(path,flags,*a,**kw):
                    if str(path)=='/run/lock/xeon-override-stress38.lock':path=Path(tmp)/'lock'
                    return open_real(path,flags,*a,**kw)
                with contextlib.ExitStack() as stack:
                    stack.enter_context(mock.patch.object(m,'Backend',return_value=backend))
                    stack.enter_context(mock.patch.object(m,'affinity_preflight'))
                    stack.enter_context(mock.patch.object(m,'reduced_identity',return_value={c:original[c] for c in m.KEEP}))
                    stack.enter_context(mock.patch.object(m,'TwoCoreSensors',autospec=True))
                    stack.enter_context(mock.patch.object(h,'read_identity',return_value=original))
                    stack.enter_context(mock.patch.object(h,'Monitor',autospec=True))
                    stack.enter_context(mock.patch.object(h,'runtime_signals',autospec=True,return_value=contextlib.nullcontext()))
                    stack.enter_context(mock.patch.object(m.d,'DiagnosticMSR',return_value=contextlib.nullcontext(FakeMSR())))
                    stack.enter_context(mock.patch.object(m.d,'DiagnosticSensors',autospec=True))
                    stack.enter_context(mock.patch.object(m.d,'extra_snapshot',autospec=True,return_value={}))
                    stack.enter_context(mock.patch.object(m.d,'VerifiedPool',autospec=True))
                    run=stack.enter_context(mock.patch.object(h,'run_experiment',autospec=True,side_effect=h.Abort('synthetic') if fail else None))
                    stack.enter_context(mock.patch.object(os,'geteuid',return_value=0))
                    stack.enter_context(mock.patch.object(os,'open',side_effect=redirected))
                    stack.enter_context(mock.patch.object(os,'sched_getaffinity',return_value=set(range(28))))
                    stack.enter_context(mock.patch.object(os,'sched_setaffinity'))
                    # Keep the real JSONL writer; synthetic sensor payload must be serializable.
                    m.TwoCoreSensors.return_value.read.return_value={}
                    m.TwoCoreSensors.return_value.inventory={}
                    with contextlib.redirect_stdout(io.StringIO()):
                        result=m.main(['--execute','--authorized-hotplug','--journal',str(Path(tmp)/'journal.jsonl')])
                self.assertEqual(result,2 if fail else 0)
                run.assert_called_once()
                self.assertEqual(backend.online(),set(range(28)))

    def test_dry_run_and_authorization_never_touch_hardware(self):
        from unittest import mock
        import contextlib,io
        m=self.load()
        with mock.patch.object(m.d,'DiagnosticMSR',side_effect=AssertionError('MSR access')),mock.patch.object(m,'offline_window',side_effect=AssertionError('hotplug')):
            with contextlib.redirect_stdout(io.StringIO()):self.assertEqual(m.main([]),0)
            with contextlib.redirect_stderr(io.StringIO()),self.assertRaises(SystemExit):m.main(['--execute'])

if __name__=='__main__':unittest.main(verbosity=2)

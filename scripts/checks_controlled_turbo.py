"""Synthetic checks for the controlled one-worker experiment; no hardware access."""
import importlib.util
import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parent
ORIGINAL = {0xCE: 0xa0080c3bf2811a00, 0x194: 0, 0x1AC: 0,
            0x1AD: 0x2020202020212323, 0x1AE: 0x2020202020202020}
class FakeMSR:
    def __init__(self): self.values, self.writes = ORIGINAL.copy(), []
    def read(self, address): return self.values[address]
    def write(self, address, value):
        self.writes.append((address, value)); self.values[address] = value
class Journal:
    def __init__(self): self.events = []
    def log(self, event, **data): self.events.append({'event': event, **data})
class Checks(unittest.TestCase):
    def load(self):
        path = ROOT / 'controlled_turbo.py'
        self.assertTrue(path.exists(), 'Controlled experiment implementation missing')
        spec = importlib.util.spec_from_file_location('controlled', path)
        h = importlib.util.module_from_spec(spec); spec.loader.exec_module(h)
        return h
    def test_ratios_cover_all_enabled_counts_and_restore(self):
        h = self.load()
        for ratio in (30, 38):
            with self.subTest(ratio=ratio):
                io, journal, observed = FakeMSR(), Journal(), []
                h.run_override(io, journal, lambda: None, lambda: observed.append(io.values.copy()), ratio=ratio)
                active = observed[0]
                self.assertEqual(active[0x1AC], 1 << 63)
                self.assertEqual([(active[0x1AD] >> (8*i)) & 255 for i in range(8)], [ratio]*8)
                self.assertEqual([(active[0x1AE] >> (8*i)) & 255 for i in range(6)], [ratio]*6)
                self.assertEqual(active[0x1AE] >> 48, ORIGINAL[0x1AE] >> 48)
                self.assertEqual(io.values, ORIGINAL)
                self.assertEqual(io.writes[-3:], [(0x1AC,0),(0x1AD,ORIGINAL[0x1AD]),(0x1AE,ORIGINAL[0x1AE])])
    def test_control_evidence_gates_38_and_keeps_one_worker(self):
        h = self.load()
        for valid_control in (True, False):
            with self.subTest(control=valid_control):
                now, journal, io = [0.0], Journal(), FakeMSR()
                class Sensor:
                    def read(self):
                        return {'temps_c': {'package':65}, 'counters':{'package0':9},
                                'active_thermal':False, 'worker_request_ratio':35,
                                'package_limit_active':0}
                monitor = h.Monitor(Sensor(), journal, 60, clock=lambda:now[0])
                class Job:
                    def __init__(self, end): self.end=end
                    def poll(self): return 0 if now[0]>=self.end else None
                class Pool:
                    collector=None
                    def __init__(self): self.started=[]; self.jobs=[]
                    def start_collector(self): self.collector=Job(60)
                    def start_stress(self, workers, seconds):
                        self.started.append((monitor.phase,workers)); job=Job(now[0]+seconds)
                        self.jobs.append(job); return job
                    def stop(self, job): self.jobs.remove(job)
                pool=Pool()
                def evidence(phase):
                    mhz=3000 if valid_control else 3200
                    return {'count':6,'median_mhz':mhz,'min_mhz':mhz,'max_mhz':mhz}
                def sleep(seconds): now[0]+=seconds
                def run():
                    return h.run_experiment(io,journal,monitor,pool,lambda:None,
                                            clock=lambda:now[0],sleep=sleep,
                                            wall_clock=lambda:now[0],evidence_reader=evidence)
                if valid_control:
                    run()
                    self.assertEqual([x[0] for x in pool.started],
                        ['stock_before_1','control30_1','candidate38_1','stock_after_1'])
                else:
                    with self.assertRaises(h.Abort): run()
                    self.assertEqual([x[0] for x in pool.started],['stock_before_1','control30_1'])
                self.assertTrue(all(n==1 for _,n in pool.started))
                self.assertEqual(io.values,ORIGINAL)
                self.assertEqual(pool.jobs,[])
    def test_clock_parser_rejects_transition_and_other_cpu_samples(self):
        import tempfile
        h=self.load()
        self.assertTrue(hasattr(h,'clock_evidence'), 'Missing clock parser')
        text='Time_Of_Day_Seconds\tCPU\tBusy%\tBzy_MHz\tCoreTmp\n'
        text+='10.3\t2\t100\t3800\t65\n11.0\t2\t99\t3000\t65\n11.5\t2\t99\t3001\t65\n'
        text+='12.0\t16\t99\t3800\t65\n12.5\t2\t10\t3800\t65\n13.0\t2\t99\t3000\t65\n14.95\t2\t100\t3800\t65\n'
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'samples.tsv'; p.write_text(text)
            result=h.clock_evidence(p,{'window_start':10,'window_end':15})
        self.assertEqual(result['count'],3)
        self.assertEqual(result['median_mhz'],3000)
        self.assertEqual(result['max_mhz'],3001)

    def test_readonly_worker_request_and_current_not_historical_limits(self):
        from unittest import mock
        h=self.load()
        self.assertTrue(hasattr(h,'worker_request'), 'Missing read-only worker diagnostics')
        with mock.patch.object(h.os,'open',return_value=123) as opened, mock.patch.object(h.os,'pread',return_value=(35<<8).to_bytes(8,'little')) as read, mock.patch.object(h.os,'close') as closed:
            self.assertEqual(h.worker_request()['worker_request_ratio'],35)
            self.assertEqual(opened.call_args.args[0],'/dev/cpu/2/msr')
            self.assertFalse(opened.call_args.args[1] & h.os.O_RDWR)
            read.assert_called_once_with(123,8,0x199); closed.assert_called_once_with(123)
        self.assertEqual(h.clipping_names(1<<17),[])
        self.assertEqual(h.clipping_names((1<<2)|(1<<8)),['power_budget','electrical_design'])

    def test_two_table_failures_restore_and_no_unreviewed_ratios(self):
        h=self.load()
        for address in (0x1AD,0x1AE,0x1AC):
            io=FakeMSR(); write=io.write; failed=[False]
            def fail(a,v):
                write(a,v)
                if a==address and v!=ORIGINAL[a] and not failed[0]:
                    failed[0]=True; raise OSError('synthetic write failure')
            io.write=fail
            with self.assertRaises(OSError): h.run_override(io,Journal(),lambda:None,lambda:None,ratio=30)
            self.assertEqual(io.values,ORIGINAL)
        io=FakeMSR()
        with self.assertRaises(h.Abort): h.run_override(io,Journal(),lambda:None,lambda:None,ratio=40)
        self.assertEqual(io.writes,[])

    def test_dry_run_describes_control_and_does_not_access_hardware(self):
        import io,json
        from unittest import mock
        h=self.load()
        with mock.patch.object(h,'MSR',side_effect=AssertionError('no hardware')), mock.patch('sys.stdout',new_callable=io.StringIO) as output:
            self.assertEqual(h.main([]),0)
            plan=json.loads(output.getvalue())
        self.assertEqual(plan['ratios'],[30,38])
        self.assertEqual(plan['worker_count'],1)
        self.assertTrue(plan['require_30x_control_before_38x'])
if __name__ == '__main__': unittest.main(verbosity=2)

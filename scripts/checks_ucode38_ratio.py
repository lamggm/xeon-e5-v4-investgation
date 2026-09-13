"""Synthetic ucode38 ratio checks. No hardware/MSR access or timed CPU load."""
import contextlib
import copy
import importlib
import io
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock
import controlled_turbo as h
import diagnostic_probe as d
from checks_controlled_turbo import FakeMSR, Journal

ROOT = Path(__file__).resolve().parent
ORIGINAL = {**h.EXPECTED, 0xCE: 0x20080c3bf2811a00}


class RatioChecks(unittest.TestCase):
    def load(self):
        self.assertTrue((ROOT/'ucode38_ratio_probe.py').is_file(), 'Missing separate ratio38 probe')
        return importlib.import_module('ucode38_ratio_probe')

    def test_fixed_dry_cli_no_hardware_or_legacy_mutation(self):
        old = copy.deepcopy((h.EXPECTED, h.MSR.ALLOWED_WRITES))
        p = self.load()
        with mock.patch.object(h.os, 'open', side_effect=AssertionError('No device/lock')) , \
             mock.patch.object(h.subprocess, 'Popen', side_effect=AssertionError('No child')), \
             mock.patch.object(Path, 'read_text', side_effect=AssertionError('No sysfs')), \
             mock.patch('sys.stdout', new_callable=io.StringIO) as out:
            self.assertEqual(p.main([]), 0)
        plan = json.loads(out.getvalue())
        self.assertFalse(plan['hardware_access'])
        self.assertEqual(plan['ratios'], [30, 35, 36])
        self.assertEqual(plan['phases'], ['stock_before_1:3s', 'control30_1:5s',
            'candidate35_1:5s', 'candidate36_1:5s', 'stock_after_1:3s'])
        self.assertEqual((plan['worker_count'], plan['affinity_cpu'], plan['workload'], plan['policy']),
                         (1, 2, 'scalar', 'none'))
        self.assertEqual(plan['expected_msrs'], h.raw(ORIGINAL))
        self.assertEqual(plan['deadline_seconds'], 60)
        self.assertEqual(plan['start_temperature'], '<90C')
        self.assertEqual(plan['stop_temperature'], '>=98C')
        self.assertFalse(plan['mailbox_access'])
        self.assertFalse(plan['hotplug'])
        self.assertEqual((h.EXPECTED, h.MSR.ALLOWED_WRITES), old)
        with mock.patch('sys.stderr', new_callable=io.StringIO):
            for args in (['--ratio','38'], ['--profile','legacy'], ['--policy','epb'],
                         ['--workload','sse2'], ['--boundary'], ['--exec']):
                with self.subTest(args=args), self.assertRaises(SystemExit) as exc:
                    p.main(args)
                self.assertEqual(exc.exception.code, 2)

    def test_sequence_control_gate_and_restoration(self):
        p = self.load()
        self.assertTrue(callable(getattr(p, 'run_experiment', None)), 'Missing fixed sequence runner')
        for bad_control, fail_phase in ((False, None), (True, None), (False, 'candidate35_1')):
            now, journal, msr = [0.0], Journal(), FakeMSR()
            msr.values = ORIGINAL.copy()
            class Sensor:
                def read(self):
                    return {'temps_c': {'package': 65}, 'counters': {'package0': 9},
                            'active_thermal': False, 'worker_request_ratio': 35, 'package_limit_active': 0}
            monitor = h.Monitor(Sensor(), journal, 60, clock=lambda: now[0])
            class Job:
                def __init__(self, end): self.end = end
                def poll(self): return 0 if now[0] >= self.end else None
            class Pool:
                collector = None
                def __init__(self): self.started, self.jobs = [], []
                def start_collector(self): self.collector = Job(60)
                def start_stress(self, workers, seconds):
                    self.started.append((monitor.phase, workers, msr.values.copy()))
                    job = Job(now[0]+seconds); self.jobs.append(job); return job
                def stop(self, job): self.jobs.remove(job)
            pool = Pool()
            def evidence(phase):
                if phase['phase'] == fail_phase: raise h.Abort('Synthetic checked-worker failure')
                mhz = 3200 if bad_control else 3000
                return {'count': 6, 'median_mhz': mhz, 'min_mhz': mhz, 'max_mhz': mhz}
            def sleep(seconds): now[0] += seconds
            def run():
                p.run_experiment(msr, journal, monitor, pool, lambda: None,
                    clock=lambda: now[0], sleep=sleep, wall_clock=lambda: now[0], evidence_reader=evidence)
            if bad_control or fail_phase:
                with self.assertRaises(h.Abort): run()
            else: run()
            names = ['stock_before_1', 'control30_1']
            if not bad_control:
                names += ['candidate35_1']
                if fail_phase is None: names += ['candidate36_1', 'stock_after_1']
            self.assertEqual([s[0] for s in pool.started], names)
            for name, workers, state in pool.started:
                self.assertEqual(workers, 1)
                if name.startswith('stock'): self.assertEqual(state, ORIGINAL)
                else:
                    ratio = 30 if name.startswith('control') else int(name[9:11])
                    self.assertEqual(state[0x1AC], 1 << 63)
                    self.assertEqual(state[0x1AD], int.from_bytes(bytes([ratio])*8, 'little'))
                    self.assertEqual(state[0x1AE], 0x2020000000000000 | int.from_bytes(bytes([ratio])*6, 'little'))
            self.assertEqual(msr.values, ORIGINAL)
            self.assertEqual(pool.jobs, [])
            self.assertEqual(sum(e['event'] == 'restored' for e in journal.events), len(names)-sum(n.startswith('stock') for n in names))
        # No implicit widening of the legacy sequence or snapshot gates.
        with self.assertRaises(h.Abort):
            h.run_experiment(FakeMSR(), Journal(), None, None, lambda: None, candidates=(35, 36))
        msr = FakeMSR(); msr.values = ORIGINAL.copy()
        with self.assertRaises(h.Abort): h.run_override(msr, Journal(), lambda: None, lambda: None, ratio=35)
        self.assertEqual(msr.writes, [])

    def test_fresh_package_and_worker_dts_without_reserved_validity_bit(self):
        p = self.load()
        self.assertTrue(hasattr(p, 'Sensors'), 'Missing separately validated thermal decoder')
        cores = (0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14)
        topology = {i: cores[i % 14] for i in range(28)}
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); hw = root/'class/hwmon/hwmon0'; hw.mkdir(parents=True)
            (hw/'name').write_text('coretemp')
            for n, label in enumerate(['Package id 0']+[f'Core {c}' for c in cores], 1):
                for suffix, value in [('label', label), ('input','69000'), ('crit','103000')]:
                    (hw/f'temp{n}_{suffix}').write_text(value)
            for cpu in topology:
                base = root/f'devices/system/cpu/cpu{cpu}/thermal_throttle'; base.mkdir(parents=True)
                (base/'package_throttle_count').write_text('9')
                (base/'core_throttle_count').write_text('4')
            msr = FakeMSR(); msr.values.update({0x1A2: 103 << 16, 0x1B1: 34 << 16, 0x690: 0})
            with mock.patch.object(h, 'worker_request', return_value={'worker_request_ratio':35}), \
                 mock.patch.object(d, 'read_worker_diagnostics', return_value={'worker_thermal_raw':hex((1<<31)|(33<<16))}) as worker:
                sensor = p.Sensors(msr, topology, root)
                sample = sensor.read()
                self.assertEqual(sample['temps_c']['package_dts'], 69)
                self.assertEqual(sample['temps_c']['worker_dts'], 70)
                self.assertEqual(len(sample['counters']), 15)
                monitor = h.Monitor(sensor, Journal(), 60, clock=lambda: 0)
                monitor.check(initial=True)
                for raw in ((5<<16), (34<<16)|1, 0):
                    msr.values[0x1B1] = raw
                    with self.assertRaises(h.Abort): monitor.check()
                msr.values[0x1B1] = 127<<16
                with self.assertRaises(h.Abort): sensor.read()
                msr.values[0x1B1] = 34<<16
                worker.return_value = {'worker_thermal_raw':hex(33<<16)}
                with self.assertRaises(h.Abort): sensor.read()
                worker.return_value = {'worker_thermal_raw':hex((1<<31)|(5<<16))}
                with self.assertRaises(h.Abort): monitor.check()
                worker.return_value = {'worker_thermal_raw':hex((1<<31)|(33<<16)|1)}
                with self.assertRaises(h.Abort): monitor.check()
                worker.side_effect = OSError('Synthetic missing core telemetry')
                with self.assertRaises(h.Abort): monitor.check()
            # Legacy observation guard is deliberately not relaxed.
            with self.assertRaises(h.Abort): h.decode_package(34<<16, 103)
            msr.values[0x1A2] = 100<<16
            with self.assertRaises(h.Abort): p.Sensors(msr, topology, root)

    def test_worker_hashes_gate_every_spawn_and_fixed_scalar(self):
        p = self.load()
        self.assertTrue(hasattr(p, 'verify_worker'), 'Missing reviewed worker integrity gate')
        self.assertTrue(hasattr(p, 'Pool'), 'Missing fixed scalar pool')
        hashes = p.verify_worker()
        self.assertEqual(hashes['binary_sha256'], 'dbadaa9642afd30167b8badb6e8b084603dbd4dce692ea6f7156fd15a629e6f2')
        self.assertEqual(hashes['source_sha256'], '15130d91bbf529a2705457eac5009b43f8473dd1f44023d7e07c61c6b743a246')
        with mock.patch.object(Path, 'read_bytes', return_value=b'synthetic changed bytes'):
            with self.assertRaises(h.Abort): p.verify_worker()
        with tempfile.NamedTemporaryFile(mode='w+') as output:
            pool = p.Pool(io.StringIO(), output, Journal())
            with mock.patch.object(pool, '_spawn', return_value=mock.Mock(pid=123)) as spawn, \
                 mock.patch.object(p, 'verify_worker', wraps=p.verify_worker) as verify:
                pool.start_stress(1, 5)
                verify.assert_called_once_with()
                self.assertEqual(spawn.call_args.args[0], ['/usr/bin/taskset','-c','2', str(ROOT/'verified_worker'), 'scalar','5'])
                output.write(json.dumps({'kind':'scalar','verified':True,'blocks':3,'elapsed':5,
                                         'affinity':[2],'result':4142101520})+'\n'); output.flush()
                self.assertTrue(pool.verify_result()['verified'])
            with mock.patch.object(pool, '_spawn', side_effect=AssertionError('Forbidden spawn')):
                for workers, seconds in ((2,5),(1,60)):
                    with self.assertRaises(h.Abort): pool.start_stress(workers, seconds)
                with mock.patch.object(p, 'verify_worker', side_effect=h.Abort('Synthetic changed worker')):
                    with self.assertRaises(h.Abort): pool.start_stress(1,3)

    def test_real_entrypoint_fake_success_failure_and_final_readback(self):
        p = self.load()
        real_runner, real_monitor = p.run_experiment, h.Monitor
        for fail_phase in (None, 'control30_1', 'candidate35_1', 'after_read', 'after_changed', 'restore_then_audit'):
            with self.subTest(fail_phase=fail_phase), tempfile.TemporaryDirectory() as tmp:
                now, msr, starts, monitors = [0.0], FakeMSR(), [], []
                msr.values = ORIGINAL.copy()
                path = Path(tmp)/'synthetic.jsonl'; lock = Path(tmp)/'lock'; lock.touch()
                write = msr.write
                def fail_restore(address, value):
                    write(address, value)
                    if fail_phase == 'restore_then_audit' and address == 0x1AD and value == ORIGINAL[address]:
                        raise OSError('Synthetic original restore failure')
                msr.write = fail_restore
                real_open = h.os.open
                def opened(name, *args, **kwargs):
                    if str(name) == '/run/lock/xeon-override-stress38.lock': name = lock
                    if str(name).startswith(('/dev/', '/sys/', '/proc/')):
                        raise AssertionError('Forbidden hardware open')
                    return real_open(name, *args, **kwargs)
                class Sensor:
                    def read(self):
                        return {'temps_c':{'package':65}, 'counters':{'package0':9},
                                'active_thermal':False,'worker_request_ratio':35,'package_limit_active':0}
                def monitor(sensor, journal, deadline):
                    obj = real_monitor(sensor, journal, 60, clock=lambda: now[0]); monitors.append(obj); return obj
                def spawn(pool, argv, output):
                    worker = 'taskset' in argv[0]
                    phase = monitors[0].phase
                    if worker: starts.append(phase)
                    seconds = int(argv[-1]) if worker else 60
                    class Job:
                        end = now[0] + seconds
                        wrote = False
                        def poll(self):
                            if now[0] < self.end: return None
                            if worker and not self.wrote:
                                output.write(json.dumps({'kind':'scalar','verified':True,'blocks':3,
                                    'elapsed':seconds,'affinity':[2],'result':4142101520})+'\n'); output.flush(); self.wrote=True
                            return 3 if worker and phase == fail_phase else 0
                    job = Job(); pool.jobs.append(job); return job
                def stop(pool, job):
                    self.assertIn(job, pool.jobs); pool.jobs.remove(job)
                    if job is pool.workload: pool.workload = None
                def sleep(seconds): now[0] += seconds
                def runner(msr, journal, monitor, pool, identity_check, **kwargs):
                    return real_runner(msr, journal, monitor, pool, identity_check,
                        clock=lambda:now[0],sleep=sleep,wall_clock=lambda:now[0],**kwargs)
                extra_calls = []
                def extra_read(msr):
                    extra_calls.append(True)
                    if len(extra_calls) == 2:
                        if fail_phase in ('after_read', 'restore_then_audit'): raise OSError('Synthetic failed final read')
                        if fail_phase == 'after_changed': return {'policies':{'synthetic':'changed'}}
                    return {'policies':{'synthetic':'unchanged'}}
                with mock.patch.object(h.os,'geteuid',return_value=0), \
                     mock.patch.object(h.os,'open',side_effect=opened), \
                     mock.patch.object(h.subprocess,'Popen',side_effect=AssertionError('No real child')), \
                     mock.patch.object(p,'read_identity',autospec=True,return_value={'topology':{2:2,16:2},'microcode':'synthetic'}) as identity, \
                     mock.patch.object(p,'MSR',autospec=True,return_value=contextlib.nullcontext(msr)), \
                     mock.patch.object(d,'extra_snapshot',autospec=True,side_effect=extra_read) as extra, \
                     mock.patch.object(d,'policy',side_effect=AssertionError('No policy writer')), \
                     mock.patch.object(p,'Sensors',autospec=True,return_value=Sensor()), \
                     mock.patch.object(h,'Monitor',autospec=True,side_effect=monitor), \
                     mock.patch.object(p.Pool,'_spawn',autospec=True,side_effect=spawn), \
                     mock.patch.object(p.Pool,'stop',autospec=True,side_effect=stop), \
                     mock.patch.object(p,'run_experiment',autospec=True,side_effect=runner), \
                     mock.patch.object(h,'clock_evidence',autospec=True,return_value={'count':6,'median_mhz':3000,'min_mhz':3000,'max_mhz':3000}), \
                     mock.patch('sys.stderr',new_callable=io.StringIO) as err:
                    result = p.main(['--execute','--journal',str(path)])
                final_failure = fail_phase in ('after_read', 'after_changed', 'restore_then_audit')
                self.assertEqual(result, 3 if final_failure else 2 if fail_phase else 0, err.getvalue())
                self.assertEqual(msr.values, ORIGINAL)
                self.assertEqual(extra.call_count, 2, 'Independent after readback even on abort')
                self.assertGreaterEqual(identity.call_count, 3)
                events = [json.loads(line) for line in path.read_text().splitlines()]
                self.assertEqual('final_verified' in [e['event'] for e in events], not final_failure)
                self.assertEqual(events[-1]['status'], result)
                if fail_phase == 'restore_then_audit':
                    fatal = next(e for e in events if e['event']=='fatal_restore_failure')
                    self.assertIn('Synthetic original restore failure', fatal['error'])
                    self.assertIn('Synthetic failed final read', fatal['error'])
                self.assertEqual(sum(e['event']=='verified_workload' for e in events), len(starts)-(1 if fail_phase and not final_failure else 0))
                self.assertEqual(starts, ['stock_before_1','control30_1'] if fail_phase in ('control30_1','restore_then_audit') else
                    ['stock_before_1','control30_1','candidate35_1'] if fail_phase=='candidate35_1' else
                    ['stock_before_1','control30_1','candidate35_1','candidate36_1','stock_after_1'])

    def test_identity_rechecked_before_staging_and_activation(self):
        p = self.load(); msr = FakeMSR(); msr.values = ORIGINAL.copy()
        for fail_check in (1, 2):
            journal, calls = Journal(), []
            def identity():
                calls.append(msr.values.copy())
                if len(calls) == fail_check: raise h.Abort('Synthetic changed identity')
            def engine(msr, journal, monitor, pool, check, clock, sleep, wall, evidence, candidates, expected, override):
                override(msr, journal, lambda: None, lambda: self.fail('No workload'), ratio=30)
            with mock.patch.object(h, '_run_experiment', autospec=True, side_effect=engine):
                with self.assertRaisesRegex(h.Abort, 'changed identity'):
                    p.run_experiment(msr, journal, None, None, identity)
            self.assertEqual(msr.values, ORIGINAL)
            self.assertNotIn((0x1AC,1<<63), msr.writes)
            if fail_check == 1: self.assertEqual(msr.writes, [])
            msr.writes.clear()

    def test_narrow_real_adapter_and_partial_write_rollback(self):
        p = self.load()
        for ratio in (30, 35, 36):
            for fail_address in (None, 0x1AD, 0x1AE, 0x1AC):
                with self.subTest(ratio=ratio, failure=fail_address):
                    values, writes, failed = ORIGINAL.copy(), [], []
                    def read(fd, size, address): return values[address].to_bytes(8, 'little')
                    def write(fd, data, address):
                        value = int.from_bytes(data, 'little'); writes.append((address, value)); values[address] = value
                        if address == fail_address and value != ORIGINAL[address] and not failed:
                            failed.append(True); raise OSError('Synthetic partial write')
                        return 8
                    with mock.patch.object(h.os,'open',return_value=777) as opened, \
                         mock.patch.object(h.os,'close') as closed, \
                         mock.patch.object(h.os,'pread',side_effect=read), \
                         mock.patch.object(h.os,'pwrite',side_effect=write):
                        with p.MSR() as msr:
                            journal = Journal()
                            if fail_address:
                                with self.assertRaises(OSError): p.run_override(msr,journal,lambda:None,lambda:None,ratio)
                            else: p.run_override(msr,journal,lambda:None,lambda:None,ratio)
                            self.assertEqual(values, ORIGINAL)
                            self.assertEqual(writes[-3:], [(a,ORIGINAL[a]) for a in (0x1AC,0x1AD,0x1AE)])
                            self.assertLessEqual(writes.count((0x1AC,1<<63)), 1)
                            for address in (0x150,0x199,0x1AF,0x610,0x194,0xCE,0x1A0):
                                with self.assertRaises(h.Abort): msr.write(address,0)
                            for rejected in (34,38,40):
                                with self.assertRaises(h.Abort): msr.write(0x1AD,int.from_bytes(bytes([rejected])*8,'little'))
                                with self.assertRaises(h.Abort): msr.write(0x1AE,0x2020000000000000|int.from_bytes(bytes([rejected])*6,'little'))
                            with self.assertRaises(h.Abort): msr.read(0x150)
                        self.assertEqual(opened.call_args.args[0],'/dev/cpu/0/msr')
                        closed.assert_called_once_with(777)
        with mock.patch.object(h.os,'open',return_value=777), mock.patch.object(h.os,'close'), \
             mock.patch.object(h.os,'pread',return_value=b'short'), mock.patch.object(h.os,'pwrite',return_value=4):
            with p.MSR() as msr:
                with self.assertRaises(OSError): msr.read(0x1AC)
                with self.assertRaises(OSError): msr.write(0x1AC,0)

    def test_initial_mismatch_bad_ratio_and_journal_failure_never_write(self):
        p = self.load()
        for address in ORIGINAL:
            msr=FakeMSR(); msr.values=ORIGINAL.copy(); msr.values[address]^=1
            with self.assertRaises(h.Abort): p.run_override(msr,Journal(),lambda:None,lambda:None,30)
            self.assertEqual(msr.writes,[])
        for ratio in (34,38,40,True,30.0,'30'):
            msr=FakeMSR(); msr.values=ORIGINAL.copy()
            with self.assertRaises(h.Abort): p.run_override(msr,Journal(),lambda:None,lambda:None,ratio)
            self.assertEqual(msr.writes,[])
        msr=FakeMSR(); msr.values=ORIGINAL.copy()
        journal=mock.Mock(); journal.log.side_effect=OSError('Synthetic fsync failure')
        with self.assertRaises(OSError): p.run_override(msr,journal,lambda:None,lambda:None,30)
        self.assertEqual(msr.writes,[])

    def test_signals_during_workload_and_rollback_restore_before_propagation(self):
        p=self.load()
        for sig in h.SIGNALS:
            for during_restore in (False,True):
                with self.subTest(signal=sig,restore=during_restore):
                    msr=FakeMSR(); msr.values=ORIGINAL.copy(); journal=Journal(); write=msr.write
                    def interrupted(address,value):
                        write(address,value)
                        if during_restore and address==0x1AC and value==0: h.signal.raise_signal(sig)
                    msr.write=interrupted
                    def workload():
                        if not during_restore: h.signal.raise_signal(sig)
                    with h.runtime_signals(), self.assertRaises(h.Abort):
                        p.run_override(msr,journal,lambda:None,workload,35)
                    self.assertEqual(msr.values,ORIGINAL)
                    self.assertIn('restored',[e['event'] for e in journal.events])
                    self.assertEqual(msr.writes[-3:],[(a,ORIGINAL[a]) for a in (0x1AC,0x1AD,0x1AE)])

    def test_restore_disable_failure_and_ignored_write_fail_closed(self):
        p=self.load()
        for mode in ('disable','table','ignored'):
            msr=FakeMSR(); msr.values=ORIGINAL.copy(); journal=Journal(); write=msr.write
            def faulty(address,value):
                if mode=='disable' and address==0x1AC and value==0: raise OSError('Synthetic disable failed')
                if mode=='table' and address==0x1AD and value==ORIGINAL[address]: raise OSError('Synthetic restore failed')
                if mode=='ignored' and address==0x1AD and value!=ORIGINAL[address]: return
                write(address,value)
            msr.write=faulty
            with self.assertRaises(h.Abort if mode=='ignored' else h.RestoreFailure):
                p.run_override(msr,journal,lambda:None,lambda:None,36)
            if mode=='disable':
                self.assertNotIn((0x1AD,ORIGINAL[0x1AD]),msr.writes)
                self.assertNotIn((0x1AE,ORIGINAL[0x1AE]),msr.writes)
            if mode=='ignored':
                self.assertEqual(msr.values,ORIGINAL)
                self.assertNotIn((0x1AC,1<<63),msr.writes)
                self.assertIn('write_readback',[e['event'] for e in journal.events])

    def test_real_benign_child_mask_and_owned_cleanup(self):
        import sys
        p=self.load()
        with tempfile.TemporaryFile(mode='w+') as output:
            pool=p.Pool(output,output,Journal())
            try:
                job=pool._spawn([sys.executable,'-c','import signal,json; print(json.dumps([int(s) for s in signal.pthread_sigmask(signal.SIG_BLOCK,set())]))'],output)
                self.assertEqual(job.wait(timeout=3),0)
                output.seek(0)
                self.assertTrue(set(json.loads(output.read())).isdisjoint({int(s) for s in h.SIGNALS}))
                with self.assertRaises(h.Abort): pool.stop(mock.Mock(pid=99999))
            finally: pool.close()
            self.assertEqual(pool.jobs,[])
            pool.close()

    def test_inherited_monitor_cutoff_gap_counter_and_stop_before_log(self):
        p=self.load(); now=[0.0]; journal=Journal(); sensor=mock.Mock()
        sample={'temps_c':{'package':69},'counters':{'package0':9},'active_thermal':False}
        sensor.read.side_effect=lambda:copy.deepcopy(sample)
        monitor=p.h.Monitor(sensor,journal,60,clock=lambda:now[0]);monitor.check(initial=True)
        stopped=[]; monitor.on_trip=lambda:stopped.append(len(journal.events))
        sample['temps_c']['package']=98
        with self.assertRaises(h.Abort): monitor.check()
        self.assertEqual(journal.events[stopped[0]]['event'],'abort_sample')
        sample['temps_c']['package']=90
        with self.assertRaises(h.Abort): monitor.check(initial=True)
        sample['temps_c']['package']=69
        for counter in (10,0):
            sample['counters']['package0']=counter
            with self.assertRaises(h.Abort): monitor.check()
        sample['counters']['package0']=9;monitor.active=True;now[0]=.101
        with self.assertRaises(h.Abort): monitor.check()
        monitor.active=False;now[0]=60
        with self.assertRaises(h.Abort): monitor.check()
        now[0]=0;sensor.read.side_effect=OSError('Synthetic missing sensor')
        with self.assertRaises(h.Abort): monitor.check()

    def test_cli_refusal_new_journal_and_identity_alias(self):
        import mailbox_get01 as m
        p=self.load();self.assertIs(p.read_identity,m.read_host_identity_ucode38)
        with mock.patch.object(p,'MSR',side_effect=AssertionError('No MSR')), \
             mock.patch.object(p,'read_identity',side_effect=AssertionError('No identity read')), \
             mock.patch('sys.stderr',new_callable=io.StringIO):
            with self.assertRaises(SystemExit) as exc: p.main(['--execute'])
            self.assertEqual(exc.exception.code,2)
            with mock.patch.object(h.os,'geteuid',return_value=1000):
                self.assertEqual(p.main(['--execute','--journal','/not-created']),2)
            with tempfile.TemporaryDirectory() as tmp, mock.patch.object(h.os,'geteuid',return_value=0):
                path=Path(tmp)/'exists';path.write_text('immutable')
                self.assertEqual(p.main(['--execute','--journal',str(path)]),2)
                self.assertEqual(path.read_text(),'immutable')
                link=Path(tmp)/'dangling';link.symlink_to(Path(tmp)/'missing')
                self.assertEqual(p.main(['--execute','--journal',str(link)]),2)


if __name__ == '__main__':
    unittest.main(verbosity=2)

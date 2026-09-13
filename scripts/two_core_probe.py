#!/usr/bin/env python3
"""Explicitly authorized <=60s two-physical-core window; one CPU2 worker.
Hotplug impacts the whole host. Software restoration cannot survive SIGKILL,
hard hang, reset, or loss of power. Use only on the verified 28-thread host.
"""
import json
import os
import sys
import time
from pathlib import Path
import controlled_turbo as h
import diagnostic_probe as d
from safety_state import RecoveryState

KEEP = {0,2,14,16}
SYS = Path('/sys/devices/system/cpu')

def cpu_set(text):
    result=set()
    for piece in text.strip().split(','):
        if not piece:continue
        edges=piece.split('-');a=int(edges[0]);b=int(edges[-1])
        if a<0 or b<a:raise h.Abort('Malformed CPU list')
        result.update(range(a,b+1))
    return result

class Backend:
    def online(self):return cpu_set((SYS/'online').read_text())
    def settings(self):
        paths=[]
        for cpu in sorted(self.online()):
            root=SYS/f'cpu{cpu}'
            paths.extend(root/part for part in ('power/energy_perf_bias','cpufreq/scaling_governor','cpufreq/scaling_min_freq','cpufreq/scaling_max_freq'))
        return {str(p):p.read_text().strip() for p in paths}
    def set_online(self,cpu,state):
        if cpu not in set(range(1,28)) or (not state and cpu in KEEP):
            raise h.Abort('Hotplug CPU outside allowlist')
        (SYS/f'cpu{cpu}/online').write_text('1' if state else '0')
    def restore_settings(self,saved):
        current=self.settings()
        if set(current)!=set(saved):raise h.RestoreFailure('Policy paths changed after online restore')
        for key,original in saved.items():
            if current[key]!=original:Path(key).write_text(original+'\n')
        if self.settings()!=saved:raise h.RestoreFailure('CPU policies did not restore')

@h.contextlib.contextmanager
def offline_window(backend,journal,*,recovery):
    original=backend.online()
    if original!=set(range(28)):raise h.Abort('Expected every CPU online before window')
    settings=backend.settings()
    journal.log('hotplug_original',online=sorted(original),settings=settings,keep=sorted(KEEP))
    started=time.monotonic()
    try:
        for cpu in sorted(original-KEEP,reverse=True):
            journal.log('hotplug_intent',cpu=cpu,online=False)
            with h.block_signals():backend.set_online(cpu,False)
        if backend.online()!=KEEP:raise h.Abort('Unexpected online mask after reduction')
        journal.log('hotplug_reduced',online=sorted(backend.online()))
        yield
    finally:
        errors=[]
        previous_mask = h.signal.pthread_sigmask(h.signal.SIG_BLOCK, h.SIGNALS)
        try:
            recovery.require_safe(journal, sys.exc_info()[1])
            for cpu in sorted(original):
                try:
                    if cpu not in backend.online():backend.set_online(cpu,True)
                except Exception as exc:errors.append(f'cpu{cpu}: {exc}')
            try:
                backend.restore_settings(settings)
                recovery.policies_restored = True
            except Exception as exc:errors.append(f'policies: {exc}')
            online=backend.online()
            recovery.topology_restored = online == original
            if online!=original:errors.append('Original online set not restored')
            journal.log('hotplug_restored',online=sorted(online),errors=errors,seconds=time.monotonic()-started,recovery=recovery.report())
            if errors:raise h.RestoreFailure('; '.join(errors))
        finally:
            recovery_error = sys.exc_info()[1]
            try:
                h.signal.pthread_sigmask(h.signal.SIG_SETMASK, previous_mask)
            except BaseException:
                # A pending signal must not replace FAILED_UNCERTAIN with Abort.
                if recovery_error is None:
                    raise


def affinity_preflight(journal):
    count=0;stranded=[]
    for path in Path('/proc').glob('[0-9]*/task/[0-9]*/status'):
        try:
            fields={line.split(':',1)[0]:line.split(':',1)[1].strip() for line in path.read_text().splitlines() if ':' in line}
            if fields.get('Kthread')=='1' or fields.get('State','').startswith('Z'):continue
            tid=int(path.parent.name);affinity=os.sched_getaffinity(tid);count+=1
            if not affinity & KEEP:stranded.append({'tid':tid,'name':fields.get('Name'),'affinity':sorted(affinity)})
        except (FileNotFoundError,ProcessLookupError):continue
    for path in Path('/sys/fs/cgroup').rglob('cpuset.cpus'):
        try:configured=path.read_text().strip()
        except FileNotFoundError:continue
        if configured and not cpu_set(configured)&KEEP:
            stranded.append({'cpuset':str(path),'configured':configured})
    journal.log('affinity_preflight',userspace_threads=count,stranded=stranded)
    if stranded:raise h.Abort('Affinities/cpusets would be stranded')


class TwoCoreSensors(d.DiagnosticSensors):
    def __init__(self,msr):
        self.msr=msr;self.target=msr.read(0x1A2);self.tjmax=(self.target>>16)&255
        if self.tjmax!=103:raise h.Abort('Tjmax changed')
        self.temps={};inventory={}
        for hw in Path('/sys/class/hwmon').glob('hwmon*'):
            try:name=(hw/'name').read_text().strip()
            except OSError:continue
            if name!='coretemp':continue
            for path in hw.glob('temp*_input'):
                label=path.with_name(path.name.replace('_input','_label')).read_text().strip()
                inventory[label]=str(path)
                if label not in {'Package id 0','Core 0','Core 2'}:continue
                if int(path.with_name(path.name.replace('_input','_crit')).read_text())!=103000:
                    raise h.Abort('Unexpected thermal critical threshold')
                self.temps[label]=path
        if set(self.temps)!={'Package id 0','Core 0','Core 2'}:
            raise h.Abort(f'Unexpected retained thermal sensors: {inventory}')
        self.counters={'package':SYS/'cpu0/thermal_throttle/package_throttle_count',
                       'core0':SYS/'cpu0/thermal_throttle/core_throttle_count',
                       'core2':SYS/'cpu2/thermal_throttle/core_throttle_count'}
        self.last=0;self.gap=0;self.inventory=inventory


def reduced_identity(original):
    if Backend().online()!=KEEP:raise h.Abort('Online mask changed during two-core test')
    text=Path('/proc/cpuinfo').read_text();info={}
    for block in text.strip().split('\n\n'):
        values={a.strip():b.strip() for a,b in (line.split(':',1) for line in block.splitlines() if ':' in line)}
        cpu=int(values['processor'])
        for key,wanted in {'vendor_id':'GenuineIntel','cpu family':'6','model':'79','stepping':'1','microcode':'0xb000040','physical id':'0'}.items():
            if values.get(key)!=wanted:raise h.Abort(f'CPU identity changed: {key}')
        info[cpu]=int(values['core id'])
    if info!={cpu:original[cpu] for cpu in KEEP}:raise h.Abort('Retained physical topology changed')
    return info


def main(argv=None):
    parser=h.argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--execute',action='store_true')
    parser.add_argument('--authorized-hotplug',action='store_true')
    parser.add_argument('--journal')
    args=parser.parse_args(argv)
    plan={'keep_online':sorted(KEEP),'physical_cores':2,'worker_cpu':2,'workers':1,'deadline_seconds':60,'ratios':[30,34,35,36],'default':'dry_run'}
    if not args.execute:print(json.dumps(plan));return 0
    if not args.authorized_hotplug:parser.error('Explicit hotplug authorization is required')
    if not args.journal or os.geteuid()!=0:parser.error('Requires root and journal')
    status=2;lock=None;affinity=os.sched_getaffinity(0)
    with h.Journal(args.journal) as journal:
        try:
            original=h.read_identity();journal.log('plan',**plan,identity=original)
            if {cpu:original[cpu] for cpu in KEEP}!={0:0,14:0,2:2,16:2}:
                raise h.Abort('Reviewed two-physical-core keep set changed')
            affinity_preflight(journal)
            lock=os.open('/run/lock/xeon-override-stress38.lock',os.O_CREAT|os.O_RDWR|os.O_CLOEXEC|os.O_NOFOLLOW,0o600)
            h.fcntl.flock(lock,h.fcntl.LOCK_EX|h.fcntl.LOCK_NB)
            with d.DiagnosticMSR() as msr:
                if h.snapshot(msr)!=h.EXPECTED:raise h.Abort('Initial ratio MSRs not stock')
                # Full thermal preflight before removing any CPUs.
                pre=d.DiagnosticSensors(msr,original);h.Monitor(pre,journal,time.monotonic()+60).check(initial=True)
                extra=d.extra_snapshot(msr);journal.log('extra_before',snapshot=extra)
                recovery = RecoveryState(h.EXPECTED, lambda: h.snapshot(msr))
                backend = Backend()
                settings_before = backend.settings()
                with h.runtime_signals():
                    window_error = None
                    try:
                        deadline=time.monotonic()+60
                        with offline_window(backend,journal,recovery=recovery):
                            os.sched_setaffinity(0,{0,14})
                            identity=lambda:reduced_identity(original)
                            identity()
                            sensors=TwoCoreSensors(msr);baseline=sensors.read()
                            journal.log('reduced_baseline',sample=baseline,inventory=sensors.inventory)
                            monitor=h.Monitor(sensors,journal,deadline);monitor.check(initial=True)
                            with open(args.journal+'.worker.log','x+') as out, open(args.journal+'.turbostat.log','x+') as stats:
                                pool=d.VerifiedPool(stats,out,'scalar',journal)
                                recovery.pool = pool
                                try:
                                    def evidence(phase):
                                        pool.verify_result()
                                        return h.clock_evidence(args.journal+'.turbostat.log',phase)
                                    h.run_experiment(msr,journal,monitor,pool,identity,evidence_reader=evidence,candidates=(34,35,36))
                                finally:pool.close()
                    except BaseException as exc:
                        window_error = exc
                    errors, observed = [], {}
                    try:
                        with h.block_signals(): os.sched_setaffinity(0,affinity)
                    except BaseException as exc:
                        errors.append(f'affinity restore: {exc!r}')
                    # Audit every postcondition even after an uncertain clock exit.
                    for name, reader, expected in (
                        ('topology_restored', backend.online, set(range(28))),
                        ('policies_restored', backend.settings, settings_before),
                        ('affinity_restored', lambda: os.sched_getaffinity(0), affinity),
                        ('ratios_verified', lambda: h.snapshot(msr), h.EXPECTED),
                        ('identity', h.read_identity, original),
                        ('extra', lambda: d.extra_snapshot(msr), extra),
                    ):
                        passed = False
                        try:
                            value = reader()
                            observed[name] = sorted(value) if isinstance(value, set) else value
                            passed = value == expected
                            if not passed: errors.append(name + ' mismatch')
                            if name == 'ratios_verified': recovery.independent_read_complete = True
                        except BaseException as exc:
                            observed[name] = {'read_error': repr(exc)}
                            errors.append(f'{name} read: {exc!r}')
                            if name == 'ratios_verified': recovery.independent_read_complete = False
                        if hasattr(recovery, name): setattr(recovery, name, passed)
                    recovery.finish(errors)
                    try:
                        journal.log('final_audit', passed=not errors, observed=observed,
                                    recovery=recovery.report(), original_error=repr(window_error))
                    except BaseException as exc:
                        if recovery.state != 'RESTORED_VERIFIED':
                            raise h.RestoreFailure('; '.join(errors) +
                                f'; final audit journal: {exc!r}; original error: {window_error!r}') from exc
                        raise h.Abort('Experiment failed; restoration independently verified; ' +
                                      f'final audit journal: {exc!r}; original error: {window_error!r}') from exc
                    if errors:
                        raise h.RestoreFailure('; '.join(errors) + f'; original error: {window_error!r}')
                    if window_error is not None:
                        if isinstance(window_error, h.RestoreFailure) and recovery.state == 'RESTORED_VERIFIED':
                            raise h.Abort('Experiment failed; restoration independently verified: ' + repr(window_error)) from window_error
                        raise window_error
                status=0
        except h.RestoreFailure as exc:journal.log('restore_failure',error=str(exc));status=3
        except BaseException as exc:journal.log('abort',error=str(exc));status=2
        finally:
            try:os.sched_setaffinity(0,affinity)
            except OSError as exc:journal.log('affinity_restore_failure',error=str(exc));status=3
            if lock is not None:os.close(lock)
            journal.log('exit',status=status)
    print(json.dumps({'status':status,'journal':args.journal}));return status

if __name__=='__main__':raise SystemExit(main())

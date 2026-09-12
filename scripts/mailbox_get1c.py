#!/usr/bin/env python3
"""Exact Linux 06_4F favored-core GET0x1C on CPU2. No other mailbox opcode.
A read-semantic command uses WRMSR, not just RDMSR. No mailbox rollback.
Reference: linux adc218676eef25575469234709c2d87185ca223a turbo_max_3.c.
"""
import json
from pathlib import Path
import controlled_turbo as h

REQUEST = (1 << 63) | (0x1C << 32)

class Mailbox:
    def __init__(self): self.fd=h.os.open('/dev/cpu/2/msr',h.os.O_RDWR|h.os.O_CLOEXEC)
    def read(self):
        data=h.os.pread(self.fd,8,0x150)
        if len(data)!=8:raise OSError('Short mailbox read')
        return int.from_bytes(data,'little')
    def write(self,value):
        if value!=REQUEST:raise h.Abort('Only exact GET1C request allowed')
        if h.os.pwrite(self.fd,value.to_bytes(8,'little'),0x150)!=8:
            raise OSError('Short mailbox write; no retry')
    def close(self):h.os.close(self.fd)


def query(io,journal):
    initial=io.read()
    journal.log('mailbox_initial',raw=hex(initial),note='Residual transport state, not capabilities')
    if initial & (1<<63):return {'success':False,'reason':'busy_before_submit','submitted':False}
    journal.log('mailbox_intent',cpu=2,request=hex(REQUEST),writes=1,
        warning='No protection from unknown firmware/kernel mailbox concurrency; no rollback or replay')
    started=h.time.monotonic()
    io.write(REQUEST)
    responses=[]
    for _ in range(2):
        response=io.read();responses.append(hex(response))
        if response & (1<<63):continue
        status=(response>>32)&255
        result={'success':status==0,'submitted':True,'status':status,'responses':responses,
                'elapsed_seconds':h.time.monotonic()-started}
        if status==0:result['ratio']=response&255
        else:result['reason']='nonzero_completion_no_generation_specific_name_assumed'
        journal.log('mailbox_result',**result)
        return result
    result={'success':False,'submitted':True,'reason':'busy_after_two_reads','responses':responses,
            'elapsed_seconds':h.time.monotonic()-started}
    journal.log('mailbox_result',**result)
    return result


def main(argv=None):
    p=h.argparse.ArgumentParser(description=__doc__)
    p.add_argument('--execute',action='store_true');p.add_argument('--journal',type=Path)
    args=p.parse_args(argv)
    if not args.execute:
        print(json.dumps({'hardware_access':False,'cpu':2,'request':hex(REQUEST),
            'opcode':'0x1C only','max_submissions':1,'max_response_reads':2,
            'preflight_read':True,'restore_mailbox':False,'no_set_no_fallback':True},indent=2));return 0
    if h.os.geteuid()!=0:return 2
    if args.journal is None:p.error('--execute requires NEW --journal')
    status=2
    with h.Journal(args.journal) as journal:
        try:
            with h.runtime_signals(),h.contextlib.ExitStack() as stack:
                lock=h.os.open('/run/lock/xeon-override-stress38.lock',h.os.O_CREAT|h.os.O_RDWR|h.os.O_CLOEXEC|h.os.O_NOFOLLOW,0o600)
                stack.callback(h.os.close,lock);h.fcntl.flock(lock,h.fcntl.LOCK_EX|h.fcntl.LOCK_NB)
                topology=h.read_identity()
                journal.log('start',cpu=2,request=hex(REQUEST),topology=topology)
                io=Mailbox();stack.callback(io.close)
                result=query(io,journal)
                if h.read_identity()!=topology:raise h.Abort('Topology changed during mailbox query')
                print(json.dumps(result,indent=2))
                status=0 if result['success'] else 2
        except BaseException as exc:
            journal.log('abort',error=repr(exc));print(repr(exc),file=h.sys.stderr)
        journal.log('exit',status=status)
    return status

if __name__=='__main__':raise SystemExit(main())

"""Synthetic tests for the exact Linux favored-core GET; no hardware access."""
import importlib
import unittest
from pathlib import Path
from checks_controlled_turbo import Journal

class MailboxTests(unittest.TestCase):
    def test_exact_request_bounded_reads_and_no_fallback_or_restore(self):
        self.assertTrue((Path(__file__).parent/'mailbox_get1c.py').exists(), 'Missing allowlisted query')
        m=importlib.import_module('mailbox_get1c')
        class IO:
            def __init__(self,reads): self.reads=iter(reads);self.writes=[];self.n=0
            def read(self): self.n+=1;return next(self.reads)
            def write(self,value): self.writes.append(value)
        for response, ok, ratio in ((35,True,35),(0,True,0),(5<<32,False,None),((0x1234<<40)|36,True,36)):
            io=IO([0,response]);result=m.query(io,Journal())
            self.assertEqual(result['success'],ok)
            self.assertEqual(result.get('ratio'),ratio)
            self.assertEqual(io.writes,[(1<<63)|(0x1c<<32)])
            self.assertEqual(io.n,2)
        io=IO([1<<63]);result=m.query(io,Journal())
        self.assertFalse(result['success']);self.assertEqual(io.writes,[])
        io=IO([0,1<<63,1<<63]);result=m.query(io,Journal())
        self.assertFalse(result['success']);self.assertEqual(io.n,3);self.assertEqual(len(io.writes),1)
        io=IO([0,1<<63,35]);self.assertEqual(m.query(io,Journal())['ratio'],35)
        io=IO([0])
        def failed(v):io.writes.append(v);raise OSError('synthetic WRMSR error')
        io.write=failed
        with self.assertRaises(OSError):m.query(io,Journal())
        self.assertEqual(len(io.writes),1);self.assertEqual(io.n,1)

if __name__ == '__main__':unittest.main(verbosity=2)

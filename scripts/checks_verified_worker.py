"""Tests for short scalar/SSE2 correctness-checked CPU load. No MSR writes."""
import json
import subprocess
import tempfile
import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parent

class WorkerTests(unittest.TestCase):
    def test_selfcheck_matches_independent_reference_and_rejects_errors(self):
        source = ROOT / 'verified_worker.c'
        self.assertTrue(source.exists(), 'Missing correctness-checked worker')
        value = 0x12345678
        for _ in range(4096):
            value ^= (value << 13) & 0xffffffff
            value ^= value >> 17
            value ^= (value << 5) & 0xffffffff
        with tempfile.TemporaryDirectory() as tmp:
            exe = str(Path(tmp)/'worker')
            subprocess.run(['/usr/bin/cc', '-O2', '-std=c11', '-Wall', '-Wextra', '-Werror',
                '-mno-avx', '-mno-avx2', '-fno-tree-vectorize', str(source), '-o', exe], check=True)
            for kind in ('scalar', 'sse2'):
                result = subprocess.run(['/usr/bin/taskset', '-c', '2', exe, kind, '0'],
                    capture_output=True, text=True, timeout=2)
                self.assertEqual(result.returncode, 0, result.stderr)
                record = json.loads(result.stdout)
                self.assertTrue(record['verified'])
                self.assertEqual(record['blocks'], 1)
                self.assertEqual(record['affinity'], [2])
                if kind == 'scalar': self.assertEqual(record['result'], value)
                else: self.assertEqual(record['result'], 1.0)
                failed = subprocess.run([exe, kind, '0', '--inject-error'], capture_output=True, text=True, timeout=2)
                self.assertEqual(failed.returncode, 3)
            for args in (['avx', '5'], ['scalar', '60'], ['scalar', '-1'], ['scalar','3junk']):
                self.assertEqual(subprocess.run([exe, *args], capture_output=True, timeout=2).returncode, 2)

if __name__ == '__main__': unittest.main(verbosity=2)

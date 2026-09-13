#!/usr/bin/env python3
"""Reproduce offline suite acceptance, including reordered scoped legacy tests.

No controller CLI --execute is launched. Existing worker tests compile a temporary
binary and run duration=0 (one correctness block), not a benchmark/stress window.
Other process tests use benign signal-mask children. Hardware adapters are fakes.
"""
import hashlib
import json
import os
from pathlib import Path
import random
import re
import subprocess
import sys
import time
import unittest

ROOT = Path(__file__).resolve().parents[3]
EVIDENCE = ROOT / 'runs/bclk-preparation/recovery'
SCRIPTS = ROOT / 'scripts'
SEED = 20260913


def flattened(suite):
    for test in suite:
        if isinstance(test, unittest.TestSuite):
            yield from flattened(test)
        else:
            yield test


def main():
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(SCRIPTS))
    modules = sorted(path.stem for path in SCRIPTS.glob('checks_*.py'))
    if sys.argv[1:] == ['--shuffled-child']:
        suite = unittest.defaultTestLoader.loadTestsFromNames(modules)
        tests = list(flattened(suite))
        random.Random(SEED).shuffle(tests)
        result = unittest.TextTestRunner(verbosity=2).run(unittest.TestSuite(tests))
        return 0 if result.wasSuccessful() else 1
    if sys.argv[1:]:
        raise SystemExit('Only --shuffled-child is supported')
    env = {**os.environ, 'PYTHONDONTWRITEBYTECODE': '1', 'PYTHONPATH': 'scripts'}
    jobs = [(name, ['python', str(Path('scripts')/(name+'.py'))]) for name in modules]
    jobs += [
        ('combined', ['python', '-m', 'unittest', 'discover', '-s', 'scripts', '-p', 'checks_*.py', '-v']),
        ('reversed', ['python', '-m', 'unittest', '-v', *reversed(modules)]),
        ('shuffled', ['python', 'runs/bclk-preparation/recovery/verify_suites.py', '--shuffled-child']),
    ]
    records = []
    for name, command in jobs:
        started = time.monotonic()
        proc = subprocess.run(command, cwd=ROOT, env=env, text=True,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=120)
        # Preserve genuine output, redacting only workstation path identifiers.
        output = proc.stdout.replace(str(ROOT), '<WORKTREE>').replace(str(Path.home()), '<HOME>')
        logfile = EVIDENCE / ('acceptance-'+name+'.log')
        logfile.write_text(output)
        counts = re.findall(r'^Ran (\d+) tests? in ', output, re.MULTILINE)
        record = {'name': name, 'command': command, 'exit_code': proc.returncode,
                  'test_count': int(counts[-1]) if counts else 0,
                  'seconds': round(time.monotonic()-started, 6),
                  'log': str(logfile.relative_to(ROOT))}
        records.append(record)
        print(json.dumps(record), flush=True)
    isolated_count = sum(r['test_count'] for r in records if r['name'] in modules)
    passed = all(r['exit_code'] == 0 and r['test_count'] > 0 for r in records)
    passed &= all(r['test_count'] == isolated_count for r in records if r['name'] not in modules)
    sources = sorted(SCRIPTS.glob('*.py')) + [SCRIPTS/'verified_worker.c', SCRIPTS/'verified_worker']
    manifest = {'passed': passed, 'shuffle_seed': SEED, 'modules': modules,
                'isolated_test_count': isolated_count, 'runs': records,
                'source_sha256': {str(path.relative_to(ROOT)): hashlib.sha256(path.read_bytes()).hexdigest()
                                  for path in sources if path.exists()},
                'scope': 'offline fake hardware; benign subprocesses and duration-zero correctness selfchecks only',
                'redaction': 'absolute worktree/home path prefixes replaced; no synthetic results substituted'}
    (EVIDENCE/'acceptance.json').write_text(json.dumps(manifest, indent=2)+'\n')
    return 0 if passed else 1


if __name__ == '__main__':
    raise SystemExit(main())

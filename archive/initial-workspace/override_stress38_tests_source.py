#!/usr/bin/env python3
"""Compatibility entrypoint: the current SINGLE-WORKER checks live in checks_stress38.py.
The earlier test_-prefixed file was removed externally; do not recreate it.
All fixtures are synthetic; this entrypoint does not run hardware stress.
"""
from pathlib import Path
import runpy

if __name__ == '__main__':
    runpy.run_path(str(Path(__file__).with_name('checks_stress38.py')), run_name='__main__')

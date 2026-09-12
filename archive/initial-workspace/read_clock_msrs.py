#!/usr/bin/env python3
"""Read-only clock audit for the observed Broadwell-EP CPU.

No register writes, module loading, firmware access, stress or tuning.
Uses Intel SDM Table 35-34 (06_4F) for ratio capability and bins.
Run: sudo python3 read_clock_msrs.py
"""
import json
import os
import sys
from pathlib import Path


def audit():
    info = {}
    for line in Path('/proc/cpuinfo').read_text().split('\n\n', 1)[0].splitlines():
        if ':' in line:
            k, v = line.split(':', 1)
            info[k.strip()] = v.strip()
    identity = {k: info.get(k) for k in ('vendor_id', 'model name', 'cpu family', 'model', 'stepping', 'microcode')}
    out = {'identity': identity, 'access': 'read-only', 'msrs': {}}
    if (info.get('vendor_id'), info.get('cpu family'), info.get('model')) != ('GenuineIntel', '6', '79'):
        out['error'] = 'CPU is not verified Broadwell-EP 06_4F. Refusing model-specific MSR access.'
        return out, 2
    try:
        fd = os.open('/dev/cpu/0/msr', os.O_RDONLY)
    except OSError as e:
        out['error'] = str(e)
        out['next_step'] = 'This audit needs authenticated root read access. Do not send passwords in chat.'
        return out, 2
    regs = {
        'MSR_PLATFORM_INFO': 0xCE,
        'MSR_FLEX_RATIO': 0x194,
        # Intel SDM vol. 4 table 2-38, specifically 06_4F.
        'MSR_TURBO_RATIO_LIMIT3': 0x1AC,
        'MSR_TURBO_RATIO_LIMIT': 0x1AD,
        'MSR_TURBO_RATIO_LIMIT1': 0x1AE,
        'MSR_TEMPERATURE_TARGET': 0x1A2,
        'IA32_THERM_STATUS': 0x19C,
        'MSR_CORE_PERF_LIMIT_REASONS': 0x690,
    }
    values = {}
    try:
        for name, address in regs.items():
            try:
                raw = os.pread(fd, 8, address)
                if len(raw) != 8:
                    raise OSError('short MSR read')
                values[name] = int.from_bytes(raw, 'little')
                out['msrs'][name] = {'address': hex(address), 'value': f'0x{values[name]:016x}'}
            except OSError as e:
                out['msrs'][name] = {'address': hex(address), 'error': str(e)}
    finally:
        os.close(fd)
    if 'MSR_PLATFORM_INFO' in values:
        val = values['MSR_PLATFORM_INFO']
        out['capabilities'] = {
            'programmable_turbo_ratio_bit28': (val >> 28) & 1,
            'programmable_tdp_bit29': (val >> 29) & 1,
            'max_non_turbo_ratio': (val >> 8) & 255,
            'note': 'Capability indicators are read-only, not writable unlock switches. A set bit alone does not prove unrestricted overclocking.'
        }
    bins = {}
    for name, first in [('MSR_TURBO_RATIO_LIMIT', 1), ('MSR_TURBO_RATIO_LIMIT1', 9)]:
        if name in values:
            for i in range(8):
                bins[str(first + i)] = (values[name] >> (i * 8)) & 255
    out['ratio_table_by_active_core_count'] = bins
    out['note'] = 'These are reported ratio limits, not measured effective clock or proof of sustained performance. CPU has 14 enabled physical cores; higher-count fields are not an operating target.'
    return out, 0 if len(values) == len(regs) else 1


if __name__ == '__main__':
    result, status = audit()
    print(json.dumps(result, indent=2))
    sys.exit(status)

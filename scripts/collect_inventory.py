#!/usr/bin/env python3
"""Read a small allowlist of proc/sys text; never open hardware devices.

Output intentionally excludes cmdline, boot IDs, serials, hostname and UUIDs.
This inventory is NOT an approval of live experiments or proof of stock state.
"""
import json
from pathlib import Path


def read_text(path):
    return Path(path).read_text().strip()


def collect(read=read_text):
    unavailable = []

    def optional(path):
        try:
            return read(path).strip()
        except OSError:
            unavailable.append(path)
            return None

    cpu_text = optional('/proc/cpuinfo')
    records = []
    for block in (cpu_text or '').split('\n\n'):
        fields = {key.strip(): value.strip()
                  for line in block.splitlines() if ':' in line
                  for key, value in [line.split(':', 1)]}
        if fields:
            records.append(fields)
    cmdline = optional('/proc/cmdline')
    return {
        'schema_version': 1,
        'scope': 'allowlisted read-only inventory; not live-experiment authorization',
        'cpu': {
            'models': sorted({f['model name'] for f in records if 'model name' in f}),
            'microcodes': sorted({f['microcode'] for f in records if 'microcode' in f}),
            'online_mask': optional('/sys/devices/system/cpu/online'),
        },
        'boot': {'linux_microcode_loader_disabled':
                 None if cmdline is None else 'dis_ucode_ldr' in cmdline.split()},
        'kernel': optional('/proc/sys/kernel/osrelease'),
        'dmi': {key: optional('/sys/class/dmi/id/' + key) for key in (
            'board_vendor', 'board_name', 'board_version',
            'bios_vendor', 'bios_version', 'bios_date')},
        'timebase': {
            'current_clocksource': optional(
                '/sys/devices/system/clocksource/clocksource0/current_clocksource'),
            'available_clocksources': optional(
                '/sys/devices/system/clocksource/clocksource0/available_clocksource'),
            'independence_validated': False,
        },
        'physical_pll': None,
        'unavailable': unavailable,
    }


if __name__ == '__main__':
    print(json.dumps(collect(), indent=2, allow_nan=False))

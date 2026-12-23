"""Offline, allowlisted summary for CPU-Z text reports, Broadwell-EP 14C/28T."""
import json
import re
import sys
from pathlib import Path

REGS = (0xCE, 0x194, 0x1AD, 0x1AE, 0x606, 0x610, 0x648, 0x649, 0x64B)


def decode(msr):
    """Use only the 14 populated bins. Never infer unlock from register contents."""
    table = msr[0x1AD].to_bytes(8, "little") + msr[0x1AE].to_bytes(8, "little")
    unit = 1 << (msr[0x606] & 15)
    power = msr[0x610]
    return {
        "turbo_by_active_cores_1_to_14": list(table[:14]),
        "platform_info_bit28": (msr[0xCE] >> 28) & 1,
        "flex_ratio_bit20": (msr[0x194] >> 20) & 1,
        "config_tdp_nominal_ratio": msr[0x648] & 255,
        "config_tdp_level1_ratio": (msr[0x649] >> 16) & 255,
        "config_tdp_selection": msr[0x64B] & 3,
        "package_limits_w": [(power >> shift & 0x7fff) / unit for shift in (0, 32)],
        "package_limits_enabled": [bool(power >> bit & 1) for bit in (15, 47)],
        "package_power_lock": power >> 63,
    }


def extract(text):
    def field(pattern):
        values = re.findall(pattern, text, re.M)
        if len(values) != 1:
            raise ValueError("Missing or ambiguous CPU-Z field: " + pattern)
        return values[0]

    model = field(r"^\s*Specification\s+Intel\(R\) Xeon\(R\) CPU (E5-26[89]0 v4)\b")
    parts = re.split(r"^CPU Thread \((\d+), 0x([0-9A-Fa-f]+)\)", text, flags=re.M)
    seen = set()
    reference = None
    for group, index, section in zip(parts[1::3], parts[2::3], parts[3::3]):
        cpu = int(index, 16)
        if group != "0" or cpu in seen:
            raise ValueError("Unexpected processor group or duplicate thread")
        seen.add(cpu)
        if not re.search(r"^\s*0x00000001\s+0x000406F1\b", section, re.M | re.I):
            raise ValueError("Missing CPUID 406F1")
        msr = {}
        for reg, hi, lo in re.findall(
                r"^\s*MSR 0x([\da-f]{8})\s+0x([\da-f]{8})\s+0x([\da-f]{8})\b",
                section, re.I | re.M):
            address = int(reg, 16)
            if address in REGS:
                if address in msr:
                    raise ValueError("Duplicate MSR")
                msr[address] = int(hi + lo, 16)
        if set(msr) != set(REGS) or (reference is not None and reference != msr):
            raise ValueError(f"Incomplete or inconsistent MSR set on CPU {cpu}")
        reference = msr
    if seen != set(range(28)):
        raise ValueError("Expected exactly 28 logical processors")
    summary = decode(reference)
    for i, ratio in enumerate(summary["turbo_by_active_cores_1_to_14"], 1):
        if int(field(rf"^\s*Ratio {i} cores?\s+(\d+)x\b")) != ratio:
            raise ValueError(f"Text and MSR disagree at bin {i}")
    return {
        "cpu_z": field(r"^CPU-Z version\s+([\d.]+)"),
        "model": model, "signature": "406F1", "matching_threads": len(seen),
        "microcode": field(r"^\s*Microcode Revision\s+(0x[\da-fA-F]+)"),
        "bclk_snapshot_mhz": float(field(r"^\s*Clock Speed \d+\s+([\d.]+) MHz \(CPU BCLK\)")),
        "max_core_snapshot_mhz": float(field(r"^\s*Clock Speed \d+\s+([\d.]+) MHz \(Cores \(Max\)\)")),
        "msrs": {f"0x{k:X}": f"0x{reference[k]:016X}" for k in REGS},
        **summary,
    }


if __name__ == "__main__":
    print(json.dumps(extract(Path(sys.argv[1]).read_text(encoding="latin1")), indent=2))

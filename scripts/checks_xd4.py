import json
import unittest
from pathlib import Path

from check_windows_stock import validate
from cpuz_406f1 import extract, decode

HERE = Path(__file__).resolve().parents[1] / "runs" / "xd4-20261221"


def load(name):
    return json.loads((HERE / name).read_text(encoding="utf-8-sig"))


def synthetic():
    lines = ["CPU-Z version 2.20.2", "Specification Intel(R) Xeon(R) CPU E5-2680 v4",
             "Microcode Revision 0xB000038", "Clock Speed 15 99.90 MHz (CPU BCLK)",
             "Clock Speed 0 2897.23 MHz (Cores (Max))", "Serial Number PRIVATE"]
    for i, value in enumerate([33, 33, 31, 30] + [29]*10, 1):
        lines.append(f"Ratio {i} cores {value}x")
    regs = load("cpuz.json")["msrs"]
    for cpu in range(28):
        lines += [f"CPU Thread (0, 0x{cpu:X})", "0x00000001 0x000406F1"]
        for reg, value in regs.items():
            lines.append(f"MSR 0x{int(reg,16):08X} {value[:10]} 0x{value[10:]}")
    return "\n".join(lines)


class Evidence(unittest.TestCase):
    def test_sanitized(self):
        self.assertEqual(extract(synthetic()), load("cpuz.json"))

    def test_conflicting_msr(self):
        with self.assertRaises(ValueError):
            extract(synthetic().replace("0x1E1F2121", "0x1E1F2222", 1))

    def test_wrong_signature(self):
        with self.assertRaises(ValueError):
            extract(synthetic().replace("000406F1", "000306F2", 1))

    def test_duplicate_cpu(self):
        with self.assertRaises(ValueError):
            extract(synthetic().replace("(0, 0x1B)", "(0, 0x0)"))

    def test_short_dump(self):
        with self.assertRaises(ValueError):
            extract(synthetic().rsplit("CPU Thread", 1)[0])

    def test_ratio_text_mismatch(self):
        with self.assertRaises(ValueError):
            extract(synthetic().replace("14 cores 29x", "14 cores 30x"))

    def test_unused_bins(self):
        msrs = {int(k, 16): int(v, 16) for k,v in load("cpuz.json")["msrs"].items()}
        msrs[0x1AE] |= 0xffff << 48
        self.assertEqual(decode(msrs)["turbo_by_active_cores_1_to_14"], [33,33,31,30]+10*[29])

    def test_calculations(self):
        result = validate(load("windows.json"), load("counters.json"))
        self.assertEqual(len(result["rounds"]), 6)
        self.assertAlmostEqual(result["implied_reference_MHz"], 1901, delta=1)

    def test_corruption(self):
        data = load("windows.json")
        data["rounds"][-1]["rows"][1]["Result"] = "0"
        with self.assertRaises(ValueError):
            validate(data, load("counters.json"))

    def test_smt_duplicate(self):
        data = load("windows.json")
        data["rounds"][-1]["rows"][1]["Cpu"] = 0
        with self.assertRaises(ValueError):
            validate(data, load("counters.json"))

    def test_counter_window(self):
        data = load("counters.json")
        data["counter_window"]["points"][0]["start"] = -1
        with self.assertRaises(ValueError):
            validate(load("windows.json"), data)


if __name__ == "__main__":
    unittest.main()

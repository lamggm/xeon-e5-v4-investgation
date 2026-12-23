"""Check the Windows evidence offline. Requires only Python 3.10+."""
import json
import sys
from pathlib import Path
from statistics import median


def check(ok, message):
    if not ok:
        raise ValueError(message)


def verify(row, operations):
    check(row["Operations"] == operations, "unexpected workload")
    seed = 1 + 2 * row["Cpu"]
    result = seed * pow(6364136223846793005, operations, 2**64) % 2**64
    check(f"{result:016x}" == row["Result"], "arithmetic mismatch")
    ticks = row["EndTicks"] - row["StartTicks"]
    check(ticks > 0 and row["TicksPerSecond"] > 0, "invalid timer")
    # Throughput only. Descheduling and SMT contention affect this measurement.
    return operations * row["TicksPerSecond"] / ticks / 1e6


def validate(data, counters):
    for k in ("processor", "signature", "cores", "threads", "board", "bios",
              "microcode_windows", "core_masks", "registry_mhz", "packages"):
        check(data[k] == counters[k], f"different hosts or configurations: {k}")
    check((data["signature"], data["cores"], data["threads"], data["packages"]) ==
          ("000406F1", 14, 28, 1), "unsupported topology")
    masks = data["core_masks"]
    check(len(masks) == 14 and all(m > 0 and m.bit_count() == 2 for m in masks)
          and {i for m in masks for i in range(m.bit_length()) if m & (1 << i)}
          == set(range(28)), "invalid core masks")
    cpus = sorted((m & -m).bit_length()-1 for m in masks)
    rounds = data["rounds"]
    check(sorted((r["workers"], r["trial"]) for r in rounds) ==
          [(n, i) for n in (1, 14) for i in (1, 2, 3)], "missing or duplicate trial")
    results = []
    for r in rounds:
        rows = r["rows"]
        expected = [2] if r["workers"] == 1 else cpus
        check(sorted(row["Cpu"] for row in rows) == expected, "affinity mismatch")
        check(len({row["TicksPerSecond"] for row in rows}) == 1, "inconsistent timer")
        rates = [verify(row, 96_000_000) for row in rows]
        common = min(row["EndTicks"] for row in rows) - max(row["StartTicks"] for row in rows)
        check(common > 0, "workers did not overlap")
        results.append(dict(workers=len(rows), trial=r["trial"],
                            median_Mimul_s=round(median(rates), 2),
                            overlap_ms=round(common*1000/rows[0]["TicksPerSecond"], 2)))
    w = counters["counter_window"]
    row = w["row"]
    rate = verify(row, 1_920_000_000)
    check(row["Cpu"] == 2 and row["StartTicks"] == 0, "counter scope")
    points = w["points"]
    check(len(points) == 4, "counter samples")
    prev = 0
    for p in points:
        check(prev < p["start"] <= p["end"] < row["EndTicks"], "sample outside window")
        prev = p["end"]

    def average(key):
        base = key + "_base"
        a, b = points[0], points[-1]
        delta = b[base] - a[base]
        check(delta > 0 and b[key] > a[key], "reset or wrapped counter")
        return (b[key] - a[key]) / delta

    perf = average("performance")
    actual = average("actual")
    return dict(rounds=results, long_Mimul_s=round(rate, 2),
                long_3cycle_equivalent_MHz=round(rate*3, 1),
                performance_pct=round(perf, 2), actual_counter_MHz=round(actual, 1),
                implied_reference_MHz=round(100*actual/perf, 1),
                scaled_registry_MHz=round(data["registry_mhz"]*perf/100, 1))


if __name__ == "__main__":
    root = Path(sys.argv[1])
    samples = [json.loads((root / name).read_text(encoding="utf-8-sig"))
               for name in ("windows.json", "counters.json")]
    print(json.dumps(validate(*samples), indent=2))

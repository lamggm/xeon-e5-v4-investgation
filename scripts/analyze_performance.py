#!/usr/bin/env python3
"""Offline worker throughput. Never infer clock frequency from throughput."""
import argparse
import hashlib
import json
import math
from pathlib import Path


def throughput(row):
    wall = row["wall_end_ns"] - row["wall_start_ns"]
    thread = row["thread_end_ns"] - row["thread_start_ns"]
    return {**{k: row[k] for k in ("blocks", "wall_start_ns", "wall_end_ns", "thread_start_ns", "thread_end_ns")},
            "wall_seconds": wall / 1e9, "thread_seconds": thread / 1e9,
            "wall_blocks_per_second": row["blocks"] * 1e9 / wall,
            "thread_blocks_per_second": row["blocks"] * 1e9 / thread}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def integer(value, minimum=0):
    return type(value) is int and minimum <= value <= 2**64 - 1


def strict_json(text):
    def pairs(items):
        result = {}
        for key, value in items:
            require(key not in result, "duplicate JSON key")
            result[key] = value
        return result

    def constant(value):
        raise ValueError("nonfinite JSON value: " + value)

    return json.loads(text, object_pairs_hook=pairs, parse_constant=constant)


def validated_rows(text):
    rows = [strict_json(line) for line in text.splitlines()]
    require(rows and all(isinstance(row, dict) for row in rows), "empty/non-object data")
    require(len(rows) >= 2 and rows[-1].get("type") == "summary", "missing final summary/batches")
    batches, summary = rows[:-1], rows[-1]
    require(summary.get("version") == "scalar-batch-v1", "unsupported worker version")
    require(summary.get("mode") in ("fixed", "duration"), "unsupported mode")
    for side in ("start", "end"):
        mask = summary.get("affinity_" + side)
        cpu = summary.get("cpu_" + side)
        require(isinstance(mask, list) and mask and all(integer(c) for c in mask) and len(mask) == len(set(mask)), "invalid affinity")
        require(integer(cpu) and cpu in mask, "invalid observed CPU")
    for row in rows:
        require(row.get("verified") is True and type(row.get("result")) is int and row["result"] == 4142101520, "unverified computation")
        require(integer(row.get("blocks"), 1), "invalid blocks")
        for clock in ("wall", "thread"):
            start, end = row.get(clock + "_start_ns"), row.get(clock + "_end_ns")
            require(integer(start) and integer(end) and end > start, "invalid timing interval")
    require(integer(summary.get("sample_count"), 1) and summary["sample_count"] == len(batches), "sample count mismatch")
    require(summary["blocks"] == sum(row["blocks"] for row in batches), "block count mismatch")
    for i, row in enumerate(batches):
        require(row.get("type") == "batch" and integer(row.get("seq")) and row["seq"] == i, "batch sequence mismatch")
        for clock in ("wall", "thread"):
            expected = batches[i - 1][clock + "_end_ns"] if i else summary[clock + "_start_ns"]
            require(row[clock + "_start_ns"] == expected, "gap/overlap in batch intervals")
            require(row[clock + "_end_ns"] <= summary[clock + "_end_ns"], "batch outside phase")
    return rows


def aligned_window(batches, bounds, clock):
    require(clock == "CLOCK_MONOTONIC", "unsupported clock/alignment; no timebase conversion")
    start, end = bounds
    require(integer(start) and integer(end) and end > start, "invalid window bounds")
    selected = [r for r in batches if r["wall_start_ns"] >= start and r["wall_end_ns"] <= end]
    require(selected and selected[0]["wall_start_ns"] == start and selected[-1]["wall_end_ns"] == end,
            "partial/outside batch alignment unsupported; no prorating or silent trimming")
    row = dict(selected[0])
    row.update(blocks=sum(r["blocks"] for r in selected), wall_end_ns=end,
               thread_end_ns=selected[-1]["thread_end_ns"])
    return {**throughput(row), "alignment": "exact_worker_batch_bounds",
            "settling": "caller_selected_not_independently_confirmed",
            "external_telemetry_aligned": False}


def historical(rows, labels, compare):
    names = labels.split(",") if labels is not None else [str(i + 1) for i in range(len(rows))]
    require(len(names) == len(rows) and all(names) and len(names) == len(set(names)), "labels must uniquely name every historical row")
    phases = []
    for name, row in zip(names, rows):
        require(row.get("kind") == "scalar" and row.get("verified") is True and row.get("result") == 4142101520, "invalid historical computation")
        require(integer(row.get("blocks"), 1), "invalid historical blocks")
        elapsed = row.get("elapsed")
        require(type(elapsed) in (float, int) and math.isfinite(elapsed) and elapsed > 0, "invalid historical elapsed")
        rate = row["blocks"] / elapsed
        require(math.isfinite(rate) and rate > 0, "historical throughput overflow/underflow")
        phases.append({"label": name, "scope": "whole_phase", "blocks": row["blocks"],
                       "wall_seconds": elapsed, "wall_blocks_per_second": rate,
                       "thread_seconds": None, "thread_blocks_per_second": None})
    comparison = None
    if compare is not None:
        require(all(name in names for name in compare), "unknown comparison labels")
        before, after = [phases[names.index(name)]["wall_blocks_per_second"] for name in compare]
        change = (after / before - 1) * 100
        require(math.isfinite(change), "historical comparison overflow")
        comparison = {"baseline": compare[0], "candidate": compare[1], "scope": "whole_phase_only",
                      "wall_throughput_change_pct": change,
                      "thread_throughput_change_pct": None, "cause": "unresolved"}
    return {"schema": "historical-analysis-v1", "phases": phases, "comparison": comparison,
            "label_provenance": "caller_supplied_order" if labels is not None else "line_numbers_only",
            "settled_window": None, "limitations": ["historical_missing_thread_time", "historical_missing_aligned_intervals",
                "whole_phase_not_comparable_to_settled_frequency", "cause_unresolved", "timebase_not_independently_validated"]}


def analyze(text, window=None, clock="CLOCK_MONOTONIC", labels=None, compare=None):
    parsed = [strict_json(line) for line in text.splitlines()]
    require(parsed and all(isinstance(row, dict) for row in parsed), "empty/non-object data")
    if all("type" not in row and "elapsed" in row for row in parsed):
        require(window is None, "historical alignment unsupported: no absolute batch bounds/thread time")
        return {**historical(parsed, labels, compare), "input_sha256": hashlib.sha256(text.encode()).hexdigest()}
    require(labels is None and compare is None, "phase labels/comparison require historical rows")
    rows = validated_rows(text)
    accounting = {"clock_gettime_calls": 2 * len(rows[:-1]) + 4,
                  "sampling_overhead_isolated": False,
                  "note": "batch intervals include timing, checking and buffering; tail excludes serialization"}
    for clock_name in ("wall", "thread"):
        sampled = sum(r[clock_name + "_end_ns"] - r[clock_name + "_start_ns"] for r in rows[:-1])
        accounting["sample_" + clock_name + "_ns"] = sampled
        accounting["tail_" + clock_name + "_ns"] = rows[-1][clock_name + "_end_ns"] - rows[-1][clock_name + "_start_ns"] - sampled
    return {"schema": "benchmark-analysis-v1", "input_sha256": hashlib.sha256(text.encode()).hexdigest(),
            "accounting": accounting,
            "whole_phase": throughput(rows[-1]),
            "settled_window": aligned_window(rows[:-1], window, clock) if window is not None else None,
            "limitations": ["external_telemetry_not_aligned", "timebase_not_independently_validated", "collector_interference_not_measured"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path)
    parser.add_argument("--window", nargs=2, type=int, metavar=("START_NS", "END_NS"))
    parser.add_argument("--clock", default="CLOCK_MONOTONIC")
    parser.add_argument("--labels", help="comma-separated historical row labels; verify order externally")
    parser.add_argument("--compare", nargs=2, metavar=("BASELINE", "CANDIDATE"))
    args = parser.parse_args()
    try:
        report = analyze(args.input.read_text(), args.window, args.clock, args.labels, args.compare)
        encoded = json.dumps(report, indent=2, allow_nan=False)
    except (ValueError, OSError, OverflowError) as exc:
        print(json.dumps({"status": "invalid", "error": str(exc)}, allow_nan=False))
        return 2
    print(encoded)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

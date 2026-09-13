#!/usr/bin/env python3
"""Compile only the hash-approved sibling scalar worker; no hardware interfaces."""
import argparse
import hashlib
import json
import math
import os
import platform
from pathlib import Path
import re
import resource
import shutil
import signal
import subprocess
import sys
import time

from analyze_performance import analyze

SOURCE = Path(__file__).resolve().with_name("benchmark_worker.c")
FLAGS = ["-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", "-fno-tree-vectorize", "-fno-tree-slp-vectorize", "-mno-avx", "-mno-avx2"]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def bounded(argv, out, stem, timeout):
    """Own one session; on timeout/exception kill its group and reap the leader."""
    with (out / (stem + ".stdout")).open("wb") as stdout, (out / (stem + ".stderr")).open("wb") as stderr:
        process = subprocess.Popen(argv, cwd=out, stdout=stdout, stderr=stderr, start_new_session=True)
        timed_out = False
        try:
            process.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
        finally:
            # Only signal while the leader remains ours and unreaped. A successful
            # wait releases its PID/PGID; signaling it afterward could hit reuse.
            if process.returncode is None:
                try:
                    os.killpg(process.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                process.wait()
    return {"returncode": process.returncode, "timed_out": timed_out, "pid": process.pid}


def run(args):
    if not (1 <= args.blocks <= 4096 and 1 <= args.batch <= 256 and math.isfinite(args.timeout) and 0 < args.timeout <= 2):
        raise ValueError("blocks 1..4096, batch 1..256, timeout (0,2] required")
    if args.seconds is not None and not (re.fullmatch(r"[0-9]+(?:\.[0-9]+)?", args.seconds) and 0.001 <= float(args.seconds) <= 0.25):
        raise ValueError("seconds must be plain decimal in [0.001,0.25]")
    return execute(args)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--source-sha256", required=True)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--blocks", type=int, default=7)
    mode.add_argument("--seconds")
    parser.add_argument("--batch", type=int, default=3)
    parser.add_argument("--timeout", type=float, default=2)
    parser.add_argument("--inject-error", action="store_true")
    args = parser.parse_args()
    try:
        return run(args)
    except (ValueError, OSError) as exc:
        print(json.dumps({"status": "refused", "error": str(exc)}))
        return 2


def execute(args):
    source = SOURCE.read_bytes()
    if not re.fullmatch(r"[0-9a-f]{64}", args.source_sha256) or sha(source) != args.source_sha256:
        print(json.dumps({"status": "refused", "error": "reviewed local source hash mismatch/invalid"}))
        return 2
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    (out / "benchmark_worker.c").write_bytes(source)
    # Establish a failure artifact before spawning anything, not an implied success.
    (out / "manifest.json").write_text(json.dumps({"schema": "benchmark-run-v1", "status": "setup_failed",
        "source_sha256": sha(source), "analysis": None, "note": "setup incomplete; inspect compile/version logs or CLI error"}, indent=2) + "\n")
    found = shutil.which("cc")
    if found is None:
        raise ValueError("cc unavailable")
    compiler = str(Path(found).resolve())
    binary = out / "benchmark_worker"
    command = [compiler, *FLAGS, "benchmark_worker.c", "-o", "benchmark_worker"]
    build = bounded(command, out, "compile", 10)
    if build["returncode"]:
        raise ValueError("compile failed; see compile.stderr")
    bounded([compiler, "--version"], out, "compiler-version", 2)
    version = (out / "compiler-version.stdout").read_text()
    mode = ["--seconds", args.seconds] if args.seconds is not None else ["--blocks", str(args.blocks)]
    argv = [str(binary), *mode, "--batch", str(args.batch)]
    if args.inject_error:
        argv.append("--inject-error")
    usage_start = resource.getrusage(resource.RUSAGE_CHILDREN)
    cpu_start, wall_start = time.process_time_ns(), time.monotonic_ns()
    run = bounded(argv, out, "worker", args.timeout)
    wall_end, cpu_end = time.monotonic_ns(), time.process_time_ns()
    usage_end = resource.getrusage(resource.RUSAGE_CHILDREN)
    (out / "worker.stdout").rename(out / "worker.jsonl")
    text = (out / "worker.jsonl").read_text()
    status = "timeout" if run["timed_out"] else "worker_failed" if run["returncode"] else "ok"
    analysis = analyze(text) if status == "ok" else None
    accounting = {"invocation_wall_ns": wall_end - wall_start, "runner_cpu_ns": cpu_end - cpu_start,
                  "child_cpu_seconds": (usage_end.ru_utime + usage_end.ru_stime) - (usage_start.ru_utime + usage_start.ru_stime),
                  "outside_workload_wall_ns": None, "collector_interference_pct": None,
                  "note": "invocation includes launch, worker setup/output, wait and cleanup; excludes compile and analysis; not an A/B overhead measurement"}
    if analysis is not None:
        full = analysis["whole_phase"]
        accounting["outside_workload_wall_ns"] = wall_end - wall_start - (full["wall_end_ns"] - full["wall_start_ns"])
    manifest = {"schema": "benchmark-run-v1", "status": status, "source_sha256": sha(source),
                "toolchain": {"runner_sha256": sha(Path(__file__).read_bytes()),
                              "analyzer_sha256": sha(SOURCE.with_name("analyze_performance.py").read_bytes()),
                              "compiler_sha256": sha(Path(compiler).read_bytes()), "python_version": sys.version,
                              "system": platform.system(), "kernel": platform.release(), "architecture": platform.machine()},
                "binary_sha256": sha(binary.read_bytes()), "flags": FLAGS, "compiler_version": version,
                "compiler": compiler, "compile_command": command, "worker_command": ["./benchmark_worker", *argv[1:]],
                "worker_version": "scalar-batch-v1", "worker_sha256": sha(text.encode()), "analysis": analysis,
                "worker_process": run, "timeout_seconds": args.timeout, "accounting": accounting}
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2, allow_nan=False) + "\n")
    print(json.dumps({"status": status, "manifest": str(args.out / "manifest.json")}))
    return 0 if status == "ok" else 2


if __name__ == "__main__":
    raise SystemExit(main())

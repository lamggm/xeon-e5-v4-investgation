#!/usr/bin/env python3
"""No devices or policy writes; compiled workloads are tiny and sequential."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "scripts/benchmark_worker.c"
FLAGS = ["-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", "-fno-tree-vectorize", "-fno-tree-slp-vectorize", "-mno-avx", "-mno-avx2"]


def reference_result():
    # Independent GF(2) bit-vector implementation, not native shift arithmetic.
    bits = [(0x12345678 >> i) & 1 for i in range(32)]
    for _ in range(4096):
        for shift, left in [(13, True), (17, False), (5, True)]:
            old = bits[:]
            for i in range(32):
                j = i - shift if left else i + shift
                bits[i] = old[i] ^ (old[j] if 0 <= j < 32 else 0)
    return sum(bit * 2**i for i, bit in enumerate(bits))


class WorkerTests(unittest.TestCase):
    def run_worker(self, *args):
        self.assertTrue(SOURCE.exists(), "new benchmark worker missing")
        with tempfile.TemporaryDirectory() as tmp:
            binary = Path(tmp) / "worker"
            compiled = subprocess.run(["cc", *FLAGS, str(SOURCE), "-o", str(binary)], capture_output=True, text=True, timeout=10)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            return subprocess.run([str(binary), *map(str, args)], capture_output=True, text=True, timeout=2)

    def test_invalid_counts_and_durations_rejected(self):
        for option, values in [
            ("--blocks", ["0", "-1", "+1", "1.5", "4097", "18446744073709551616", "", "NaN"]),
            ("--seconds", ["+0.005", " 0.005", "0x1p-8", "0", "-1", "nan", "NaN", "inf", "1e999", "0.0001", "0.251", "", "0.01junk"]),
        ]:
            for value in values:
                with self.subTest(option=option, value=value):
                    run = self.run_worker(option, value, "--batch", 4)
                    self.assertEqual(run.returncode, 2)
                    self.assertEqual(run.stdout, "")
        for value in ["0", "-1", "257", "NaN"]:
            with self.subTest(batch=value):
                self.assertEqual(self.run_worker("--blocks", 1, "--batch", value).returncode, 2)

    def test_duration_is_bounded_with_batch_samples(self):
        run = self.run_worker("--seconds", "0.005", "--batch", 4)
        self.assertEqual(run.returncode, 0, run.stderr)
        rows = [json.loads(line) for line in run.stdout.splitlines()]
        summary = rows[-1]
        self.assertEqual(summary["mode"], "duration")
        self.assertEqual(summary["requested_duration_ns"], 5_000_000)
        self.assertGreaterEqual(summary["wall_end_ns"] - summary["wall_start_ns"], 5_000_000)
        self.assertLess(summary["wall_end_ns"] - summary["wall_start_ns"], 1_000_000_000)
        self.assertEqual(sum(row["blocks"] for row in rows[:-1]), summary["blocks"])
        self.assertEqual(summary["sample_count"], len(rows) - 1)

    def test_injected_compute_error_is_not_success(self):
        run = self.run_worker("--blocks", 7, "--batch", 3, "--inject-error")
        self.assertEqual(run.returncode, 3)
        rows = [json.loads(line) for line in run.stdout.splitlines()]
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["type"], "computation_error")
        self.assertFalse(rows[0]["verified"])
        self.assertEqual(rows[0]["block"], 0)
        self.assertNotEqual(rows[0]["result"], reference_result())

    def test_fixed_work_independent_result(self):
        run = self.run_worker("--blocks", 7, "--batch", 3)
        self.assertEqual(run.returncode, 0, run.stderr)
        rows = [json.loads(line) for line in run.stdout.splitlines()]
        batches, summary = rows[:-1], rows[-1]
        self.assertEqual([r["blocks"] for r in batches], [3, 3, 1])
        expected = reference_result()
        self.assertEqual(expected, 4142101520)
        for row in rows:
            self.assertTrue(row["verified"])
            self.assertEqual(row["result"], expected)
            self.assertGreater(row["wall_end_ns"], row["wall_start_ns"])
            self.assertGreater(row["thread_end_ns"], row["thread_start_ns"])
        self.assertEqual(summary["type"], "summary")
        self.assertEqual(summary["blocks"], 7)
        self.assertEqual(summary["sample_count"], 3)
        self.assertIn(summary["cpu_start"], summary["affinity_start"])
        self.assertIn(summary["cpu_end"], summary["affinity_end"])
        for a, b in zip(batches, batches[1:]):
            self.assertEqual(a["wall_end_ns"], b["wall_start_ns"])
            self.assertEqual(a["thread_end_ns"], b["thread_start_ns"])


class AnalyzerTests(unittest.TestCase):
    def analyze(self, text, *args):
        script = ROOT / "scripts/analyze_performance.py"
        self.assertTrue(script.exists(), "offline analyzer missing")
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "worker.jsonl"
            path.write_text(text)
            return subprocess.run(["python", str(script), str(path), *map(str, args)], capture_output=True, text=True, timeout=2)

    def test_historical_derived_overflow_is_cleanly_refused(self):
        row = {"kind": "scalar", "verified": True, "blocks": 7, "result": 4142101520, "elapsed": 1e-320}
        run = self.analyze(json.dumps(row))
        self.assertEqual(run.returncode, 2, run.stdout + run.stderr)
        self.assertEqual(json.loads(run.stdout)["status"], "invalid")
        self.assertNotIn("Traceback", run.stderr)
        # Finite individual rates can still overflow the relative comparison.
        text = "\n".join(json.dumps({**row, "elapsed": value}) for value in (1e300, 1e-300))
        run = self.analyze(text, "--labels", "before,after", "--compare", "before", "after")
        self.assertEqual(run.returncode, 2, run.stdout + run.stderr)
        self.assertEqual(json.loads(run.stdout)["status"], "invalid")
        self.assertNotIn("Traceback", run.stderr)

    def test_real_historical_comparison_is_whole_phase_only(self):
        path = ROOT / "runs/ucode38-two-cpu-CYK6ii17/live.jsonl.worker.log"
        text = path.read_text()
        run = self.analyze(text, "--labels", "stock-before,30x,35x,36x,stock-after", "--compare", "35x", "36x")
        self.assertEqual(run.returncode, 0, run.stderr)
        report = json.loads(run.stdout)
        self.assertEqual(len(report["phases"]), 5)
        expected = (542277 / 5.000006139 / (644217 / 5.000004053) - 1) * 100
        self.assertAlmostEqual(report["comparison"]["wall_throughput_change_pct"], expected)
        self.assertIsNone(report["comparison"]["thread_throughput_change_pct"])
        self.assertIsNone(report["settled_window"])
        self.assertIn("historical_missing_thread_time", report["limitations"])
        self.assertIn("historical_missing_aligned_intervals", report["limitations"])
        self.assertEqual(self.analyze(text, "--window", 1, 2).returncode, 2)
        self.assertEqual(self.analyze(text, "--labels", "wrong,count").returncode, 2)
        for old, new in [('3.000002543', 'NaN'), ('3.000002543', '0'), ('383673', '-1'), ('true', 'false')]:
            self.assertEqual(self.analyze(text.replace(old, new, 1)).returncode, 2)

    def test_window_requires_exact_supported_batch_boundaries(self):
        text = WorkerTests().run_worker("--blocks", 7, "--batch", 3).stdout
        rows = [json.loads(line) for line in text.splitlines()]
        start, end = rows[1]["wall_start_ns"], rows[2]["wall_end_ns"]
        run = self.analyze(text, "--window", start, end, "--clock", "CLOCK_MONOTONIC")
        self.assertEqual(run.returncode, 0, run.stderr)
        selected = json.loads(run.stdout)["settled_window"]
        self.assertEqual(selected["blocks"], 4)
        self.assertEqual(selected["wall_start_ns"], start)
        self.assertEqual(selected["wall_end_ns"], end)
        self.assertEqual(selected["thread_start_ns"], rows[1]["thread_start_ns"])
        self.assertEqual(selected["thread_end_ns"], rows[2]["thread_end_ns"])
        for left, right, clock in [(start + 1, end, "CLOCK_MONOTONIC"), (start, end - 1, "CLOCK_MONOTONIC"), (0, end, "CLOCK_MONOTONIC"), (start, start, "CLOCK_MONOTONIC"), (end, start, "CLOCK_MONOTONIC"), (start, end, "CLOCK_REALTIME"), (start, end, "CLOCK_MONOTONIC_RAW")]:
            with self.subTest(bounds=(left, right), clock=clock):
                failed = self.analyze(text, "--window", left, right, "--clock", clock)
                self.assertEqual(failed.returncode, 2)
                self.assertEqual(json.loads(failed.stdout)["status"], "invalid")

    def test_malformed_nonfinite_empty_or_inconsistent_streams_rejected(self):
        import copy
        good = WorkerTests().run_worker("--blocks", 7, "--batch", 3).stdout
        rows = [json.loads(line) for line in good.splitlines()]
        bad = ["", "\n", "not json", "[]", "null", '{"x":NaN}', '{"x":Infinity}', '{"x":1,"x":2}']
        for index, key, value in [
            (0, "blocks", 0), (0, "blocks", True), (0, "blocks", 1.5),
            (0, "result", 0), (0, "verified", False), (0, "wall_end_ns", float("nan")),
            (0, "wall_end_ns", 0), (0, "thread_end_ns", 0), (1, "seq", 9),
            (1, "wall_start_ns", 1), (1, "thread_start_ns", 1),
            (-1, "blocks", 8), (-1, "sample_count", 99), (-1, "version", "unknown"),
            (-1, "affinity_start", []), (-1, "cpu_end", -1), (-1, "mode", "unknown"),
        ]:
            changed = copy.deepcopy(rows)
            changed[index][key] = value
            bad.append("\n".join(json.dumps(row) for row in changed))
        bad.extend(["\n".join(json.dumps(r) for r in rows[:-1]), json.dumps(rows[-1]), good + good])
        for text in bad:
            with self.subTest(text=text[:100]):
                run = self.analyze(text)
                self.assertEqual(run.returncode, 2, run.stdout + run.stderr)
                self.assertEqual(json.loads(run.stdout)["status"], "invalid")
                self.assertNotIn("Traceback", run.stderr)

    def test_real_fixed_worker_wall_and_thread_throughput(self):
        worker = WorkerTests().run_worker("--blocks", 7, "--batch", 3)
        run = self.analyze(worker.stdout)
        self.assertEqual(run.returncode, 0, run.stderr)
        report = json.loads(run.stdout)
        full = report["whole_phase"]
        summary = json.loads(worker.stdout.splitlines()[-1])
        self.assertEqual(full["blocks"], 7)
        self.assertAlmostEqual(full["wall_blocks_per_second"], 7e9 / (summary["wall_end_ns"] - summary["wall_start_ns"]))
        self.assertAlmostEqual(full["thread_blocks_per_second"], 7e9 / (summary["thread_end_ns"] - summary["thread_start_ns"]))
        self.assertIsNone(report["settled_window"])
        self.assertIn("external_telemetry_not_aligned", report["limitations"])


class RunnerTests(unittest.TestCase):
    def runner(self, out, *args):
        script = ROOT / "scripts/benchmark_runner.py"
        self.assertTrue(script.exists(), "reviewed-source runner missing")
        return subprocess.run(["python", str(script), "--out", str(out), *map(str, args)], capture_output=True, text=True, timeout=15)

    def test_toolchain_provenance_and_missing_compiler_are_explicit(self):
        import hashlib
        import os
        import sys
        digest = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "provenance"
            run = self.runner(out, "--source-sha256", digest, "--blocks", 1)
            self.assertEqual(run.returncode, 0)
            report = json.loads((out / "manifest.json").read_text())
            self.assertIn("toolchain", report, "toolchain provenance missing")
            provenance = report["toolchain"]
            self.assertEqual(provenance["runner_sha256"], hashlib.sha256((ROOT / "scripts/benchmark_runner.py").read_bytes()).hexdigest())
            self.assertEqual(provenance["analyzer_sha256"], hashlib.sha256((ROOT / "scripts/analyze_performance.py").read_bytes()).hexdigest())
            self.assertEqual(provenance["compiler_sha256"], hashlib.sha256(Path(report["compiler"]).read_bytes()).hexdigest())
            self.assertTrue(provenance["python_version"])
            failed = Path(tmp) / "no-compiler"
            env = {**os.environ, "PATH": str(Path(tmp) / "empty")}
            result = subprocess.run([sys.executable, str(ROOT / "scripts/benchmark_runner.py"), "--out", str(failed), "--source-sha256", digest], capture_output=True, text=True, timeout=2, env=env)
            self.assertEqual(result.returncode, 2)
            self.assertNotIn("Traceback", result.stderr)
            self.assertEqual(json.loads((failed / "manifest.json").read_text())["status"], "setup_failed")
            self.assertFalse((failed / "worker.jsonl").exists())

    def test_overhead_accounting_does_not_claim_interference_measurement(self):
        import hashlib
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "accounting"
            run = self.runner(out, "--source-sha256", hashlib.sha256(SOURCE.read_bytes()).hexdigest(), "--blocks", 7, "--batch", 3)
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            manifest = json.loads((out / "manifest.json").read_text())
            self.assertIn("accounting", manifest, "runner accounting missing")
            accounting = manifest["accounting"]
            rows = [json.loads(line) for line in (out / "worker.jsonl").read_text().splitlines()]
            full = rows[-1]
            for clock in ("wall", "thread"):
                measured = full[clock + "_end_ns"] - full[clock + "_start_ns"]
                sampled = sum(r[clock + "_end_ns"] - r[clock + "_start_ns"] for r in rows[:-1])
                phase = manifest["analysis"]["accounting"]
                self.assertEqual(phase["sample_" + clock + "_ns"], sampled)
                self.assertEqual(phase["tail_" + clock + "_ns"], measured - sampled)
                self.assertGreaterEqual(phase["tail_" + clock + "_ns"], 0)
            whole_wall = full["wall_end_ns"] - full["wall_start_ns"]
            self.assertEqual(accounting["outside_workload_wall_ns"], accounting["invocation_wall_ns"] - whole_wall)
            self.assertGreaterEqual(accounting["outside_workload_wall_ns"], 0)
            self.assertGreater(accounting["runner_cpu_ns"], 0)
            self.assertGreaterEqual(accounting["child_cpu_seconds"], 0)
            self.assertIsNone(accounting["collector_interference_pct"])
            self.assertEqual(manifest["analysis"]["accounting"]["clock_gettime_calls"], 2 * full["sample_count"] + 4)

    def test_runner_duration_validation_and_failure_artifacts(self):
        import hashlib
        digest = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            run = self.runner(base / "duration", "--source-sha256", digest, "--seconds", "0.005", "--batch", 4)
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            manifest = json.loads((base / "duration/manifest.json").read_text())
            self.assertEqual(manifest["worker_command"][1:3], ["--seconds", "0.005"])
            for options in [("--blocks", "0"), ("--blocks", "-1"), ("--blocks", "4097"), ("--batch", "0"), ("--batch", "257"), ("--seconds", "nan"), ("--seconds", "inf"), ("--seconds", "-1"), ("--seconds", "0.251"), ("--seconds", "0"), ("--seconds", "+0.005"), ("--timeout", "nan"), ("--timeout", "0"), ("--timeout", "-1"), ("--timeout", "2.1")]:
                with self.subTest(options=options):
                    refused = self.runner(base / "refused", "--source-sha256", digest, *options)
                    self.assertEqual(refused.returncode, 2)
                    self.assertFalse((base / "refused").exists())
            failure = self.runner(base / "injected", "--source-sha256", digest, "--blocks", 1, "--inject-error")
            self.assertEqual(failure.returncode, 2)
            report = json.loads((base / "injected/manifest.json").read_text())
            self.assertEqual(report["status"], "worker_failed")
            self.assertEqual(report["worker_process"]["returncode"], 3)
            before = (base / "duration/manifest.json").read_bytes()
            repeat = self.runner(base / "duration", "--source-sha256", digest)
            self.assertEqual(repeat.returncode, 2)
            self.assertNotIn("Traceback", repeat.stderr)
            self.assertEqual((base / "duration/manifest.json").read_bytes(), before)

    def test_wait_exception_cleans_up_owned_child_regression(self):
        # Additional regression coverage of the already-GREEN timeout finally.
        import benchmark_runner as runner
        import os
        import sys
        from unittest.mock import patch
        original_wait = runner.subprocess.Popen.wait
        seen = []

        def fail_once(process, *args, **kwargs):
            if not seen:
                seen.append(process.pid)
                raise RuntimeError("injected wait failure")
            return original_wait(process, *args, **kwargs)

        with tempfile.TemporaryDirectory() as tmp:
            with patch.object(runner.subprocess.Popen, "wait", fail_once):
                with self.assertRaisesRegex(RuntimeError, "injected wait failure"):
                    runner.bounded([sys.executable, "-c", "import time; time.sleep(30)"], Path(tmp), "exception", 1)
            with self.assertRaises(ProcessLookupError):
                os.kill(seen[0], 0)
            with self.assertRaises(ChildProcessError):
                os.waitpid(seen[0], os.WNOHANG)

    def test_normal_child_is_not_signaled_after_reap(self):
        import benchmark_runner as runner
        import sys
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as tmp:
            with patch.object(runner.os, "killpg", wraps=runner.os.killpg) as killpg:
                result = runner.bounded([sys.executable, "-c", "pass"], Path(tmp), "normal", 1)
            self.assertEqual(result["returncode"], 0)
            killpg.assert_not_called()

    def test_timeout_kills_and_reaps_owned_child(self):
        import benchmark_runner as runner
        import os
        import sys
        self.assertTrue(hasattr(runner, "bounded"), "owned-group timeout helper missing")
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp)
            result = runner.bounded([sys.executable, "-c", "import time; time.sleep(30)"], out, "sleeper", 0.03)
            self.assertTrue(result["timed_out"])
            self.assertLess(result["returncode"], 0)
            with self.assertRaises(ProcessLookupError):
                os.kill(result["pid"], 0)
            with self.assertRaises(ChildProcessError):
                os.waitpid(result["pid"], os.WNOHANG)
        import hashlib
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "timeout"
            run = self.runner(out, "--source-sha256", hashlib.sha256(SOURCE.read_bytes()).hexdigest(), "--blocks", 7, "--timeout", "0.000001")
            self.assertEqual(run.returncode, 2)
            manifest = json.loads((out / "manifest.json").read_text())
            self.assertEqual(manifest["status"], "timeout")
            self.assertIsNone(manifest["analysis"])

    def test_reviewed_local_source_provenance_and_fixed_result(self):
        import hashlib
        digest = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "run"
            run = self.runner(out, "--source-sha256", digest, "--blocks", 7, "--batch", 3)
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            manifest = json.loads((out / "manifest.json").read_text())
            self.assertEqual(manifest["status"], "ok")
            self.assertEqual(manifest["source_sha256"], digest)
            self.assertEqual(manifest["binary_sha256"], hashlib.sha256((out / "benchmark_worker").read_bytes()).hexdigest())
            self.assertEqual(manifest["flags"], FLAGS)
            self.assertTrue(manifest["compiler_version"])
            self.assertEqual(manifest["worker_version"], "scalar-batch-v1")
            self.assertEqual(manifest["analysis"]["whole_phase"]["blocks"], 7)
            self.assertEqual(manifest["worker_sha256"], hashlib.sha256((out / "worker.jsonl").read_bytes()).hexdigest())
            for invalid in ["0" * 64, "not-a-hash"]:
                refused = self.runner(Path(tmp) / "refused", "--source-sha256", invalid, "--blocks", 1)
                self.assertEqual(refused.returncode, 2)
                self.assertFalse((Path(tmp) / "refused").exists())


if __name__ == "__main__":
    unittest.main(verbosity=2)

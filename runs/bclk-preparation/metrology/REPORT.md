# E2 metrology evidence — preparation only

## Verified outcomes

- `python scripts/checks_benchmark_metrology.py`: **16 tests passed**, `final-suite.log` (10.736 s). Fifteen incremental RED→GREEN behavior cycles are retained as `01-*` through `15-*`; the additional wait-exception regression covers the already-green timeout `finally`, without a claimed extra RED cycle.
- Compiled scalar worker, 7 blocks / batches 3,3,1: correct independent-reference result; measured phase **0.000062870 s wall**, **0.000061692 s thread CPU**.
- Duration smoke, requested **0.005 s**, batch 4: **468 correct blocks**, **0.005019542 s wall**, **0.004993997 s thread CPU**. These tiny unpinned, unguarded software smoke checks are not stock/OC benchmarks and should not be compared for a performance conclusion.
- Injected calculation error: runner exit 2, worker exit 3, `worker_failed`, no successful analysis.
- Forced runner timeout: exit 2, `timeout`, killed/reaped child, no successful analysis.
- Exact worker-boundary subwindow accepted; a one-nanosecond partial-boundary change rejected. External frequency telemetry remains explicitly unaligned.
- Disassembly of the exact saved binary's `scalar_block` shows the intended integer shifts/XOR loop and no AVX instructions in that function. No claim about background processes or library internals follows.
- Real historical worker log: five phases, **35x 128843.29555962463 blocks/s**, **36x 108455.26683862337 blocks/s**, **-15.823895711800018%** whole-phase change. Missing thread time/aligned intervals prevent causal explanation or valid joining to settled frequency summaries.

## Commands and files

`invocations.json` preserves the exact runner and window-selection commands and exit codes. In addition:

```sh
python scripts/checks_benchmark_metrology.py
python scripts/analyze_performance.py runs/ucode38-two-cpu-CYK6ii17/live.jsonl.worker.log --labels stock-before,30x,35x,36x,stock-after --compare 35x 36x
objdump -d --disassemble=scalar_block runs/bclk-preparation/metrology/fixed-smoke/benchmark_worker
```

For each numbered development cycle, RED ran the named new test via `python scripts/checks_benchmark_metrology.py Class.test_name`; GREEN ran the whole then-current scoped suite. The recorded logs name the tests. Cycle 06 saved the full expected rejection failures rather than truncating the evidence file.

Primary evidence:

- `final-suite.log`, numbered RED/GREEN logs.
- `fixed-smoke/manifest.json`, `duration-smoke/manifest.json`: exact source/binary/worker/toolchain hashes, commands, version, flags, wall/thread summaries and accounting.
- `injected-smoke/`, `timeout-smoke/`: negative artifacts, no fabricated successful rows.
- `aligned-smoke.json`, `partial-window-refusal.json`.
- `historical-analysis.json`, with immutable input SHA-256 `32acb7a3094982bbb25bd59312766fd28f19f8b10f8cb5367f6e37cda7f02d81`.
- `scalar-disassembly.log`, `invocations.json`, `sanitization.json`, `evidence-manifest.json`.

The worker hash approved for these runs is `33b0da3425cf30df6aaf88ffed722a792beb4f40a18eca1b419b8404cbbd9c06`. The unchanged historical `scripts/verified_worker.c` is `15130d91bbf529a2705457eac5009b43f8473dd1f44023d7e07c61c6b743a246`. Base HEAD is `f7172db755203ec42dbb600f7bca80eeec7c4541`; new code is staged, **not committed**.

New traceback logs replace the local home path with `<HOME>`; `sanitization.json` records pre/post hashes and the exact transformation. Historical data and measured numeric values were not edited. Saved binaries remain local artifacts and are not staged; their exact hashes and source snapshots are included. No private inventory, serials, boot UUIDs or firmware dumps were collected.

## Accounting and limits

For the fixed smoke invocation, runner wall span **1584088 ns**, runner CPU **312622 ns**, worker phase **62870 ns**, outside-workload wall residual **1521218 ns**. The residual is not collector interference: it includes process launch/setup/output/wait/cleanup. `collector_interference_pct` is null. No <1% assertion is made.

The worker supports only fixed `1..4096` blocks, batches `1..256`, or duration `0.001..0.25` s, with 65536 buffered samples and a 2 s native alarm. Runner worker timeout is at most 2 s (compile/version have separate 10/2 s deadlines). Actual positive smoke duration requests were only 0.005 s; failed parser regression cases briefly exercised 0.005 s and `0x1p-8` during RED before their grammar was tightened. Work was sequential and no hardware/policy/device operation was used. Timeout/exception test children only slept; no stress/OC test occurred.

**G2 remains BLOCKED.** Missing: independently validated BCLK timebase, external telemetry alignment, task perf counters, stock profile/affinity/safety gates, controlled collector A/B overhead and repeatability, historical causal diagnosis, durable live-run integration and long-duration/gaming coverage. Read `docs/benchmark-protocol.md` for the exact data contract and remaining E2 work.

# E2 metrology preparation — scalar toolchain v1

**Status: working software preparation, G2 BLOCKED.** This toolchain does not authorize or implement an OC/BCLK test. It neither verifies stock state nor establishes safe target affinity, thermal state, topology, microcode, or recovery. The saved executions are tiny ordinary unpinned CPU smoke checks, not target-machine benchmarks. Historical workers, controllers and archived results remain unchanged.

## Components and trust boundary

- `scripts/benchmark_worker.c`: the known scalar 32-bit xorshift computation, 4096 steps per block from seed `0x12345678`. Each block is compared with `4142101520`; mismatch emits `computation_error` and exits 3 without a success summary. The independent reference in `scripts/checks_benchmark_metrology.py` operates on arrays of bits over GF(2), not the native shift implementation. It validates the constant and actual compiled output. This is a limited computational check, not general CPU/RAM stability coverage.
- `scripts/benchmark_runner.py`: only compiles its sibling source, with a mandatory explicit reviewed source SHA-256, fixed GCC-compatible flags and no arbitrary executable/source/compiler CLI override. It copies the exact approved bytes into an exclusive output directory before compiling. The hash gate is an integrity check, not an automatic code review: do not approve unknown bytes by blindly substituting their newly calculated hash.
- `scripts/analyze_performance.py`: offline strict JSONL validation, whole-phase and optional exact-boundary worker-window throughput, historical limitations and optional historical relative comparison. It never derives MHz or causal diagnoses from throughput.

The compiler is the locally installed `cc` resolved through PATH; use a trusted PATH/toolchain. Manifests record its resolved executable, version text and hash, source/binary/worker-log hashes, flags, runner/analyzer hashes, Python version, kernel and architecture. They intentionally omit hostname, serial numbers, boot UUID and private inventory. This is not a hermetic build or attestation of compiler subprograms/libraries. Keep scripts and the exclusive output directory unchanged during a run; the tool is not hardened against a malicious concurrent local writer.

## Limits and invocations

Linux/x86-64, Python standard library and a GCC-compatible `cc` are required. No installation is performed. Flags:

```text
-std=c11 -O2 -Wall -Wextra -Werror -fno-tree-vectorize
-fno-tree-slp-vectorize -mno-avx -mno-avx2
```

Worker CLI (argument order is intentionally fixed):

```text
benchmark_worker --blocks N --batch B [--inject-error]
benchmark_worker --seconds DECIMAL --batch B [--inject-error]
```

- Fixed work: `1..4096` blocks. Batches: `1..256` blocks, final fixed-work batch may be shorter.
- Duration: plain decimal `0.001..0.25` seconds. Duration is checked between batches, so completion may overshoot by one batch plus scheduling/observation delays. This is not an exact stop-time guarantee.
- Buffer: at most 65536 batch records. Exhaustion fails rather than silently dropping records. Output is emitted **after** the measured phase, so a crash/timeout may lose all buffered samples. Logs/manifests are not fsync-backed safety journals.
- Worker has a 2-second `alarm` covering work and output. Runner worker deadline is `(0,2]` seconds, default 2; compiler deadline 10 seconds; compiler-version deadline 2 seconds. These are separate deadlines, not a 2-second end-to-end build limit.
- Runner defaults: 7 blocks, batches of 3. `--seconds` and `--blocks` are mutually exclusive. `--inject-error` is a test-only corruption switch, not a hardware fault injection.
- Worker exits: 0 complete/verified, 2 invalid arguments, 3 computation mismatch, 4 observation/allocation/output failure; alarm termination is a signal exit. Runner/analyzer return 2 on refused/invalid/failed runs. Inspect manifest status, not just a file's existence.

Reviewed worker SHA-256 for this version:

```text
33b0da3425cf30df6aaf88ffed722a792beb4f40a18eca1b419b8404cbbd9c06
```

Actual smoke command (already executed; an existing output directory is refused, not overwritten):

```sh
python scripts/benchmark_runner.py \
  --out runs/bclk-preparation/metrology/fixed-smoke \
  --source-sha256 33b0da3425cf30df6aaf88ffed722a792beb4f40a18eca1b419b8404cbbd9c06 \
  --blocks 7 --batch 3
python scripts/checks_benchmark_metrology.py
```

Other exact invocations and exit codes are in `runs/bclk-preparation/metrology/invocations.json`. Each smoke directory contains the source snapshot, compiler outputs, local binary, worker JSONL/stderr and manifest. Binary files are local build artifacts, not staged for publication; their hashes and bounded hot-loop disassembly are retained as text evidence.

No subprocess loads are parallelized. The runner has no device/MSR/PCI/MEI/I2C access, affinity/governor/hotplug writes, privilege adjustment, `perf`, `turbostat`, firmware, boot or service commands. It is **not** the live safety supervisor: no thermal or stock-state guard is implemented here.

## Timing/count contract and alignment

Every `batch` has sequence number, positive verified block count, checked result and integer nanosecond start/end values for `CLOCK_MONOTONIC` and `CLOCK_THREAD_CPUTIME_ID`. The final `summary` carries total blocks, sample count, version/mode and starting/ending CPU plus observed affinity masks. These are observations, not affinity changes. Matching endpoint masks/CPU does **not** prove no intermediate migration or policy change.

The measured phase starts after allocation/initial affinity observation, and ends after final affinity/CPU observation. Batch boundaries are contiguous independently in each clock. Two clock reads cannot be atomic: initial wall precedes initial thread read; endpoints read thread then wall. The small read skew, timing calls, checking, loop bookkeeping and buffer writes are not removed from the measured intervals. On small smoke samples they matter. The wall/thread clocks are distinct accounting APIs, **not demonstrated independent physical time references**.

`whole_phase` reports `blocks / wall_seconds` and `blocks / thread_seconds` over the complete measured phase. The optional selection is:

```text
python scripts/analyze_performance.py worker.jsonl --window START_NS END_NS --clock CLOCK_MONOTONIC
```

Both bounds must coincide exactly with contiguous **worker batch** bounds. The selected thread interval comes from the same records. Partial batches, outside/empty/reversed intervals, unknown clock conversion and historical window alignment are refused; no prorating, interpolation, hidden warmup removal or silent trimming. `settled_window` is a schema label for caller-selected bounds, not proof that the system settled. Output explicitly says `caller_selected_not_independently_confirmed` and `external_telemetry_aligned: false`.

**External frequency/telemetry joining is not implemented.** The CLI accepts no raw turbostat timestamps and makes no shared-frequency-window claim. A future adapter needs trustworthy same-boot/clock provenance, complete collector interval bounds and exactly shared windows; receipt timestamps and phase labels alone are insufficient. `CLOCK_MONOTONIC_RAW` is deliberately not accepted as interchangeable with MONOTONIC.

## Accounting is not collector-interference measurement

Analyzer accounting reconciles summed batch wall/thread durations with whole-phase durations and reports the residual tail. Clock-read count is `2 * sample_count + 4` at the source-code level (not an assertion that every call is a syscall). It does not isolate the incremental cost of calls/checking/buffering.

Runner accounting records worker-invocation wall duration, runner process CPU time during that invocation, reaped child user+system CPU time, and invocation wall time outside the worker's measured phase. This includes launch/setup/output/wait/cleanup; compilation and analysis are excluded. CPU child accounting has its own OS resolution and is not the exact workload thread interval. Python waiting granularity can dominate tiny fixed-work invocations. `collector_interference_pct` remains **null**. None of these residuals equals an A/B throughput loss, and none demonstrates overhead below 1%.

Timeout/exception cleanup kills only the owned process group while the leader remains unreaped, then reaps it. A normally reaped leader is never signaled afterward (PGID reuse hazard). This is not a general descendant supervisor: unexpected detached children, external termination during spawn, SIGKILL, hard hangs, blocked kernel I/O and power loss are not solved. Real-child timeout and injected wait-exception cleanup are tested; this delivery does not claim complete handled-signal recovery. Failed setup leaves an explicit incomplete manifest when output creation succeeded. Disk failure can prevent evidence persistence.

## Historical result, not a new experiment

```sh
python scripts/analyze_performance.py \
  runs/ucode38-two-cpu-CYK6ii17/live.jsonl.worker.log \
  --labels stock-before,30x,35x,36x,stock-after --compare 35x 36x
```

Label order is caller supplied and was checked against the historical `REPORT.md` sequence; the worker log itself has no phase labels. Its exact SHA-256 is recorded in `historical-analysis.json`. Whole-phase 35x: **128843.29555962463 blocks/s**; 36x: **108455.26683862337 blocks/s**; relative change **-15.823895711800018%**. Thread time and absolute per-batch intervals are absent. Therefore no aligned settled throughput, scheduler-share separation or causal clock-stretching explanation can be recovered from that log. Do not compare these whole-phase rates to trimmed frequency summaries as if their windows matched.

## Remaining E2 / G2 blockers

1. Authorized, stock-verified target profile with known CPU/SMT affinity and independent safety supervision; the smoke checks do not provide it.
2. Task/thread `perf stat` integration: supported events, cycles/instructions/task-clock/context switches/migrations, time-enabled/time-running and multiplexing accounting. No unavailable counter is reported as zero.
3. Validated external collector intervals and genuinely shared settled windows, with clock-domain/boot provenance.
4. Controlled stock A/B repetitions: minimal instrumentation, task counters, turbostat, full supervisor; collector CPU, journal latency, other-core activity, overhead and repeatability uncertainty. The proposed 1% goals are unmeasured.
5. Historical anomaly remains bounded as an observed whole-phase regression, not causally explained. A new stock→30x→stock control and any 35x/36x diagnosis require separate authorization.
6. Active/available clocksource, TSC/APERF/MPERF/watchdog investigation and an approved independent timebase validation strategy before BCLK. Neither nominal 100 MHz nor agreement of software clocks validates the changed domain.
7. Durability, full fault/signal handling and integration with the separately owned recovery controller before live hardware use. Long-run stability and gaming validation are outside these tiny limits.

**No claim of <1% overhead, clock stretching, validated BCLK timebase, stable OC or readiness to perform a BCLK write follows from this delivery.**

# Microcode38 ratio probe — offline preparation

Production and test sources are frozen for parent review; no commit or live hardware execution was performed by this implementation subagent.

## Deliverable

- New `scripts/ucode38_ratio_probe.py`: fixed stock3s → control30x5s → candidate35x5s → candidate36x5s → stock3s, one CPU2 scalar correctness-checked worker. Each override restores stock before the next phase.
- New `scripts/checks_ucode38_ratio.py`: 13 tests with synthetic devices, sensors and workloads; one real benign subprocess only prints its signal mask.
- Modified `scripts/controlled_turbo.py`: 17 additions / 7 deletions. Optional explicit snapshot and package-decoder parameters default to the original behavior; extracted private sequence mechanics remain behind the unchanged legacy public candidate whitelist.
- No imported legacy module globals are assigned; legacy CPU/microcode, expected snapshot, ratios and CLI defaults remain unchanged.

The new controller uses the exact existing `mailbox_get01.read_host_identity_ucode38` read-only identity gate (diagnostic boot token, all CPU revisions, DMI, sparse full topology, caller CPU2 affinity). Importing the identity helper never invokes mailbox transport. The CE expectation is exactly `0x20080c3bf2811a00`; other expected fields are unchanged.

Writes are restricted to the semaphore0x1AC and reviewed all-active-count1..14 table values at0x1AD/0x1AE for30/35/36 and stock. Fields15..16 are preserved. There are no mailbox, hotplug, policy, voltage, power-limit or protection writes. Scalar source and binary hashes are enforced before execution and every worker spawn.

Fresh package DTS uses0x1B1[22:16] without treating reserved bit31 as a validity flag. Worker0x19C bit31 validity remains required; package/core cutoff, missing sensor, invalid values, Tjmax103, throttle counter changes and active thermal status remain guarded. Preflight<90C, cutoff>=98C, cooldown<80C, sampled50ms / maximum detected gap100ms and inherited60s alarm/deadline are unchanged.

Journal-before-write, checked staging/activation, finally rollback, signal-masked disable-before-table restoration and full readback reuse the tested machinery. Identity is also rechecked before staging and activation. Independent final snapshot/policy verification runs after workload failure; verification failures return3, including read failures, and retain the original restoration error if a secondary audit fails.

## Real test evidence

`final-summary.json` records **85 original + 13 new = 98 passing tests**. Every suite ran in a separate interpreter. `checks_controlled_safety.py` ran directly (16 selected checks), not through empty discovery. No imported TestCase classes inflate totals.

- `01`–`07` and `09` RED/GREEN logs retain actual failing and passing runs for the vertical implementation slices.
- `08-inherited-safety-coverage.log` records passing characterization checks for reused narrow I/O, partial writes, all handled signals, process ownership and inherited monitor behavior; no artificial RED was manufactured for already-working reused code.
- `final-checks_*.log` are the final isolated regression outputs.
- `dry-run.json` is actual CLI output; `git diff --check` passed.
- Original worker checks compile a temporary binary and run their existing zero-second single-block scalar/SSE2 self-check/error-injection tests. No3s/5s stress worker or privileged hardware operation was run here.

## Invocation

From repository root, safe default (executed during preparation):

```sh
python -B scripts/ucode38_ratio_probe.py --dry-run
```

After parent review and commit only, the separately authorized live invocation is:

```sh
sudo python -B scripts/ucode38_ratio_probe.py --execute --journal runs/ucode38-ratio-20260913/experiment.jsonl
```

The journal and sidecars must be NEW; the shared `/run/lock/xeon-override-stress38.lock` must already exist. No arbitrary ratio/profile/workload/policy options exist, and abbreviated `--execute` is rejected. A completed negative experiment may return0; that is not an overclock claim.

## Frozen source SHA256

- `scripts/controlled_turbo.py`: `c26a0633add9f98e9bfb58caccbf1677db62b358955b759d7967c930c675ae20`
- `scripts/ucode38_ratio_probe.py`: `7597dcf9016aeb670ae5180d3484d17dba3062c857a22aed428bcba1fe6cd961`
- `scripts/checks_ucode38_ratio.py`: `dcf6f46d92199780044e012aeae573ccaa8b962268ae4dab5d1087911b87e1a8`

## Remaining risks / review boundary

- No synthetic test or register readback establishes effective clocks, correctness under sustained load, or physical overclock capability.
- SIGKILL, hard hangs, power loss, blocked I/O and intervening thermal peaks defeat software-only guarantees; no independent hardware watchdog exists. MSR writes may taint the kernel, which restoration does not undo.
- The shared userspace lock cannot exclude firmware/kernel or uncoordinated external writers. Freeze the checkout and worker during a live run: hash-before-spawn does not pin an immutable executable inode against concurrent replacement.
- New code still depends on the existing turbostat parser and inherited Linux telemetry/policy snapshot scope. Effective-clock positive-control evidence must pass before candidates; insufficient samples or telemetry delays abort rather than relaxing guards.
- Parent-owned passive observations and worker-provenance files elsewhere in the run directory were not produced or modified by this subagent. The unrelated untracked `sources/icc-deep-audit.md` was left untouched.

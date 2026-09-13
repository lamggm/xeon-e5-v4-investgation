# Recovery runbook — preparation only

## Scope and authorization

This implements the E1 **ratio-restoration → CPU-reactivation dependency** and
order-independent legacy test reuse. It does not authorize a live ratio, hotplug,
BCLK, mailbox, firmware or boot experiment. No BCLK backend is implemented here.
The software evidence is in [`runs/bclk-preparation/recovery/`](../runs/bclk-preparation/recovery/).

## Recovery certainty contract

Both operational hotplug callers must provide a `RecoveryState` to
`offline_window`; there is no permissive default. The actual entrypoints bind it
to the exact previously validated MSR baseline and a fresh `h.snapshot(msr)`
reader. Tests inject synthetic adapters instead.

1. The existing durable originals/intent journal remains before mutations.
   Identity, address/value allowlists, reduced CPU masks, sensor decoders and
   thermal deadlines are unchanged.
2. Inner override transactions still restore using the reviewed sequence:
   deactivate/read back the semaphore before restoring either table, then audit
   the complete original ratio/control snapshot. The certainty module does **not**
   write registers, replay dumps, retry candidates or implement mailbox rollback.
3. Before reactivating **any** removed CPU, the outer window blocks handled
   signals, closes only its registered owned process pool and independently reads
   the complete ratio/control baseline. Pool-cleanup failure, unreadable state or
   mismatch denies reactivation. A previous successful audit cannot be reused.
4. This also applies when no ratio write occurred: a fresh matching snapshot and
   no remaining owned processes permit restoration after preflight/body/partial
   hotplug failures. No mutation alone is not sufficient if readback is unavailable.
5. Matching clocks yield `CLOCK_RESTORED_VERIFIED`, **not** whole-system success.
   Only then are the original CPU mask and snapshotted policies restored. Each
   entrypoint independently audits clock/control, topology, policies, original
   affinity, identity and extra power/policy state before finishing.
6. `RESTORED_VERIFIED` is emitted only after all those postconditions pass.
   A policy, topology, affinity, identity, extra-snapshot or clock audit failure
   yields `FAILED_UNCERTAIN` with separate flags and errors. An intermediate
   `hotplug_restored` event contains the clock checkpoint and topology/policy
   flags; consult final state, not the event name alone.

`RecoveryState` records `owned_stopped`, `ratios_verified`,
`independent_read_complete`, `topology_restored`, `policies_restored` and
`affinity_restored` separately. BCLK restoration is **not applicable**, not an
unearned true flag. The object is process-local evidence, not a crash-recovery
journal or hardware interlock.

## Errors, logging and signals

- A failed log is not proof of uncertain hardware. If independent final audits
  prove the complete original state, an earlier restoration/log exception remains
  an **abort** (nonzero status), explicitly saying restoration was independently
  verified. It never becomes a successful measurement or permission for another
  candidate.
- Unknown clocks keep removed CPUs offline even if writing the failure journal
  also fails. The original ratio/body error is explicitly retained in the new
  recovery failure and final-audit failure, not only in an implicit traceback.
- A final-audit journal failure cannot replace an uncertain-hardware exception
  with an ordinary I/O error. CLI-level durable-log failures can still prevent a
  final event from being written; inspect available output and do not infer
  restoration merely from an exit code.
- SIGINT/SIGTERM/SIGALRM arriving during recovery are deferred until protected
  readback/hotplug cleanup completes. A pending signal does not downgrade an
  uncertain recovery exception. Other errors/signals remain nonzero aborts.
- The normal/full-topology and microcode-specific identity validators are not
  widened. Package/core DTS semantics and reserved-bit assumptions are untouched.

## If recovery is uncertain in a future authorized window

1. Stop the experiment; do not run another candidate or manually broaden the
   online CPU mask as routine cleanup. The controller attempts to stop only its
   owned process groups and intentionally leaves the reduced mask in place.
2. Retain the original journal, failure output and known-good baselines. Record
   which individual postconditions are known versus unavailable; logging loss
   must remain explicit. Use the separately approved evidence medium and
   off-machine copy procedure for any future BCLK experiment.
3. Escalate to the operator and the **previously approved, platform-specific**
   recovery procedure. This document supplies no automatic reboot, shutdown,
   firmware reset, arbitrary register replay or generic PLL command. Reboot is
   not proof that persistent state returns to stock.
4. Do not resume testing until exact identity and the complete original state
   have been independently re-established under an authorized recovery window.

SIGKILL, hard hangs, power loss, blocked kernel/filesystem I/O, external actors
changing state after a successful read, and hardware/firmware faults defeat or
outlive software recovery. Neither a same-host supervisor nor these tests removes
those limits. Software readback is not effective-clock or stability proof.

## Caller audit

- `ucode38_two_cpu_probe.execute_live` → real `u.run_experiment` →
  `controlled_turbo._run_experiment` → fixed ucode38 override wrapper →
  `controlled_turbo.run_override/restore`; cleanup and the new independent
  reactivation checkpoint run before the outer CPU-online loop.
- `two_core_probe.main` is the other operational hotplug entrypoint. It now uses
  the same mandatory certainty contract and independent final postconditions;
  its original 0x40 identity and four-logical-CPU keep set are preserved.
- `ucode38_ratio_probe`, `controlled_turbo`, `diagnostic_probe`,
  `override_stress38` and `staged_ratio_probe` do not own a CPU-reactivation loop.
  Their register restoration mechanics/allowlists are not rewritten by E1.
- Repository `scripts/` call-site search found only those two operational
  `offline_window` callers/CPU-reactivation loops. Helper tests now provide
  explicit synthetic baselines. Historical `archive/` copies are untouched and
  are not updated operational entrypoints.

## Offline verification

Run from the repository root, without sudo:

```sh
PYTHONDONTWRITEBYTECODE=1 python runs/bclk-preparation/recovery/verify_suites.py
```

The runner executes each `checks_*.py` in its own interpreter, combined discovery,
reverse module order and flattened seeded-random test order. It verifies nonzero
counts and equality of isolated/aggregate totals and writes actual logs, source
hashes and command/status metadata. The previously invisible controlled safety
suite now participates in discovery via `load_tests`; per-test scoped patches
restore `checks_stress38.h`, including teardown/cleanup, and survive flattening.

All device adapters in these tests are synthetic. Existing process tests launch
benign children; the unchanged worker suite builds a temporary binary and runs
zero-duration, one-block correctness checks, not timed stress or a benchmark.
The operational worker source/binary and historical experiment data are unchanged.

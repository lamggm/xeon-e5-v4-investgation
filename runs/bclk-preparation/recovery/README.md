# E1 recovery preparation — execution evidence

**Base:** `f7172db`; branch `prep/bclk-recovery`. No commit created.

## Result

- Reproduced the actual unsafe outer re-online after persistent inner semaphore
  restoration failure through `ucode38_two_cpu_probe.execute_live`, using the real
  experiment/override/restore chain and fake hardware, fake jobs and virtual phase
  time. The original code brought back removed CPUs with the override still active.
- Added an explicit mandatory, freshly verified recovery contract to both actual
  hotplug entrypoints. No clock uncertainty, incomplete owned-process cleanup, or
  unavailable independent read permits CPU reactivation.
- Separated `CLOCK_RESTORED_VERIFIED` from whole-system `RESTORED_VERIFIED`; final
  topology, policies and affinity have their own audited flags. Preserved original
  ratio/body errors across recovery and final-log failures. A proved complete
  restoration plus failed evidence remains an abort, not hardware uncertainty.
- Removed import-time `checks_stress38.h` contamination; compatible safety checks
  are now discoverable and scoped per test, including flattened/reordered suites.
- **Final acceptance: 13 isolated modules, 121 tests in their sum; 121 each in
  combined discovery, reversed module order and seeded flattened shuffle. All
  commands exited 0.** The recovery module contributes 16 top-level test methods
  with adversarial subcases. Its isolation regression also executes a nested
  safety suite; nested execution is not added to the top-level test count.

All hardware responses are explicitly synthetic. Existing tests run benign
signal-mask children and a temporary zero-duration one-block correctness worker;
no timed hardware stress, live hotplug, MSR/device access, BCLK, firmware, services,
sudo or boot experiment was performed. Historical worker source/binary are intact.
BCLK readiness remains **BLOCKED**; these tests are software evidence only.

## Exact RED commands and logs

All commands ran from the worktree root. Each command below was:

```sh
PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=scripts python -m unittest checks_recovery_state.RecoveryTests.TEST_NAME -v > runs/bclk-preparation/recovery/LOG 2>&1
```

Each RED command returned **1** for the behavioral regression indicated:

| Log | TEST_NAME | Observed failure |
|---|---|---|
| `red-01.log` | `test_real_inner_disable_failure_must_not_reonline_from_outer_entry` | CPUs re-online with active override after real inner restoration failure |
| `red-02.log` | `test_safety_suite_import_and_execution_restore_legacy_module` | import replaced shared legacy module global |
| `red-03.log` | `test_legacy_main_also_withholds_online_after_real_restore_failure` | other real hotplug entrypoint bypassed recovery dependency |
| `red-04.log` | `test_failed_final_log_cannot_hide_uncertain_hardware` | final log error replaced uncertain-hardware exception |
| `red-05.log` | `test_final_audit_reports_clock_topology_policy_and_affinity_separately` | final report lacked recovery postconditions |
| `red-06.log`, `red-06b.log` | `test_pending_signal_cannot_replace_uncertain_recovery_failure` | legacy unmask replaced RestoreFailure with signal Abort; first run reported unexpected-exception errors, second used explicit exception-type assertions |
| `red-07.log` | `test_clock_checkpoint_is_not_whole_system_restored` | premature whole-system restored state |
| `red-08.log` | `test_uncertain_recovery_preserves_original_ratio_failure_even_with_log_failure` | original inner ratio failure missing from propagated error |
| `red-09.log` | `test_legacy_entrypoint_finishes_or_fails_each_recovery_postcondition` | legacy final recovery state missing on success/failure |
| `red-10.log` | `test_verified_hardware_with_failed_log_is_not_reported_as_uncertain` | proved restored hardware incorrectly reported as RestoreFailure |

The RED files are genuine captured interpreter output. Absolute worktree/home
path prefixes were subsequently replaced with `<WORKTREE>` / `<HOME>` to redact
workstation identifiers; trailing spaces emitted on unittest subtest headers were
removed for diff hygiene. Assertions, exceptions, counts and timings are unchanged.
No historical output was fabricated or recreated after the fix.

## Exact GREEN and acceptance commands

`green-01.log` used the corresponding RED-01 command, replacing the output name.
`green-02.log` used the corresponding RED-02 command, replacing the output name.
`green-03.log` through `green-08.log` each used:

```sh
PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=scripts python -m unittest checks_recovery_state -v > runs/bclk-preparation/recovery/green-NN.log 2>&1
```

`green-09.log` and `green-10.log` each used:

```sh
PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=scripts python -m unittest checks_recovery_state checks_two_core_probe checks_ucode38_two_cpu -v > runs/bclk-preparation/recovery/green-NN.log 2>&1
```

All GREEN commands returned **0**. `adversarial-01.log` records an intermediate
passing recovery suite; `combined-initial.log` records the first passing combined
suite before the subsequent reporting/signal hardening. They are not final counts.

The complete final acceptance was generated by:

```sh
PYTHONDONTWRITEBYTECODE=1 python runs/bclk-preparation/recovery/verify_suites.py
```

See [`acceptance.json`](acceptance.json) for every exact child argv, exit status,
count, duration, log path, source SHA-256 and shuffle seed (`20260913`). All child
commands receive `PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=scripts` and run at repo root.
The verifier checks count agreement, not just exit status. `acceptance-*.log`
files are the final isolated/combined/reversed/shuffled output. Source hashes in
the manifest describe this prepared source, not historical experiment revisions.

## Limits / handoff

The certainty object is process-local, not durable crash recovery. SIGKILL, power
loss, hard hangs, blocked kernel I/O, external concurrent hardware changes and
firmware persistence remain outside the proof. Register readback is not measured
frequency or stability. A full disk may prevent a final durable event; never infer
hardware recovery solely from process status. No PLL identity, clock tree,
external recovery method or BCLK write path is provided here.

See [`docs/recovery-runbook.md`](../../../docs/recovery-runbook.md) for the contract,
operational caller audit and fail-closed manual escalation. The only operational
CPU-reactivation loops found in `scripts/` are the two modified hotplug controllers.
Thermal/identity/ratio allowlists and archived experiment artifacts were not weakened
or rewritten. Parent review/integration and broader readiness assessment remain.

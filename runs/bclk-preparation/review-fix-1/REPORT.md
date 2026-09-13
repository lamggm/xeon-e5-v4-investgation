# Review fix 1 — final-audit exception classification

## Outcome and scope

Fixed only the concrete logic error in `private/review/verdict.json`. Both final-audit journal exception handlers now use the completed `recovery.state`: anything other than `RESTORED_VERIFIED` remains `RestoreFailure`; independently verified restoration raises `Abort`, preserving both the final journal exception and the original window error in the message, with exception chaining.

Production changes are confined to the exception blocks in `scripts/ucode38_two_cpu_probe.py` and `scripts/two_core_probe.py`. `scripts/checks_recovery_state.py` adds one regression method and the minimal fake-hardware harness extensions needed to inject successive journal failures and invoke the actual microcode38 `main`. No refactor or optional provenance suggestion was implemented.

## Strict RED → GREEN

Before either production edit, `red.log` captured two failing subtests. The legacy `hotplug_restored` logging exception is an unwrapped `OSError`, unlike the microcode38 path; that case already returned 2 but lost the original error when the final journal failed. To also reproduce the legacy historical-`RestoreFailure` classification branch naturally, the test was expanded with `restored` + `final_audit`. No production code had changed at this point.

`red-expanded.log` captures three genuine failures:

- microcode38 `main`, `hotplug_restored` + `final_audit`: status 3 instead of 2.
- legacy `main`, `hotplug_restored` + `final_audit`: original failure/verified-restoration diagnosis lost.
- legacy `main`, `restored` + `final_audit`: status 3 instead of 2.

All cases first prove final audit passed, `RESTORED_VERIFIED`, empty recovery errors, all six postconditions true, and original ratio/topology/policy state. GREEN additionally requires status 2, an abort event retaining both event-specific disk errors, no restoration-failure event, and exit status 2. Failed evidence never becomes a successful measurement.

The unchanged regression passed after the narrow source fix (`green-regression.log`). RED/GREEN JSON records contain exact argv, environment, return code and source/test SHA-256 values.

## Commands and results

All commands ran from `<HOME>/Projects/xeon-e5-v4-investgation`, with `PYTHONPATH=scripts PYTHONDONTWRITEBYTECODE=1`.

```sh
python -m unittest -v checks_recovery_state.RecoveryTests.test_two_failed_journals_after_verified_recovery_abort_both_entrypoints
```

RED: exit 1, one test with three failing subtests after expansion. GREEN: exit 0, one test with all three scenarios passing.

Each affected suite ran in a fresh interpreter using `python -m unittest -v MODULE`:

| Module | Tests | Exit |
|---|---:|---:|
| checks_recovery_state | 17 | 0 |
| checks_two_core_probe | 3 | 0 |
| checks_ucode38_two_cpu | 7 | 0 |
| checks_controlled_turbo | 6 | 0 |
| checks_controlled_safety | 16 | 0 |
| checks_ucode38_ratio | 13 | 0 |
| checks_diagnostic_probe | 4 | 0 |
| **Total** | **66** | **all 0** |

`green-suites.json` records exact executed argv and hashes; individual logs retain full unittest output. Existing suites cover genuine disable/table/readback/cleanup/policy/topology/affinity failures, signals and ordinary restoration.

Additional fake-hardware controls exercised BOTH actual `main` entrypoints with a persistent disable failure plus failed `final_audit` logging: status 3, `FAILED_UNCERTAIN`, no CPU reactivation, active semaphore retained, and both original hardware and journal failures preserved. Exact `python -c` code/argv is in `green-uncertain-controls.json`; output is in the matching log.

`git diff --check -- scripts/checks_recovery_state.py scripts/two_core_probe.py scripts/ucode38_two_cpu_probe.py` exited 0. `fix.patch` is the exact fix-only delta against the parent's original index, not its larger integration diff.

## Preservation and handoff

`baseline.json` captures the starting HEAD, index, status and SHA-256 for existing repository files plus private review artifacts. `prestage-verification.json` verifies that only the three allowed baseline files changed and that the original index was still untouched before staging. Historical review snapshots and old acceptance/evidence were not overwritten. Every new artifact belongs to this directory.

Staging is restricted to these three changed files and new fix evidence; no commit or push. An initial post-stage assertion detected concurrent unrelated index updates after the clean prestage check. All nine updated/new entries exactly match their already-existing baseline worktree contents, and no unrelated worktree file changed (`concurrent-index-updates.json`). Those external staging updates were preserved, never reverted. Final target-blob verification is recorded in `stage-verification.json`. The parent retains full integrated-suite execution and independent re-review. This run used fake MSR/topology/sensors/process adapters, temporary ordinary files and existing offline tests only: no sudo, real device access, live hotplug/ratio workload, BCLK, boot, flash, mailbox or service operations.

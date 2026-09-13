#!/usr/bin/env python3
"""Re-run compatible legacy guards against the CURRENT controlled module.
Synthetic hardware only; the one real child prints its signal mask, no stress.
Injection is scoped to each test, including setUp/tearDown and cleanup.
"""
import unittest
from unittest import mock
import checks_stress38 as legacy
import controlled_turbo as current

SELECTED = {
    legacy.GuardTests: ('test_thermal_guard_boundaries_history_and_deadline',
        'test_decode_package_thermal_invalid_and_active', 'test_cpu_guard_exact_identity_and_topology'),
    legacy.FinalSafetyTests: ('test_real_benign_child_does_not_inherit_blocked_signals',
        'test_ignored_candidate_has_raw_readback_evidence', 'test_sigalrm_during_restore_is_deferred_until_verified',
        'test_sampling_gap_and_sensor_failure_abort', 'test_worker_escalation_is_forbidden',
        'test_execute_as_nonroot_refuses_without_msr'),
    legacy.TransactionTests: ('test_initial_mismatch_or_guard_failure_never_writes',
        'test_journal_failure_before_mutation_never_writes', 'test_restore_failure_loud',
        'test_disable_failure_prevents_table_restore_under_override'),
    legacy.IOTests: ('test_real_msr_adapter_allowlist_and_short_io_synthetic',),
    legacy.RuntimeTests: ('test_cutoff_preserves_abort_sample_before_raising',
        'test_owned_process_pool_cleanup_never_targets_unowned_pid'),
}
class _CurrentModule:
    def run(self, result=None):
        with mock.patch.object(legacy, 'h', current):
            return super().run(result)


def load_tests(loader, tests, pattern):
    # Per-test scope survives flattening/reordering by aggregate runners.
    suite = unittest.TestSuite()
    for cls, names in SELECTED.items():
        scoped = type('Controlled' + cls.__name__, (_CurrentModule, cls), {})
        suite.addTests(scoped(name) for name in names)
    return suite


if __name__ == '__main__':
    unittest.main(verbosity=2)

"""Explicit, readback-based permission to expand CPU topology.

This is not a BCLK backend or reboot mechanism. The reader must cover the exact
reviewed ratio/control baseline; an exception, finally block, or log is not proof.
"""
import controlled_turbo as h
from typing import Any


class RecoveryState:
    def __init__(self, original, reader):
        self.original = original.copy()
        self.reader = reader
        self.pool: Any = None
        self.owned_stopped = True  # No owned processes registered yet.
        self.ratios_verified = False
        self.independent_read_complete = False
        self.topology_restored = False
        self.policies_restored = False
        self.affinity_restored = False
        self.state = 'PREPARED'
        self.errors = []

    def verify_before_reactivation(self):
        """Idempotent process cleanup and a fresh read; never replay registers."""
        self.state = 'RESTORING'
        self.ratios_verified = False
        self.independent_read_complete = False
        self.errors = []
        if self.pool is not None:
            self.owned_stopped = False
            try:
                self.pool.close()
                self.owned_stopped = True
            except BaseException as exc:
                self.errors.append(f'owned-process cleanup: {exc!r}')
        try:
            observed = self.reader()
            self.independent_read_complete = True
            self.ratios_verified = observed == self.original
            if not self.ratios_verified:
                self.errors.append('independent ratio/control snapshot mismatch')
        except BaseException as exc:
            self.errors.append(f'independent ratio/control read: {exc!r}')
        self.state = 'CLOCK_RESTORED_VERIFIED' if self.safe_to_reactivate else 'FAILED_UNCERTAIN'

    def finish(self, errors):
        """Only the entrypoint, after all independent final audits, may finish."""
        self.errors.extend(errors)
        complete = (self.safe_to_reactivate and self.topology_restored and
                    self.policies_restored and self.affinity_restored and not self.errors)
        self.state = 'RESTORED_VERIFIED' if complete else 'FAILED_UNCERTAIN'

    @property
    def safe_to_reactivate(self):
        return self.owned_stopped and self.ratios_verified and self.independent_read_complete

    def report(self):
        return {key: getattr(self, key) for key in (
            'state', 'owned_stopped', 'ratios_verified', 'independent_read_complete',
            'topology_restored', 'policies_restored', 'affinity_restored', 'errors')}

    def require_safe(self, journal, original_error=None):
        self.verify_before_reactivation()
        if not self.safe_to_reactivate:
            message = 'CPU reactivation withheld: ' + '; '.join(self.errors)
            if original_error is not None:
                message += f'; original error: {original_error!r}'
            try:
                journal.log('recovery_uncertain', **self.report(), automatic_reboot=False,
                            original_error=repr(original_error))
            except BaseException as exc:
                message += f'; recovery journal: {exc!r}'
            raise h.RestoreFailure(message)

# GET01 comparison preparation — firmware microcode 0x0B000038

## Historical preparation status: blocked before hardware submission

**Update:** authentication and the authorized single submission were subsequently completed. See [LIVE-RESULT.md](LIVE-RESULT.md) and status.json. The remaining text documents the earlier preparation/blocker, not the current execution state.

User explicitly authorized preparation/validation and one GET01 submission on CPU2, MSR 0x150, request 0x8000000100000000. No SET, clocks, voltage, hotplug, NVRAM or flash.

The boot was verified read-only: dis_ucode_ldr, all 28 logical CPUs online, every CPU at 0x0B000038. Exact DMI/CPU/topology/affinity validation now passes. See readonly-identity.json.

**No mailbox submission was attempted. No result exists under 0x0B000038. Authorization has not been consumed.** Ordinary sudo failed for lack of a terminal/password; an installed KDE ksshaskpass attempt timed out without a password after 180 seconds. No credentials were requested in chat or bypass attempted. No privileged before snapshot or live journal was created.

The root-owned shared experiment lock is absent after reboot. Before eventual execution, authenticate locally, create the absent lock exclusively (do not replace an existing inode), take an independent read-only control/thermal/policy snapshot, commit/tie the controller to its exact revision, then execute once with --firmware-microcode38 and a new exclusive journal. Inspect any journal after interruptions; never blindly retry. Capture independent controls/kernel logs afterward. This document does not schedule any execution.

## Controller validation

- New separate read_host_identity_ucode38 selected by explicit --firmware-microcode38. Legacy ratio/identity validator remains unchanged and still rejects 0x0B000038.
- Transport, query, legacy identity and dry_plan ASTs compared against baseline: unchanged. One consumed-before-pwrite budget, exact request, initial-busy refusal, two response reads, no retry/restore/replay remain intact.
- Initial synthetic fixtures mistakenly assumed contiguous physical core IDs. Live read-only identity refused before any hardware access. Both the previous 0x40 journal and current cpuinfo confirm sparse core IDs 0–6,8–14. Fixtures were corrected first, refusal captured in red-sparse-topology.log, then the new validator corrected to this exact topology.
- Full isolated validation: **85 tests passed**, including 5 new tests and 80 existing tests. Authoritative counts in verified-tests.json. Earlier discovery-only output missed the 16 tests selected by checks_controlled_safety.py's __main__; final validation executes that suite directly. Importing the baseline TestCase initially duplicated 25 tests in new-suite discovery; changed to a module import before final counts.
- Independent review approved the initial scope-preserving diff; the subsequent sparse-ID correction was locally verified against both boot records and the final tests. No claim that the child reviewed the final correction.
- Actual OcInit source hash checked: e2acf6f50a115a4f3855ad4da21f5af8d7481e776d03ffe94f9a1524323b24e4, 9728 bytes. Do not use the corrupted hash from older conversation summaries.

The previous valid result under 0x0B000040 remains payload 0x223, bit8 false. No A/B gate conclusion is available until the authorized new submission actually runs.

# GET01 A/B result — gate unchanged under firmware microcode

The user completed local sudo authentication and instructed execution. Exactly one GET01/domain0 request 0x8000000100000000 was submitted to CPU2 MSR 0x150 using controller commit b7926ecad7aadcb0ae34a7713adea6e1c1c35d8b. The authorization is now consumed: no repeat submission is authorized.

| Boot revision | Completion | Raw payload | Low byte | OcInit bit8 |
|---|---|---|---|---|
| 0x0B000040 (previous) | 0 | 0x00000223 | 35 | false |
| 0x0B000038 (current) | 0 | 0x00000223 | 35 | false |

Current identity was verified before and after: all 28 CPUs online at 0x0B000038, reviewed CPU/DMI/topology and dis_ucode_ldr. Query took one response read; journal contains exactly one intent, one result and successful exit. No SET, fallback, mailbox replay, clocks, voltage, hotplug, flash or NVRAM change was performed.

## Independent after-check

CPU0/CPU2 sampled control MSRs (0xCE,0x194,0x1AC,0x1AD,0x1AE,0x1A2,0x610,0x606,0x19A), CPU identity, all captured per-CPU EPB/governor/min/max policies, thermal throttle counters and HM55 BIOS_CNTL were unchanged across the query. Coretemp maximum at before/after snapshots was 55 C; snapshots are not continuous peak measurements. Fresh CPU2 core DTS was valid and below 90 C in preflight. BIOS_CNTL remained 0x08.

Kernel taint changed 12288 -> 12292 (xor 4): log explicitly records CPU_OUT_OF_SPEC for unrecognized MSR 0x150 WRMSR transport. This is not erased by leaving controls unchanged. The captured kernel interval contains that warning and its documentation link, not a machine-check or thermal fault.

## Additional observation across boots

The initial read-only stock comparison refused because MSR_PLATFORM_INFO (0xCE) was 0x20080c3bf2811a00 instead of the previous boot's 0xa0080c3bf2811a00: only bit63 differs (xor 0x8000000000000000). Both CPU0 and CPU2 agree. Other stock controls matched. The new value was recorded as this boot's read-only baseline; no register or production validator was changed to obtain it. Its meaning remains unclassified, not an OC-unlock claim. Bit28 and the observed OcInit mailbox gate did not change.

## Conclusion and bounds

Skipping the Linux update from 0x38 to 0x40 does not open the tested GET01/OcInit bit8 gate on this platform. This removes that particular update as a sufficient explanation/solution for this gate, not every possible microcode effect, fuse mechanism or physical overclock possibility. No frequency test under 0x38 was authorized or performed in this run, so this is not an effective-clock A/B experiment.

Do not keep the older microcode as a daily setup merely for this negative result: return to the normal Arch Linux entry at a coordinated reboot. No reboot was issued. Prior boot preparation/report files preserve their historical statements; this file supersedes the earlier sudo blocker.

Evidence: before-live.jsonl, get01-live.jsonl, after-live.jsonl, kernel-after.log, comparison.json (hashes and computed checks).

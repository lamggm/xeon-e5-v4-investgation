# Sensitive follow-up scope — firmware microcode ratio-path A/B

User requested deeper investigation, authorized more sensitive work, asked for sudo and instructed execution. Ordinary sudo -v succeeded before preparation. Authorization was narrowed and disclosed to a bounded live ratio-path test, not unrestricted firmware or mailbox experimentation.

Explicit execution authorization recorded privately: `[PRIVATE MESSAGE REDACTED; bounded authorization is described below]`. For this run, "tudo" is explicitly bounded to a window of at most 60 seconds with only CPU0 and CPU2 online, one worker, and the 30x/35x/36x sequence under microcode `0x0B000038`, followed by restoration and verification of all 28 logical CPUs and every snapshotted policy. Abort if active GREENBOT builds, affinities/cpusets, or host state make topology reduction unsafe. This authorization does not include BCLK, voltage, NVRAM, flash, reboot, additional mailbox commands, or physical modification.

Execution blocker recorded before hardware mutation: `sudo -n true` returned `sudo: a password is required`. With no interactive authentication available, no interactive sudo prompt may be attempted and no live experiment may begin under this authorization state.

## Hypothesis

Identical GET01 payloads under 0x0B000038 and 0x0B000040 do not establish identical behavior of the separate MSR0x1AC/0x1AD/0x1AE ratio-override path. A verified positive-control boundary experiment under 0x38 is still missing.

## Fixed live scope

- Exact reviewed E5-2690v4/DMI/sparse topology, 28 online CPUs, microcode38 on all CPUs, diagnostic boot parameter.
- One CPU2 scalar self-checking worker; no hotplug or policy changes.
- Stock -> 30x positive control -> 35x -> 36x -> stock. All enabled active-count fields uniform; fields15/16 preserved.
- Only documented override MSR0x1AC and ratio tables0x1AD/0x1AE writes, with strict values and original restoration between phases.
- Fresh thermal diagnostics, initial temperature below90C, cutoff at98C, 60-second deadline, no escalation if positive control fails.
- Existing shared experiment lock, exclusive fsynced journal, restoration on handled errors/signals and independent before/after audit.
- No new GET01 (previous authorization consumed), other mailbox commands, voltage, power-limit, thermal-protection, BIOS/NVRAM/flash, BCLK/PLL/SMBus writes, or automatic reboot.
- Hard hang/SIGKILL/power loss can defeat software rollback; no hardware watchdog exists. User was informed before preparation. No claim of guaranteed recovery.

## Parallel static work

Review actual IccPlatform/IccOverClocking extracted modules for concrete clock-control paths and unresolved hardware dependencies. Investigate the cross-boot MSR_PLATFORM_INFO bit63 difference without labeling it an unlock. No firmware execution or hardware access by research subagent.

Preparation artifacts and synthetic tests are not live experiment results. A live result must be separately recorded and tied to an exact committed controller revision.

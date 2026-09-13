# ICC executable deep audit — actual mapped firmware

## Result and scope

**These modules implement an ME/HECI ICC interface, not an identified external SMBus PLL driver.** `IccPlatform` has an actual unused-clock power-down path; `IccOverClocking` publishes a callable clock-control protocol with response-dependent gates. Neither its presence nor an enabled setup item establishes that the HM55 hybrid's ME implements the expected service. No local PLL part number, independent CPU clock domain, or unlock was identified.

Only existing files were read and disassembled; public source/PDF bytes were downloaded into analysis memory. No firmware was executed and no hardware, sudo, NVRAM, flash, SMBus, or mailbox operation was performed. This report is the sole intentional file change. Findings below extend, rather than repeat, `pll-firmware-identification.md` and `ocinit-static-audit.md`.

## Evidence identity and offset convention

Project root: `/home/lamggm/Projects/xeon-unlock-investigation`.

Common extracted-volume path under `private/firmware/mapped-rom-read1.bin.dump/`:

`2 5C60F367-A505-419A-859E-2A4FF6CA6FE5/`

For both modules the executable suffix is:

`1 EE4E5898-3914-4259-9D6E-DC7BD79403CF/0 PE32 image section/body.bin`

| Alias / module directory | PE bytes | SHA-256 | Entry RVA / ImageBase |
|---|---:|---|---|
| P: `58 IccPlatform` | 3104 | `8926993299adacd8b7b2f8fbaa60d8498ac03105f0efa132fb3241a39a1d07e1` | `0x3c0` / `0` |
| O: `59 IccOverClocking` | 43840 | `e0d5df1664ddaea2b2f98a3dda625c30fe177f930f372bac563682cdfe2af14e` | `0x280` / `0x10000000` |

All `P+`/`O+` references below are **PE file offsets = RVAs**, verified against section raw/virtual offsets. For O, add ImageBase only when using a disassembler displaying preferred virtual addresses. They are not offsets into the compressed ROM.

UEFIExtract `info.txt` gives compressed FFS locations:

- P: GUID `14257B56-BDA2-4FAF-8E4F-C885DF75583C`, image base offset `0x11b620`, FV-relative offset `0x8b620`, size `0x70d`.
- O: GUID `5BBA83E5-F027-4CA7-BFD0-16358CC9E123`, image base offset `0x11bd30`, FV-relative offset `0x8bd30`, size `0x2cc2`.
- Original `private/firmware/mapped-rom-read1.bin` SHA-256: `d2690fc26a3edb5ab23e7a1d1cc2375e14d3fa0c09290a86eb3eee6eff0473f1`.

Reproduction requires only static `objdump -D -b binary -m i386:x86-64 -M intel --start-address=<function-start> --stop-address=<end> <body.bin>`, plus PE-header inspection. Start on the function boundaries cited here; `.text` contains data as well as instructions.

## 1. Proven backend and exposed executable paths

**O entry `0x280–0x30c`:** locates GUID `cfb33810-6e87-4284-b203-a66abe07f6e8`, saves the interface at `O+0xa5a0`, and installs GUID `8e8cbc58-834c-41e3-b8ca-f00ccf5a717c` with table `O+0x98f0`. Intel's published HECI header identifies the first GUID and the exact method ordering.[1]

The installed table contains 13 function RVAs:

`500, 530, 560, 590, 5c0, 5f0, 620, 650, 680, 6b0, 6d0, 720, 770` (hex).

Examples of reachable getter/setter-shaped pairs:

- `O+0x590 → 0xe60 → 0xc70`: obtains selector-4 data, checks permissions, decodes a clock value.
- `O+0x5c0 → 0xe90`: corresponding update path; passes third argument `1`, checks channel and returned policy, encodes caller frequency into the low 13-bit field.
- `O+0x5f0 → 0x1440`: tries returned selector-2 then selector-3 data.
- `O+0x620 → 0x1520`: corresponding update path with capability checks.

These are behavioral descriptions, **not recovered original function names**. Publishing the table does not execute those operations or prove a setup callback invokes them on this machine. O's DXE dependency expression requires HECI and `b42b8d12-2acb-499a-a920-dd5be6cf09b1`; the latter's semantics were not established.

**Transport `O+0x7500 → 0x3c0`:** allocates/copies a buffer, calls HECI method `+0x40` and requires returned mode zero, then calls method `+0x00` (`SendwACK`) at `O+0x4a2`, with host address `0`, destination address `8`. This is the ICC endpoint, independently matching Coreboot's `MEI_ADDRESS_ICC`.[1][2] The transport is not MSR `0x150`.

No decoded `RDMSR`, `WRMSR`, port `IN`/`OUT`, or `CPUID` instruction was found in O's inspected executable instruction list. Its external indirect calls resolve to Boot Services/HECI and pool management, not an observed SMBus protocol. **This bounds the conclusion to these two modules; it does not exclude a different board driver or what ME does behind HECI.** P also contains chipset MMIO access, discussed below, so “all ICC firmware is passive” would be false.

## 2. Concrete command construction

O's common header builder `0x78a0–0x796f` creates the five-dword ICC header: API version `0x00030000`, command, response/status field initially zero, payload length, reserved zero. The exact layout matches [2]. Do not substitute a newer platform's ICC opcode names merely because its endpoint is also 8.

| O builder | Wire command | Directly observed request construction |
|---|---:|---|
| `0x7970` | `0x06` | Header only, `0x14` bytes. Decoder `0x79a0` expects successful response length `0x20`; returned dword at `+0x14` supplies the version subsequently gated by init. |
| `0x7b50` | `0x07` | `0x18` bytes, selector bytes at `+0x14/+0x15`; init wrapper `0x7620` supplies both zero and consumes capability records. |
| `0x7d80` | `0x08` | Same fixed request dimensions and selector positions; wrapper `0x76a0` supplies a requested selector. Init asks for selector `3`. |
| `0x8000` | `0x09` | Copies a caller-built record to `+0x18`, length from record dword 0 bits `10:0`; byte argument at `+0x14`; total size `0x18 + record_length`. |
| `0x8280` | `0x0a` | Copies a record to `+0x18`, same length extraction; byte argument at `+0x16`. |
| `0x84d0` | `0x0b` | Copies a record to `+0x18`, same length extraction. |

Transport wrappers reside at `0x8770`, `0x8930`, `0x8ab0`, `0x8c60`, `0x8e00`, `0x8fe0`, respectively. The `0x06` response decoder checks command equality, reports response status separately, and checks length before decoding (`O+0x7a61–0x7ac3`). A transport success is not automatically an ICC success.

**Safety-relevant discovery:** API initialization itself is not a standalone passive hardware-ID function. `O+0x5b90` sends `0x06/0x07/0x08`, and reaches `0x5720`, which builds a `0x110`-byte record with bit 13 set and per-channel request flags, then calls `0x7730 → 0x8c60` (command `0x09`). The complete operation semantics of that record and commands `0x09–0x0b` are not established here. Do not invoke the exported API as a supposedly write-free query or equate command `0x09` alone with one universally named SET/GET operation.

## 3. Gates and defaults actually used

### O: service-version and returned-capability gates

`O+0x5b90–0x5e95` implements lazy initialization and an in-use flag (`0xa2a0`), not a CPU OC-unlock check:

- Version returned by command `0x06` must have high word **4 or 5**, low word **0** (`0x5c3a–0x5c7f`); otherwise internal error `0x1012`.
- Accepted version 4.0 sets channel count **8**, version 5.0 sets **2** (`0x5c7f–0x5cd3`). This returned data version is distinct from header API constant `0x30000` and does not establish ME firmware version.
- Capability helper `0x9c0` requires nonzero `(channel_record_dword >> 8) & 0x3fff`; absent support returns `0x101f`.
- Update path `0xe90` rejects out-of-range channels, then requires returned record bit 13 clear and the channel's bit present in a mask (`0xf3b–0xf7b`). Caller SSC-type restrictions are checked against returned channel bits `21:20` (`0xf7b–0xfae`).

Thus an available generic numeric control is insufficient: version, channel existence, capability and record permissions still intervene. No connection from these gates to `MSR_PLATFORM_INFO[63]` was found.

### P: unused-clock shutdown, not CPU frequency selection

`P+0x400` first calls `0x88c` and requires result `2`. That helper reads the dword at the hard-coded base `0x80000000 + 0xb0040`, inspects bits `19:16` and `3:0`, and returns its classification. This resembles ME PCI status at an ECAM address; **its value and address validity on the actual hybrid are not established by disassembly**.

P computes a four-byte policy (`0x61c`) and writes `IccMbpData` under GUID `64192dca-d034-49d2-a6de-65a829eb4c74` (`0x439–0x460`, Runtime Services `SetVariable`, attributes 2, size 4). If that fails, it can install protocol `346b6db3-39a3-400e-81bd-216db5797446` exposing the computation. On suitable UEFI revision it registers ReadyToBoot GUID `7ce88fb3-4bd7-4679-87a8-a8d8dee50d2b` (`0x844`). **The binary itself can write variables when executed; this audit did not execute it.**

ReadyToBoot callback `P+0x720` reads `IntelSetup` (size `0x17cb`) and, specifically, tests **offset `0x12ed == 1`** (`0x796`). IFR identifies this as **ICC Unused Clocks**, default enabled: empty PCI/PCIe-slot clocks are shut off. It is not a BCLK-overclock enable. The callback does not additionally test the UI's `Override ICC Clock Enables` byte `0x12eb` here.

Helper `P+0x4d8` requires byte `+0xb7 == 0x1b` in another platform protocol, then derives enable/mask values using four packed entries at `0x360`: `(0x400000,7), (0x200000,4), (0x800000,5), (0x10000,6)`. It reads chipset/root-port configuration and **writes** a value derived from the RCBA-relative `+0x38b0` register at `0x589` before reading `+0x38b4`. It is not a safe read-only identification routine.

`P+0x8cc` further requires another policy protocol's byte `+1` bit 4 clear, HECI mode zero, and status low nibble zero. It constructs:

`{version=0x30000, command=3, status=0, length=0x0c, reserved=0, enables, mask, no_response=1}`

and sends `0x20` bytes through HECI `SendMsg` (`+0x10`) to host 0 / destination 8 (`0x94b–0x996`). This exactly matches **ICC_SET_CLOCK_ENABLES**, not PLL frequency programming.[2] The callback does not establish successful firmware execution: e.g. it ignores the returned status of `0x4d8` before attempting the transport path.

### MBP-derived policy is not a physical PLL identifier

`P+0x61c` obtains protocol `71a19494-2ab6-4e96-8581-cf34254273fe`. Offsets `+0x4f/+0x50/+0x51/+0x53` have the structural layout of ICC profile count, soft strap, index and register-bundle metadata in [2]. The four-byte result includes profile information and a lock-policy classification. In particular, `P+0x6af–0x714` recognizes bundle constants `0x000d0301`, `0x000d0401`, `0x00047f01`, returning classification 0 for selected patterns, 7 for other bundles, or 1/2 for the zero-count case. IFR labels these policy values Default/Custom/All Locked/All Unlocked. The metadata-layout identification is source-correlated, not a recovered complete original protocol declaration.

**Those constants are register-bundle/address-mask evidence, not vendor/device IDs identifying an ICS chip.** No I²C slave address or local chip identification follows from them.

The existing validated terminal NVAR payload at `private/firmware/mapped-rom-read1.bin.dump/0 8C8CE578-8A3D-4F1C-9935-896185C32DD3/0 NVAR store/1018 IntelSetup/body.bin` has size 6091 and SHA-256 `f3fd6e076ff0707c4580a071c3a0090d9eaae662ee8f1248293248b23cec20e6`. Direct selected-byte reads give `12eb=0`, `12ec=0`, `12ed=1`, `12ef=0`, `130f=0`. These are persisted-image data, **not proof of live dispatch, ME acceptance, or actual post-EOP lock state**. IFR says default EOP policy leaves dynamic registers writable; this describes the option, not a measured service permission.

Parent supplied a separate read-only inventory: efivarfs exists but `IntelSetup-*`, `Icc*`, `ICC*`, `MeSetup-*` names are absent. This audit did not repeat it. Runtime absence does not negate the on-flash IntelSetup evidence, and no blind variable write is justified.

## 4. MSR_PLATFORM_INFO bit 63 on 06_4F

**Intel documents it as reserved, not as an OC capability or lock.**

- Intel SDM Vol. 4 **335592-071US**, October 2019, §2.16 explicitly covers E5/E7 v4 `06_4F`; Table **2-36**, printed **2-249–2-250** (PDF pages **265–266**), gives `MSR_PLATFORM_INFO 0xCE` and **bits `63:48: Reserved`**.[3]
- Cross-check against Intel-hosted combined SDM **325462-084US**, June 2024: Vol. 4 Table **2-36**, printed **2-310–2-311**, PDF pages **4815–4816**, retains **`63:48 Reserved`** for this family.[4]
- Computed exactly: `0xa0080c3bf2811a00 XOR 0x20080c3bf2811a00 = 0x8000000000000000`. Only bit 63 differs. Documented capability bits **28, 29 and 30 are all 1 in both values**.

Conclusion: record a reserved-bit difference between the supplied microcode-40/38 observations. Its implementation meaning and causal origin remain unknown; the comparison alone does not isolate microcode from other reboot-state differences. It does not document OC enable/disable, and does not authorize a write. Do not confuse this with **a different register**, `MSR_TURBO_RATIO_LIMIT3 0x1ac[63]`, whose Broadwell override semantics were already covered in prior work.

## 5. Actionable identification boundary

1. **Do not run these API getters as write-free discovery:** even initialization sends requests, and P's callback writes both chipset state and clock enables. No command or register probing is proposed.
2. An **already captured** `IccMbpData` would be only a four-byte profile/lock-policy summary, not PLL identity. An already captured ME-to-BIOS ICC profile payload could establish bundle metadata; it would still not establish which physical clock outputs feed the CPU. No corresponding runtime variable is currently supplied.
3. The actual-board powered-off marking/photograph and exact routing evidence remain the meaningful next step for external PLL identification. The earlier related-board `932SQ420DGLF` lead is not upgraded by these binaries.
4. Remaining unknowns are explicit: actual local ME ICC service/version/responses, whether the DXE dependencies and platform gates passed on this boot, original names/full semantics of commands `0x06–0x0b`, post-EOP permissions, external PLL identity and clock-net routing. No change to NVRAM, ME image, ICC locks or firmware follows from this audit.

## Supporting sources

[1] Intel HECI protocol source, GUID, method table and mode definitions: <https://raw.githubusercontent.com/intel/efiwrapper/master/drivers/heci/heci_protocol.h>. Retrieved bytes SHA-256 `de326ba5a74596b857d5ac490d9dee0837a931c6a6282fbc2341287a6a16fa96`.

[2] Coreboot Lynx Point source, ICC endpoint/header/clock-enable command and MBP structures: <https://raw.githubusercontent.com/coreboot/coreboot/main/src/southbridge/intel/lynxpoint/me.h>. SHA-256 `6c0ce0d48be677af941336fab35486fe5d4c8bf22ae139dba1f99f7d4734a4df`. Used for exact byte-layout correlation, **not** as HM55 hardware documentation.

[3] Intel SDM 335592-071US, mirrored primary document: <https://kib.kiev.ua/x86docs/Intel/SDMs/335592-071.pdf>. Retrieved SHA-256 `a13b0e7e16c3db741838ee5e3518e44efd63ca1dcd35075f9f059b3213d91993`.

[4] Intel-hosted SDM 325462-084US: <https://cdrdv2-public.intel.com/825743/325462-sdm-vol-1-2abcd-3abcd-4.pdf>. SHA-256 `b0eb1fa3445b26dfa0eca6b8c264f74793367bb1f474988b2e48d2dd32b95662`.

Local IFR corroboration: `private/firmware/Platform-pe32.bin.0.0.en-US.uefi.ifr.txt`, SHA-256 `d36b6dfd34e28b59bad619d3e56aadfead6fa6123bac9e5c79fc9a65ffa554aa`; offsets `0x3a11b` (override), `0x3a14b` (watchdog), `0x3a16c` (unused clocks), `0x3a19d/0x3a1e0` (EOP locks), `0x3a214` (profile).

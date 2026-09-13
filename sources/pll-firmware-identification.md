# X99-P4 V8.2 HM55: PLL identification and offline firmware evidence

## Outcome

**An exact DMI-identity-matching, vendor-hosted BIOS archive was retrieved and inspected without running any firmware or touching host hardware.** Its decompressed SMBIOS template contains `American Megatrends Inc.`, `5.11`, `02/19/2025`, board `X99-P4`, revision `V8.2`. This is stronger evidence than a matching filename. It remains a reference image for **offline analysis only**, not proof that it is byte-identical to this machine’s installed firmware or safe to flash.[66]

**The exact board’s external PLL is still unidentified.** A concrete, photographically legible lead is **ICS `932SQ420DGLF` on a related X99-8D3**, not on a verified X99-P4 V8.2. Its datasheet establishes a shared CPU/SRC/PCI frequency-control domain, making this a meaningful identification target rather than permission to try a clock utility.[84][105][106]

No motherboard schematic or boardview establishing the X99-P4 V8.2 clock nets was found. No BCLK change, SMBus scan/query/write, host firmware dump, hardware read, installation, or Git operation was performed. Downloaded archives were unpacked in memory; no bundled EFI/EXE/BAT/NSH was executed. Only this findings document was intentionally saved.

### Supplied host facts, not remeasured here

- CPU: E5-2690 v4, CPUID `406F1`, loaded microcode `b000040`.
- LPC: Intel HM55 `8086:3b09`, revision `06`; SMBus controller `8086:3b30`.
- DMI: `X99-P4`, `V8.2`, AMI `5.11`, `02/19/2025`.
- Supplied scalar/two-physical-core controls: requested ratios 30/34/35/36 produced approximately 3000/3400/3500/3500 MHz without reported power/thermal flags.

Those PCI IDs and supplied identity define this investigation. **“X99” on the product name is not proof of Wellsburg/X99/C612 hardware.** The multiplier observations do not identify a PLL or establish an isolated CPU BCLK domain.

## 1. Exact firmware source and verification

### Primary download

Vendor-hosted URL, successfully retrieved as a RAR5 archive:

<http://www.angxunmb.com/web/userfiles/download/X99P4V8.2_005_H55_HM55_2025-2-19.rar>

- Archive: **4,356,774 bytes**.
- Archive SHA-256: `59b3001906b96890adcffde4cd52fe86c09a83d4918b4685fbd1e75f14536b51`.
- Firmware member: `X99 P4 V8.2_005_H55_HM55_2025-2-19/EFI/ROM/X99P4005.bin`.
- Firmware size: **16,777,216 bytes**.
- Firmware SHA-256: `e54037684767151b8af265a7ddd69c3502574bd4983f943b61dafca895ea4c67`.
- Raw binary contains: `BIOS Message: X99P4 Ver:005 02/19/2025 11:30:27`.[66]

The hashes were computed over a separate successful retrieval using Python through the terminal, with libarchive reading the RAR in memory. The archive also includes automatic-start/flash-related files; **do not put the entire archive contents on boot media merely to inspect the BIN**.[66]

### Identity verified inside compressed firmware

A valid LZMA-alone stream starts at file offset **`0xB059A8`** in the BIN. It decompresses to **7,671 bytes**, an EFI raw section containing an SMBIOS template. Parsing its first records yielded:[66]

| Template record | Verified string fields |
|---|---|
| Type 0, BIOS | `American Megatrends Inc.`; `5.11`; `02/19/2025` |
| Type 1, system | `INTEL`; `X99-P4`; other fields use `Default string` |
| Type 2, baseboard | `INTEL`; `X99-P4`; `V8.2`; template serial `MB-202502192025` |

The Type 0/1/2 records start at decompressed-section offsets `0x14`, `0x56`, and `0xBB`, respectively. This is a parsed template in a downloaded image, **not the live machine’s SMBIOS and not its measured serial number**. The template’s `INTEL` manufacturer field is likewise not evidence that Intel manufactured the board.[66]

**Match status:** model, revision, AMI version, and BIOS date all match the supplied DMI. `005` is the vendor build identifier; it is not a contradiction of AMI version `5.11`.[66]

**Provenance qualification:** this is an original-looking stock package served by the same manufacturer domain that publishes the V8.2 product and BIOS listings. PC Mehanik independently names the V8.2/HM55/2025-02-19 package as factory firmware.[1][20][66] However, the working origin is HTTP, and no signed release manifest or authenticated vendor signature was verified. Hashes identify the retrieved bytes; they do not independently authenticate the manufacturer. This is a good offline comparison source, not an authorization to flash.

### Discovery and alternative-image traps

| Source/image | Actual result and mismatch status |
|---|---|
| PC Mehanik `X99-P4_V8.2_005_H55_HM55_2025-2-19.rar` | Its page explicitly lists the exact revision/chipset/date and calls it factory BIOS. Download endpoint `/download/1596/` redirected to `/net-dostupa/download-id/1596/` and returned HTML, not an archive. That restricted mirror was not bypassed.[1][34] |
| Manufacturer `X99P4V8.2_005_H55_HM55_2025-2-19.rar` | Exact candidate above. The path was initially inferred from the manufacturer’s naming pattern plus the mirror’s filename, then accepted only after an actual HTTP 200 RAR download, successful extraction, and internal identity validation.[66] |
| Manufacturer `X99P4V9.01_005_H55_HM55_2025-2-19.rar` | Downloaded successfully: 3,717,571-byte archive with a 16,777,216-byte `X99P4005.bin`. Same build message/date, **different revision**: its decompressed Type 2 template says `V9.01`.[40] |
| Manufacturer `X99P4V8.2_004_2024-12-6.rar` | Published in the manufacturer listing and downloaded successfully: 3,718,857-byte archive with a 16,777,216-byte `X99P4004.bin`. Raw build message is `X99P4 Ver:004 12/06/2024 15:43:03`: correct revision family, **older date/build**.[30][41] |
| EletrônicaBR HM55 package | June 2024 repair contribution: the author describes a customer dump modified with “clear me” and another file with GPU incompatibilities. Not an untouched, exact-date 2025-02-19 original. Download requires forum access/credits; not downloaded here.[22] |
| Retro Web HM55/PM55 V8.2 pages | Useful identity/photo leads, but each explicitly reports **no BIOS files and no board documents available**.[2][3] |

Offline byte comparison of the retrieved V8.2 and V9.01 `005` BINs found **829 differing bytes**, confined between `0xB05988` and `0xB05D65` inclusive, around the compressed SMBIOS-template area. Their BINs are **not identical**. This narrow difference is useful for comparison, but does not prove PCB equivalence or crossflash safety.[40][66]

## 2. Firmware already contains concrete offline clock-analysis targets

The exact V8.2 BIN was scanned for valid bounded LZMA-alone streams; 228 streams were successfully decompressed. EFI section headers were walked for the following items to verify their UI names, rather than naming modules merely from random executable strings:[66]

| LZMA stream offset in BIN | Verified content | Why it matters |
|---|---|---|
| `0x902DC8` | EFI UI name `Platform`; decompressed stream length 634,378 bytes | Includes clock-related setup/help strings below. |
| `0x91B6C0` | EFI UI name `IccPlatform`; stream length 3,150 bytes | A specific platform/ICC module for later static call-path analysis. |
| `0x91BD88` | EFI UI name `IccOverClocking`; stream length 43,894 bytes | A specific clock-control module, not just a BIOS-menu screenshot. |

Exact strings recovered from `Platform` include:[66]

- `ICC Clocking Library`
- `ICC Profile`
- `ICC Locks after EOP`
- `BCLK`
- `DMI/PEG Ratio. Sets the DMI/PEG clock divider ratio for use when overclocking BCLK`
- `Override ICC Spread Spectrum Configuration`

**Interpretation:** these provide real files and offsets for subsequent offline IFR extraction and disassembly. They do **not** prove the UI is exposed, that its controls reach an external PLL, that the relevant ME services work on HM55, or that a DMI/PEG strap is functional on this board. Static searches of the raw image plus those decompressed streams did not find ASCII part names matching `932SQ...`, `9LPRS...`, `SLG8SP...`, or the literal `ClockGen`. This limited string search cannot establish that no clock-programming code exists.[66]

A useful next offline question is whether `IccOverClocking`/`IccPlatform` reach a working ME/HECI ICC service, or whether another board-init path programs an external synthesizer. An ICC menu alone is not the answer. Do not transplant Wellsburg ICC assumptions into an HM55 machine.

## 3. Distinguishing the hardware variants

### Manufacturer evidence is more specific than the marketing name

The manufacturer’s V8.2 product page specifies **“Southbridge PM55/HM55 Chipset series”**, LGA2011-3, dual-channel DDR4, six rear USB2.0 ports and four internal USB2.0 ports. Its HTML title confusingly says `X99-P4-V5.0`, while the actual product heading/body says `X99-P4-V8.2`: use the body, images, PCI IDs and firmware template together, not the title alone.[20]

PC Mehanik’s comparison identifies V8.2 HM55/PM55 by the battery below the graphics slot and beside the chipset heatsink; it distinguishes V9.0 H55 with the battery lower in the center. It describes the H55-family variants as having four SATA ports and no native SATA3/USB3, versus other X99-P4 variants based on H81/C612. These are **visual triage cues**, not a substitute for the supplied PCI identity.[1]

Retro Web separately catalogs V8.2 with `BD82HM55` and with `BD82PM55`, and catalogs another X99-P4 V1.0 as Wellsburg/X99 while noting X99/B85/H81/C612 variants. Therefore even “P4 V8.2” alone does not distinguish HM55 from PM55; the supplied LPC ID does.[2][3][14]

**Source inconsistency:** Retro Web’s HM55/PM55 pages list two USB3.x ports, contrary to the manufacturer’s V8.2 USB2.0 specification. Do not interpret a blue connector, a populated USB3-shaped header, or that database field as proof of native USB3.[2][3][20]

### Photos and markings

- **Exact V8.2 manufacturer overview:** <http://www.angxunmb.com/web/userfiles/product/GB/X99-P4-V8.21.jpg>. Visually inspected; no reliable PLL part number could be read from that image. It is useful to locate the battery/clock area, not identify its silicon.[73]
- **Variant comparison image, linked by PC Mehanik:** <https://pcmehanik.ru/wp-content/uploads/2025/09/X99-P4_H55_Family.jpg>. Use its author’s accompanying captions for V8.2 versus V9.0 layout comparison; it is not a circuit diagram.[1]
- **EletrônicaBR’s firsthand HM55 repair report:** locates an external clock generator next to the CMOS battery and contrasts it with its C612 example. That observation is board-specific; “C612 never has an external clock chip” would be an unjustified generalization.[22]
- **Win-Raid post 171 images:** both were inspected, but neither supplied a legible part marking. They establish an inspection area, not an exact PLL.[35][74][75]
- **Important Win-Raid correction:** post 174 initially says the user’s H57 board has a long ICS chip; post 175 explicitly retracts that with “Correction: There’s no ICS.” Post 172’s claim that H57 has native USB3 also should not be used as hardware evidence. The discussion is not a verified HM55 V8.2 netlist.[35]

## 4. Concrete clock-generator lead: ICS 932SQ420DGLF

A Mi899 issue about Huananzhi X99-PD4/related cheap LGA2011-3 boards links a high-resolution **ZSUS X99-8D3** photograph and identifies `932SQ420D`.[84] Independent visual inspection of that photograph found the full main marking **`932SQ420DGLF`**, with an ICS logo, on a long two-sided-lead IC immediately left of the battery holder. A metal-can component marked nearby as `Y3` is below/left. **This is a different DDR3 board, not proof of the chip fitted to this DDR4 P4 V8.2.**[106]

Photo: <https://ae01.alicdn.com/kf/S01caac513c394bb1b3b5547735573167N/ZSUS-X99-8D3-Motherboard-Set-Kit-With-Intel-LGA2011-3-Xeon-E5-2676-V3-CPU-DDR3.jpg>

The same issue contains a conflicting secondhand claim that the IC has nothing to do with CPU base frequency and is only for PCIe signaling.[85] The **chip datasheet** contradicts that as a general description: it calls the device a main Romley server clock synthesizer and specifies four HCSL CPU outputs, driven by a 25-MHz crystal, with CPU outputs of 100 or 133.33 MHz. However, only a board netlist/physical routing can determine which outputs are actually connected on a particular motherboard.[105]

### Datasheet evidence and domain coupling

The original Renesas PDF endpoint was blocked during retrieval. An actual IDT datasheet, **932SQ420D Rev J `010715`**, was downloaded from Datasheet4U and its text extracted successfully:[105]

<https://datasheet4u.com/pdf/902334/932SQ420D.pdf>

- **Page 1:** block diagram shows a common **`CPU_SRC_PCI PLL (SS)`** feeding CPU, SRC and PCI outputs; separate non-spreading PLLs feed NS_SAS/NS_SRC, DOT96/48M and REF14M.[105]
- **Pages 2–4:** 64-TSSOP pinout distinguishes CPU0–CPU3, SRC0–SRC2, NS_SRC, NS_SAS and reference/USB-related outputs. This is the pinout to compare against a physical marking/package **if** `932SQ420DGLF` is confirmed.[105]
- **Page 18:** the CPU/SRC/PCI selection table explicitly couples their frequencies. For example, one row gives CPU 100.00 MHz / SRC 100.00 MHz / PCI 33.33 MHz; another gives CPU 101.30 MHz / SRC 101.30 MHz / PCI 33.77 MHz. These are **datasheet examples, not proposed settings**.[105]
- **Page 19:** non-spreading outputs have a separate margining table, with an explicit warning that operation other than its default entry is not guaranteed.[105]

This supplies a falsifiable next identification branch: **if** the local PLL is this part, changing its CPU/SRC/PCI domain is not a CPU-only frequency operation. Whether that reaches CPU BCLK, PCH DMI, GPU reference or storage clocks depends on the missing board routing. Separate PLL domains inside the IC do not prove that the motherboard uses them to isolate CPU overclocking.

### Other searched models: do not promote them to identifications

`ICS9LPRS502`, `ICS9LPRS365`, and Silego `SLG8SP585V` surfaced in generic CK505/older-platform searches. The SLG8SP585V datasheet index includes an HM55-era `ZY9B` notebook schematic context, not this X99-P4 motherboard.[67] No readable exact-board marking or board-specific schematic tied any of them to V8.2. **The photograph-supported 932SQ420DGLF lead is materially stronger than selecting a random legacy PLL from a utility list.**[84][106]

## 5. Intel evidence: what must be mapped before BCLK work

### CPU-side requirements, specific to E5 v4

Intel datasheet **333809-003US**, Volume One, June 2016, was retrieved from Intel’s public document host.[97]

- Section 2.2.6, printed page 16, says processor core, uncore, QPI, PCIe and DDR4 interface frequencies are generated from `BCLK{0/1}_DP/DN`, through internal PLLs.[97]
- Table 28, printed page 53: **“BCLK0 and BCLK1 run at 100MHz from the same clock source.”** It identifies these as reference inputs to various processor PLLs, including QPI and PCIe.[97]

Thus a CPU-only domain cannot be presumed from the name “BCLK.” This document does not establish a working 125-MHz strap on the HM55 hybrid board.[97]

### PCH-side requirements, specific to 5-series

Intel **322169-003**, June 2010, was retrieved from a datasheet archive and parsed, rather than applying a modern Intel clock-topology page.[101]

- Table 4-1, printed page 113, specifies separate 100-MHz `CLKIN_SATA` and `CLKIN_DMI` references, 14.31818-MHz `REFCLK14IN`, and 96-MHz `CLKIN_DOT96` used to generate USB/SIO and HDA clocks.[101]
- Section 5.29, printed page 274, distinguishes buffered clock-chip operation from clocks supplied by the PCH and lists CK505/platform clock requirements.[101]

**Limitation:** this is a family-level document for original 5-series platforms. Its old processor-clock examples are not the E5-v4 CPU specification, and it is not evidence of how Angxun wired this hybrid. The exact host’s HM55 identity does not map every PCH input to a particular external PLL output.

### Identification gate still open

The remaining physical evidence needed is a sharp, powered-off macro photograph of the **actual board’s** clock area beside the battery, showing full IC marking, package/pin-1, neighboring crystal marking, PCB reference designator, and a wider image tying that crop to the board. A vendor photo of an apparently identical board is insufficient for a definitive assignment.

Once a part is confirmed, an exact-revision schematic/boardview or competent unpowered continuity mapping would need to establish at least:

1. Which outputs feed CPU `BCLK0` and `BCLK1`.
2. Which feed HM55 DMI and SATA references.
3. Which feed the GPU/other PCIe endpoints and any buffers.
4. Whether the 96-MHz/48-MHz and non-spreading domains are separate in the actual wiring.

This is an evidence checklist, **not a recommendation to probe the running machine**. No arbitrary SMBus operations, register addresses, clock writes, pin straps or utility presets are proposed here.

## 6. What the advance does and does not establish

**Established:** an accessible manufacturer-hosted stock reference with internally verified matching DMI fields; exact archive/BIN hashes; concrete compressed module offsets for offline ICC investigation; a real related-board PLL marking; and datasheet evidence that its CPU adjustment domain also affects SRC/PCI.

**Not established:** the PLL fitted to the actual P4 V8.2, its motherboard clock-net topology, functional HM55 ICC services, above-35× multiplier operation, a safe BCLK increase, or suitability of any downloaded image for flashing.

The immediate low-risk advance is therefore **offline analysis of the identified `X99P4005.bin`, especially `IccPlatform`, `IccOverClocking` and the `Platform` forms/callbacks**, while obtaining an actual-board PLL marking. There is now a specific firmware and a photograph-backed clock-chip hypothesis to test, rather than another generic X99 BIOS or blind SMBus experiment.

## Retrieval limitations

The configured web extractor was search-only, so public pages were read with HTTP requests instead. Several search calls failed or returned weak keyword matches; no absence-of-search-result was treated as proof of absence. Renesas/AllDataSheet served 403 challenges; manufacturer datasheet content was instead read from the identified PDF mirror. OldRigRevive’s main P4 page returned a hosting-error page during direct retrieval, so its search snippets were not used as body-level evidence. No forum access restriction was bypassed.

## Sources

[1] https://pcmehanik.ru/parts/mb/2011-3/x99-p4/

[2] https://theretroweb.com/motherboards/s/angxun-angthumb-xlz-x99-p4-v8-2-hm55

[3] https://theretroweb.com/motherboards/s/angxun-angthumb-xlz-x99-p4-v8-2-pm55

[14] https://theretroweb.com/motherboards/s/angxun-angthumb-xlz-x99-p4-v1-0-x99

[20] http://www.angxunmb.com/en/desktop-motherboard/x99-p4-v8-2.html

[22] https://eletronicabr.com/en/topic/364551-bios-x99-p4-hm55-read-the-description/

[30] http://angxunmb.com/biosxiazai/page2/

[34] https://pcmehanik.ru/download/1596/

[35] https://winraid.level1techs.com/t/guide-overclock-bios-mods-for-chinese-x99-mbs/104683.json?page=9

[40] http://angxunmb.com/web/userfiles/download/X99P4V9.01_005_H55_HM55_2025-2-19.rar

[41] http://angxunmb.com/web/userfiles/download/X99P4V8.2_004_2024-12-6.rar

[66] http://www.angxunmb.com/web/userfiles/download/X99P4V8.2_005_H55_HM55_2025-2-19.rar

[67] https://www.datasheetarchive.com/?q=slg8sp585v

[73] http://www.angxunmb.com/web/userfiles/product/GB/X99-P4-V8.21.jpg

[74] https://winraid.level1techs.com/uploads/default/original/3X/f/4/f41fe717e7e0ef8c232c46074eb1814541e97611.jpeg

[75] https://winraid.level1techs.com/uploads/default/original/3X/5/0/506d3ad1d20b69bfe76b0a54e13fb64c756dc411.jpeg

[84] https://github.com/miyconst/Mi899/issues/99#issuecomment-1907997450

[85] https://github.com/miyconst/Mi899/issues/99#issuecomment-1908023382

[97] https://cdrdv2-public.intel.com/333809/xeon-e5-v4-datasheet-vol-1.pdf

[101] https://datasheet.datasheetarchive.com/originals/library/Datasheets-EC1/DSAQ00181611.pdf

[105] https://datasheet4u.com/pdf/902334/932SQ420D.pdf

[106] https://ae01.alicdn.com/kf/S01caac513c394bb1b3b5547735573167N/ZSUS-X99-8D3-Motherboard-Set-Kit-With-Intel-LGA2011-3-Xeon-E5-2676-V3-CPU-DDR3.jpg


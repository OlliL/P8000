# 191 Release: the start disk (UDOS) and its sources

## Status

open (after 190)

## Goal

The WEGA 3.1 start disk (`w31start`, a UDOS disk of 80 cylinders x 2 sides x 16 sectors of 256 bytes) built by a script, as RAW
image and as CopyQM/TeleDisk, byte-identical with the original RAW image for the initial release (as 190). Then, step by
step, every binary file of the disk that is now kept 1:1 in the tree is replaced by a file built from sources here, until the
disk is made from sources only (without the emulator).

## Done when

- `host/floppies/mkstart.py` builds `start.raw` (and `.cqm`, `.td0` with `--convert`); `legacy/followup_start.py` makes the
  initial release byte-identical with `tmp/wega31_disks/w31start.cqm` (as RAW). **Done 2026-12-08** (see Log).
- Every file in the table below that is marked "tree 1:1" has been replaced by a built or checked-in source file, and the
  1:1 copy is deleted from `host/floppies/start/files`.
- Nothing reads `tmp/` at build time (the one-time extractor `extract_start.py` is the only reader of the original).

## Disk and tools

- File system: UDOS NDOS, read and written by `host/tools/udosfs.py` (`write_file` now also takes the places of the sectors, the
  secret flag and descriptor bytes). The 38 sectors of the UDOS system (boot sector with the label `P8000SYS`, loader,
  GET/SAVE package) belong to no file; they are byte-identical with the UDOS system disk `udossys.cqm`: `start/system.bin`.
- `host/floppies/start.csv`: the manifest (directory order, descriptor attributes, dates). `start/files/`: the data of the files,
  1:1 from the original. `WEGA` is stored as `WEGA.koppel` (a case-insensitive file system cannot hold `wega` and `WEGA`).
- `legacy/start/`: layout (where NDOS put every file), 7 left-over sectors, the padding of 2 files; deleted with the follow-up
  script.
- CopyQM/TeleDisk: `dskconv` of libdsk 1.5.22 with the format `p8000udos` (`host/floppies/libdskrc`: 80x2x16x256, first sector 1).
  The `.cqm` has the size of the original and differs from it in the same 8 header bytes as the floppies of 190.

## Files of the disk and what replaces them

All 56 files, grouped by origin (the sizes are those of the original).

### UDOS system (UDOS 3.1, the UDOS of the P8000 8-bit part)

`OS` `NDOS` `ACTIVATE` `CAT` `COPY` `DATE` `DEACTIVATE` `ECHO` `IMAGE` `PAUSE` `PRINT` `RENAME` `SET` `SETLP` `SETFD` `STATUS` `LP` `UPROG`:
byte-identical with the UDOS system disk `udossys.cqm` (the same holds for the 38 system sectors). No sources in the tree.
They stay as 1:1 files; the sensible end state is one UDOS system image (`udossys` as a source of its own, kept as binary)
which the script takes them from. Needed: nothing to build. Open: the owner decides whether they remain binaries.

### Configuration of the disk (UDOS)

| File | Kind | Remark |
|---|---|---|
| `DO` (P, 1024) | UDOS program | differs from `udossys`; no source |
| `DAY` (P, 256) | UDOS program | differs from `udossys`; no source |
| `OS.INIT` (A, 13) | text | `0/DAY` and `0/WEGA` (CR line ends): trivial, can be generated |
| `README` (A, 36120) | text | the start disk's README (German); no source in the tree; keep as text file |

### Built from the tree already (byte-identical with the originals in the install tree)

`boot0.fd` `boot0.rm` `boot0.ud` (`src/cmd/BOOT0`), `boot` (`src/uts/conf`), `sa.cat` `sa.format` `sa.install` `sa.mkfs`
`sa.shipdisk` `sa.timer` `sa.verify` `sa.diags` (`src/cmd/standalone`). These are found in the build result of `make -C src`
(`make install`, `make floppies`) and must be taken from there: delete the 1:1 copies as soon as the script takes them from the
install tree (cheap, first step; same `PREFIX` and `FLOPPIES` as 190).

### Variants of files in the tree

| File | Tree | Difference |
|---|---|---|
| `mfs` (A, 509) | `src/cmd/mfs.sh` | the start disk has the version with `mount /dev/z1`, `/dev/z2` (P8000-compact, second disk) |
| `rc_csh` (A, 1177) | `src/etc/rc_csh` | `fsck` of `rz1`, `rz2`; the clock module lines |
| `checklist` (A, 56) | `src/etc/checklist` | `/dev/rz1`, `/dev/rz2` added |
| `INSTALL` (A, 1840) | none | "Installation der zweiten Platte fuer P8000-compact" (a shell script) |

Needed: put the variants into the tree (e.g. `src/etc/compact/`) as sources and build the disk files from them; the files are
text with CR line ends and an FFH end mark: the script converts. No tool is missing.

### Kernel

`wega` (B, 96628 bytes): a kernel of its own (the root kernel `wega` of the install tree has
97282 bytes and another text size). Needed: find the configuration of `src/uts/conf` that makes it (`make.wega`,
`make.boot`, `conf.c` for the start disk: the `ud` device), check byte identity. Not started.

### Coupling software (Z80, the P8000 8-bit part)

`WEGA` (P, 8192, stored as `WEGA.koppel`): the program that starts WEGA and couples the 8-bit part (putud/getud). Sources are
`UDOS/WEGA/K.*.S` (`K.ACT`, `K.BLK`, `K.BUF`, `K.NEU`, `K.P8000`, `K.PROM`, `K.LINK`, `koppeldoc`) in the repository. Needed: the
UDOS Z80 assembler `U8ASM`/`ASM` and the linker `PLINK` (or `ZLINK`): both are UDOS programs (on `udossys`). Without the
emulator: an assembler for U8ASM syntax and a linker for the PLINK format, written for the host (checked against the `WEGA`
bytes); or the original tools run in an emulator for the Z80 under UDOS (not wanted).

### Firmware (ROM images in UDOS format; sources in `firmware/`)

| Files | Source |
|---|---|
| `MON16_1H/1L/2H/2L_3.1` (P, 4136 each) | `firmware/MON16` (Z8000 monitor 3.1, `makefile`) |
| `MON16_1H/1L/2H/2L_3.1_UDOS` (P, 4096 each) | 4096 bytes each; the origin is not checked yet (probably the same sources) |
| `MON8_1_3.1`, `MON8_2_3.1` (P, 4136) and `MON8_1_3.1_UDOS`, `MON8_2_3.1_UDOS` | `firmware/MON8/K.MON8.S` (Z80 monitor; its header says 3.0), `FW8ASMLINK` |
| `WDC_1_4.2`, `WDC_2_4.2` (P, 4136) and `WDC_1_4.2_UDOS`, `WDC_2_4.2_UDOS` | `firmware/WDC/wdc.firm.s` (version 4.2) |

Needed: the Z8000 assembler of the tree (`as`, the PLZ/ASM tools) for MON16 if the `makefile` uses it, a Z80 assembler (U8ASM
syntax, as above) for MON8 and WDC, and, if the images are made from them, the way the UDOS file is made from a ROM file (the files of 4136 bytes are 40 bytes
longer than the `_UDOS` ones of 4096). Check first whether the sources give exactly these
bytes (the versions on the disk and in `firmware/` may differ).

## Tools to build (summary)

1. Z80 assembler for the UDOS syntax (`U8ASM`, `ASM`; `K.*.S`, `K.MON8.S`, `wdc.firm.s`) and the linker (`PLINK`, `ZLINK`; `K.LINK`,
   `FW8ASMLINK`), as host tools in C or Python, byte-exact against the originals.
2. Z8000 assembler (`as`, `PLZ/ASM`) for `firmware/MON16`: part of the toolchain of the tree (check `makefile`).
3. A tool that writes the descriptor of a UDOS file (`udosfs.py` has it; extend with the entry point and the segment bytes 28H..7FH
   for type P) so that `start.csv` can lose the raw `tail` column.
4. The variants (mfs, rc_csh, checklist, INSTALL) as sources in the tree, and the text conversion (LF to CR, end mark).
5. The kernel configuration of the start disk (`wega`).
6. Finally: remove `legacy/`, the extractor and the 1:1 copies from `start/files` that are built now.

## Log

- 2026-12-08: step 1: `extract_start.py` (one time) wrote `start.csv`, `start/files/` (56 files), `start/system.bin` (38 sectors),
  `legacy/start/`. `mkstart.py` builds the disk, `legacy/followup_start.py` makes it byte-identical (RAW; `.cqm` has the size of
  the original and 8 header bytes of difference as the floppies of 190). `udosfs.py`: `write_file(secret, place, desc_set)`.
  `mkfloppies.convert` takes a format and reads `host/floppies/libdskrc` (`p8000udos`) through a temporary `$HOME/.libdskrc`.

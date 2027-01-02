# cpu/z8000: repeating block instructions take their 11 cycles of overhead only once

> Draft, not to be sent yet (2026-12-29). Built; WEGA (`p8000_16`) and ZEUS (`s8000`) boot and run a row of tests with it, the values below are measured. Open: the review by @OlliL. Then remove this paragraph.

AI disclosure: this change was made with the help of Claude Opus 5.6 (Anthropic).

The repeating block instructions (`ldir`, `cpir`, `inirb`, `otirb`, `trirb` and so on) were charged with the wrong number of cycles.

**What the manual says.** The Zilog product specification "Z8001/2 Z8000 CPU" (April 1985), instruction set summary, p. 418 to 421, gives for n elements:

| Instructions | once | repeating | table in MAME, before | repeating in MAME, before |
|---|---|---|---|---|
| `ini`, `ind`, `outi`, `outd`, the special and the byte forms | 21 | 11 + 10n | 21 | 21n |
| `ldi`, `ldd`, `cpi`, `cpd`, and the byte forms | 20 | 11 + 9n | 11 | 11n |
| `cpsi`, `cpsd`, and the byte forms | 25 | 11 + 14n | 11 | 11n |
| `trib`, `trdb`, `trtib`, `trtdb` | 25 | 11 + 14n | 25 | 25n |

**Why 10 cycles for each element of `inirb`, and not 21.** The two columns of the manual fit together: 21 = 11 + 10 * 1, 20 = 11 + 9 * 1, 25 = 11 + 14 * 1. So the number for the single instruction
is the overhead of 11 cycles and one transfer. When it repeats, the overhead comes once and only the transfer is repeated. The core executes the
instruction again for each element by setting the PC back, and took the full number of the opcode table each time, the overhead included. 512 bytes by `inirb` took
10752 cycles instead of 5131.

**The change.**

- `repeat_block()` sets the PC back, as before, and gives the 11 cycles back. The last pass, which does not go back, keeps them, so n elements take exactly 11 + n * (9, 10 or 14).
  The instruction is still executed element by element, so interrupts between two elements work as before.
- The opcode table had only the overhead, 11, for the instructions `BAxx` and `BBxx`. They now have 20 (`ldi`, `ldd`, `cpi`, `cpd` and their repeating forms, which share the entry) and 25 (`cpsi`, `cpsd`).

Changing the 21 of the table to 10 would not be right: the single instructions do take 21 cycles, and the overhead of the repeating ones would be lost.

**How it was found.** WEGA, the UNIX of the P8000 (Z8001, 4 MHz), reads its hard disk with one `inirb` of 512 bytes for each block. I compared `dd` with 4 KB blocks in MAME
with a real P8000, which has a hard disk emulator without any mechanical delay in the place of the disk (www.pofo.de/P8000/wdcemu.php):

| | MAME before | MAME with this change | real P8000 |
|---|---|---|---|
| raw disk | 139 KB/s | 237 KB/s | 180 KB/s (SD card), 224 KB/s (IDE disk) |
| disk through the buffers of the kernel | 80 KB/s | 104 KB/s | 101 KB/s (SD card), 99 KB/s (IDE disk) |

Samples of the program counter showed 76 % of the time of the raw read in this one instruction. Two more `dd`, on a RAM disk without any disk access, stay near the real machine: 135 KB/s (before 121, real 128) and 100 KB/s (before 95, real 93).

**What is affected.** All drivers with a Z8001 or Z8002: `ldir`, the input and output and the translate instructions get faster, `cpsir`/`cpsdr` and the single
`ldi`, `ldd`, `cpi`, `cpd`, `cpsi`, `cpsd` get slower. I can only test the P8000 and the System 8000. Please check whether others
(Pole Position, Olivetti M20 and M24, Commodore 900, Onyx, WICAT) depend on the old timing.

Not part of this change: the core does not add the cycles of segmented addresses (`ld r,address` takes 9 cycles nonsegmented, 10 with a short and 12 with a long segmented address).

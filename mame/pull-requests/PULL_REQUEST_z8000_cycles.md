# cpu/z8000: repeating block instructions take their 11 cycles of overhead only once

The repeating block instructions (`ldir`, `cpir`, `inirb`, `otirb`, `trirb` and so on) were charged with the wrong number of cycles. The core runs them again for each element and took the full number of the opcode table every time, the overhead included.

## What changed

The Zilog product specification "Z8001/2 Z8000 CPU" (April 1985), p. 418 to 421, gives for n elements:

| Instructions | once | repeating | MAME before |
|---|---|---|---|
| `ini`, `ind`, `outi`, `outd` | 21 | 11 + 10n | 21n |
| `ldi`, `ldd`, `cpi`, `cpd` | 20 | 11 + 9n | 11n |
| `cpsi`, `cpsd` | 25 | 11 + 14n | 11n |
| `trib`, `trdb`, `trtib`, `trtdb` | 25 | 11 + 14n | 25n |

Both columns fit together: the single instruction is the overhead plus one transfer (21 = 11 + 10, 20 = 11 + 9, 25 = 11 + 14). Repeating adds only further transfers, not the overhead again. So 512 bytes by `inirb` take 11 + 10 * 512 = 5131 cycles, MAME took 21 * 512 = 10752.

So the changes made are:
- `repeat_block()` sets the PC back as before and gives the 11 cycles back. Only the last pass keeps them. Interrupts between two elements work as before.
- The opcodes `BAxx` and `BBxx` had only the overhead (11) in the table. They now have 20 and 25.

I found this while compiling WEGA, the UNIX of the P8000 (Z8001, 4 MHz), which reads each disk block with one `inirb` of 512 bytes. `dd` with 4 KB blocks, compared with my real P8000 (it has a hard disk emulator without mechanical delay, www.pofo.de/P8000/wdcemu.php):

| | MAME before | MAME now | real P8000 |
|---|---|---|---|
| raw disk | 139 KB/s | 237 KB/s | 180 KB/s (SD card), 224 KB/s (IDE disk) |
| through the kernel buffers | 80 KB/s | 104 KB/s | 101 KB/s (SD card), 99 KB/s (IDE disk) |

## Side effects

This affects all drivers with a Z8001 or Z8002. I/O, translate and longer `ldir` get faster, `cpsir`/`cpsdr` and the single `ldi`, `ldd`, `cpi`, `cpd`, `cpsi`, `cpsd` get slower.

## Tested

- the cycles of 177 test cases captured by @tpaxia on a real Z8001 (https://github.com/tpaxia/z8000_test), run in MAME with the test machine of that project. This change alters the cycles of 17 of them (`ldi`, `ldd`, `ldir`, `cpi`, `cpir`, `cpsi`, `cpsd`, `cpsir`, `cpsdr`). None of the 17 matched the real chip before, all 17 match exactly now. The I/O and translate instructions are not among them
- registers, flags, memory and I/O of 2946 test cases from the same project: no result got worse
- `dd` on a real P8000, see above
- P8000: a complete native build of the WEGA operating system, more than 24 hours of compiling
- System 8000: a complete native build of the ZEUS operating system, 2 days of compiling
- Olivetti M20: 99 passes of the motherboard test of OliTest, passed with the old and with the new Z8000 core (the new one gets through it faster, 33 instead of 29 passes in 1000 seconds)
- Olivetti M20: a BASIC program that sorts 20 times 300 numbers and adds them up in double precision, all results correct with the old and with the new core
- Olivetti M20: formatting a floppy and copying all files of the PCOS 3.0e disk to it, same disk contents with the old and with the new core except for the volume number, which depends on the time
- Olivetti M20 with the 8086 card: MS-DOS 2.0 boots, sorting, copying, comparing files and a BASIC program give the correct results with the old and with the new core

AI disclosure: this change was made with the help of Claude Opus 5.6.

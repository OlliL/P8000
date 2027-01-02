# cpu/z8000: PC offset wraps at FFFF instead of carrying into the segment

While implementing the P8K port, I found this bug in the Z8000 implementation. P8K works without the fix so I chose to open a seperate PR for this one.

## What changed

The instruction fetch advanced the 32 bit PC with `m_pc += 2`, so an opcode or
operand word at offset FFFE carried into the segment number. Instructions and
multi-byte data cannot cross segment boundaries (U8000 description, 3.4.2), and
the offset of indexed, base and relative addresses already wraps without
touching the segment number in the core (5.5.5, 5.5.7, 5.5.8). Moore's
"Z8000 Handbook" (chapter 2, p. 19) says the same for the PC: past FFFF it wraps
to 0000 with no carry into the segment register. The Z8001/Z8002 CPU manual
(SGS-Thomson edition, p. 66) adds that the segment number does not change when
the program counter is used as a base: relative addresses are located in the same
segment as the instruction. I checked it on a real P8000
(Z8001): an instruction at the last word of a segment is followed by the word at
offset 0 of the same segment, not of the next one.

The fetch now wraps the offset the same way. This also keeps the segment intact
that a Z8001 in non-segmented mode takes from the PC.

The repeating block instructions (`ldir`, `cpir`, `inir`, `otdr`, `trtirb` and so on)
start themselves again with `m_pc -= 4`. After a fetch that wrapped, this would borrow
from the segment, so they now use `addr_sub(m_pc, 4)`, which wraps the offset downwards too
(the fetch uses `addr_add(m_pc, 2)`). I checked it with an `ldir` at the end of a segment on the emulator and on a real P8000
(Z8001): the repeat stays in the segment and copies all words.

## Side effects

This affects all drivers with a Z8001 or Z8002, but only code that runs past the end of a 64 KB segment.

## Tested

- PC wrap at the end of a segment on a real P8000: https://github.com/OlliL/P8000/tree/master/mame/tests/05-z8000-pc-wrap-ffff
- `ldir` at the end of a segment on a real P8000: https://github.com/OlliL/P8000/tree/master/mame/tests/06-z8000-block-instruction-restart
- registers, flags, memory and I/O of 2946 test cases captured on a real Z8001 (https://github.com/tpaxia/z8000_test), run in MAME with the test machine of that project: no result got worse
- P8000: a complete native build of the WEGA operating system, more than 24 hours of compiling
- System 8000: a complete native build of the ZEUS operating system, 2 days of compiling
- Olivetti M20: 99 passes of the motherboard test of OliTest, passed with the old and with the new Z8000 core
- Olivetti M20: a BASIC program that sorts 20 times 300 numbers and adds them up in double precision, all results correct with the old and with the new core
- Olivetti M20: formatting a floppy and copying all files of the PCOS 3.0e disk to it, same disk contents with the old and with the new core except for the volume number, which depends on the time
- Olivetti M20 with the 8086 card: MS-DOS 2.0 boots, sorting, copying, comparing files and a BASIC program give the correct results with the old and with the new core

AI disclosure: this change was made with the help of Claude Sonnet 5.5 and Claude Opus 5.6.

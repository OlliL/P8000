# EPROM images of the P8000

Images of the EPROMs of the P8000, its hard disk controller (WDC), its terminals and keyboards.
The sources of MON8, MON16, the WDC firmware and the terminal firmware are in the directories beside this one.

The CRC in the tables is a CRC-16 over the complete image: polynomial 1021, start value FFFF, not reflected.

## MON8: monitor of the 8-bit part

Two EPROMs of 4 KB each.

| Version | Date | Origin | `MON8_1_…` | CRC | `MON8_2_…` | CRC |
| --- | --- | --- | --- | --- | --- | --- |
| 2.1, 8-bit part only | 05/87 | Enrico Grämer | `2.1_NUR8BIT` | 759D | `2.1_NUR8BIT` | 7BA6 |
| 3.0 | 01/88 | UDOS 3.0 system floppy | `3.0` | 5BF9 | `3.0` | A8D5 |
| 3.1 | 01/89 | floppy for the update from WEGA 3.0 to 3.1 | `3.1` | 3522 | `3.1` | CB96 |
| 3.1, 8-bit part only | 01/89 | | `3.1_NUR8BIT` | 6C71 | `3.1_NUR8BIT` | 6C31 |

"NUR8BIT" means "8-bit only".

The last 8 bytes of the second EPROM hold the CRC of the first EPROM, its complement, the CRC of the second EPROM
without these 8 bytes, and its complement. All four versions agree with it.

## MON16: monitor of the 16-bit part

Four EPROMs of 4 KB each. `H` holds the even addresses, `L` the odd ones; `1` is the lower half (0000-1FFF), `2` the upper half (2000-3FFF).

| Version | Date | Origin | `1L` | `1H` | `2L` | `2H` |
| --- | --- | --- | --- | --- | --- | --- |
| 2.1 | 15.04.1987 | EPROMs 889 383-3 (1L), 889 384-3 (1H), 889 385-3 (2L), 889 386-3 (2H); reports itself as version 2.0 | 0405 | 6E69 | BA14 | 026D |
| 3.0 | 22.01.1988 | UDOS 3.0 system floppy | 63A4 | 07CE | 4FC1 | E6EE |
| 3.1 | 14.04.1989 | floppy for the update from WEGA 3.0 to 3.1 | 9E74 | 6D61 | CBC9 | 566B |
| 3.3 | 01.11.1988 | G. S. Meyer; reports itself as "3.3 - SKS/V2" | 8C11 | DEC3 | D9C6 | D211 |

The files are named `MON16_<EPROM>_<version>`, the table shows the CRCs.

## WDC: firmware of the hard disk controller

Two EPROMs of 4 KB each, `WDC_1_…` and `WDC_2_…`. The number at the end of the version stands for the hard disk, see below.

| Version | Origin | CRC `WDC_1` | CRC `WDC_2` |
| --- | --- | --- | --- |
| 2.4_04 | | 8E81 | B0DA |
| 3.0_01 | UDOS 3.0 system floppy | 2DA7 | 0B08 |
| 3.0_02 | UDOS 3.0 system floppy | 1DD5 | DFDF |
| 3.0_04 | UDOS 3.0 system floppy | 29B2 | 6B15 |
| 3.2_04 | | 7CA9 | 4FAB |
| 3.2_05 | | 6DD3 | 46EF |
| 3.3_04 | Enrico Grämer | FBB3 | EF92 |
| 3.3_05 | | EB29 | C74A |
| 3.4_04 | from an EPROM floppy of R. Kurth; the second EPROM is not needed | F066 | - |
| 3.4_05 | from an EPROM floppy of R. Kurth; the second EPROM is not needed | 1505 | - |
| 4.0_05 | | 070F | ADA8 |
| 4.2 | floppy for the update from WEGA 3.0 to 3.1 | 2C43 | 5D66 |
| [4.0_04](WDC/selfmade) | made from 4.0_05 with a hex editor; not tested, there is no `sa.format` that works with 4.0 | 3F16 | 62C2 |
| [3.6_05](WDC/nonworking) | does not work, see below | FADA | 22BB |

From 3.0 on the EPROMs contain their own CRCs, as described for MON8 (3.4 has them at the end of its only EPROM).

**3.6_05 is damaged:** data bit 1 is set in every byte of the first EPROM. Its CRC should be E779, it is FADA.
The second EPROM is good.

### Hard disk parameters

Versions up to 4.0 have the parameters of the disk built in.

| Ending | Cylinders | Heads | Start of precompensation | Ramp mode |
| --- | --- | --- | --- | --- |
| _01 | 615 | 4 | 128 | yes |
| _02 | 615 | 8 | 128 | yes |
| _04 | 820 | 6 | 820 | no |
| _05 | 1024 | 5 | 1024 | no |

Where they are (`WDC_2` starts at 1000; words have the low byte first):

| Parameter | 3.0 | 3.2 | 3.3 | 3.4 | 4.0 |
| --- | --- | --- | --- | --- | --- |
| start of precompensation | 00F8 | 00F8 | 00F8 | 00F8 | 011F, 0494, 0B8F |
| heads | 0106, 0129, 02DF, 0802, 082F, 0D34 | 0106, 0129, 02DF, 07E5, 0812, 0D17 | 0106, 0129, 02DF, 07E5, 0812, 0D08 | 0106, 0129, 02DF, 07E5, 0807, 0D01 | 012A, 014D, 051D, 065F, 0973, 0B28, 0B7F |
| cylinders - 1 | 0125 | 0125 | 0125 | 0125 | 0149 |
| start-up time of the drive in seconds | 0153 | 0153 | 0153 | 0153 | 018E |
| cylinders + 1 | 0177 | 0177 | 0177 | 0177 | 0309 |
| cylinders | 0273, 0D2B | 0273, 0D0E | 0273, 0CFF | 0273, 0CF8 | 0652, 098C, 0E69 |
| jump to the ramp mode, 0000 without | 02B0 | 02B0 | 02B0 | 02B0 | 04E7 |

4.0 has the number of cylinders or the start of precompensation also at 0F99, 1007, 1240 and 12F2; which of the two is not known.
The start-up time is 15 seconds, in 3.2_04, 3.3_04 and 3.4_04 it is 23 seconds.

## TERMINAL

### Firmware

| File | Size | CRC | Terminal | Origin | Remark |
| --- | --- | --- | --- | --- | --- |
| `P8T_1_3.1` | 2 KB | 2FE5 | GLE terminal | | |
| `P8T_1_4.1` | 4 KB | 66D7 | type 1 | UDOS 3.0 system floppy | 4 KB variant with VT100 and ADM31; the cursor is a filled block |
| `P8TCVB` | 4 KB | 4650 | type 1 | UDOS 3.1 system floppy | variant of 4.1; the cursor is a blinking filled block |
| `P8TCU` | 4 KB | FE84 | type 1 | UDOS 3.1 system floppy | variant of 4.1; the cursor is an underline |
| `P8TCUB` | 4 KB | DE03 | type 1 | UDOS 3.1 system floppy | variant of 4.1; the cursor is a blinking underline |
| `P8T_1_5.0` | 4 KB | 6C8C | type 2 | | |
| `P8T_1_6.0` | 4 KB | 55F2 | WDOS terminal | | |

`P8T_1_4.1` and its variants report themselves as 4.2 of January 1988.

### Character sets

| File | Size | CRC | Origin | Remark |
| --- | --- | --- | --- | --- |
| `P8TDZS` | 2 KB | D5BC | UDOS 3.1 system floppy | German characters |
| `P8TEZS` | 2 KB | F794 | type 2 terminal, PROM U2616D39 | English characters |
| `P8T_1_6.0_ZG1` | 4 KB | A78C | WDOS terminal | character set 1 |
| `P8T_1_6.0_ZG2` | 4 KB | D557 | WDOS terminal | character set 2 |

## KEYBOARD

| File | Size | CRC | Terminal |
| --- | --- | --- | --- |
| `K801.02` | 2 KB | A761 | GLE and type 1 terminal |
| `K7673.01` | 2 KB | 9738 | type 2 terminal |
| `K7673.09` | 2 KB | 5814 | type 2 terminal |

## EMR: Z8 emulator

P8000 EMR emulator V.9.1.

| File | Size | CRC |
| --- | --- | --- |
| `Ez8mon1.bin` | 4 KB | 7157 |
| `Ez8mon2.bin` | 4 KB | 1184 |

## HDD: EPROMs from the boards of hard disks

| File | Size | CRC | Drive | Board | Label of the EPROM |
| --- | --- | --- | --- | --- | --- |
| `hh1090.bin` | 4 KB | C0FE | Microscience HH-1090 | FAB NO. 710039-003 | |
| `robvs3.bin` | 4 KB | D36B | robotron VS3 | FAB 20520-001 REV D | |
| `st251mlc.bin` | 4 KB | B666 | Seagate ST251 MLC-1 | FAB 20938-300 REV D | ST 251 FA F18F |

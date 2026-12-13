# src/cmd/plz/asm: PLZ/ASM, the assembler /bin/as (plzasm 1.6) and its pass 2 (increment 170, step 3)

Not built yet: the sources are written module by module from the binary and compared with
`host/recon/plzcmp.py ../../../wega31_root/bin/as@LO-HI MODULE.o` (the original range against the object, addresses
masked; the data of each module against its range of the data, where only the words relocated by ld may differ).
PLZ/SYS modules (`.p`) by `plz -c`, PLZ/ASM modules (`.s`) by `as -u`, C by `ccv0` without -O.

## The resident part of /bin/as (0x0000..0x2c6e, the same in /lib/as2 and /lib/asz2)

The link order: the start-up, start.s, asov.c, libc (libc-v19.a), then the PLZ modules (so libc lies in the middle of
the code and of the data).

| Code | Data | Source | State |
|---|---|---|---|
| 0x0000..0x002a | 0x0000 | start-up, crt0 kind zilog (src/lib/libc/nonseg/crt) | as for uimage, plz |
| 0x002a..0x0052 | - | start.s | equal |
| 0x0052..0x01de | 0x0002..0x00aa | asov.c (the overlay loader) | equal but `ld r7,r7; ld r6,r6` (step 5) |
| 0x01de..0x0f6a | 0x00aa..0x01ae | libc-v19.a: printf .. cerror (with execve) | libc.py walk: no gap |
| 0x0f6a..0x1028 | 0x01ae..0x0214 | driver.p (main) | equal |
| 0x1028..0x1624 | 0x0214..0x02a4 | asplzio.p (plzio 810325) | equal |
| 0x1624..0x16f4 | 0x02a4..0x02d0 | io.s | equal |
| - | 0x02d0..0x03d8 | version.s (data only: copyright, SCCS S8K.VERSION.S, the listing head) | equal |
| 0x16f4..0x1960 | 0x03d8..0x0404 | putnum.p | equal |
| - | 0x0404..0x1b14 | symtab.s (data only: the permanent symbol table) | equal |
| 0x1960..0x1eec | 0x1b14..0x1ce0 | cmdline.p | equal |
| - | 0x1ce0..0x3600 | stack.s (data only) | equal |
| 0x1eec..0x2096 | 0x3600..0x394e | files.p | equal |
| 0x2096..0x2c6e | 0x394e.. | not yet (37 procedures) | |

## Not yet

The rest of the resident part, the overlay of pass 1 (0x2c70..0xb568, with the tail module of the link at 0xb564),
the data of as (0x6d00 bytes), the link, pass 2 (as2, asz2 and their d files).

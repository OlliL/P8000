# ttyconfig: the source

`/etc/ttyconfig` of WEGA (SCCS `@[$]ttyconfig.c	1.7  11/18/83 15:15:43 - 87wega3.2`) has no known source;
`src/cmd/ttyconfig.c` is written from the binary and the man page (`ttyconfig(M)`, `mdmctl(2)`): the character devices of
`/dev` with the majors 8 and 23 (the two serial boards) by minor number; `mdmctl` request 0x7413 reads the modem mask of
a board (a long, a bit per line), 0x7414 sets it; `-m`/`-t` PORTS (numbers, ranges, commas) set or clear the bits;
without arguments the ports are listed. Built by ccvm with libc.a. Byte-identical, measured 2026-11-30.

The frames: the register slots of vm (`OLDCC.md`, vm) need 21 more symbol entries in front of the functions than the
headers the code needs give; `<sgtty.h>` and `<utmp.h>` give them (a guess: `<termio.h>`, `<pwd.h>`, `<utmp.h>` fit
too), and `register fd, i` of readdev stands behind `st`. lookup leaves its double loop with `goto found`.
The corpus: `tests.txt` (6 cases; the emulator has no mdmctl: every board reads as missing).

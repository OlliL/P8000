# setlp: the source

`/etc/setlp` of WEGA (SCCS `@[$]setlp.c	1.3  10/25/83 13:56:19 - 87wega3.2`) has no known source; `src/cmd/setlp.c` is
written from the binary: `getopt` "l:w:s:d:", the line printer parameters (`struct lparms` of `<sgtty.h>`) read with
SHOWLPR and written with SETLPR on `dev` (default `/dev/lp`, the first initialized data, in front of the SCCS line).
Built by the shipped cc with libc-v12. Byte-identical, measured 2026-11-30.

Names (main, usage, number) and the order of the locals are guesses that fit the bytes; `'0' <= *p` is the form of the
int compare. The corpus: `tests.txt` (6 cases; the emulator has no /dev/lp).

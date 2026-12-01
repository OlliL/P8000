# shut: the source

`/etc/shut` of WEGA (SCCS `@[$]shut.c	1.6  11/24/82 10:49:09 - 87wega3.2`) has no known source; `src/cmd/shut.c` is
written from the binary and `shut(M)`: it takes the minutes until the shutdown and between the warnings as arguments or
asks for them (on a terminal), sends the warnings to the console and to every terminal of /etc/utmp (a write that hangs
is given up after 60 s: setret, alarm), from the 5 minute mark every minute, and ends with the final warning. Built by
ccv1 with libc-v13 (scanf, doscan 0_3, endopen 0_6 and the other members of shut added, owner 2026-12-01).
Byte-identical, measured 2026-12-01.

Forms the bytes decide: `<setret.h>` (ret_buf, setret, longret) for the timeout of a write; `buf[1024]` for setbuf;
the unused `int j` of broadcast (findings.json). The corpus: `tests.txt` (9 cases; what follows the first warning waits
minutes of real time and is not in it).

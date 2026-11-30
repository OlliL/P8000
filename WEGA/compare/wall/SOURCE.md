# The source of wall

`/etc/wall` of WEGA (SCCS `wall.c 1.1 07/23/82`) is the C program of Version 7 (V7 `cmd/wall.c`); System III and Plexus have
a shell script (`cmd/wall.sh`), System V another C program (with -g). No V7 source lies in `tmp`: `src/cmd/wall.c` was
written from the V7 program as known, with the SCCS line of WEGA; the strings of the binary match it ("Cannot open
/etc/utmp", "Try again", "cannot open %s", `"\07\07\07Broadcast Message ...\n\n"`), and ccv0 with the PLZ order and
libc-v1.a give the bytes of the original (measured 2026-11-30, the first build).

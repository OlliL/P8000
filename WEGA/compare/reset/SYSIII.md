# reset against System III

System III has no `reset.c` (the file of the name in tmp/sys3, `games/trk/reset.s`, is another program; Plexus has the
same). `src/cmd/reset.c` (SCCS line `reset.c 1.3 12/13/83`) is written after the binary: two ioctls on fd 2 around the
defaults of the man page (erase ^h, kill ^x), the forms fitted to the bytes with the shipped cc. Measured 2026-12-05.

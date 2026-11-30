# mount against System III

`/etc/mount` of WEGA against `cmd/mount.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]mount.c	2.3  03/03/83 18:53:42 - 87wega3.2` (the first data of the binary).
- `NMOUNT 40` defined in the source (the param.h of the build has none), and the names of an entry copied up to
  `NAMSIZ` (32, WEGA's mnttab.h) instead of 10.
- The super block is read with `sizeof super` (System III: 512).
- The name of the super block is compared without a leading `/`; the warning prints the whole directory (`<%s>`, System
  III `<%.6s>`); "precede" (System III "preceed").

ccv1 and libc-v6.a (with the stub mount.o behind lseek, owner 2026-11-30) give the bytes of the original.

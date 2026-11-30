# umount against System III

`/etc/umount` of WEGA against `cmd/umount.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]umount.c	2.2  03/03/83 18:54:43 - 87wega3.2` (the first data of the binary).
- `NMOUNT` 40 (System III's mnttab.h: 20): the table read and searched has 40 entries of 70 bytes, as in setmnt.

Everything else is the System III source unchanged: ccv1 and libc-v9.a (with the stub umount.o, owner 2026-11-30) give
the bytes of the original.

# dcheck against System III

`/etc/dcheck` of WEGA. System III has no `dcheck.c` (tmp/sys3); the base is `cmd/dcheck.c` of V7. Measured 2026-11-28.

## WEGA's own

- The SCCS line `static char sccsid[] = "@[$]dcheck.c\t1.1  07/23/82 20:07:23 - 87wega3.2";` stands in the data (SCCS 1.1 07/23/82).

## Forms that follow the bytes, not the V7 text

- The globals after itab in the order nfiles, fi, ilist, nerror, ino, headpr, iaddr, ecount (V7: iaddr, ilist, fi, ino, ecount, headpr, nfiles, nerror): the order of the bss of the original.

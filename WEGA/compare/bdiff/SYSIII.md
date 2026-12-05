# bdiff against System III

`/usr/bin/bdiff` of WEGA against `cmd/sccs/src/bdiff.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]bdiff.c\t2.1  01/26/83 16:57:54 - 87wega3.2` in place of `SCCSID(@(#)bdiff\t5.1)`.
- Linked with comobj (`src/cmd/sccs/lib`, WEGA's changes in the head of its Makefile), libPW-v1.a (xalloc of System III) and libc-v4.a.

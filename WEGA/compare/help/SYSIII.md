# help against System III

`/usr/bin/help` of WEGA against `cmd/sccs/src/help.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]help.c\t2.1 01/26/83 17:08:24 - 87wega3.2 ` in place of `SCCSID(@(#)help\t5.1)`.
- `setret(Fjmp)` for `setjmp(Fjmp)` (WEGA's fatal.h: `ret_buf Fjmp`, libPW fatal: `longret`).
- findprt: `char *q` (System III: `register char *q`).
- Linked with comobj (`src/cmd/sccs/lib`, WEGA's changes in the head of its Makefile), libPW-v1.a (xalloc of System III) and libc-v4.a.

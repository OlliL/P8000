# comb against System III

`/usr/bin/comb` of WEGA against `cmd/sccs/src/comb.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]comb.c\t2.1  01/26/83 17:00:44 - 87wega3.2` in place of `SCCSID(@(#)comb\t5.1)`.
- `setret(Fjmp)` for `setjmp(Fjmp)` (WEGA's fatal.h: `ret_buf Fjmp`, libPW fatal: `longret`).
- Linked with comobj (`src/cmd/sccs/lib`, WEGA's changes in the head of its Makefile), libPW-v1.a (xalloc of System III) and libc-v4.a.

# fsdb against System III

`/etc/fsdb` of WEGA against `cmd/fsdb.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]fsdb.c	3.2  09/01/83 14:32:47 - 87wega3.2`; the stdio.h of the time (not oldv7).
- The banner `"\nWEGA %s assembly\n"` with ASSEM `"T/S"` (System III: VAX or 11/70 under #ifdef).
- `setret`/`longret` of `<setret.h>` for setjmp/longjmp.
- Only `bp` of main is a register variable (cptr, c, iptr in the frame); the parameter c of putf is no register.
- `uid` reads 2 bytes (`get(2)`); MIN is 14 (the minor device number behind MAJ 13).
- put, length 4: `*(long *)bptr = item` (System III stores one byte).
- `~(long)(char *)ADRMSK` where System III has `~(long)ADRMSK` (the original computes the mask at run time).

ccv1; open: putf (one operand) and the library (compare/fsdb/findings.json).

# fsdb against System III

`/etc/fsdb` of WEGA against `cmd/fsdb.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]fsdb.c	3.2  09/01/83 14:32:47 - 87wega3.2`; the stdio.h of the time (not oldv7).
- The banner `"\nWEGA %s assembly\n"` with ASSEM `"T/S"` (System III: VAX or 11/70 under #ifdef).
- `setret`/`longret` of `<setret.h>` for setjmp/longjmp.
- Only `bp` of main is a register variable (cptr, c, iptr in the frame).
- `uid` reads 2 bytes (`get(2)`); MIN is 14 (the minor device number behind MAJ 13).
- put, length 4: `*(long *)bptr = item` (System III stores one byte).
- `~(long)(char *)ADRMSK` where System III has `~(long)ADRMSK` (the original computes the mask at run time).
- fprnt: maj and min decimal (`%3.3d`), min from `di_addr[2]` (System III: octal, `di_addr[0]`).

ccvm (vm: padded strings, D12) and libc-v8.a, extended by fseek, ungetc, filbuf, setbuf, ctime 0_1, getenv 0_2,
l3 0_2 (ccv1), setret and read (owner 2026-11-30; cc and scc stay identical) give the bytes of the original.

# delta against System III

`/usr/bin/delta` of WEGA against `cmd/sccs/src/delta.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]delta.c\t2.3  01/26/83 17:02:34 - 87wega3.2` in place of `SCCSID(@(#)delta\t5.1)`.
- `setret(Fjmp)` for `setjmp(Fjmp)` (WEGA's fatal.h: `ret_buf Fjmp`, libPW fatal: `longret`).
- `Diffpgm` is `/usr/bin/bdiff` (System III: `bdiff`).
- In the loop that writes the d-file: `fflush(gpkt.p_gout)` behind `fputs` and `if (ferror(gpkt.p_gout)) perror("d_file")` (this links perror and the error list).
- The calls `skipline(line,num_lines)` (System III: undefined, the function is `skiplines`) call `skiplines`; the name is not in the binary (guess).
- Linked with comobj (`src/cmd/sccs/lib`, WEGA's changes in the head of its Makefile), libPW-v1.a (xalloc of System III) and libc-v4.a.

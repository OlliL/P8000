# setmnt against System III

`/etc/setmnt` of WEGA against `cmd/setmnt.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]setmnt.c	2.2  03/03/83 18:55:22 - 87wega3.2` (the first data of the binary).
- `NMOUNT` 40 (System III 20): the bss holds 40 entries of 70 bytes.
- The error of creat: `fprintf(stderr, "/etc/mnttab: cannot create")` (without a newline) instead of
  `write(2, "creat error\n", 12)`; that links printf and `_doprnt` in.
- The end of the input: `exit(0)` (System III `exit(1)`).

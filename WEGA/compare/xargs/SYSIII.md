# xargs against System III

`/usr/bin/xargs` of WEGA against `cmd/xargs.c` (2.1) of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]xargs.c\t2.2  01/24/83 21:02:07 - 87wega3.2.` (the first data of the binary, with the point); the SCCSID 2.1 of System III stays in main.
- cat: the form of libPW (`src/lib/libPW/cat.c`, nonsegmented): dest and five sources in registers, copied to `regs[5]`, then `_cat` walks them and the stack arguments. Its sccsid `@(#)cat 1.1` is not in the original. xindex stays as in System III.

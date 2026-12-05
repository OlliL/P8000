# unpack against System III

`/usr/bin/unpack` of WEGA against `cmd/unpack.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]unpack.c\t2.1  07/28/82 15:41:51 - 87wega3.2` (the first data of the binary).
- setjmp.h is setret.h, env `int env[9]` (18 bytes in the original), as in pcat; the code that uses it (COMPATABILITY) is not compiled.

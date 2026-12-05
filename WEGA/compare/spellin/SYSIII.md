# spellin against System III

`/usr/bin/spellin` of WEGA against `cmd/spell/spellin.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]spellin.c\t1.1  07/23/82 22:12:58 - 87wega3.2` (the first data of the binary); the version string `@(#)spell.src 1.4` of System III is not in it.
- The messages are `fprintf(stderr, "...")` with the text in place; System III writes the char arrays errmsg1, errmsg2 with fwrite.

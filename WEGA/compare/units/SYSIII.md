# units against System III

`/usr/bin/units` of WEGA against `cmd/units.c` of System III. Measured 2026-12-05 (the strings and the code of the
original).

## WEGA's own

- The SCCS line `@[$]units.c	2.1  01/14/83 20:29:51 - 87wega3.2` (the first data of the binary).
- The table is `/usr/lib/units` (System III `/usr/lib/unittab`).
- `printf("Initializing the units table\n")` behind `signal(8, fperr)`, before `init()`.
- `get()` is `char` (declared at the top) and ends the input by `feof(inp)` (System III: `int`, `c == EOF`); `c` of
  `init` is `char`, and the copy of the dimensions of a unit without a value counts with another `int` (`t` or `f`:
  the same bytes, a guess).
- `printf("%u units; %u bytes\n\n", ...)` (System III `%l`).

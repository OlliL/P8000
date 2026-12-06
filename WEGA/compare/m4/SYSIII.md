# m4 against System III

`/usr/bin/m4` of WEGA against `cmd/m4/` of System III. Measured 2026-12-06.

## Not the System III source

- System III has the later m4 of four files (m4.c, m4ext.c, m4macs.c, m4y.y); WEGA's has the SCCS lines of `m4.c` and
  `m4y.y` (07/23/82) only, and its strings (`m4: shift not yet implemented`, `m4: no space for alloc`, the names of the
  built-ins in lower case) are those of V7 `cmd/m4/m4.c` and `m4y.y` (the same in 32V). Source: `src/cmd/m4/` from V7.

## WEGA's own (against V7)

- The SCCS lines `@[$]m4.c\t1.1  07/23/82 20:30:59 - 87wega3.2` (in front of the includes) and
  `@[$]m4y.y\t1.1  07/23/82 20:31:11 - 87wega3.2` (in the `%{ %}` block).
- The predefined name `wega` in place of `unix` (`install("wega", eoa)` under `#ifdef unix`).
- Built by ccv0 ($(PLZ), oldv7) with libc-v1; m4y.y by the yacc of WEGA.

## Open

- lookup and yyparse: two places of codgen (`findings.json`).

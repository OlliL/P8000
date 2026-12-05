# tsort against System III

`/usr/bin/tsort` of WEGA against `cmd/tsort.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]tsort.c\t2.1  11/18/83 14:46:01 - 87wega3.2` (System III has none) behind the leading comment; the
  rest is System III unchanged.
- Built by ccvm (crt0 3.2 11/18/83) with the shipped libc; tsort has its own index() (ld: "symbol redefined in
  archive").

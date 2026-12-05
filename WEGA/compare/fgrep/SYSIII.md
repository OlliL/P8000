# fgrep against System III

`/usr/bin/fgrep` of WEGA against `cmd/fgrep.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]fgrep.c\t2.2  11/18/83 13:24:11 - 87wega3.2` (System III has none) in front of the includes.
- The usage test also asks for -e: `(argc <= 0) && !fflag && !eflag`, so `fgrep -e exp` without a file reads the
  standard input (System III printed the usage). Found as the one extra `test` of eflag in main.
- Built by ccvm (crt0 3.2 11/18/83) with the shipped libc.

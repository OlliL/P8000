# wc against System III

`/usr/bin/wc` of WEGA against `cmd/wc.c` of System III. Measured 2026-12-05.

## WEGA's own

- Not the System III source: WEGA's wc is V7's wc.c (unix-history-archive `V7/usr/src/cmd/wc.c`: stdio with fopen and
  getc, "can't open", `"%7ld "` for the words, no usage message) with the SCCS line `@[$]wc.c\t1.1  07/24/82 03:48:45 -
  87wega3.2`. System III reads with open/read into b[512], says "cannot open", exits 2 and has a usage message.

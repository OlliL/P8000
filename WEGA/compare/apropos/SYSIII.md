# apropos against System III

`/usr/bin/apropos` of WEGA: System III has no apropos. Measured 2026-12-06.

## The source

- `usr/src/cmd/apropos.c` of 3BSD (2BSD the same with the Berkeley copyright line; 4BSD has a shell script) with the
  SCCS line of WEGA `@[$]apropos.c\t1.2  11/01/82 08:14:47 - 87wega3.2` in front; the message is spelt "nothing
  appropriate" (Berkeley: "apropriate").
- apropos(): an unreferenced label `st:` in front of calloc: the original loads argv again from the frame (S-REG-RELOAD,
  as whatis of the same day).
- Built by ccv0 ($(PLZ), oldv7), the start-up of 11/82 (crt0 stamp1), libc-v11, byte-identical.

# users against System III

`/usr/bin/users` of WEGA: System III has no users. Measured 2026-12-06.

## The source

- `cmd/users.c` of 4BSD (10/1/80), not of 3BSD: putline ends the name with `temp[NMAX] = 0` (3BSD does not; 4 bytes),
  with the SCCS line of WEGA `@[$]users.c\t1.1  07/24/82 03:41:31 - 87wega3.2` in place of the Berkeley one.
- Built by ccv0 ($(PLZ), oldv7) with libc-v1, byte-identical at the first build.
- The message of a missing utmp is `who: cannot open utmp` (as in 4BSD).

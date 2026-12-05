# cb against System III

`/usr/bin/cb` of WEGA against `cmd/cb.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]cb.c\t2.1  07/23/82 22:19:41 - 87wega3.2` (System III has none) in front of the includes; the rest is
  System III unchanged.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), libc-v1.a; cb has its own puts (ld: "symbol redefined in archive").
- `spflg[..][..]` and `sind[..][..]` (global arrays of arrays): (row + column) + address by OLD_D5G with OLD_D5GR of v0.

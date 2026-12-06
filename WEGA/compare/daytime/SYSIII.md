# daytime against System III

`/usr/bin/daytime` of WEGA: System III has no daytime. Measured 2026-12-06.

## The source

- `src/daytime.c` of 2BSD (the same as 2.9BSD) with the SCCS line of WEGA `@[$]daytime.c\t1.1  07/23/82 23:05:35 - 87wega3.2`
  in front.
- WEGA rounds to five minutes, not to a quarter: twelve entries in quadrants ("five after", "ten after", "20 after",
  "25 after", "25 'til", "20 'til", "10 'til", "5 'til" besides the four of 2BSD), `q = (min+3) / 5`, `q >= 12` the next
  hour, `q > 6` the hour of the "'til".
- `int *t;` stands behind `tv[2]` (the frame of the original: hour, min, q, tv, t).
- Built by ccv0 ($(PLZ), oldv7) with libc-v1, byte-identical.

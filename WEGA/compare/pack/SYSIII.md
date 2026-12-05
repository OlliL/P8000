# pack against System III

`/usr/bin/pack` of WEGA against `cmd/pack.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]pack.c\t2.1  07/28/82 14:45:34 - 87wega3.2` (System III has none) in front of the includes.
- `maskshuff` (not pdp11) in the byte order of the Z8000, `{&mask.c0, &mask.c1, &mask.c2, &mask.c3}`; System III has
  c3 .. c0 there (the order of a little-endian machine). Plexus has the Z8000 order too, but inside the pdp11 branch of
  a broken `#ifdef STOCKIII` nesting.
- Built by ccv0p (07/82; ccv0 gives other long registers and frame sizes in four functions) with the bss in PLZ
  order, libc-v1.a with fltioc 0_5 in front (the real floating point output of `%.1f`, cut from pack), atof, ecvt 0_1,
  pow10 0_1.

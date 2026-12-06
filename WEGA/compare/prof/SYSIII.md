# prof against System III

`/usr/bin/prof` of WEGA (prof.c 1.2 07/24/82) is not the prof of System III but the V7 prof.c (unix-history-archive
V7/usr/src/cmd/prof.c: the static cbuf[350], the heading with two blanks in front of #call, %6ld), adapted to s.out.
Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]prof.c\t1.2  07/24/82 02:33:32 - 87wega3.2` in front of the includes.
- s.out: `struct s_exec` (magic N_MAGIC1 or N_MAGIC3), the symbols at s_segt + s_imsize (+ s_imsize for the relocation
  when not SF_STRIP), `struct s_nlist` entries of type N_CODE (+N_EXT); the addresses are taken as they are (V7 divides by
  sizeof(UNIT)): lowpc, highpc, sn_value and cvalue.
- valcmp compares the unsigned values three-way (V7 returns the difference).
- Built by ccv0p with the bss in PLZ order, libc-v1.a (fltioc 0_5 in front, qsort 0_4).

## Open

- Four floating point places of main (findings.json).

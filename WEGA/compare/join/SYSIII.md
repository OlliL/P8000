# join against System III

`/usr/bin/join` of WEGA against `cmd/join.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]join.c\t2.1  07/24/82 01:00:40 - 87wega3.2` (System III has none); the rest is System III unchanged.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), libc-v1.a.

## Open

- output: `temp = ppi[olistf[i]][olist[i]];` is built otherwise by ccv0 (the product in rr0, the base added as a
  constant); the original has the product in rr2 and the base as the displacement of the load. The line stays in the
  form of System III (owner, 2026-12-05); findings.json.

# eqn against System III

`/usr/bin/eqn` of WEGA. Measured 2026-12-07.

## The source

- `usr/src/cmd/text/eqn.d` of System III (e.y, e.h and 20 C files; its own files, not those of neqn.d: 13 differ) with
  the SCCS lines of WEGA in front, all `1.1  07/23/82`.
- io.c: the line `int notused[] = "@(#) eqn.src 1.2@(#)"` of System III is gone (the data of WEGA have no such text).
- eqn.mk of System III is replaced by a Makefile of WEGA (ccv0, libc-v1.a, `ld -i`: text and data separate, as `-n` of
  eqn.mk; no liby: main and yyerror are in io.c).

## Changes for the bytes

- Only for the shipped build (-DSHIPPED; e.h, glob.c): ebase is `&ebase0[1]`: the shipped cc folds `eht[i]-ebase[i]` to 0
  (host/KNOWLEDGE.md, quirks of /bin/cc; every height would be 0).
- shift.c bshiftb, shift2: `0 - VERT(...)` for `-VERT(...)` (the original has `neg r2; add r2,#0`).

## Open

- Five functions, all codgen (findings.json): funny and shift2 (the pair of a division), paren and move (a parameter
  in its register or from its frame home), setsize (`lda r7,1(r7)`, as neqn). The product of `VERT(n)`,
  `(((n)+1)/3)*3`, in a new pair behind `div rr0` is OLD_D2MO of codgen (not for r1; host/OLDCC.md, D2M).

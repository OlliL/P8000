# neqn against System III

`/usr/bin/neqn` of WEGA. Measured 2026-12-07.

## The source

- `usr/src/cmd/text/neqn.d` of System III (e.y, e.h and 20 C files) with the SCCS lines of WEGA in front, all
  `1.1  07/23/82`. V7, 32V, 4BSD and 4.1cBSD have the same files (sqrt.c `=+` in V7).
- pile.c of the System III tree here is not the source (the file holds a manual page): taken from V7 neqn.
- io.c: the line `int notused[] = "@(#) neqn.src 1.3@(#)"` of System III is gone (the data of WEGA have no such text).
- neqn.mk of System III is replaced by a Makefile of WEGA (ccv0, libc-v1.a, `ld -i`: text and data separate, as `-n` of
  neqn.mk; no liby: main and yyerror are in io.c).

## Changes for the bytes

- Only for the shipped build (-DSHIPPED; e.h, glob.c): ebase is `&ebase0[1]`: the shipped cc folds `eht[i]-ebase[i]` to 0
  (host/KNOWLEDGE.md, quirks of /bin/cc; every height would be 0).

## Open

- integral, setsize: two places of codgen (findings.json), 4 bytes each. (move: OLD_D2MO of codgen, not for r1; host/OLDCC.md.)

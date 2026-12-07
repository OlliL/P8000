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

- `eht[i]-ebase[i]` is written `eht[i]-ebase[i & 0177777]` at its ten places (diacrit, eqnbox, fromto, putout, matrix,
  boverb, lpile, sqrt): every compiler here folds the plain form to 0 (host/KNOWLEDGE.md, quirks of /bin/cc; OLDCC.md
  D65), the original computes it. With the plain form neqn gives every height as 0 (the corpus: 2 of 17).
- io.c setfile: the label `sv:` in front of `svargv = argv` (the original loads argv from its frame home).
- e.y: `#include "bss.c"` in front of e.h (below).

## Open

- integral, setsize: two places of codgen (findings.json), 4 bytes each. (move: OLD_D2MO of codgen, not for r1; host/OLDCC.md.)
- bss.c (a file of WEGA's reconstruction, included by e.y in front of e.h) lists the commons in the order of the original;
  neqn is built without the `-H` of the old cas. `-H` alone gives that order but for `_yyv` (the original has it behind
  `_lp`) and `_keytbl` (behind `_sp`): increment 172, which removes bss.c again.

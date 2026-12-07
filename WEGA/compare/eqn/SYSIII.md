# eqn against System III

`/usr/bin/eqn` of WEGA. Measured 2026-12-07.

## The source

- `usr/src/cmd/text/eqn.d` of System III (e.y, e.h and 20 C files; its own files, not those of neqn.d: 13 differ) with
  the SCCS lines of WEGA in front, all `1.1  07/23/82`.
- io.c: the line `int notused[] = "@(#) eqn.src 1.2@(#)"` of System III is gone (the data of WEGA have no such text).
- eqn.mk of System III is replaced by a Makefile of WEGA (ccv0, libc-v1.a, `ld -i`: text and data separate, as `-n` of
  eqn.mk; no liby: main and yyerror are in io.c).

## Changes for the bytes

- `eht[i]-ebase[i]` is written `eht[i]-ebase[i & 0177777]` at its ten places (diacrit, eqnbox, fromto, putout, matrix,
  boverb, lpile): every compiler here folds the plain form to 0 (host/KNOWLEDGE.md, quirks of /bin/cc; OLDCC.md D65),
  the original computes it; as neqn (compare/neqn/SYSIII.md).
- shift.c bshiftb, shift2: `0 - VERT(...)` for `-VERT(...)` (the original has `neg r2; add r2,#0`).
- io.c setfile: the label `sv:` in front of `svargv = argv` (the original loads argv from its frame home).
- e.y: `#include "bss.c"` in front of e.h. bss.c (a file of WEGA's reconstruction) lists the commons in the order of the
  original; eqn is built without the `-H` of the old cas. The order is that of neqn but for ebase, which lies behind
  rfont here. Increment 172 removes bss.c again.

## Open

- Eight functions, all codgen (findings.json): six places of `VERT(n)`, `(((n)+1)/3)*3`, where the original multiplies
  in a new register pair behind the division (diacrit, funny, setintegral, paren, shift2, text; move of neqn is the
  same), move (a parameter loaded again behind `?:`) and setsize (`lda r7,1(r7)`, as neqn).

# awk against V7

`/usr/bin/awk` of WEGA: the awk of V7 (`usr/src/cmd/awk`), not the later one of System III (that one has `register`
locals in node1 ..., a larger record and other code), built on 03/11/83 with the SCCS lines `1.1  03/11/83 ... -
87wega3.2` (token.c 1.2). Measured 2026-12-07. Sources in `src/cmd/awk`.

## The source

- awk.g.y, awk.lx.l, b.c, main.c, token.c, tran.c, lib.c, run.c, parse.c, proc.c, awk.def, tokenscript of V7 with the SCCS
  lines of WEGA; awk.h (the y.tab.h of awk.g.y) and token.c (made from it by tokenscript) are kept as sources.
- Link order: awk.lx.o b.o main.o token.o tran.o lib.o run.o parse.o proctab.o awk.g.o (V7: awk.g.o first), libm,
  libc-v6 (with popen 0_3 cut from awk and 13 more members, owner 2026-12-07); ccv1 with src/head/oldv7; crt0 3.1
  03/11/83; `ld -i`. proctab.c by proc (cc), whose status is ignored (main without exit).

## Changes of WEGA

- getsval (tran.c): a whole number is printed by `sprintf(s, "%.20ld", (long)vp->fval)`, V7 has `"%.20g", vp->fval`.

## Open

Clusters K1 (scratch registers in relop, assign, instat) and K2 (a frame word of cgotofn) in `findings.json`.

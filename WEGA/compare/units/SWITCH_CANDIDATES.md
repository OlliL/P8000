# units: switch candidates (phase B)

Measured 2026-12-05: the v1l codgen built in a copy (the link line of stage1/stage2: s1p, s1d, s1f, /lib/libc.a) with
switches of v1j added to `OLD_V1L` in oldcc.h, units.c of src/cmd/units compiled by ccv1l, linked as in its Makefile.

| Id | Behaviour | Switch | Witnesses | Status |
|---|---|---|---|---|
| K1 | a double argument of a call is evaluated before the other arguments (`printf("\t/ %e\n", 1./f)`) | `OLD_D69` (v1j) | main | candidate: v1l + D69 makes main exact |
| K2a | a float register compared with memory without the rounding `fld dbl` first (`p->factor == 0.`, `lp->factor != 1.0`) | `OLD_D62` (v1, v1j) | convr, init | candidate: v1l + D62 makes both exact |
| K2b | getflt: `d*10.` left side first into f0, and the result of `getflt()` kept in f0 for `d/getflt()` (ours: the right side first, the result spilled to the frame) | none found (D75, D70, D73, D74 change nothing) | getflt | open; source forms tried: `d*10`, `10.*d`, `(c-'0')`, `d /= getflt()`, `e = getflt(); d/e`, `d/(e = getflt())` |

v1l + D62 + D69: 3 blocks left, all in getflt. units (crt0 01/14/83) is of the day of lex, size, od (v1l); whether D62
and D69 hold for them is not measured (`oldcc.sh matrix ccv1l`): the owner decides on a compiler change.

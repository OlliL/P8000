# 171 Odd source forms: a missing compiler switch, not a bent source

## Status

open (opened 2026-12-06 by the owner; after 169; next since 2026-12-15)

## Goal

Every reconstructed source is read once more for the forms that were bent to make the compiler give the bytes of the
original (`HOWTO_reconstruct.md`: "the odder a form, the less likely it was written"). For each one: the plain form a
programmer of the time would have written, and the rule of the old compiler that gives the original's code from it
(an existing switch extended, else a new one, two witnesses). The source keeps the bent form only where no rule is found,
with the reason in `findings.json`.

## Done when

- Every odd form of the list below has a verdict: plain now (with the switch named), or kept (the reason in
  `findings.json`, the switch candidate in `compare/NAME/SWITCH_CANDIDATES.md`).
- No regression: checkall ALL OK, the models of v0/v0p strictly equal, the bench of v0 not worse, `oldcc.sh matrix` of
  every version touched and `matrix check` clean (`HOWTO_reconstruct.md`, "Evidence rules").
- `host/SYMPTOMS.md`: the remedies that name a bent form point to the switch instead.

## Read first

- `host/HOWTO_reconstruct.md`, "Evidence rules" (the order of the remedies, two witnesses, no regression).
- `host/OLDCC.md`, section 3 (the switches), `host/SYMPTOMS.md` (S-EXPR-ORDER, S-REG-SCRATCH, S-ODD-FORM).

## How to find them

- The notes of `compare/*/findings.json` that name a source form (2026-12-06: 55 notes; most in cas 9, adb 6, gopt 5,
  lint1 5, ps 3; lp, lp_ban, upkeep, csh, scodgen, codgen, ex2.13preserve 2 each).
- In the sources: casts to reach a member or an element by a byte offset (`*(int *)((char *)tab + (j * 10 + 8))`),
  flat indexes of arrays of arrays (`a[0][i*N+j]`, `(tab + g * 5)[k]`), unreferenced labels, `x = (t = e, t)`, a
  statement split only for a register, `while (0)`, `if (!a) ; else`.
- Compare with the source of System III or Plexus where there is one: a form that differs from it without a reason of
  WEGA is a suspect.

## Known

- Arrays of arrays (2026-12-05, increment 169): banner `p->alpha[0][i*pposs+j]` was bent; `p->alpha[i][j]` is plain again
  by OLD_D5G in v0; cb and join need OLD_D5GR and OLD_D2M (OLDCC.md, OLDCC_LOG.md 2026-12-05).
- gopt (vc, the segmented passes; beta2.c, lpinv2.c, reg2.c, live2.c): `BBIT(j, n)` as `*(int *)((char *)betatbl + ((j) *
  10 + 8))`, `PY(i)` as `*(int *)((char *)edges + ((i) * 4 + 2))`, `GF(i, o, t)` as `*(t *)((char *)gnodes + ((i) * 10 +
  (o)))`, the stores `*(int *)((char *)betatbl + (i * 10 + 8)) &= ~4096` (lpinv2): a member of an element of a global
  array of structures by its byte offset. Plain would be `betatbl[j].f`, `edges[i].y`, `gnodes[i].f`: which rule of
  vc gives the original's address arithmetic for them (OLD_D5S has the v0 form "(index*size + member + index) + address";
  SYMPTOMS S-EXPR-ORDER remedy 2 names gopt initlive).
- popt memreg `atoi(&regs[TL + i][len] + 1)` (v0p): tried 2026-12-05 against OLD_D5GR, plain forms do not give it; the
  form is plain enough and stays unless a rule shows up.
- Loop and jump forms against popt (2026-12-08, increment 169; `OLDCC_LOG.md` 2026-12-08):
  - The popt of v1 (`OLD_D20`, `OLD_D52`) was too much for some ccv1 programs: bcheck chkdict, error substitute (ccv1l
    was taken for the file), lint1 chkstr (`goto yes`, SYMPTOMS S-POPT-MOVE remedy 13) are plain by ccv1p (the popt
    of v1r = shipped = v0p). Done.
  - Goto skeletons that were never needed: ld (ccv1, nine) and sld (shipped scc, six) are plain while/for by their
    own compiler; bcheck ask is plain by ccv1 and ccv1p. Done. A skeleton is not a proof of a rule: try the plain loop
    first.
  - The other direction, popt without switches (shipped, v0p, v1r) against the popt of v1 (overlay of /lib/popt with
    the popt of v1, `OLD_D20` alone, `OLD_D52` alone: `tmp/tmp/v1p/pv`, `ovs_*`): man manual (13 plain forms) and str
    chktype (while, for) do not change with any of them. str's original keeps `jpr eq,out; jpr body` at the bottom:
    no popt makes that of a while.
  - Still to check, plain form by the own compiler first, then against the popts v0, v1, `OLD_D20`, `OLD_D52`: make
    lookarch (vm), ttyconfig lookup (vm), dqueuer main and dispatch (vq), upkeep change (v0p: `goto start; do ...
    start: ... while`, "loop not entered at top"), chkout nextcmd and keyword (v0), zmprint phelp (v0), cparse and
    scparse defid, optim, oalloc (v0p; the switches OLD_D20L, OLD_D20C were dropped for these forms, OLDCC_LOG.md),
    codgen and scodgen setbin, argscan, match, optim (v0p), csh main, Dword, execute, donice (v1), cas yylex, jpr and
    gopt clropt, chkcalls (vc), bcheck check (`if (0) { nofile: ... }`: the same by ccv1 and ccv1p).
- vm words of ccvm (2026-12-09, increment 169 G6; OLDCC.md, "vm"): whois (written from the binary) is byte-identical
  only with the cparse entries the original had in front of each function. Plain: five unused headers, the forward
  declarations in front of setstr, `copy(buf, dirname(path))` in oldname. Odd, kept by the owner's decision
  (2026-12-09) until a rule is found: `int unused;` in find, and twelve unused `extern int w0, ..., w11;` in front of
  update (any 12 or more entries in front of any, prefix or update give it; 11 do not). Plain would be no such lines:
  a rule of ccvm that gives the stale words of the cparse heap without the entries (OLD_D1S).

## Steps

1. The list: every note and every grep hit with program, function, form, the plain form; sorted by mechanism (address
   arithmetic, operand order, registers, labels).
2. Per mechanism: the plain form built with the current compilers; what differs, against the switches of OLDCC.md.
3. A rule found: the switch, the witnesses made plain, the checks of "Done when".

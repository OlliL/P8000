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

## Where the findings are kept

Planned with the owner 2026-12-15, nothing of it made yet; the trial (1.0) tests it, then it is adapted before all programs
get it.

- `compare/NAME/findings.json`, per function a list `deviations`, one entry per place that differs from the base (a function
  can have several):

  ```json
  "deviations": [{
    "base": "s1 = str;",
    "ours": "st: s1 = str;",
    "verdict": "suspect",
    "bytes": "ld r1,0(r15) in place of the register",
    "group": "G-PARAM-HOME"
  }]
  ```

  The facts (base, ours, bytes) are entered at once; the group may be missing or provisional, it often shows only at the
  third case. A real change is entered too, with `"verdict": "wega"` and a short reason, so that no place is examined twice.
- `host/ODD_FORMS.md`, built like `SYMPTOMS.md`: a section per group (`G-...`) with the problem, the supposed cause, its
  symptom (`S-...`), what was tried, the status. Not in `SYMPTOMS.md`: a symptom is coarser (S-REG-RELOAD holds several
  groups) and answers "what do I see, what helps"; a group says "this form of the base our compiler does not give, which
  rule is missing" and is a list of work. When a group is solved, its rule goes to `OLDCC.md` and the symptom points to the
  switch.
- A script (the pattern: `host/tools/symptoms.py`): makes the overview from the findings (per group the functions, the
  programs, the independent witnesses, the compiler versions; no number is kept by hand); lists the places without a
  group; merges and splits groups; checks that every place of the diff against the base has an entry (a program is done when
  none is missing); shows the diff with the verdict and the group at each place. The sources carry no remarks about it.

## Steps

Planned with the owner 2026-12-15, not started. The aim of step 1 (owner): as equal to the base source as possible; a `diff`
between the base and the WEGA source shows only the real differences (adaptation to the system, extended or changed
function).

1. [ ] The base of every source, and the differences to it.
   - [ ] 1.0 Trial with five programs (m4, dd, eqn, csh, ls): 1.1 and 1.2 complete. Report: the number of differences per
     outcome of 1.2, what the script did alone, what had to be read, the time. Then the owner decides on cost and benefit
     before anything else is done.
   - [ ] 1.1 The base: a script compares every source with all candidates, per function (a program can be mixed). Our sources
     were mostly copied from System III and look like it for that reason: what counts are the places where the candidates
     differ from each other and the bytes of the original decide. Recorded: the best fitting source with its release and path,
     in a file of its own; `coverage.py` shows it as a column of `src/COVERAGE.md`.
     Candidates that fit equally well (owner): System III, V7, BSD, Plexus, System V, in this order. Plexus stands behind
     because it is a System III port of its own; the developers of ZEUS and Plexus had no exchange.
     Rules for it (owner 2026-12-15): (1) the order decides only a real tie; a source that measurably fits better is the
     base. Where that is Plexus, it means "the closest source, the common ancestor not known", not "taken from Plexus".
     (2) BSD always with its release; of several that fit equally well the oldest. (3) A source younger than the SCCS date
     of the WEGA program cannot be its base (it stays useful for comparison).
   - [ ] 1.2 Every difference: the form of the base put back, built, compared. The direction (owner 2026-12-15): start with
     the file of the base and take over only the changes the bytes need; comments, layout and order then come from the base.
     What stays in the diff: real changes, the SCCS line, the corrections under `#ifdef SHIPPED`, odd forms without a rule.

     | Result | Meaning |
     |---|---|
     | bytes equal | our change was not needed: the form of the base stays, also comments and layout |
     | bytes differ, behaviour differs | a real change of WEGA (or of ZEUS before it): stays |
     | bytes differ, behaviour equal | a suspect: on the list for 1.3 (groups) |

   - [ ] 1.3 The suspects in groups (owner 2026-12-15; "Where the findings are kept"), before any rule is looked for. A group: the problem in one sentence
     (the form of the base, the form we had to write, what the original does differently in the bytes), the functions and
     programs, the compiler versions. One form can have several causes (a goto in place of a switch) and one cause several
     forms: the group goes by the difference in the bytes, the form is only the first sorting. A function and its segmented
     copy count once. Report to the owner: the table of the groups, sorted by the number of witnesses.
   - [ ] 1.4 The rules, group by group, from frequent to rare; a report after each group. The order of the remedies as in
     "Evidence rules". A programmer may have rewritten a line, too: a pattern in several programs is the sign of a compiler
     rule. The owner may stop when only groups with few witnesses are left; those stay as they are, with the note of their
     group.
   - First the programs; then the libraries and the kernel with the same script.
2. [ ] The odd forms left in the code that has no base: WEGA's own parts of a program taken from elsewhere, and the programs
   reconstructed as a whole. After step 1, because its rules have the better evidence (the form before is known).
   Groups seen 2026-12-15 (110 functions with S-ODD-FORM, the segmented copies not counted): a label no goto names, mostly
   in front of the first statement (troff, m4, lp, cpp, col, dd, SEND); a cast against the folding of constants (fsdb, login, ps);
   `x[i]-y[i & 0177777]` (eqn); byte offsets (gopt); unused locals for the frame (ld, passwd, whois, sed); goto skeletons
   (codgen, cparse, cas, sld).

Decided by the owner (2026-12-15):

- Switches of the old compilers may be changed and added in 171 without asking each time (the checks of "Evidence rules"
  stay). A new compiler version only after talking to the owner. No compiler is touched before 1.4: first the groups, then
  the decision which one comes first.
- No fixed number of attempts. Nobody changes a source taken from elsewhere without a reason: either the change has a
  plausible explanation, or the compiler can be adapted. A place without either stays open in its group with what was tried;
  it is not closed as "kept".
- A function that loses "exact" by a change of a compiler does not prove the change wrong (refines "No regression" of
  "Evidence rules" for 171). It may be bent itself, or the change is too wide. Every loss is examined:

  | The function that differs now | Meaning |
  |---|---|
  | was bent; exact with the form of the base | one more witness for the change; the form of the base stays |
  | has the form of the base already | against the change: too wide, or it belongs to another compiler version |
  | was bent; not exact with the form of the base either | open: the rule is not complete, or another one is missing |
  | has no base (code of WEGA) | weak evidence: the plain form is tried, it does not decide alone |

  The same holds for the switches we have: one that was found with bent sources can be too narrow or wrong. Committed is
  only a state in which every program is exact again.

# 171 Odd source forms: a missing compiler switch, not a bent source

## Status

active (opened 2026-12-06 by the owner; steps 1 and 2 done but for the 82 functions named at the end of 2.2)

## Goal

Every reconstructed source is read once more for the forms that were bent to make the compiler give the bytes of the
original (`HOWTO_reconstruct.md`: "the odder a form, the less likely it was written"). For each one: the plain form a
programmer of the time would have written, and the rule of the old compiler that gives the original's code from it
(an existing switch extended, else a new one, two witnesses), or the plausible reason for the change. A source taken from
elsewhere is as equal to its base as possible.

## Done when

- Every source has its base recorded (or that it has none), and every place that differs from it an entry with a verdict.
- Every odd form is plain now (the rule named), or is open in a group of `host/ODD_FORMS.md` with what was tried; the owner decides
  where the work on the groups stops.
- checkall ALL OK, every program exact, the models of v0/v0p strictly equal, the bench of v0 not worse, `oldcc.sh matrix` of every
  version touched and `matrix check` clean (`HOWTO_reconstruct.md`, "Evidence rules"). A function that loses "exact" on the way is
  judged by the table under "Decided by the owner".
- `host/SYMPTOMS.md`: the remedies that name a bent form point to the switch instead.

## Read first

- `host/ODD_FORMS.md`: the groups, what is known and what was tried.
- `host/HOWTO_reconstruct.md`, "Evidence rules" (the order of the remedies, two witnesses).
- `host/OLDCC.md`, section 3 (the switches), `host/SYMPTOMS.md`.

## How to find them

- Code with a base: the comparison with it (1.2) finds them all, also those nobody noted.
- Code without a base (step 2): the notes of `findings.json` (2026-12-15: 110 functions with S-ODD-FORM, 89 more whose notes name a
  goto, an unused local or label, `if (0)` or a special form), and a search of the sources: labels no goto names (66),
  casts to reach a member by a byte offset, flat indexes of arrays of arrays, `if (0)`, unused locals, a statement split only for a
  register.
- An unexplained place: first the other sources (another release may have just this form), then the compiler.

## Where the findings are kept

Planned with the owner 2026-12-15; made so far: `host/ODD_FORMS.md`. The trial (1.0) tests it, then it is adapted before all
programs get it.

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
- `host/ODD_FORMS.md` (made 2026-12-15 with the open points of the former list "Known", as provisional groups), built like
  `SYMPTOMS.md`: a section per group (`G-...`) with the problem, the supposed cause, its symptom (`S-...`), what was tried, the
  status. Not in `SYMPTOMS.md`: a symptom is coarser (S-REG-RELOAD holds several groups) and answers "what do I see, what helps";
  a group says "this form of the base our compiler does not give, which rule is missing" and is a list of work. When a group is
  solved, its rule goes to `OLDCC.md` and the symptom points to the switch.
- A script (the pattern: `host/tools/symptoms.py`): makes the overview from the findings (per group the functions, the
  programs, the independent witnesses, the compiler versions; no number is kept by hand); lists the places without a
  group; merges and splits groups; checks that every place of the diff against the base has an entry (a program is done when
  none is missing); shows the diff with the verdict and the group at each place. The sources carry no remarks about it.

## Sources that come from the WEGA developers

Some sources in `src/` are not reconstructed: the owner got them from a developer of WEGA. List of the owner for `src/cmd`
(2026-12-16); the kernel, the boot programs, `doscopy`, `copydisk`, `format` and `verify` compared file by file with the copy
the owner keeps of what was handed over (file dates 1989). What it means for 171:

- **unchanged**: no search for a base and no suspects, the source is the original. An unusual form in it is genuine. Where its
  bytes are exact, it is evidence for the compiler; a compiler change that breaks it is wrong or too wide.
- **derived**: our source is another version made from a genuine one. The genuine file is the base (1.1); only our changes to
  it can hold odd forms. For `pburn`, `doscopy`, `copydisk`, `format`, `verify` and the standalone programs the change goes backwards
  (owner 2026-12-16): the sources handed over are newer versions that were not released yet in WEGA 3.1, ours are taken back
  from them to the version of 3.1. A difference is thus a later change of the developers undone, not one of WEGA to a base.
- Complete developments of WEGA (owner 2026-12-16): the standalone programs, `pburn`, `doscopy`, `copydisk`, `format`, `verify`. No base in
  System III, V7, BSD or Plexus is looked for, also not for single functions.
- **decompiled by the developers**: not the original source. Treated like a reconstruction of our own: the base is looked for.

| Sources | Kind |
|---|---|
| `cmd/dumpdir.c`, `getud.c`, `putud.c`, `restor.c`, `cmd/BOOT0/*.s` | unchanged |
| `cmd/fse` | from original sources (owner 2026-12-16), since the first check-in (8823eef0) only the `Makefile` changed; `fsepar.c` is ours, cut down from `fseinst.c` |
| `cmd/dump.c` | unchanged but for a correction under `SHIPPED` |
| `cmd/tar.c` | derived: from the version of 12.1.88 (in git: dc4c1a94) to that of 1.8.88 |
| `cmd/copydisk`, `cmd/format`, `cmd/verify` | 1.6 unchanged; 1.5 derived |
| `cmd/doscopy` | 1.3 unchanged; 1.0 and 1.1 derived |
| `cmd/pburn` | 1.4: four of the six files as first checked in (1988/89), `pb.cmdline.c` and `pb.devud.c` added 2026; 2.1, 2.3, 2.6 derived. Not in the copy: checked against git only |
| `cmd/standalone` | `sa.cat.c`, `sa.install.c`, `sa.mkfs.c`, `sa.timer.c` unchanged; `sa.function.s`, `sa.verify.c` derived; `sa.diags`: files with and without changes since 1989, to be sorted one by one |
| `uts/conf` | `conf.c`, `event.s`, `fpe.s`, `mch.s`, `wpar.c`, `bconf.c`, `bfd.c`, `bmch.s`, `bmd.c`, `bmisc.c`, `boot.c`, `brm.s`, `bsys.c`, `bud.s` unchanged; `u.s` derived |
| `uts/dev` | `blockdev.c`, `chardev.c`, `disk.s`, `dump.c`, `fd.c`, `koppel.s`, `md.c`, `mt.c`, `mt.d.s`, `rd.d.s`, `ttydev.c`, `ud.c`, `udev1.d.s` ... `udev6.d.s` unchanged; `bio.c`, `cpu2.c`, `lp.c`, `siok.c` derived (a few lines) |
| `uts/sys` | `machdep.c`, `main.c`, `prf.c`, `rdwri.c`, `timer.c`, `trap.c` unchanged |
| `uts/sys`: `alloc.c`, `debug.c`, `fio.c`, `iget.c`, `malloc.c`, `mkseg.c`, `pipe.c`, `slp.c`, `sys1.c`, `text.c`; `uts/dev`: `mem.c`, `partab.c`, `sys.c`, `tt0.c`, `tty.c` | decompiled by the developers (directory `c/` of the copy, "part 2" of the kernel in git, 2008), later changed here until the bytes were equal |

Two more programs with a known history (owner 2026-12-16):

- `cmd/remote`: the base are the sources Zilog shipped with ZEUS 3.21 (`tmp/zeus321_root/usr/src`, 11/19/84; those of WEGA are
  older, 11/18/83, `local` 02/28/84). Measured: `getfile.c`, `putfile.c`, `remote.c` differ in 3, 5 and 3 places, `local.c` is another
  program text (139 of 146 lines).
- `cmd/gld.c`: a development of WEGA whose source was not handed over; ours is reconstructed. Its base is `ld.c` of 4.3BSD (found
  2026-12-16: the page buffers with `p_blkshift`, `p_blksize` and the buffered output with `bufsize` stand there first, 4.2BSD has neither;
  10 functions equal, 20 changed, 11 rewritten for s.out).

That the files of `c/` are decompiled is a conclusion from the files, nobody told it: `sys1.c` and `tt0` number the blocks of
the machine code in comments ("b24", "von b3"); the version string of `mkseg.c` has `@i` for the tabs, as a debugger prints
them; `mem.c` has the test of `cpass()` the wrong way round; `slp.c` lacks a comparison with `runout`.

## Steps

Planned with the owner 2026-12-15, not started. The aim of step 1 (owner): as equal to the base source as possible; a `diff`
between the base and the WEGA source shows only the real differences (adaptation to the system, extended or changed
function).

1. [x] The base of every source, and the differences to it.
   - [x] 1.0 Trial with five programs (m4, dd, eqn, csh, ls; 2026-12-16, result below): 1.1 and 1.2 complete. Report: the number of differences per
     outcome of 1.2, what the script did alone, what had to be read, the time. Then the owner decides on cost and benefit
     before anything else is done.
   - [x] 1.1 The base (programs): a script compares every source with all candidates, per function (a program can be mixed). Not for the
     unchanged sources of the developers; for the derived ones the base is known ("Sources that come from the WEGA developers"). Our sources
     were mostly copied from System III and look like it for that reason: what counts are the places where the candidates
     differ from each other and the bytes of the original decide. Recorded: the best fitting source with its release and path,
     in a file of its own; `coverage.py` shows it as a column of `src/COVERAGE.md`.
     Candidates that fit equally well (owner): System III, V7, BSD, Plexus, System V, in this order. Plexus stands behind
     because it is a System III port of its own; the developers of ZEUS and Plexus had no exchange.
     Rules for it (owner 2026-12-15): (1) the order decides only a real tie; a source that measurably fits better is the
     base. Where that is Plexus, it means "the closest source, the common ancestor not known", not "taken from Plexus".
     (2) BSD always with its release; of several that fit equally well the oldest. (3) A source younger than the SCCS date
     of the WEGA program cannot be its base (it stays useful for comparison).
   - [x] 1.2 (programs) Every difference: the form of the base put back, built, compared. The direction (owner 2026-12-15): start with
     the file of the base and take over only the changes the bytes need; comments, layout and order then come from the base.
     What stays in the diff: real changes, the SCCS line, the corrections under `#ifdef SHIPPED`, odd forms without a rule.

     | Result | Meaning |
     |---|---|
     | bytes equal | our change was not needed: the form of the base stays, also comments and layout |
     | bytes differ, behaviour differs | a real change of WEGA (or of ZEUS before it): stays |
     | bytes differ, behaviour equal | a suspect: on the list for 1.3 (groups) |

     Tools (2026-12-16): `host/recon/basetry.py` puts every place back into the form of the base, alone and with its neighbours, compiles
     and keeps what leaves the object the same (and what `make shipped` still compiles with the same names); `baserec.py` writes the
     bases (`host/recon/bases.json`) and the verdicts read by hand into the `findings.json`; `baserec.py check` says what is missing.
     A comment of the base with a date later than the SCCS date of our file is not taken over (owner 2026-12-16, putfile.c: the note of
     15dec83 in a source of 11/18/83): the base can be younger than the WEGA version.
     For a real change the entry is one per function with its reason. What differs outside of functions is not listed, except a suspect.
     Progress: [x] the trial programs; [x] the files of `src/cmd/*.c` (but `dump`, `dumpdir`, `getud`, `putud`, `restor`, `tar` of the developers, `gld`);
     [x] the directories (acct ... zsc, ex, lint, roff, the loaders); [x] cparse, codgen, popt (the casts against warnings and
     the `%prec` of the grammar stay: nothing is put back there), cpp; [x] gld; [x] the libraries; [x] the kernel. Its objects were
     made by an older scc (OLDCC.md, vk): nine files need `sccvk` here, so its odd forms count like those of the programs. Put back only in the
     files without a text of the WEGA developers (acct ... ureg); those of `c/` keep their text, their places are recorded all the same.
     `basetry.py` leaves every genuine source of the developers alone (GENUINE).
     A form goes back only when there is no new warning (owner 2026-12-16): a cast or a declaration can be needed here and not on the machine
     of the base (`_ptr` is `unsigned char *` in the stdio.h of WEGA, `char *` in V7, System III and Plexus; `PINT` is a long in the segmented
     libPW; a pointer has 32 bits in segmented code).
     Not needed (owner 2026-12-16): the sources derived from those of the developers (tar, pburn, doscopy, copydisk, format, verify,
     standalone): their base is known, and the original cc and scc build them, so they say nothing about a rule of the old compilers.
     Left out (owner 2026-12-16): `src/lib/old*` (oldlibc, oldslibc, oldlibPW, oldcurses, oldtermlib): only helpers for the byte-identical build, they go
     when there is a new WEGA version one day.
     Result with the libraries (2026-12-16, `baserec.py check`): with the kernel 3851 functions equal to their base, 975 changed by WEGA or ZEUS,
     about 125 with a suspect form, 1020 in files without a base (step 2), 47 in genuine sources of the kernel. Nearly all suspects stand in five groups.
     No base, so all of them step 2: cc.c, gopt, cas, plz, sld, the queuer, zsc, backend, zmenu and the files with `null` in `bases.json`.
     Comments and layout of the base only where the file differs by a quarter at most, and conditionals only as a whole.
   - [x] 1.3 The suspects in groups (owner 2026-12-15; "Where the findings are kept"), before any rule is looked for. A group: the problem in one sentence
     (the form of the base, the form we had to write, what the original does differently in the bytes), the functions and
     programs, the compiler versions. One form can have several causes (a goto in place of a switch) and one cause several
     forms: the group goes by the difference in the bytes, the form is only the first sorting. A function and its segmented
     copy count once. Report to the owner: the table of the groups, sorted by the number of witnesses.
     The groups are kept apart by who compiles (2026-12-16): only a form in a source built by one of our old compilers can be the sign of a
     missing rule. Where the original cc or scc of WEGA 3.1 builds it (adb, gld), our form is a real change or not yet the right source form.
     Also by the driver the Makefile uses today (owner 2026-12-16): `baserec.py groups -w`, the table in `ODD_FORMS.md`.
     Result (2026-12-16): 117 functions in 25 groups. Four hold 70 of them: G-REG-SLOT 31 (unused frame words, as many as register
     locals have; Zilog's code above all), G-ARRAY-DIFF 16 (v0), G-STATIC-LOCAL 12 (v0, no counter-example), G-PARAM-HOME 11.
     The kernel is an exception to the line above: the shipped scc builds it only with the bent forms, and its objects are older.
     Proposed order of 1.4: G-STATIC-LOCAL, G-ARRAY-DIFF (each one driver, one condition), then G-REG-SLOT.
   - [x] 1.4 The rules, group by group, from frequent to rare; a report after each group. The order of the remedies as in
     "Evidence rules". A programmer may have rewritten a line, too: a pattern in several programs is the sign of a compiler
     rule. The owner may stop when only groups with few witnesses are left; those stay as they are, with the note of their
     group.
     - [x] G-STATIC-LOCAL (2026-12-16): `OLD_D3SL`, for v0, v0a, v0z, v0p and vc; 17 unused labels gone (`OLDCC_LOG.md`).
     - [x] G-ARRAY-DIFF (2026-12-16): `OLD_D65` was a switch of ex, now the missing x-x rule of v0, v1 and vq (OLD_D68 went into it); the masks gone in eqn, neqn, more. The
       shipped cc has the fault, so those three have an `#ifdef SHIPPED` at the declaration. G-NEG-ZERO looked at, stays open.
     - [x] G-REG-SLOT (2026-12-16): `OLD_D1S` in vl (libc) and vk (the kernel modules of Zilog); 8 functions of other programs stay open.
     - [x] G-CONST-FOLD (2026-12-16): `OLD_D82`, so far of v1m only, with long and in all old versions; ps prcom stays.
     - [x] G-TRUTH-BYTE (2026-12-16): `OLD_D8L`, known from v0 and v1, in vm, v1m, vl, vk and the segmented v1 too.
     - [x] G-NOT-ZERO (2026-12-16): `OLD_D2X`, known from v0p, in v0 and v1 (not segmented) too.
     - [x] G-HEADER-TYPE (2026-12-16): no compiler: daddr_t was a long in sys/param.h up to 04/83 (`src/head/oldv7/sys/param.h`: icheck, df); fsck needed nothing.
     - [x] G-WHILE-AND (2026-12-16): a source form, `continue;` for `;` as the empty body (popt xjump, backjmp).
     - [x] G-GOTO-LAYOUT, step 1 (2026-12-16): five source forms, no rule; the plain forms by script, defid and cbranch as in the base; two unused locals gone with them.
     - [x] G-DIGIT-TEST (2026-12-16): source forms: the block of the base with a copy of it in front (csh donice, execute).
     - [x] G-PARAM-HOME, step 1 (2026-12-16): four programs had the wrong driver (ccv0 for ccv0p and back), `OLD_D3KR` new, `OLD_D3K2` refined, `OLD_D19P` in v0p.
     - [x] The rest of step 1 in one pass (2026-12-16): 15 of 26 done: the driver (dd: ccv1j), the base (write: V7, rm main: System III, cparse tymatch: Plexus), `OLD_D19P` behind a subscript, `OLD_D88`, the
       rule of G-PARAM-HOME (spell s), and five real changes of WEGA. 11 stay, with what was tried (`ODD_FORMS.md`).
     Full checkall with corpora: after several groups (owner 2026-12-16), per group `checkall -b` at most. Full run ALL OK 2026-12-16 at 06ef08be (D1S in libc and kernel, D82, D8L, D2X, the old sys/param.h). Since then not run with corpora: the source forms of G-WHILE-AND, G-GOTO-LAYOUT and G-DIGIT-TEST (objects equal); D3KR, D3K2, D19P, D88, the drivers of six programs.
   - First the programs; then the libraries and the kernel with the same script.
2. [ ] The odd forms left in the code that has no base: WEGA's own parts of a program taken from elsewhere, and the programs
   reconstructed as a whole. After step 1, because its rules have the better evidence (the form before is known).
   How (owner 2026-12-16):
   - [x] 2.1 The candidates: `host/recon/oddscan.py -b` reads them from the tokens of the sources (a label no goto names, a goto into a block, a cast of a cast, a mask of all bits, `if (0)`;
     weaker: an unused local, three gotos or more, a loop by goto), from S-ODD-FORM and from words in the notes. S-ODD-FORM alone has 29 of the functions without a base, the scan finds 176 more or less
     sure ones, and 370 functions have no entry at all. In a function with a base only what the base has not. First run: 5843 functions, 325 found, 59 with a sure sign.
   - [ ] 2.2 Program by program, the small ones first, then ld and sld, the libraries, the kernel, last popt, codgen and cparse. For each function:
     the plain file with every driver of the time first; then the natural spellings by script; a rule of the compiler only with several witnesses.
     - [x] backend, comm.d, bcheck, dfilter, upkeep, objdu (2026-12-16): four solved by a plain form or the right driver (`host/ODD_FORMS.md`, "Step 2"); SEND substr and getn keep their label.
     - [x] whois, the other single programs, the unused locals of all small programs (2026-12-16): LOAD by ccvm, whois with one odd line for two, 37 unused locals are in the sources elsewhere.
     - [x] zmenu, zmprint, the queuer, zsc, ps, pstat, uucp, screen, sh, csh, text (2026-12-16): keyword (zsc) and phelp (zmprint) plain; the rest guessed names, the authors' locals or left from step 1.
     - [x] ld, sld (2026-12-16): eight functions of sld from the jumps of the binary to loops and switches, chk_ranlib in both; endload and ins_block keep gotos.
     - [x] The libraries (2026-12-17): 13 functions plain (3 of libc, 10 of libcisam), the compilers unchanged; libcisam freerec keeps its goto, ldlong `l = l`.
     - [x] The kernel (2026-12-17): exece, getxfile, wakeup and debug plain; the goto of canon and mkseg and three unused locals stay.
     - [x] popt (2026-12-17): rmove as one switch without 17 labels of a dispatch, usesreg and regof plainer; four labels stay.
     - [x] codgen, cparse (2026-12-17): match, getreg, regjam, freereg, symreg, rsmatch and argregs, clocal, oalloc plain; argscan, reclaim, getpreg and the MINUS loop of optim keep their gotos.
       The forms were searched by script, hundreds in a minute: the order of the cases, the side of each test, ends written out or shared.
     - [x] ex _doprnt (2026-12-17), overlooked with the programs: plain, as the one of the libc.
     - [x] The full checkall with the corpora (2026-12-17, at 50157ccf): ALL OK, 355 corpora, 50920 inputs. The matrix of all versions measured again: no switch without a witness that had one.
     - [x] gopt, cas, plz, cc.c and the files of codgen, cparse, mip that are not in `bases.json`: the scan took its files from there and never looked at them (found 2026-12-17: 73 files,
       775 functions, 34 with a sure sign, 23 of them in gopt). Eleven functions of gopt plain, the weak signs looked through; what stays, with the nearest form of each: `ODD_FORMS.md`. setasop, types, egrep execute are the text of their base.
     - [x] The full checkall with the corpora at the end (2026-12-17): ALL OK, 355 corpora, 50920 inputs; the bench of v0 as before (171 of 175, 107 lines), `matrix check` clean.
     - [x] 1.1 and 1.2 for the files that were not in `bases.json` (2026-12-17): 61 files have no base (gopt, cas, plz, cc.c, the rest of codgen), 13 one of the PCC, egrep or expr; 78 functions
       near to their base read one by one: all differences are real changes of WEGA but one, codgen upput, plain now. `baserec.py check`: 3953 functions equal, 1201 changed, 1588 in files without a base.
       (`basetry.py` is no help there: it broke the layout of sym1.c and vinit1.c, taken back.)
     - Compare .s files with the targets of the jumps; the finished program decides.
   - Without a base equal bytes are no proof: of several forms that fit the most natural one is taken. An unused local can be the authors'. What stays gets its note in the findings.
   - A program that is not stripped (zmenu, zmprint, bd, bcmp) is compared as a whole, not by its code: the numbers of the labels are in its symbol table.
   - A new kind of odd form found on the way goes into `oddscan.py`.

Result of the trial (2026-12-16):

| Program | Base | Functions equal to it | Real changes | Suspects |
|---|---|---:|---:|---|
| m4 | V7 `cmd/m4` | 37 of 39 | 1 | 1 G-PARAM-HOME |
| dd | System III `cmd/dd.c` (Plexus the same) | 10 of 12 | 2 | 1 G-PARAM-HOME |
| eqn | System III `cmd/text/eqn.d` (Plexus the same) | 47 of 57 | 0 | 10 G-ARRAY-DIFF, 2 G-NEG-ZERO, 1 G-PARAM-HOME |
| csh | 2.9BSD `ucb/oldcsh` (before Plexus: two places decided by the bytes) | 244 of 270 | 26 | 4 G-GOTO-LAYOUT (one of them is `_doprnt`, the same text as in ls) |
| ls | 4BSD `cmd/ls/ucbls.c` (the true ancestor lies between 2BSD and 4BSD) | 7 of 18 | 11 | 1 G-GOTO-LAYOUT |

- Real changes: functions; suspects: places. Every function that differs has its `deviations` (`baserec.py check`).
- Three forms were bent without need and are back in the form of the base, the bytes equal: csh exportpath (the loop), csh getpwent
  (the place of an `#ifndef`), ls pputchar (one condition in place of two ifs). ls main had S-ODD-FORM for what the base has.
- `host/recon/basecmp.py`: `rank` (the base, per function), `diff`, `check`, `merge` (comments and layout of the base; the tokens stay
  ours). Alone it finds the base and all differences; read by hand: the reason of each difference, and what `merge` proposes
  (a comment of the base can be wrong for ours: ls `cdfirst`). The trees are searched by the name of the function, so a base of
  another file name is found (ls in ucbls.c).
- The diff of ls to its base stays large (806 lines): 257 without the own printf at the end of the file.
- What is left, counted by the script over `src/cmd` (a function that stands twice counts once): 5838 functions, 3278 equal to a source
  at hand, 1456 differ from the one of the same name, 1104 have none of that name. Most of those that differ: cparse 92, codgen 86, popt 50.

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

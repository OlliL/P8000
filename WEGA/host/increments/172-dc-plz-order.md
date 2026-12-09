# 172 dc, ex, neqn and eqn: the PLZ order and the names the table lacks

## Status

planned (2026-11-29, parked from 166 by the owner: decide it when every program of the tree is restored, PLZ/ASM and
PLZ/SYS included, 170)

## Goal

/bin/dc from the System III sources (dc.c split into dc1.c and dc2.c as WEGA has them, dc.h as System III) and /bin/ex
(edit, vi, view) without exbss.c (the BSD headers define the variables) and /usr/bin/neqn and /usr/bin/eqn without bss.c, with the old
cas `-H`, byte-identical; or the proof that one of them keeps the order of its declarations.

## Done when

- dc.h as in System III (no WEGA arrangement of the commons), `$(PLZ)` in dc/Makefile, /bin/dc byte-identical (checkall);
  or the measurement that excludes the PLZ order, recorded in OLDCC_LOG.md, and dc.h stays as it is.
- ex2.13recover: exrecbss.c gone (it lists the commons up to nb and pkill only), `$(PLZ)` alone gives the order, or the
  measurement that excludes it (pkill must lie behind nb: 7 bytes of nb differ without exrecbss.c, 2026-12-04).
- ex: exbss.c gone, `-H` in the rules of ex/Makefile (the CCV0A lines), /bin/ex and its links byte-identical; or the
  measurement that excludes it, and exbss.c stays.
- neqn: src/cmd/text/neqn.d/bss.c and its `#include` in e.y gone, `$(PLZ)` back in neqn.d/Makefile (the rule of the
  objects), the commons of /usr/bin/neqn in place by `-H` alone (`_yyv` behind `_lp`, `_keytbl` behind `_sp`; Known);
  or the measurement that excludes it, and bss.c stays.
- eqn: the same for src/cmd/text/eqn.d/bss.c (the order of neqn but for `_ebase`, behind `_rfont`).
- [done 2026-12-09, Known] zmenu, zmprint (src/cmd/zmenu): the symbol tables in the order of the original (owner 2026-12-07). Their images are
  byte-identical and the tables have every entry of the original (names cut to 8 by symcut); the order differs where the
  members of libc-v1 and libtermlib-v1 list their symbols: the original linked members assembled with `-:a-H`. Build
  them so (a copy of the libraries for these two, or the libraries themselves when no member has commons that would move
  the bss of another user: check every member), and the four places of zmenu.o (`_menopn`, `_alpha`, `_fgets`, `_time`).

## Read first

- OLDCC_LOG.md, 2026-11-29 "the PLZ order is per program: -H of the old cas" (the dc measurement).
- OLDCC.md D17 (the option -H), host/recon/asorder.py (the model).

## Known

- With the System III dc.h and -H: the code exact, 48 of the 49 commons of dc1.o in place; `_dummy` (hash 406; 406 MOD and
  453 R2 taken) takes slot 500, before `_symlst` (503) and `_headmor` (583). The original has it behind `_headmor` and in
  front of `_nbytes` (615): slot 594, which needs slot 500 taken when `_dummy` is entered (547 is FREMSTEP) and 594 free.
- Not the name on 500: any identifier of dc1.c, dc2.c, dc.h, the System III dc.c; the 22 directives of /bin/cas (its
  keyword table has 403 words, the others are those of as), entered before or after the names of as. The only label that
  hashes to 500 directly is `L97`; the labels come behind the `.comm` lines in the .s of ccv0.
- An extra permanent name on 500 keeps dcheck and cpp exact (model).
- ex (v0a, 280 commons in exbss.c, 26 modules; measured 2026-11-29 with the .s of every module after mkstr, xstr and
  shrink.sh, without exbss.c): the model of the order of the declarations gives 44 of 280 in order (16 in place), the
  PLZ model 250 of 280 (186 in place). The rest are single names at another slot, as `_dummy` of dc: `_ruptible` (model
  293) lies between `_io` (192) and `_SO` (212) in the original, `_firstln` (612), `_TI` (717), `_initev`, `_AL`, `_UL`,
  `_Command` and others; about 30 places of the table that the original had taken or free otherwise. The data for
  step 1, together with dc. A guess to check first: the strings of xstr and the labels differ from the original.
- sdiff (v0, 07/82; 2026-12-06): with the System III source and -H the code is exact and every common but one in place:
  `_odes` (hash 377; 377 AND, 424 F0 taken) takes slot 471, in front of `_diffdes` (512); the original has it behind
  `_diffcmd` (513) and in front of `_diffbuf` (531): slot 518, which needs slot 471 taken when `_odes` is entered (the
  .comm of odes is name 26 of the .s). Not the name on 471: any identifier of sdiff.c, a libc name, an identifier of the
  System III sources (searched), any place of the .comm of odes further down the .s (simulated). A third witness of the
  same kind as `_dummy` of dc (500) and the places of ex.
- neqn (v0, 07/82; 2026-12-07): with -H every common but two in place. `_yyv` of e.o (hash 471, the slot free in the
  model) takes 471, in front of `_lp` (501); the original has it behind `_lp` and in front of `_dbg` (1160): slot 518,
  so slot 471 is taken when `_yyv` is entered: the same slot as for `_odes` of sdiff (two programs, two modules, one
  slot: a name of the table itself, not of the module). `_keytbl` of lex.o (hash 347; 347 RH2, 394 DIV taken) takes
  441, in front of `_sp` (515); the original has it behind `_sp` and in front of `_token` (1505): slot 535, the chain
  347, 394, 441, 488, 535 with `_delim` (hash 347 too) on one of 441 and 488, so the other one is taken as well.
  Taken slots so far: 471 (twice), 500 (dc), 441 or 488.
  eqn (2026-12-07): the same e.y and the same commons; its order is that of neqn with `_ebase` behind `_rfont`, which `-H`
  gives there (font, size, integral exact with -H); `_yyv` and `_keytbl` displaced as in neqn.
  troff (v0, 07/26/82; 2026-12-07): with -H most commons in place, several at other slots and the bss 2 bytes larger
  than the original's (7170 for 7168); the list of the displaced names is not made yet (compare/troff/SYSIII.md).
  Until then bss.c (included by e.y in front of e.h) sets the order and neqn is built without `-H` (owner, 2026-12-07).
- zmenu, zmprint (2026-12-09): the labels count. ccv0 gives every external name a label number (one per declarator,
  struct tags none, a function definition two, a string one), and the labels are entered into the table of -H with the
  names, so they take slots. One name fewer in front of main (`char *getenv(), *getlogin();` without `*ctime()`, the
  code the same) gives zmprint.o and zmenu.o the order of the original symbol table (a label offset of -1 over the whole
  file is one of 25 of 3150 offsets that fit zmprint.o, one of 3 that fit zmenu.o; leaving out getenv or getlogin does
  not, the place matters). The library members (done 2026-12-09, both byte-identical): the members of oldlibc by v0,
  v0p and the assembler sources with -H (the code unchanged, all 223 objects measured; the shared members of ../libc
  stay as they are, data.o of /lib/libc.a among them), doprnt 0_3.s with `.extern __fltuse` (the compiler writes it for
  code with double; the cut had lost it), libtermlib-v1 with -H, and in cr_put.c of libcurses-v1 the WEGA test of plod
  as two ifs (`if (outline < _win->_begy) goto nondes; if (outcol < _win->_begx) goto nondes;`: the same code, one label
  less, so `L187` no longer takes slot 363 of `_putpad`). checkall ALL OK: no other user of these libraries changes.
  For dc, sdiff, neqn: the labels in front of the commons are few (sdiff: L24 only), a shift of the labels does not
  give slot 471.
- The unstripped programs of zeus321_root (cpp 1.7 of 02/85, lp, prs, get, delta, val) are later builds with the order of
  their declarations and long names whole: no witness of the 1982 table.

## Steps

1. When 170 and 160 are done: the conditions of every program with the PLZ order (slots that must be taken or free, as
   for dc and the about 30 places of ex) over all of them; a name of the table takes its slot in every module.
2. Candidates for slot 500 (dc) and 471 (sdiff): the names of the PLZ assembler and of plzcg/plzsys (their tables), symbols the compiler of
   1982 wrote and ccv0 does not (labels, strings, names of the functions declared in dc.h).
3. Then dc.h as in System III with -H and ex without exbss.c with -H, or the old order kept with the reason.

## Decisions

- Owner 2026-11-29: dc is parked here; the other programs of 166 go on.

## Log

- 2026-11-29: created from 166.
- 2026-11-29: ex added (owner): found with exbss.c while 166 unified the bss lists, PLZ model 250 of 280.
- 2026-12-04: ex2.13recover added (owner): with -H all blocks are exact and 7 bytes (nb) differ because pkill (ex.h) lies in front of nb
  (slot 941 displaced); no source form moves it. src/cmd/ex/exrecbss.c (commons up to nb, then pkill, in the order of the
  original) is the stopgap like exbss.c. Analyse again with all witnesses; then exrecbss.c goes or stays.

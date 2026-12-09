# 172 dc, ex, neqn and eqn: the PLZ order and the names the table lacks

## Status

planned (2026-11-29, parked from 166 by the owner: decide it when every program of the tree is restored, PLZ/ASM and
PLZ/SYS included, 170)

## Goal

/bin/dc from the System III sources (dc.c split into dc1.c and dc2.c as WEGA has them, dc.h as System III) and /bin/ex
(edit, vi, view) without exbss.c (the BSD headers define the variables) and /usr/bin/neqn and /usr/bin/eqn without bss.c, with the old
cas `-H`, byte-identical; or the proof that one of them keeps the order of its declarations.

## Done when

- [done 2026-12-09] dc.h as in System III (no WEGA arrangement of the commons), `$(PLZ)` in dc/Makefile, /bin/dc byte-identical (checkall);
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
- The taken slots (2026-12-09): EXT (471) and FOR (500), PLZ words the /bin/as of WEGA 3.1 lacks (it has DO, OD, IF, FI,
  REPEAT, EXIT, EXTERNAL, not FOR, BY, TO); of about 60 PLZ words tried, only EXT, FOR and BY (441) hash onto the slots
  wanted, all three in free slots of the table. In the old cas (plzperm.h) and asorder.py behind the permanent names:
  EXT and FOR. Real builds: sdiff byte-identical; dc with the System III dc.h and -H byte-identical (14 bytes off with
  the table of 1983). BY is refuted: with it grpck and diff3prog (checkall) move commons (diff3prog: `_d13` loses 488).
  neqn without bss.c: with EXT and FOR 16 bytes off (with BY identical), so `_keytbl` needs 441 or 488 taken by a name
  of lex.o itself (488 must stay free in diff3prog, 441 in grpck: not a name of the table). Open: neqn and eqn without bss.c (the name of lex.o), ex without exbss.c.
- The unstripped programs of zeus321_root (cpp 1.7 of 02/85, lp, prs, get, delta, val) are later builds with the order of
  their declarations and long names whole: no witness of the 1982 table.

## The PLZ order: what is known (2026-12-09)

- Table: the permanent names of /bin/as, then EXT and FOR (the table of 1982; witnesses sdiff `_odes` on 471, dc
  `_dummy` on 500 with the System III dc.h). BY (441) is refuted by grpck and diff3prog. A probe of the real old cas
  (names on 394, 395, 441, 442, 488, 489) gives the slots of asorder.py.
- Entries: every name of the .s with its first 8 characters, in the order cas enters them, the labels (`L..`, `~L..`)
  included: a label can take the slot of a global. ccv0 numbers its labels on from one per external declarator (a
  struct tag none, a function definition two, a string one), so a declaration in front of a function, or a test
  written with `||` instead of two ifs, moves the labels behind it (zmenu, zmprint: `*ctime()` not declared; cr_put.c
  of libcurses-v1: two ifs).
- The compiler writes names the C source does not have: `.extern __fltuse` for code with double; a .s cut from a
  binary loses them (doprnt 0_3.s).
- Libraries: the members of the old libraries by v0, v0p and the assembler sources were assembled with -H (oldlibc,
  oldtermlib, oldcurses); the members shared with /lib/libc.a were not.
- ld: the symbol table of a program lists the entry symbol first, then every global at its first appearance, module by
  module (undefined references included); ld allocates the commons in that order.
- The model can miss what the real cas enters: diff3prog with BY moved `_d13` in a real build where asorder.py showed
  no change. A rule is decided by real builds (an old cas of the table in a copy of OLDROOT: tmp/tmp/g7/oldroot2,
  wbin2), not by the model alone.
- Tools (scratch, tmp/tmp/g7): sim.py (the table of ld from the objects, a choice of -H per module), lab.py (label
  offsets that give an order), the -H build of src/lib (hbin, H/).

## Steps

1. When 170 and 160 are done: the conditions of every program with the PLZ order (slots that must be taken or free, as
   for dc and the about 30 places of ex) over all of them; a name of the table takes its slot in every module.
2. [done 2026-12-09: EXT, FOR] Candidates for slot 500 (dc) and 471 (sdiff): the names of the PLZ assembler and of plzcg/plzsys (their tables), symbols the compiler of
   1982 wrote and ccv0 does not (labels, strings, names of the functions declared in dc.h).
3. Then dc.h as in System III with -H (done 2026-12-09) and ex without exbss.c with -H, or the old order kept with the reason.

## Decisions

- Owner 2026-11-29: dc is parked here; the other programs of 166 go on.

## Log

- 2026-11-29: created from 166.
- 2026-11-29: ex added (owner): found with exbss.c while 166 unified the bss lists, PLZ model 250 of 280.
- 2026-12-04: ex2.13recover added (owner): with -H all blocks are exact and 7 bytes (nb) differ because pkill (ex.h) lies in front of nb
  (slot 941 displaced); no source form moves it. src/cmd/ex/exrecbss.c (commons up to nb, then pkill, in the order of the
  original) is the stopgap like exbss.c. Analyse again with all witnesses; then exrecbss.c goes or stays.
- 2026-12-09: zmenu, zmprint exact (labels of ccv0, the library members with -H); sdiff exact (EXT, FOR in the table of
  the old cas; BY refuted by checkall); dc with the System III dc.h exact in a real build; neqn without bss.c 16 bytes
  off (`_keytbl`: a name of lex.o).
- 2026-12-09: dc: dc.h of System III, `$(PLZ)` in dc/Makefile (checkall).

# 172 The PLZ order (-H of the old cas) and the names the table lacks

## Status

in work (2026-11-29 parked from 166 by the owner; programs done one by one since 2026-12-09). Every program below is
byte-identical in the tree; OPEN means: its order still comes from a stopgap file (bss.c, exbss.c, exrecbss.c) instead
of `-H` alone.

| Program | State | What remains |
|---|---|---|
| dc | DONE 2026-12-09 | - |
| sdiff | DONE 2026-12-09 | - |
| zmenu | DONE 2026-12-09 | - |
| zmprint | DONE 2026-12-09 (again 2026-12-12) | - |
| troff | DONE 2026-12-12 | - |
| neqn | OPEN | bss.c: `_keytbl` behind `_sp` (slot 441 or 488 taken) |
| eqn | OPEN | bss.c: as neqn |
| ex (edit, vi, view) | OPEN | exbss.c: about 30 places |
| ex2.13recover | DONE 2026-12-12 | - (a data module of its own: exrecbss.c with all its commons) |

## Goal

Every program of this list with `-H` alone, without a file that sets the order of its commons, byte-identical; or the
measurement that excludes it (recorded in OLDCC_LOG.md), and the stopgap stays.

## Read first

- OLDCC_LOG.md, 2026-11-29 "the PLZ order is per program: -H of the old cas" (the dc measurement).
- OLDCC.md D17 (the option -H), D85 (two labels more for each function of v0); host/recon/asorder.py (the model).

## The PLZ order: what is known (2026-12-12)

- Table: the permanent names of /bin/as, then EXT (471), FOR (500) and a name in slot 1861 (TRACE has the slot; which
  name is not known): witnesses sdiff, dc, troff. BY (441) is refuted by grpck and diff3prog. The name in 1861 moves no
  other program of v0 (109 files) or v0p (57 files) but ex2.13recover, which has all its commons in exrecbss.c. A probe of the real old cas
  (names on 394, 395, 441, 442, 488, 489) gives the slots of asorder.py.
- The PLZ documents (PLZ/ASM manual, appendix D; PLZ/SYS report and grammar) name no word for 471, 500, 441, 488 or
  1861; EXT and FOR are not among their reserved words (2026-12-12).
- Entries: every name of the .s with its first 8 characters, in the order cas enters them, the labels `L..` included
  (a label can take the slot of a global); the frame constants `~L1`, `~L2` of codgen take no slot (troff, 2026-12-12).
- Labels: ccv0 numbers its labels on from one per external declarator (a struct tag none, a string one, a function
  definition two and with D85 two more), so a declaration in front of a function, or a test written with `||` instead
  of two ifs, moves the labels behind it (zmenu: `*ctime()` not declared; zmprint: the declarations in front of phelp;
  cr_put.c of libcurses-v1: two ifs).
- The frame constants numbered by cparse (a prefix and the number of a D85 label) are refuted: no prefix of 1 to 4
  letters fits troff and neqn without bss.c together (2026-12-12).
- The compiler writes names the C source does not have: `.extern __fltuse` for code with double; a .s cut from a binary
  loses them (doprnt 0_3.s).
- Libraries: the members of the old libraries by v0, v0p and the assembler sources were assembled with -H (oldlibc,
  oldtermlib, oldcurses); the members shared with /lib/libc.a were not.
- ld: the symbol table of a program lists the entry symbol first, then every global at its first appearance, module by
  module (undefined references included); ld allocates the commons in that order.
- The model can miss what the real cas enters (diff3prog with BY moved `_d13` in a real build where asorder.py showed no
  change): a rule is decided by real builds (checkall), not by the model alone.
- The unstripped programs of zeus321_root (cpp 1.7 of 02/85, lp, prs, get, delta, val) are later builds with the order
  of their declarations and long names whole: no witness of the 1982 table.
- Tools (scratch, tmp/tmp/g7): sim.py (the table of ld from the objects, a choice of -H per module), lab.py (label
  offsets that give an order), the -H build of src/lib (hbin, H/).

## dc -- DONE (2026-12-09)

dc.h as in System III (no WEGA arrangement of the commons), `$(PLZ)` in dc/Makefile, /bin/dc byte-identical (checkall).
With the System III dc.h and -H the code was exact and 48 of 49 commons of dc1.o in place: `_dummy` (hash 406; 406 MOD,
453 R2 taken) took slot 500 in front of `_symlst`; the original has it behind `_headmor`: slot 500 taken, by FOR. Not
the name on 500: any identifier of dc1.c, dc2.c, dc.h, the System III dc.c, the directives of /bin/cas; the only label
on 500 is `L97`. 14 bytes off with the table of 1983 (without FOR).

## sdiff -- DONE (2026-12-09)

System III source and -H: the code exact, every common but `_odes` (hash 377; 377 AND, 424 F0 taken) in place; it took
471 in front of `_diffdes`, the original has it behind `_diffcmd` (518): slot 471 taken, by EXT. Not the name on 471:
any identifier of sdiff.c, a libc name, an identifier of the System III sources, a later place of its .comm.

## zmenu -- DONE (2026-12-09)

The symbol table in the order of the original (owner 2026-12-07): `char *getenv(), *getlogin();` without `*ctime()` in
front of main (a label offset of -1, one of 3 of 3150 offsets that fit zmenu.o); the members of libc-v1 and
libtermlib-v1 assembled with -H (the original linked such members); cr_put.c of libcurses-v1 with two ifs (`L187` no
longer on slot 363 of `_putpad`). checkall ALL OK, no other user of these libraries changes. Unchanged by D85.

## zmprint -- DONE (2026-12-09, again 2026-12-12)

As zmenu (the same libraries). With D85 (2026-12-12) the symbol table had `_time` behind `_pheader`, `_colflag` (home
1418: `_strcat`, L129, L160; the original has 1512): zmprint.c (written from the binary) declares `long time(); char
*ctime(); int atou(), ttyslot(), ungetc();` in front of phelp (5 labels between main and phelp), byte-identical; its
undeclared ctime is gone with it.

## troff -- DONE (2026-12-12)

V7 troff of 07/26/82 with -H: OLD_D85 of v0 (n1, n3, t6 fit only with it), `~L1`/`~L2` without a slot (`~L2` took 429
before `_oline`), the name in slot 1861 of the table (`_xeibuf` behind `_olinep`). Fitted, troff their one witness (OLDCC.md D17,
D85; OLDCC_LOG.md 2026-12-12).

## neqn -- OPEN

Stopgap: src/cmd/text/neqn.d/bss.c, included by e.y in front of e.h; neqn is built without `-H` (owner, 2026-12-07).
Done when: bss.c and its `#include` gone, `$(PLZ)` back in neqn.d/Makefile, the commons of /usr/bin/neqn in place.

- 2026-12-07: with -H every common but two in place: `_yyv` of e.o (hash 471) and `_keytbl` of lex.o.
- `_yyv`: in place since EXT takes 471 (2026-12-09).
- `_keytbl` (hash 347; 347 RH2, 394 DIV taken) takes 441, in front of `_sp` (515); the original has it behind `_sp`, in
  front of `_token`: slot 535, the chain 347, 394, 441, 488, 535 with `_delim` (hash 347 too) on one of 441 and 488, so
  the other one is taken too. Not a name of the table: 488 must stay free in diff3prog, 441 in grpck (BY refuted). So a
  name or label of lex.o itself.
- 2026-12-09: without bss.c 16 bytes off (`_keytbl`). 2026-12-12, model with D85 and `~L` without a slot: still only
  `_keytbl`/`_sp`; no prefix of numbered frame constants fits it together with troff.
- Next: a label of lex.o (or of a module in front of it) on 441 or 488 by a source form (a declaration, the form of a
  test), as for zmenu and zmprint; build without bss.c and with -H.

## eqn -- OPEN

Stopgap: src/cmd/text/eqn.d/bss.c. The same e.y and the same commons as neqn; its order is that of neqn with `_ebase`
behind `_rfont`, which -H gives there (font, size, integral exact with -H); `_yyv` and `_keytbl` as in neqn. Goes with
neqn.

## ex (edit, vi, view) -- OPEN

Stopgap: src/cmd/ex/exbss.c (280 commons). Done when: exbss.c gone, `-H` in the CCV0A rules of ex/Makefile, /bin/ex and
its links byte-identical; or the measurement that excludes it.

- 2026-11-29 (v0a, 26 modules, the .s of every module after mkstr, xstr and shrink.sh, without exbss.c): the order of
  the declarations gives 44 of 280 in order (16 in place), the PLZ model 250 of 280 (186 in place). The rest are single
  names at another slot: `_ruptible` (model 293) lies between `_io` (192) and `_SO` (212) in the original, `_firstln`
  (612), `_TI` (717), `_initev`, `_AL`, `_UL`, `_Command` and others: about 30 places taken or free otherwise.
- Not measured again since EXT, FOR (2026-12-09), D85 (v0a uses the cparse of v0) and `~L` without a slot (2026-12-12).
- Next: the model again with these; a guess to check first: the strings of xstr and the labels differ from the original.

## ex2.13recover -- DONE (2026-12-12)

Plexus exrecover.c with the WEGA sccsid, ccv0p (no D85), and src/cmd/ex/exrecbss.c: a data module with all 169 commons of
exrecover.o in the order of the original, linked behind crt0.

- 2026-12-04: with -H every block exact and 7 bytes (nb) off: pkill (ex.h) lies in front of nb.
- 2026-12-12: no table and no label can give the order with exrecover.o alone: the original has `_DB`, `_nb`, `_pkill`,
  `_VB`; `_nb` is on its home 952, `_VB` on 968, and `_pkill` (home 894) probes 894, 941, 988: never between 952 and
  968. So the original had the commons in a module of its own; exrecbss.c holds all of them (before: only up to nb and
  pkill, a cut that made the name in slot 1861 move `_ospeed`). With it the table does not matter for exrecover.

## Decisions

- Owner 2026-11-29: dc is parked here; the other programs of 166 go on.
- Owner 2026-12-07: neqn keeps bss.c until the order is understood.

## Log

- 2026-11-29: created from 166; ex added (owner): found with exbss.c while 166 unified the bss lists, PLZ model 250 of 280.
- 2026-12-04: ex2.13recover added (owner): exrecbss.c as the stopgap.
- 2026-12-09: zmenu, zmprint exact (labels of ccv0, the library members with -H); sdiff exact (EXT, FOR; BY refuted by
  checkall); dc with the System III dc.h exact; neqn without bss.c 16 bytes off.
- 2026-12-12: troff exact (D85, `~L` without a slot, a name in slot 1861); ex2.13recover: a data module of all its commons; D85 into v0, zmprint declares five names; the numbered frame
  constants refuted (troff against neqn); the PLZ documents searched (no word for the slots).

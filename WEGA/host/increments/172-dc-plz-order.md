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
| neqn | DONE 2026-12-12 | - |
| eqn | DONE 2026-12-12 | - |
| ex (edit, vi, view) | OPEN | exbss.c: 29 of 282 commons off without it |
| ex2.13recover | OPEN | exrecbss.c: `_nb`, `_SR` off without it |

## Goal

Every program of this list with `-H` alone, without a file that sets the order of its commons, byte-identical; or the
measurement that excludes it (recorded in OLDCC_LOG.md), and the stopgap stays.

## Read first

- OLDCC_LOG.md, 2026-11-29 "the PLZ order is per program: -H of the old cas" (the dc measurement).
- OLDCC.md D17 (the option -H), D85 (two labels more for each function of v0); host/recon/asorder.py (the model).

## The PLZ order: what is known (2026-12-12)

- Table: the permanent names of /bin/as, then EXT (471), FOR (500) and a name in slot 1861 (TRACE has the slot; which
  name is not known): witnesses sdiff, dc, troff. BY (441) is refuted by grpck and diff3prog. The name in 1861 moves no
  other program of v0 (109 files) or v0p (57 files) but ex2.13recover (`_ospeed`, home 1861), whose exrecbss.c lists all its commons for now. A probe of the real old cas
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

## neqn -- DONE (2026-12-12)

System III sources with the WEGA sccsids, `$(PLZ)` in neqn.d/Makefile, bss.c gone: byte-identical by the rules of v0 since
2026-12-12 (OLD_D85, `~L` without a slot), a real build. Before: 2026-12-07 two commons off (`_yyv`, `_keytbl`), `_yyv` in
place by EXT (2026-12-09), 16 bytes off (`_keytbl`) without D85.

- The model (asorder.py) still shows `_keytbl` in front of `_sp` with D85; the real build has it in place: the model
  misses something of the real cas here (as for diff3prog with BY). Tried in the model before the build and not needed:
  block-level extern data written through their label (`L81 := _keytbl` at the end; cparse OLD_D86 and an alias in the
  old cas, built and taken out again).

## eqn -- DONE (2026-12-12)

As neqn (the same e.y and commons, `_ebase` behind `_rfont` by -H): bss.c gone, `$(PLZ)` in eqn.d/Makefile, byte-identical.

## ex and ex2.13recover: the source (2026-12-12)

- Source: 2.9BSD `usr/src/ucb/ex/ex2` (ex/vi 2.13; unix-history-archive), the base of record (owner 2026-12-12). Plexus
  `cmd/plx/ex` is the same but for 2 lines of expreserve.c (371 against 373 changed lines to our tree, the WEGA edits);
  2BSD, 3BSD (3.2) and 2.9BSD ex3 are far (2900 to 5400 lines); V7 and System III have no ex. 2.9BSD `makefile.u3`
  (UNIX 3.0) has our option list (`-DLISPCODE ... -DBEEHIVE`) and the chain mkstr, xstr, cc.
- No version has a data module: the variables are definitions in the headers (ex.h, ex_tty.h, ...), every module
  includes them, ld merges the commons, and their order is that of the module that names them first (ex.o for ex,
  exrecover.o for ex2.13recover). exbss.c (2026-11-24) and exrecbss.c (2026-12-04) are our stopgaps, written while the
  PLZ order was not understood; the original had no such file (no version of the source has one, and nobody would write
  one after taking ex over as it is).
- The code of ex.o and exrecover.o is byte-identical; what differs can only be what the assembler enters into its table
  in front of the commons: the labels (their numbers follow the declarators of the headers, the strings, D85 of v0),
  names the compiler writes, the order of first mention. Our ex.h differs from 2.9BSD in 16 lines, ex_tune.h in 2 (WEGA
  edits, partly reconstructed): a declaration more or less there moves every label behind it (as for zmenu, zmprint,
  troff).

## ex (edit, vi, view) -- OPEN

Stopgap: src/cmd/ex/exbss.c (280 commons). Done when: exbss.c gone, `-H` in the CCV0A rules of ex/Makefile, /bin/ex and
its links byte-identical.

- 2026-11-29 (v0a, 26 modules, without exbss.c, model): the order of the declarations gives 44 of 280 in order, the PLZ
  model 250 of 280.
- 2026-12-12, real build without exbss.c, `-:a-H` on x.s (EXT, FOR, the name in 1861, D85 of the cparse of v0, which v0a
  uses, `~L` without a slot): code and data equal, 29 of 282 commons off (2552 bytes; the model: 26): `_ruptible`,
  `_intty`, `_nleft`, `_UPPERCASE`, `_firstln`, `_OCOLUMNS`, `_die`, `_TI`, `_XB`, `_DC`, `_anymarks`, `_inopen`,
  `_argc`, `_ED`, `_BT`, `_obuff`, `_Command`, `_altfile`, `_DM`, `_costCM`, `_xCR`, `_outcol`, `_xchng`, `_nflag`,
  `_vcnt`, `_hold`, `_workcmd`, `_lastvgk`, `_splitw`. Block-level extern data at the end of the module (model) changes
  nothing.
- 2026-12-12, step 1 and 2 of "how to go on" (model, ex.o alone, its 176 `.comm`):
  - The headers: ex.h differs from 2.9BSD only by setret.h/ret_buf for setjmp.h/jmp_buf (WEGA has no setjmp.h; both
    headers hold one typedef, no declarator) and ex_tune.h by the path of EXSTRINGS (one string either way): no label moves.
  - The `.comm` of ex.s come first, before any label: label offsets (-60 .. +60) change nothing (26 off always).
  - One name more at any place of ex.s with any hash: none gives fewer than 13 off; the order of entry (declaration,
    reverse, alphabetic, that of the original) does not decide either. What decides is the set of taken slots.
  - The slots ex.o needs taken or free: 13 of the 24 off need a slot that the EPU names hold (FSUB, FSUBD, F6, FCPFX,
    FLDTQ, FCPZ, FCP, NAN, INV, DBL, PC2, FUN, SOTDRB through probing). The table without the EPU block (FABS .. PROJ, the
    end of the table of /bin/as, appended last): 11 off (`_UPPERCASE`, `_firstln`, `_die`, `_TI`, `_pkill`, `_HZ`, `_DC`,
    `_Command`, `_altfile`, `_TE`, `_argc0`); without the EPU_RANGES of /bin/as (no -f): 13. EXT, FOR, TRACE change
    nothing for ex.o.
  - ex2.13recover the other way: with the EPU names 3 off, without them 19 to 20. ex is v0a, exrecover v0p: two times,
    two assemblers is possible (an as before the EPU names for ex).
  - The rest without the EPU block: the homes 585, 717, 894, 1188, 1572 (then 1754, 1770) taken leaves `_firstln`,
    `_die`, `_HZ` off; that is fitted, not a finding. 894 is the home of `_pkill` in both ex and exrecover.
  - Real build (2026-12-12, measurement only: the old cas with plzperm.h without FABS .. PROJ, ex without exbss.c,
    `-:a-H` on x.s): 12 of 282 commons off (29 with the EPU names): `_UPPERCASE`, `_firstln`, `_die`, `_TI`, `_pkill`,
    `_DC`, `_Command`, `_altfile`, `_TE`, `_argc0`, `_lastcnt`, `_altdot`. The model holds.
  - Not it (model, without the EPU block): the jp stubs of shrink.sh in front of the commons (10 off), the `.comm` at the
    end of the module or at their first use (21), names cut to 6, 7, 9 or not cut (8 is right), words of the PLZ manuals
    in the slots 585, 717, 894, 1188, 1572 (none fits). `_commands` (cut `_command`) has the home 1572 of `_Command`: in
    front of the commons it would put `_Command` right.
  - Measured with the real /bin/as (host/recon/asorder.d/probe.sh, the 176 names of the `.comm` of ex.s cut to 8):
    without -f 13 off, with -f 25; uncut names 24. ex2.13recover (its names): with -f 5, without 21. So ex was assembled
    without -f and exrecover with it; a natural reading (a guess): the driver passes -f, the .s of ex after shrink.sh was
    assembled by hand.
  - The 13 left are exactly the 13 descents of the slots along the order of the original: each lies one or more probes
    further on. An exact search (every common a slot of its probe chain, the slots rising in the order of the original)
    has no solution by taking more slots alone: permanent names must be missing. DBL must be (so the whole EPU block
    FABS .. PROJ, not only the EPU_RANGES of -f), and then at least 5 more, e.g. UGE (slot 664 for `_die`), SUB, LDA,
    `$FI`, `$SDEFAULT` (alternatives exist; basic mnemonics missing is not plausible). Not it either: another table size
    or step (2039/47 is clearly best), the permanent names left out or entered after the module's names (30),
    single or paired extra slots, stub names before the commons in any naming scheme, deleting `.comm` of names that are
    data elsewhere, the 13 entered at their first use (none is used in ex.o's code).
  - The other 25 modules (model, the commons each names first): without -f all in order but `_lastcnt` (ex_cmds2, 61
    commons: 1 off without -f, 5 with -f); so every module of ex was assembled without -f, and the open part is ex.o
    (11 to 13) and `_lastcnt`. `_lastcnt` needs slot 124 taken before it (then 171); names whose chain gives 124:
    `_putreg`, `_nonzero` (home 124), `_deleten` (30), `_newline`, `_vrepain` (77). Every function declared in the
    headers entered in declaration order with the commons puts `_lastcnt` right (`int putreg();` of ex.h comes before
    ex_vis.h) but moves 4 others (`_holdupd`, `_WCOLS`, `_Peekkey`, `_INS`); only the declared ones the module uses, or the
    defined function names in front, change nothing.
  - `_die`, `_firstln` and `_vmacbuf` are used nowhere in the code of ex: the binary fixes only their gaps, not which of
    them stands where; their places in target.txt are ours. Without them as constraints (they still take their slots)
    and with the table without the EPU block no permanent name has to be missing (exact search), and ex.o comes out
    exactly with 8 more taken slots: 980 (`sp`: the alias `sp := r15` at the head of every .s, entered; it puts `_HZ`
    right) and the homes of 7 commons, 585 `_UPPERCASE`, 717 `_TI`, 894 `_pkill`, 1188 `_DC`, 1572 `_Command`,
    1754 `_CM`, 1770 `_xCR` (each must find its home taken). `_commands` (cut `_command`, a jp stub of ex.o) has 1572;
    nothing else of ex.o hashes to the others (not the stub names in any scheme, not struct members, not the
    identifiers of ex.c; `FLD` of the EPU block has 894). Open: what took those 7 homes.
  - With `FLD` (the only EPU name that helps alone) in the table without the EPU block, plus `sp`: `_pkill` right too;
    left the homes 585, 717, 1188, 1572, 1754, 1770 (`_UPPERCASE`, `_TI`, `_DC`, `_Command`, `_CM`, `_xCR`). No word of
    the CPU manuals or the PLZ manuals hashes there (585 KEYWORDS, 1188 ROOM only), nor the section names of as
    (`x_p`, `x_d`).
- ex2.13recover, real build without exrecbss.c (2026-12-12): its code uses only 32 of its 174 commons; the binary fixes
  the others only by their sizes. With the cas of today 10 bytes off: `_nb` (+4) and `_vercnt` (-2) of the used ones
  (`_pkill`, `_ospeed`, `_WECHO` around them). With a cas without TRACE: 7 bytes, only `_nb` (`_pkill`, 4 bytes, stands
  in front of it, behind it in the original). `_pkill` needs 894 (FLD there) and 941 taken: no name of exrecover.s
  reaches 941, and in ex 941 must stay free (`_pkill` lies between 932 and 968 there).
- One pattern for all (2026-12-12, model): the fitted names of the table are each the first free slot of a common's own
  probe chain: EXT 471 (sdiff, `_odes` 377, 424, 471), FOR 500 (dc, `_dummy` 406, 453, 500), TRACE 1861 (troff, the home
  of `_xeibuf`), exrecover 941 (`_pkill` 894 FLD, 941). As if that common were entered twice, as two entries, and the
  object order followed the second. ex.o comes out exact so: the table without the EPU block, `sp` entered, and
  `_UPPERCASE`, `_TI`, `_DC`, `_Command`, `_CM`, `_xCR`, `_pkill` entered twice (`_die`, `_firstln`, `_vmacbuf` free).
  Every common twice, or every name: 39 to 53 off. What selects these names is open: not the number of uses, not the
  declaration (one each), not bit 15 of the raw hash, not their neighbours in the `.comm` list.
- The twice-entered names of every program (model, /bin/as table without EXT, FOR, TRACE, `sp` entered, the order of
  the exact builds by nm, names the code does not use left free; greedy search): dc `_dummy`; sdiff `_odes`; troff
  `_xeibuf`; ex `_CM`, `_Command`, `_DC`, `_TI`, `_UPPERCASE`, `_lastcnt`, `_pkill`, `_xCR` (table without the EPU
  block); ex2.13recover none for its 32 used names (the gaps of the unused ones: real build, 7 bytes `_nb`/`_pkill`).
  `sp` entered changes none of dc, sdiff, troff. In every case the only identifier of the preprocessed source that
  can reach the needed slot is the name itself; labels reach it only if entered earlier (dc). Not the rule: the probe
  count at entry, the occupancy around the slot (+-1, +-47), a static name, a declared function or extern, the first
  module with a common instead of a reference (ld), every name or every common twice (order by first or second copy),
  `~L1`, `~L2` new in every block.
- Measured on the real /bin/as (2026-12-12, host/recon/asorder.d/README.md): probe.sh had a module of one letter,
  which as refuses (no module, no sections); fixed. A valid module enters its sections `M_p`, `M_d` first, and with
  them the model gives random200 exactly (`pr_d` pushes `_vdw` from its home 197). `internal` names, constants and
  labels take slots without being in the object; as never makes two entries of one name (a second role merges, and
  the name is then dropped from the object); names in other case are two entries with one home. So a common entered
  twice cannot come from as itself: the slot in front of it is taken by another name that is not in the object
  (an internal, a constant, a label or a section name of the original module). Not found yet which: the section
  names of the file names (dc1, sdiff, n1, ex, x, ex_cmds2, exrecover) and forms of the 7 function names of ex.c do
  not hit the slots.
- The old cas shares the symbol table of the PLZ assembler (hash, 2039/47, the permanent names, -f; a guess: the same
  code); its own names in lower case would be other entries with the homes of the upper case permanent names. Single
  lower case names in front of the commons explain single cases exactly: `and` (sdiff: AND 377, F0 424, then 471 =
  EXT), `r2` (dc: R2 453 in the chain of `_dummy`, then 500 = FOR), `fld` (ex without the EPU names: 894 for `_pkill`;
  exrecover with -f: FLD 894, then 941). But not as a table: of the 403 names of pstdata.h 135 alone make it worse
  (add, ret, jp, test, ...), all of them 15 to 81 off; every token of the .s entered at its first appearance, or the
  commons at the end of the module: worse (dc 12, ex 25 to 36).
  The lower case twin of every one of the 441 permanent names alone (in front of the commons): 8 help (LONG, MOD, R2,
  AND, MRES, TRIRB, FLD, F0, at the places 22, 26, 43, 146, 231, 323, 356, 388 of the table), about half make it
  worse, spread over the whole table: no range or group of the table is a natural set. Before the commons a .s has only
  `fp := r15; sp := r15;`, so ex.o's 8 slots cannot come from twins entered on use.
- All 43 programs with -H (the 40 single-module rules of src/cmd/Makefile, dc, troff, ex, exrecover; .s by their
  compiler, the order of the exact builds; `_environ` left out, crt0 not modelled): with the table of today without
  EXT, FOR, TRACE (with -f) 38 are in order; twice-entered names needed only by dc `_dummy`, sdiff `_odes`, troff
  `_xeibuf`, grpck `_delim` (FOR's work there) and ex (8, without the EPU block). No program but ex is better without
  -f. The twice names have no common place in their `.comm` list (last, middle, first) or size. A second, invisible
  entry of a form derived from every name (without `_`, cut to 7, with `~`, `.`, `__`, `S`, a `_` behind) makes all
  worse (20 to 109 off against 13).
- The code of cas (src/cmd/cas, byte-exact with /bin/cas; the old cas is our reconstruction of it): the scanner looks a
  name up (stlook, the chain of hash(1000)); not found, it is NEWNAME and the parser enters it (stenter, which never
  looks: every call is a new entry, and plzadd follows every call). Two entries of one name come only from a
  redefinition in another block (defsym, mode 6: `~L1 :=` of every function) or from a new name scanned a second time
  before the parser has entered the first (lookahead). Neither fits the `.comm` lines of ex.o in front of every block;
  the shipped cas keeps its own table (hashtab[1000]), so watching it run tells nothing about the slots.
- No label offset (-60 .. 60) makes dc, sdiff, grpck or troff exact without EXT, FOR, TRACE; no internal name of cas
  ('', '.', '$', the directives, ...) lands on a needed slot; the best EPU subset for ex is FLD alone (8 off). A fixed
  list of names in the table (as EXT, FOR) cannot hold ex either: the 8 slots of ex as fixed names break cb (`_string`)
  and pcat (`_intnode`) and move `_dirtcnt` of ex; `sp` entered, which ex needs (`_HZ`), breaks grpck (`_baddigi`).
  So the slots of ex are its own, not of a table, and no natural cause in the code or the sources has been found.

## ex2.13recover -- OPEN

Stopgap: src/cmd/ex/exrecbss.c (all 169 commons of exrecover.o in the order of the original; before 2026-12-12 only those
up to nb, pkill). 2.9BSD exrecover.c with the WEGA sccsid, ccv0p (no D85).

- 2026-12-04: with -H every block exact and 7 bytes (nb) off.
- 2026-12-12 (model, without exrecbss.c): `_nb` and `_SR` off. `_SR` (home 980) needs 980 taken; `_pkill` (home 894:
  894, 941, 988) lies between `_nb` (952) and `_VB` (968) in the original: with exrecover.o alone that needs a chain of
  further taken slots (`_VB` and the names behind it move too). No label `L<n>` hashes to 941; `sp` (980) and `fp` (441)
  of the header of every .s are not in the table (grpck, curses would move).

## ex and ex2.13recover: how to go on

1. The headers against 2.9BSD: ex.h (16 lines), ex_tune.h (2): which of the WEGA edits are proven by the binary (code,
   strings), which are reconstructed; a declarator more or less in front of the code moves the labels.
2. The label search per module, model first, then a real build: for ex.o (first mention of nearly all commons) and
   exrecover.o the label offsets (uniform from the start, or from a place) that give the order of the original, as for
   troff and zmprint (tmp/tmp/var: lab*.py, zm*.py).
3. For an offset found: its natural form in the source (a declaration of 2.9BSD that WEGA's header has or lacks, a
   string, a function), not an added line; a real build, then checkall.
4. ex: the strings of xstr and mkstr (x.c, xs.c of 2.9BSD, `ex2.13strings`) and shrink.sh decide which labels and names
   are in the .s; check that ours give the .s of the original module (the stubs of shrink.sh enter names too).
5. Only when 1 to 4 give nothing: the exact conditions (which slots taken or free when) as the measurement, and the
   stopgaps stay with that reason.

## Decisions

- Owner 2026-11-29: dc is parked here; the other programs of 166 go on.
- Owner 2026-12-07: neqn keeps bss.c until the order is understood (done 2026-12-12).
- Owner 2026-12-12: 2.9BSD ex2 (2.13) is the source of ex; ex and ex2.13recover open again (no data module in any version).

## Log

- 2026-11-29: created from 166; ex added (owner): found with exbss.c while 166 unified the bss lists, PLZ model 250 of 280.
- 2026-12-04: ex2.13recover added (owner): exrecbss.c as the stopgap.
- 2026-12-09: zmenu, zmprint exact (labels of ccv0, the library members with -H); sdiff exact (EXT, FOR; BY refuted by
  checkall); dc with the System III dc.h exact; neqn without bss.c 16 bytes off.
- 2026-12-12: troff exact (D85, `~L` without a slot, a name in slot 1861); exrecbss.c lists all commons of exrecover; neqn, eqn without bss.c; ex: 2.9BSD ex2 as the source, ex and ex2.13recover open (no data module in any version); D85 into v0, zmprint declares five names; the numbered frame
  constants refuted (troff against neqn); the PLZ documents searched (no word for the slots).

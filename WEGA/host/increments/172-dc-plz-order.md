# 172 The PLZ order (-H of the old cas) and the names the table lacks

## Status

In work (parked from 166 by the owner 2026-11-29). Every program below is byte-identical in the tree; OPEN means: its
order still comes from a file that sets the order of its commons (exbss.c, exrecbss.c) instead of `-H` alone.

| Program | State | What remains |
|---|---|---|
| dc | DONE | - |
| sdiff | DONE | - |
| zmenu | DONE | - |
| zmprint | DONE | - |
| troff | DONE | - |
| neqn | DONE | - |
| eqn | DONE | - |
| ex (edit, vi, view) | OPEN | exbss.c; without it 12 of 282 commons off (real build without -f) |
| ex2.13recover | OPEN | exrecbss.c; without it 7 bytes off (`_nb`; real build, table without TRACE) |

## Goal

Every program of this list with `-H` alone, without a file that sets the order of its commons, byte-identical. A
mechanism that is fitted to the data, not found in a source, is marked as fitted (host/HOWTO_reconstruct.md, phase B).

## Read first

- OLDCC.md D17 (the option -H, the table), D85 (two labels more for each function of v0); host/recon/asorder.py (the
  model), host/recon/asorder.d/README.md (the measurements on the real /bin/as).

## What is established

### The table and its hash

- The order of the symbols in an object of the old cas is the order of the slots of the hash table of the PLZ
  assembler /bin/as: 2039 slots, the hash of the length byte and the characters (folded to upper case), open
  addressing with the step 47, the permanent names of as entered first; the EPU names (FABS .. PROJ, the end of the
  table) only with -f. ld allocates the commons in the order of the symbol tables, module by module, at their first
  mention (undefined references included).
- A name of a module counts with its first 8 characters (cpp `_bufstack`; ex: 6, 7, 9 or no cut are all worse).
- The table size and step are those of as: for ex every other size (1009 .. 4093) and step (1 .. 61) is far worse.
- The table of today plus three names it lacks, EXT (471), FOR (500) and TRACE (1861), gives every program with -H but
  ex and ex2.13recover exactly (checkall). These three are fitted: no document names them, and each is exactly the first
  free slot in the probe chain of one common (sdiff `_odes`: 377 AND, 424 F0, 471; dc and grpck `_dummy`, `_delim`: 500;
  troff `_xeibuf`: its home 1861).

### What /bin/as enters (measured, asorder.d/README.md)

- A module needs a name of two characters or more and its `end`; as enters its sections `M_p`, `M_d` first. With them
  the model gives the 200 random names exactly.
- `internal` names, constants (`:=`) and labels take a slot but are not in the object; a label keeps its slot after its
  procedure.
- as never makes two entries of one name: a second role (a label or a constant, then `external`) merges with the
  first, and the name is then not in the object at all. A name in other case is another entry with the same home.
- An `external` name with a type becomes a common in the object.

### The old cas

- The old cas is our reconstruction of the shipped /bin/cas (src/cmd/cas) with the PLZ table (OLD_CAS, -H): the scanner
  looks a name up; a name not found is entered by the parser (stenter, which enters without looking, and every entry
  goes into the PLZ table). The shipped cas keeps its own table (hashtab[1000]), so it shows nothing of the PLZ slots.
- Labels `L..` take slots, the frame constants `~L1`, `~L2` do not (troff). The header aliases `fp`, `sp` are not entered
  (grpck, curses).
- ccv0 numbers its labels on from one per external declarator (a string one, a function definition two, with D85 four):
  a declaration in front of a function moves every label behind it (zmenu, zmprint, cr_put.c of libcurses-v1).

### ex and ex2.13recover

- Source: 2.9BSD `usr/src/ucb/ex/ex2` (ex/vi 2.13), the base of record. Plexus `cmd/plx/ex` is the same but for 2 lines
  of expreserve.c; V7 and System III have no ex. 2.9BSD `makefile.u3` has our option list and the chain mkstr, xstr, cc.
- No version of the source has a data module: the variables are definitions in the headers, and their order is that
  of the module that names them first. exbss.c and exrecbss.c are ours.
- ex.c and the headers are those of 2.9BSD but for the WEGA edits, which are needed and move no label: setret.h and
  ret_buf for setjmp.h and jmp_buf (one typedef either way), the path of EXSTRINGS (one string either way), a `.exrc` in
  the current directory (in the code of ex).
- The code of ex.o and exrecover.o is byte-identical with and without the data modules; only the order of the commons
  differs.
- In ex.s the `.comm` stand first, in the order of the declarations, before any label and any code: labels and their
  numbers cannot act on ex.o.
- ex was assembled without -f, ex2.13recover with it (the real /bin/as with the names of the `.comm`: ex 13 off without
  -f, 25 with it; exrecover 5 with -f, 21 without). A guess: the .s of ex was assembled by hand after shrink.sh, the
  driver passes -f.
- Of the 26 modules of ex only ex.o (8 to 13 off) and `_lastcnt` (ex_cmds2.o) are not in order; every other module is.
- The code of ex uses `_die`, `_firstln`, `_vmacbuf` nowhere: the binary fixes their gaps, not which of them stands
  where. ex2.13recover uses 32 of its 174 commons; the others are fixed only by their sizes.
- Real builds without the data modules: ex with a table without the EPU block 12 of 282 commons off; ex2.13recover with
  a table without TRACE 7 bytes off (`_nb` behind `_pkill`; with TRACE 10 bytes, `_ospeed` off too).
- In the model ex.o is exact with the table without the EPU block, `sp` entered and 8 more taken slots: the first free
  slots of `_UPPERCASE` (585), `_TI` (717), `_pkill` (894), `_DC` (1188), `_Command` (1572), `_CM` (1754), `_xCR` (1770)
  and, in ex_cmds2.o, `_lastcnt` (124). ex2.13recover needs 941 taken before `_pkill` (894 is FLD with -f); ex needs 941
  free.

## The programs

### dc -- DONE

dc.h as in System III, `$(PLZ)` in dc/Makefile. Code exact; `_dummy` needs slot 500 taken (FOR).

### sdiff -- DONE

System III source, `$(PLZ)`. Code exact; `_odes` needs slot 471 taken (EXT).

### zmenu -- DONE

`char *getenv(), *getlogin();` without `*ctime()` in front of main (a label offset of -1); the members of libc-v1 and
libtermlib-v1 assembled with -H; cr_put.c of libcurses-v1 with two ifs.

### zmprint -- DONE

As zmenu; with D85 it declares `long time(); char *ctime(); int atou(), ttyslot(), ungetc();` in front of phelp.

### troff -- DONE

V7 troff of 07/26/82 with -H: OLD_D85 of v0, `~L1`/`~L2` without a slot, TRACE in slot 1861 (`_xeibuf` behind
`_olinep`). Fitted, troff their one witness.

### neqn -- DONE

System III sources with the WEGA sccsids, `$(PLZ)`, bss.c gone: exact by the rules of v0 (OLD_D85, `~L` without a slot).
The model still shows `_keytbl` in front of `_sp`; the real build has it in place.

### eqn -- DONE

As neqn (the same e.y and commons): bss.c gone, `$(PLZ)`.

### ex (edit, vi, view) -- OPEN

exbss.c (280 commons) sets the order. Done when exbss.c is gone, `-H` is in the CCV0A rules of ex/Makefile and /bin/ex
and its links are byte-identical. What is missing: what takes the 8 slots (see "What is established"); no natural
cause found.

### ex2.13recover -- OPEN

exrecbss.c (all 169 commons of exrecover.o) sets the order. 2.9BSD exrecover.c with the WEGA sccsid, ccv0p. What is
missing: slot 941 taken before `_pkill`, and slot 1861 free for `_ospeed` while troff needs it taken.

## What was investigated and what it showed

### The table

- Words for the slots of EXT, FOR, TRACE and of ex: the PLZ/ASM manual (appendix D), the PLZ/SYS report and grammar,
  the Z8000 CPU manuals: none (EXT and FOR are not reserved words there).
- An older as without the EPU names for ex: refuted by the dates (troff 07/82 with them, ex 10/82); -f explains it.
- Missing permanent names for ex (an exact search of the slots): with all names fixed, DBL must go (the EPU block),
  then UGE, SUB, LDA and more: basic mnemonics, not plausible. With `_die`, `_firstln`, `_vmacbuf` free no permanent
  name has to go.
- A subset of the EPU names for ex: FLD alone helps (894), no other.
- A fixed list of extra names (as EXT, FOR) for ex: its 8 slots break cb (`_string`) and pcat (`_intnode`) and move
  `_dirtcnt`; `sp` entered breaks grpck (`_baddigi`). The slots of ex are its own.
- The table kept from module to module, in link, reverse or alphabetic order: far worse (38 to 46 off).

### The order of entry in a module

- The `.comm` in another order (reverse, alphabetic, the order of the original), at the end of the module, at their
  first use: no better or worse.
- Function names in front of the commons (the defined ones, the called ones, the declared ones): the declared functions
  in declaration order put `_lastcnt` right (`int putreg();` of ex.h has home 124) and move 4 others; the others change
  nothing.
- The jp stubs of shrink.sh in front of the commons, under any naming scheme: at best 10 off.
- Label offsets (-400 .. 400) with the `.comm` first or last; for dc, sdiff, grpck, troff without EXT, FOR, TRACE
  (-60 .. 60): none fits.
- `~L1`, `~L2` as an entry once, or new in every block (as defsym of cas does): worse for troff.

### One name entered twice

- The fitted slots of all programs are each the first free slot of one common's own probe chain, as if that common were
  entered twice. Over all 43 programs with -H (the table without EXT, FOR, TRACE): needed by dc `_dummy`, sdiff `_odes`,
  troff `_xeibuf`, grpck `_delim` and ex (8 names); the other 38 are in order without.
- What would select them: not the number of uses, the kind of declaration, a static or extern, the size, the place in
  the `.comm` list, bit 15 of the raw hash, the probe count at entry, the occupancy around the slot, the first module
  with a common (ld). Every name or every common twice: far worse.
- as itself never makes two entries of one name (measured); in cas only a redefinition in another block or a name
  scanned twice before it is entered can, and neither fits the `.comm` lines of ex.o.
- Within each source only the name itself reaches its needed slot: no other identifier, static, declared function, local
  name or struct member does (`_n` 717 and `_commands` 1572 for ex are single hits).

### Names the tool could enter

- Section names of as for the file names (dc1, sdiff, n1, ex, x, ex_cmds2, exrecover) and forms of the 7 function names
  of ex.c: no hit.
- Lower case twins of the permanent names (cas spells its mnemonics in lower case): single ones explain single cases
  exactly (`and` for sdiff, `r2` for dc, `fld` for `_pkill` in ex and exrecover), but as a set no: of the 441 twins 8
  help, about half harm, spread over the whole table; the 403 names of pstdata.h all together 15 to 81 off; every token
  entered at its first appearance: worse.
- Internal names of cas ('', '.', '$', the directives) and a second, derived form of every name (without `_`, cut to 7,
  with `~`, `.`, `__`, `S`, a trailing `_`): no hit, or worse (20 to 109 off against 13).

### Tools

- The model: host/recon/asorder.py; the measurement on the real as: host/recon/asorder.d/probe.sh (fixed 2026-12-12: the
  module of one letter was refused by as).
- Scratch scripts in tmp/tmp (exs/, exr2/, twice/ with the .s of all 43 programs) and the scratch pad of the session.

## Open

What takes the 8 slots of ex and slot 941 of ex2.13recover (and, if they are of the same kind, the slots of EXT, FOR and
TRACE). The sources, the code of cas, the measurements of as and the documents give no natural cause; a mechanism fitted
to ex alone would be a fitted switch or a fitted data module.

## Decisions

- Owner 2026-11-29: dc is parked here; the other programs of 166 go on.
- Owner 2026-12-07: neqn keeps bss.c until the order is understood (done 2026-12-12).
- Owner 2026-12-12: 2.9BSD ex2 (2.13) is the source of ex; ex and ex2.13recover open again (no data module in any version).
- Owner 2026-12-12: no new switches; one mechanism of the tool that holds for all programs is wanted, no `-HH` ways.

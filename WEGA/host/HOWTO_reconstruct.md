# HOWTO: reconstructing a WEGA binary

Goal: `make install` gives the original, `cmp` is the only proof (`checkall`). Bugs of the original are rebuilt and listed in `KNOWLEDGE.md`, "Bugs and quirks". Rules of the project: `../CLAUDE.md`. The plan: `increments/README.md` (the programs: increment 160 with its parts 167, 168, 169; PLZ: 170).

Phase A of a program is done in the running session, step by step, from `setup.py` to the commit; no subagents (the definitions in
`.claude/agents/` stay, used only when the owner names them). Phase B (an open block that needs the compiler) follows when phase A
is through, for the open blocks of one or several programs with the same mechanism.
Phase B is the final phase: it ends only with the program byte-identical. Leaving it in `OPEN` of checkall is never a
result of phase B; when only a fitted mechanism (a switch, a compiler version of its own, a tool option) gives the bytes,
it is taken and marked as fitted, with its one witness, in `OLDCC.md` and `findings.json` (owner 2026-12-12).

## Working rules (context economy)

What costs context is the output of the tools, not the thinking. Rules:

- The state is in `compare/NAME/findings.json` (name, file, status, note of every function, kept up to date after every function),
  not in the conversation.
- Never print a whole disassembly or diff into the conversation. Segmented: `odisc.py -s FUNC` (calls, strings, size), `odisc.py -o FUNC`
  (listing to a file, then `sed -n a,bp`); nonsegmented: `odis.py FUNC` (the listing of one function, `odis.py LO HI` a range), `fnc.py FILE.c FUNC ...` (one line per function, the diff in `tmp/tmp/fnc/FUNC.diff`), `fnc.py -a FILE.c`
  (only the names that are not OK). A diff is read in parts (`sed -n`), a listing only for the function in hand.
- Write the draft of a function from the outline and the listing, compile and compare it at once; at most 6 attempts per block, then note
  it in `findings.json` and go on. A recurring cause is written once, as a cluster of `findings.json` (phase A, below), not in every note again.
- After each function: `findings.json` (name, file, status, note; `rename.py [-m]` for names), `make part`; a commit per module step.
  A case block or tail of the original that belongs to a function gets `part_of: FUNC` (fnc.py takes it into the range), no note.
  A note says only what is odd in the source (dead code, an unused local, a goto form, a guessed name, a bug of the original),
  not what was tried: attempts go to `OLDCC_LOG.md` when they concern the compiler, else nowhere.
- When fnc.py has every function masked-equal, the program is not done: link it and compare strictly (Phase B, framemap.py);
  the masked compare hides frame layout, constants, globals and members (gopt: about 50 functions).
- A program with a host port (`host/cc/*`, `host/cas`, ld, ar, ...): a change of its source in `src` goes into the host copy
  in the same commit; the host build without warnings with gcc and clang (`make -B`, `make -B HOSTCC=clang`), then its
  corpus `[host]` (`host/tools/corpus.sh --host NAME`).
- Before trying anything on an open problem: `grep` its topic in `OLDCC_LOG.md` and the program's `findings.json`; what was
  tried stands there (the HANDOFF is only a summary).
- Every `z8k-emu` run gets `timeout N`; after a run, and after stopping one, look for leftovers (`pgrep -x z8k-emu`; never
  `pkill -f` with a pattern that matches the own shell): experimental builds can loop.

## Phase A

Never in phase A: change a compiler pass or a switch, change cas, edit a shipped header, write odd forms to force bytes, spend more than 6 attempts on one function. When stuck: note it and go on. A function left open is a normal result.
Phase A looks for changes of the source only (forms, options, headers of the build, WEGA's own edits). Differences that no
source change removes are kept for phase B in `findings.json`: grouped into clusters where several functions show the same
kind of difference (probably one cause), each with its functions, what was tried and the findings or guesses so far. A trace
of a pass (KDBG, poptrace) is phase B (owner 2026-11-23).
Every program leaves phase A with three things, whether it is byte-identical or not (owner 2026-11-30): its corpus
(step 4, with its line in `compare/CORPORA`: checkall runs only the corpora listed there), its Makefile target and its install (step 2: `make install` builds and installs it). One that is not
byte-identical yet goes into `OPEN` of `host/tools/checkall.sh` (reported, not counted), so that checkall builds it and its
corpus runs.

1. **Setup: `python3 host/recon/setup.py NAME [ORIG]`** (ORIG below the WEGA root, default `bin/NAME`; nonsegmented programs, E707 or E711; the library part includes a termlib linked before the libc).
   It does the mechanical start and prints a report (RESULT, SCCS, SOURCE, DATE, COMPILER, OWN_LIM, LIBC, FILES); an existing
   source, `progcfg.py` or `findings.json` is kept. What it does, and what is decided from it:
   1. **SCCS lines.** The `@[$]` strings of the binary name the own source files, their order and dates; several lines mean
      several files, a date other than System III's means WEGA changed it.
   2. **Source from System III** (`tmp/sys3/usr/src`, the path of `src/COVERAGE.md`, else `cmd/NAME.c` or `cmd/NAME/`), copied
      unchanged to the same place in the V7 layout: a single file to `src/cmd/NAME.c` (its rules in `src/cmd/Makefile`: SIMPLE,
      `ranlib`, `size` are the pattern), a directory to `src/cmd/NAME/` with its own Makefile (`dc/Makefile` is the pattern).
      A source not below `cmd` is only named. What WEGA changed against System III goes later to `compare/NAME/SYSIII.md`.
      For what is specific to the Z8000 the Plexus sources (`tmp/plexus`) are the second base; they may be copied from too (owner 2026-11-22). Without a source: step 3.
   3. **Dating.** The line of `OLDCC_DATES.md`, and the compiler of that time (`OLDCC.md`, section 2): D1 tight = v0 (1982),
      slots = v1 (01/83 .. 07/83, neighbours v1r, v1j, v1l), loose with the libc of 09/83 = the shipped cc (scc). The script names the
      candidate; the decision measures the neighbours too ("Evidence rules"). No candidate (`candidate ?`: a program too
      small for D1 and D12, etc/update): the date of its SCCS line names the version, the neighbours are measured.
   4. **compare/NAME/.** `progcfg.py` (NAME, ORIG, OWN_LIM, ORIG_LIM when stripped, CC; for a segmented program SEG and CC by
      hand, `compare/sld` is the pattern), the inventory (`inventory.py`, kept in `tmp/tmp/NAME/inv.json`) and the first
      `findings.json` (`own_table.py`: every function start `f<entry>` with orig, size_orig, status open, and the two fields written by hand, empty: `"note": ""` and `"symptoms": []`, the entries of `SYMPTOMS.md` the note belongs to, an odd form that fits with `S-ODD-FORM` beside its cause). Names later with `rename.py`.
   5. **Library and OWN_LIM.** The work with the libc and its tool `host/recon/libc.py` (walk, place, cut, fit, table,
      groups) are described in `host/recon/README.md`, chapter "Work with the libc"; the rules here. The walk of `host/recon/libc.py walk` over every `src/lib/libc-vN.a` and the shipped `/lib/libc.a`: the libc
      starts at the first member of at least 32 bytes (with the members right before it); the best library covers the most
      bytes from there (its fit masks every constant, frames too: a member is exact only after a byte comparison, KNOWLEDGE.md "oldlibc"). No gap: that library is LIBC; when several cover it alike (a small program), the one of a program of the same date.
      OWN_LIM of the report can lie behind small members (`__callex`, `exit`, `_cleanup` of etc/update): `nm -n` of the
      build shows the first member, progcfg.py gets it. A gap is a module of another version, or a program of another library: the
      decision is made by measuring. `ld` takes from an archive what is referenced, in its order. `crt0.list` must have the program.
      When the walk leaves gaps (no libc-vN fits as it is), the manual assignment: `python3 host/recon/libc.py place PROG [START]`
      (nonsegmented; `make -C src/lib/oldlibc` first). It names the members the program needs with every version that fits,
      then per libc-vN the members it has in another version (a collision) and those it lacks; for the libraries without
      collision it walks the original binaries of their users (the programs of `src/cmd` that link them; `-u vN=a,b` sets
      them) and tests the order the program needs against the order the users force, transitively (a forced pair is a
      collision; a pair only the Makefile list has the other way round is free); last the SCCS stamps of the users and of
      the program (crt0 and sources, from `host/OLDCC_DATES.md`). The owner decides which library takes the program (a new
      or extended libc-vN only with the owner). What was added or moved for the program, and the users measured unchanged,
      goes into the comment at the head of `src/lib/oldlibc/Makefile` (the line of its library); `host/LIBC_MEMBERS.md` is
      generated. A move of members is derived, not tried: `host/LIBC_MEMBERS.md` gives the position of every member in every
      user (the number in front), so the order that keeps them all and fits the new program is read off there (programs newer
      than the table: the Makefile comment, libc.py place); one change, then the build of all users.
      The names `libc.py place` gives are those of the fit: members that are equal with their constants masked (getpwuid and
      getgrgid 0_1, index and strchr) can stand for each other; the reference of the program decides which one it links,
      so an order conflict that `place` or the table shows for such a member is checked with `nm` of a trial build first.
      In `host/LIBC_MEMBERS.md` the library column can name several libraries (`libtermlib-v1.a, libc-v11.a`; ex is there
      as bin/edit). An old version of a
      libPW member goes to `src/lib/oldlibPW` (libPW-vN.a, the order of libPW), as the libc ones to oldlibc: an object in
      front of `$(LIBPW)` lands in front of all libPW members. A module directory that holds only what is built is not in
      git and not in the copy of checkall: its rule makes it (`mkdir -p`).
      A member that no source or compiler gives (a frame no compiler makes, a size no version has) is cut from the original
      as assembler (nonsegmented): `WEGA=tmp/wega31_root python3 host/recon/libc.py cut SPEC PROG OUTDIR OWNOBJ.o`. Run it on
      a scratch copy of the module directories of `src/lib/oldlibc` (OUTDIR); OWNOBJ.o may be a dummy crt0.o with `noown`.
      SPEC, one line per module in link order: `NAME old START END DATASIZE [dstart=HEX] [text:SYM=HEX ...] [SYM=HEX ...]
      [comm:SYM=HEX:SIZE ...]` (addresses of the original, hex), plus `noown` and `tsym SYM=HEX` for the text names the module
      calls (e.g. `tsym _getenv=2664`); the docstring of `libc.py cut` has the full format. It writes `NAME/0_<n>.s` (cas syntax).
      Pointer words in the data stay raw bytes: make them `.addr` (`host/tools/datafix.py MODULE.s DSTART WORD=data|SYM ...`,
      or by hand with a `D<offset>` label, ctime/0_3: `_tzname`). Check: `cas -u` the module and compare its bytes with the
      original at the same address (`host/tools/sout.py`, `SOut`): only relocation words may differ. Then the module gets a
      rule `0_<n>.o: 0_<n>.s ; $(CAS) -u -o 0_<n>.o 0_<n>.s` in its Makefile and its place in the `LIBvN` list; the
      `src/lib/oldlibc/README.md` names where it was cut from.
2. **Build and compare**. The own code with the stdio.h of the time for ccv0 and ccv1 (`src/head/oldv7`), the
   start-up file from `crt0.list`, linked with LIBC (`E="z8k-emu -r $OLDROOT"; $E /bin/ccv1 -O -I../head/oldv7 -c x.c`; the old
   compilers need `make -C host oldroot` once; the emulator sees only paths below its root and the working directory). Then
   `host/tools/bincmp.py ORIG NEW -v` (NEW stripped when ORIG is), in this order; each one moves the rest:
   - Data size, then data bytes (`SYMPTOMS.md`, S-DATA-STRINGS).
   - Bss (S-DATA-BSS; `-v` shows new -> original). A program of ccv0 or ccv0p: first whether its bss is the PLZ order
     (`host/recon/asorder.py`, `OLDCC.md` D17; a try with `-H` needs the old cas of the sources in OLDROOT: "invalid option
     -H" means an OLDROOT older than it, `make oldinstall PREFIX=$OLDROOT` in `src/cmd/cas`); then the declarations in the order of its historical source and `$(PLZ)` in
     its rule (never in `make shipped`: SHIPCC sets `PLZ=` empty, checkall fails on `-H`). Otherwise the declarations in the
     order of the original; a program of several modules has the list of its globals in a header that the first module
     linked includes (cparse `mfile1`, codgen `mfile3`, popt `z2.h`, gopt `gdata.h`), no `bss*.c`.
   - Code: the blocks of `bincmp.py`, per block at most 6 attempts with the forms of `SYMPTOMS.md` (below). Then record it in `findings.json` (per function a `note`, only for an open difference, an odd form, a guessed name, dead code) and go on. `odis.py NAME` shows the original of a function of findings.json, `odis.py LO HI` any range.
   The Makefile rules: an `install` target that strips when the original is stripped and sets the mode of the original (`ls -l` of the WEGA root: setmnt 700, clri 4750); `make install` of `src/cmd` must reach it (a directory: SUBDIRS, `shipped`). One file of `src/cmd` (the pattern: `dcheck`, `setmnt`) takes seven places of `src/cmd/Makefile`: SIMPLE, its rules (`NAME.o`, `NAME` with `crt0-NAME.o` and its LIBC), the two lists of the crt0 rules (`crt0-NAME.s`, `crt0-NAME.o`), the install line, the three `rm -f` lines of clean (`NAME.o`, `crt0-NAME.o`, `crt0-NAME.s`). The product goes into `src/cmd/.gitignore`, the one file for all of `src/cmd` (`/NAME`; a program of a subdirectory `/DIR/NAME`; no `.gitignore` of its own in a subdirectory; `*.o` and `crt0-*.s` are there already). A hard link or a 1:1 copy of another file (the same inode, or `cmp` equal) is no program of its own: `ln` (or `cp`) in the install target of the original. A rule that does not take `CFLAGS` carries `$(SHIP)` (`-DSHIPPED` in `make shipped`).
3. **No source.** One C file per module, K&R, a draft per function from `odis.py`, compared by `fncheck.py DRAFT LO HI` (compiled with progcfg CC under `WEGA_ROOT`; for an old compiler: `CC = '/bin/ccv1'` and `WEGA_ROOT=$OLDROOT`). Names from messages, system calls, strings. The source carries no status; findings go to `findings.json` only.
4. **Corpus**. The bytes do not prove a draft while it is open. The original and ours run under the emulator on the same cases; outputs, messages, exit codes and the files left behind are compared: `compare/NAME/corpus.py` and `compare/NAME/cases/` or the blocks of `compare/NAME/tests.txt` (`host/recon/casefile.py`; dc, rm, mv, tar, sum are patterns: every case with an expectation from the man page or the source) (the case format: head comment of `host/recon/corpusrun.py`; `--show` runs the original alone; the C sources as inputs: `host/recon/corpusc.py`; design: `host/increments/110-corpus-architecture.md`), run by `host/tools/corpus.sh NAME` (`CORPUS_BIN_WEGA=FILE`: a build outside the tree); a line in `compare/CORPORA`, placed by the TIME line of its run (the list is sorted by time), lets checkall run it. The case format, its special cases (files a program writes into the tree, daemons) and the troubleshooting: `compare/README.md`. Run it after each batch, and at the end of the program against the byte-identical build: `cmp` and the local corpus run are the proof of a program; `checkall` runs the corpus again on `make shipped` (the shipped cc, `-DSHIPPED`), so what it can still find is a defect of the shipped build (step 5). A quirk of the original that makes a case fail there (mostly a read of what the original leaves undefined: a null pointer, the frame, a buffer) is fixed in the source under `#ifdef SHIPPED`, entered in `KNOWLEDGE.md`, "Quirks fixed in the shipped build", and the case gets a `fixed:` line (or `fixed()` in corpus.py; the head comment of corpusrun.py); the cause first, per corpus.
5. **Handoff or done.** `IDENTICAL`: the install target lets `checkall` compare it; no `make clean` before it: checkall copies the working tree with `git ls-files -co --exclude-standard`, so what `.gitignore` names (programs, `*.o`, `crt0-*.s`) stays out; only a file neither tracked nor ignored goes along (`git status` shows it); `make clean` in `src/cmd` also removes the `crt0.o` of the passes that the matrix needs. When `cmp` is equal: the functions of `findings.json` get their names (`f<entry>` -> the name: `nm -n` of the unstripped build, or `rename.py` where the sources must change too; the start-up code has status `crt0`) and status `exact`; `findings.py NAME` writes `FINDINGS.md`, which lists only the open and masked functions and the exact ones with a note (odd forms, guessed names, dead code, a kept bug); `findings.json` keeps every function. `src/COVERAGE.md` comes once at the end of the session (below): `WEGA=<WEGA_ROOT> CHECK_NAME=cov sh host/tools/checkall.sh -b` (build and install only, the install tree stays in /tmp/wega_check.cov/install), `INSTALL=/tmp/wega_check.cov/install python3 host/tools/coverage.py`. Not identical: the program in `OPEN` of `host/tools/checkall.sh`, the open functions and their clusters in `findings.json` (the compiler, what was tried), COVERAGE shows it `partial`. Either way: `cmp` and the local corpus run (`host/tools/corpus.sh NAME`) pass, report, commit. **checkall** (owner 2026-11-30, 2026-12-06, 2026-12-07): `checkall -b` (build, install, `cmp` of every file) only after every 3 or 4 programs and after a change of an existing libc, not after each program; the corpus of each new or changed program is run by hand against its byte-identical build and against its shipped build (`make shipped` of its directory with the shiplayer, `CORPUS_BIN_WEGA=`; compare/README.md, troubleshooting). That is all a full run adds for these programs, so a full checkall (hours) runs only after agreement with the owner, also after a change of a compiler, a library, the emulator, the corpus runner or a shared tool. A program that changes no compiler, library, emulator or runner can only show a defect of its shipped build there (a quirk fixed under `#ifdef SHIPPED`, step 4). `src/COVERAGE.md` (coverage.py) and `host/LIBC_MEMBERS.md` (`libc.py table`) are made once at the end of the session, not after each program (owner 2026-12-07): the last `checkall.sh -b` of the session keeps its install tree for coverage.py, then one commit. After a change of a compiler the generated tables of the compiler come before the commit, made by
      whoever made the change: `checkall.sh -b` (it is enough for that test), then `oldcc.sh matrix log`, `oldcc.sh matrix
      VERSION` and `matrix check` (compiler, Evidence rules); LIBC_MEMBERS.md and COVERAGE.md at the end of the session. `host/tools/checkall.sh` is not edited while a run goes (bash reads the script piece by piece: a later
      line runs garbled); OPEN changes before the start or after the end.

### Forms that often decide

Every difference: first `host/SYMPTOMS.md` (`grep -i WORD`, `python3 host/tools/symptoms.py find WORD ...`): what is
seen, why, and the forms that fixed it before, with the functions where they did; the order in which to try the entries
when no symptom fits is at its head. A solved difference adds to its entry and its findings.json note names it
(`"symptoms": ["S-..."]`, then `symptoms.py write`). Symptoms and forms are described there only. The rule here: plain
forms first; `goto`, unused labels and spare locals only when nothing plain fits, marked in `findings.json` as odd forms
(S-ODD-FORM).

## Libraries (increment 150)

A library of `/lib` or `/usr/lib` (`libX.a` and its segmented `slibX.a`) the same way; the
pattern is `src/lib/libl` (Makefile with build/nonseg and build/seg, `mkar.sh`, `arhdr_*.s`, `Library.SC`).

1. **Setup: `python3 host/recon/libsetup.py libX`.** For every member of `libX.a` and `slibX.a` the source, from System III
   (`tmp/sys3/usr/src/lib/libX`), else the unix-history-archive (`UNIX_ARCHIVE`, every release with a `libX`), in each tree by name,
   else by its object (a file WEGA renamed; liby: `libmai.c` is `main.c`); an odd last member: its padding byte in `arhdr_*.s`. It copies the sources to `src/lib/libX/` under WEGA's names (`Library.SC`
   names them), writes `mkar.sh`, `arhdr_libX.s`, `arhdr_slibX.s` (the member headers of the originals) and `Library.SC`, and
   reports per member the best compiler (every compiler of its kind, with and without -O, with the headers of the guest,
   `src/head/oldv7`, `src/head/oldcptr`): EXACT or the bytes that differ. A library without any source directory is skipped.
2. **Makefile** after `src/lib/libl/Makefile`: the compiler of the time (`Library.SC` dates the sources; `OLDCC.md`, section
   2), the members in the order of the archive; `install` to `lib` or `usr/lib`; `src/lib/Makefile` must reach it.
3. **Members:** each member to EXACT as in phase A, step 2 (source forms, at most 6 attempts per member, a member that stays
   open: `findings.json` of `compare/libX`, the archive in `OPEN` of checkall). A member without a source: note it.
4. **Done:** the archive byte-identical (`cmp`), the two tables, `COVERAGE.md`, commit. A library has no corpus of its own:
   the programs that link it are its test.

## Phase B

For what is left: finding the source form of a hard function, and changing the compiler.

- The order (owner 2026-11-21): source forms, exhausted and written down; then an existing switch changed; a new switch only
  when changing an existing one changes other users; a new compiler only with the owner. A compiler change is never the
  first reaction to a difference: a trace (below) first. Forms tried go to `OLDCC_LOG.md`.
- When no source form fits, the difference is not fixed at once but collected: `compare/NAME/SWITCH_CANDIDATES.md`, one
  row per kind of behaviour (an id K1, K2, ...; the guessed mechanism and pass; the open witnesses with their differing
  lines; the status: candidate, built, refuted). A new difference of the same kind joins its row as a witness; the
  search for source forms of the other functions goes on. Only when the source phase is through are the candidates
  worked one by one, the one with the most witnesses first: trace, then an existing switch changed or a new one built,
  each with all its witnesses at once (gopt: K5, K7/K8 were each one mechanism behind several functions). A witness that
  becomes exact leaves its row; a row without witnesses leaves the file. When the program is done the file is deleted:
  the switches it led to go to `compare/NAME/COMPILER.md` (switch, pass, mechanism, witnesses), the rest to `OLDCC_LOG.md`.
- How popt treats a function: `recon/poptrace.sh PROG FUNC`, or popt built with `-DTRACE`. Which copy of a tail stays depends on the order iterate, comjump, rmove (`OLDCC.md`, D20). When the mechanism is clear but the form is not, try the combinations by script instead of by hand.
- A change of a pass, measured in a copy: `recon/oldvar.sh NAME PATCH.py [PASS]`. Removing a switch: a patch deleting its `#define`.
- Before a compiler change, understand the mechanism by a trace: a temporary `printf("KDBG ...")` in the pass (codgen: rsuse
  in getreg and rsreturn, rbusy, a tree dump in order), the module compiled with `-S` by a compiler in a copy of OLDROOT
  (fnc.py: `FNC_ROOT`), never committed. The trace often shows the source form (a variable used for two purposes, a
  statement order) instead of a switch.
- The masked compare (fnc.py) hides frame offsets, constants, globals and members: when the masked count is complete, link
  and compare strictly (`host/tools/bincmp.py`; segmented: `recon/framemap.py`, the frame offsets new -> orig per function).
- The checks of each compiler change, before its commit: "Evidence rules", the last item (`oldcc.sh build codgen v0`,
  `v0a`, `v0p`: remove the installed file first); checkall on the change as a variant (`R=$(git stash create); make -C host
  checkall ... NAME=x PATCH=$R`). The shipped codgen, scodgen, popt stay byte-identical: change them only inside `#ifdef OLD_*`; a cosmetic change of the
  passes (names, macros) is compared against a fixed good commit, every variant and `/lib` (a baseline rebuilt on the way
  hid one wrong instruction, 2026-11-22). 2-3 switch changes per checkall, each measured alone first.
- The vc build of a pass: `cd src/cmd/cc/codgen; rm build/segvc/*.o; PATH=<wbin>:$PATH make build/segvc/scodgen` (spopt:
  `src/cmd/cc/popt`, `build/segvc/spopt`), then into OLDROOT/lib/vc; experiments in a copy of OLDROOT (`FNC_ROOT`). The
  text of the vc scodgen is near 64 KiB: measure its size after each change.
- Compiler changes are in `src/cmd/{cparse,codgen,popt,cas}` behind a switch, set in the version (`codgen/oldcc.h`, the `build/nonsegVER` rules of the pass Makefile). The normal build stays identical.
- Function-level check for a program with a model: `RECON_PROG=NAME python3 host/recon/strictcmp.py` (`-c` also compares call forms, `STRICT_CTX=12 ... -v FUNC` shows context). A model (`MODULES`, `model_link` in `compare/NAME/progcfg.py` like `compare/cpp` or `popt/tools`) is needed for a program of v0p; add it to PROGS of `recon/switchmatrix.py`.
- Structs and names when the bytes stand: `rename.py OLD NEW [-n] [-m]` (sources, tables, findings.json, the .md of the program, KNOWLEDGE.md; `-m`: OLD is a placeholder for a function that exists under the name NEW, e.g. `fn1d22` in a module whose neighbour is written later: gopt; the external names must differ in their first 7 characters: delquad and delquads clash); `findings.py PROG` then writes FINDINGS.md; sizes from address distances, names from debug strings, then System III, then Plexus for Z8000 parts (the WEGA changes: `compare/NAME/SYSIII.md`). The exact count must not drop.

## Evidence rules for the old compilers

- The order of the remedies (owner, 2026-11-15/21/23): 1. source forms (written down, each one tried); 2. extend an existing
  switch whose rule the finding refines (grep `codgen/oldcc.h` and `OLDCC.md` for it first: the address form of an element rule goes
  into that rule, a parameter case at a label into the label rule); 3. a new switch name only when no existing switch covers the
  mechanism. Ask the owner before touching a pass.
- Which compiler (owner 2026-11-05): 1. the date of the program (`OLDCC_DATES.md`) names the candidate, the version whose time it lies in (`OLDCC.md`, section 2). 2. Always measure the neighbouring versions too. 3. A new rule goes into the existing version first; `checkall` shows whether its programs stay identical. 4. A new version only when two programs or modules provably contradict each other; it must fit the time line and differ from its neighbour by as few switches as possible. 5. Time and witnesses of each version stand in `OLDCC.md`. 6. No run-time option of a pass to choose a rule per Makefile (like `ccv0 -:2-z`): a rule that would break the existing users of a version goes into a new compiler version (owner 2026-12-13).
- A switch needs two independent functions, preferably in different programs. A function and its segmented copy are one. A function that fits only through a switch nothing else needs is a suspect source form. Exceptions only by the owner; they are noted at the switch in `OLDCC.md`, section 3.
- No regression: every exact function stays exact in every program of the same compiler version. A program of another time is no counter-witness.
- The odder a form, the less likely it was written, even when the bytes fit. An odd form that fits is recorded in `findings.json`; a plainer form or a switch stays possible.
- The test bench (`recon/witness.py`, the System III sources of `tmp/sys3`) is read only by comparison with and without a switch: WEGA changed many System III sources.
- A switch name has at most 8 characters: the cpp of the old compilers reads no more (`OLD_D2POV` was `OLD_D2PO`; the matrix then shows no witness for either).
- After a switch (new or changed), before its commit: the v0/v0p models (`oldcc.sh build codgen v0|v0p`, then `oldcc.sh model P`
  for cparse scparse codgen scodgen popt spopt cpp: strictly equal) and `oldcc.sh bench` (not worse); `oldcc.sh matrix log` and
  `oldcc.sh matrix VERSION` (every version whose pass builds the switch is in) and `oldcc.sh matrix check`; (matrixfind finds the pass builds by `make -n -B install` in the
  working tree: the `crt0.o` of cparse, codgen and popt must be there, `make clean` in `src/cmd` removes them and the
  pass is silently missing from the tables: `make crt0.o` in each first); the whole program at work (fnc.py -a, no regression);
  `make -C host checkall` (umask 002: the emulator tests expect it); `OLDCC.md` updated. A vc switch also: the text of the vc
  scodgen stays below 64 KiB (`OLDCC.md`, vc), and the cas model of vc runs (checkall builds /bin/cas with the shipped scc,
  not with sccvc: d12model RECON_PROG=cas with sccvc, or `MATRIX_VER=vc oldcc.sh matrix OLD_X`, whose baseline builds cas). `OLDCC_SWITCHES_<VERSION>.md` are generated (`host/recon/matrixrun.py`, increment 165): one per compiler version, every switch of its pass builds taken out alone and every module of the version (programs and library members, as the build log of `oldcc.sh matrix log` shows them) compared with the build function by function; the data of a module are a row of their own. Rerun them (`oldcc.sh matrix VERSION`) after every change of a pass or a switch and when a program or module of a version is added; `oldcc.sh matrix check` reports what is out of date.

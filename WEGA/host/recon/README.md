# host/recon: shared tools for reconstructing a binary

Used by the programs of `src/cmd` with a `tools/` directory. The layout of such a directory is the same for all of them:

- `progcfg.py`: the configuration (NAME, ORIG, OWN_LIM, ... see `progcfg.py` here); the corpus is `corpus.py` beside it;
- `findings.json`: per function file, orig, size_orig, status, and a note only for an odd source form, a guessed name,
  dead code; `FINDINGS.md` is generated from it (`findings.py NAME`; `findings.py -w`: of all programs, nothing measured);
- `SYSIII.md` (where it exists): what the source has that System III has not, what is WEGA's.

Nothing in `tools/` runs: the scripts are here and take the program by name (`RECON_PROG=NAME`, a name or a
directory); `host/tools/corpus.sh NAME` runs the corpus of a program, `oldcc.sh` the work on the old compilers. No
Makefile of `src` refers to `tools/` or `host/`, so `src` can go to a WEGA system without them.

| Script | Purpose |
|---|---|
| `progcfg.py` | loads the program configuration |
| `findings.py PROG` | `findings.json`: `compiler`, `measured_at`, per function `file`, `orig`, `size_orig`, `status` from strictcmp, `note` by hand, writes `FINDINGS.md`; through `oldcc.sh findings PROG` |
| `odis.py NAME` / `odis.py LO HI` | disassemble the original code of a function (NAME: orig and size_orig in findings.json) |
| `basecmp.py rank/diff/merge` | the base of our sources (increment 171): every function against the function of the same name in System III, V7, BSD, Plexus, System V; what differs; comments and layout of the base taken over |
| `basetry.py FILE.c ...`, `baserec.py VERDICTS FILE.c ...`, `baserec.py groups -w` (the suspects by group and driver, into `ODD_FORMS.md`) | increment 171, 1.2: the forms of the base put back automatically where the object stays the same; bases and verdicts written to `bases.json` and the `findings.json` |
| `oddscan.py [-v] [-b] [PREFIX ...]` | increment 171, step 2: the functions with a form that looks bent for the bytes |
| `callcmp.py OLD NEW NM` | call-trace comparison of two emulator traces (the functions of findings.json) |
| `plzdec.py SYM ...` | decompiler of the code of plzcg (increment 170): the PLZ/SYS modules of a program from its machine code and a symbol file (`plzdec.d/plzsys.sym`: module bounds, types, names, comments); `-c` compiles each module with the original tools and compares it, relocations resolved, with the original; `-w DIR` writes the sources |
| `../tools/plz2c.py CONFIG DIR` | PLZ/SYS modules to C99 (increment 170, step 4.6): the first version of the port of plzsys and plzcg in host/PLZ; the configurations are in `plz2c.d/`. The port is worked on by hand since, so the output is not to be copied over it |
| `plzcmp.py`, `plzinv.py`, `plzdata.py`, `plzcat.py` | PLZ programs: compared procedure by procedure, the inventory of the root, data as PLZ/ASM declarations, the code pattern catalogue (host/PLZ.md 7) |
| `zcode.py` | instruction lists and the two normal forms (masked, strict) of the comparison |
| `strictcmp.py [-m] [-v NAME]` | (`STRICT_CTX=n`: lines of context for -v) every function of our linked program against the original; strict: only code addresses masked (the authority; `-m` is the old masked form) |
| `paramreload.py BINARY [-v]` | in each function of a nonsegmented binary (no source needed) the reads of a parameter's frame home while its register still holds it (R; `-v` also the reads of the register, K), with the predecessors of the place; the scan that found `OLD_D3K2` |
| `reloaddiff.py BINARY OBJ...` | per function of our objects (located in the original by its first instructions) the R events of paramreload against the original's: where our compiler and the original disagree about a parameter reload |
| `fncheck.py DRAFT LO HI` | a draft compiled alone against a range of the original (masked, a first look) |
| `d12model.py` | our modules linked under the data layout of the old cc (strings at the end of each file, unpadded); data compared; the input of strictcmp |
| `rename.py OLD NEW ...` | rename everywhere: sources, tables, findings.json, the .md files of the tools and of the project |
| `inventory.py`, `own_table.py` | function starts and call graph of an original (nonsegmented or segmented), the first `findings.json` |
| `libc.py COMMAND ...` | the work with the libc of the old programs: which library, which members, cut, fit, the table and the groups (chapter "Work with the libc" below) |
| `datemap.py [-m] [WEGA]` | the build dates of all original programs (crt0 stamp, own SCCS ids, libc marks, D12 read from the data), the input of `host/OLDCC_DATES.md` |
| `witness.py [-c ARGS] [PROG ...]` | test bench of the old compiler v1: the System III sources (SYS3SRC, not in git) of 26 WEGA programs of the v1 time compiled with ccv1 (or another compiler) and aligned with the originals; equal functions per program, compared with and without a switch |
| `oldvar.sh NAME PATCH.py [PASS]` | a change of a pass of ccv0p measured in a copy: the three models with it, the functions that changed against the last `oldcc.sh model` |
| `poptrace.sh PROG FUNC` | what popt does with one function: the nodes after each iteration, the blocks moved by codemove |
| `corpusrun.py` | corpus test of a program (through `host/tools/corpus.sh NAME`): the original and every candidate on the cases of `compare/NAME/corpus.py` and `compare/NAME/cases/`; the store `WEGA/.corpus` (head comment: the case format) |
| `corpusc.py` | the inputs of the corpus of the compiler passes: the C sources and what the original earlier passes make of them |
| `oldcc.sh` | the work on the old compilers: model, lines, findings, matrix, bench |
| `framemap.py` | a linked segmented program against the original when the layout is the same: per function the frame offsets new -> orig (declaration and chain order), and with -o the other differing pairs (constants, globals, members, jumps); gopt |
| `matrixfind.py [--log DIR] [VERSION ...]` | the switch matrix, step 1: the versions (drivers of src/cmd/cc), their pass builds, the switches of each build and where each acts; with the build log the programs and modules of each version |
| `matrixstage.py check --log DIR` | the store (`WEGA/.matrix`) and the stage runner of the matrix: every module of the build log stage by stage, every other call again; the baseline must be the build |
| `matrixrun.py run --log DIR [VERSION ...]`, `check` | the switch matrix: each switch of each version taken out alone, every module of the version compared function by function: `host/OLDCC_SWITCHES_<VERSION>.md`, data in `host/recon/matrix/` (through `oldcc.sh matrix`) |

Popt trace: build popt v0p (`src/cmd/cc/popt/build/nonsegv0p`) with `-DTRACE` in addition to its switches, run it under the emulator as `popt + in.s out.s` on the codgen output of one function (`ccv0p -S` without -O, cut to the function): out.s holds the node list after every iterate and comjump round and every block move (`/*CM ...*/`).

## Work with the libc

Every old program was linked from a libc of its time. The rebuild links it from a library of the same members in the
same versions and order: the libraries `src/lib/libc-vN.a` (`src/lib/oldlibc`, segmented `src/lib/oldslibc`), whose
modules `NAME/0_n` are built from C with the compiler of their rule or, where no source and compiler give them, cut
from an original as assembler. One tool does the work: `host/recon/libc.py COMMAND ...` (until 2026-12-05 eleven
tools: whichlibc, libcver, libcplace, libcmatrix, libcgroups, unlink, unlink_seg, libc_data_seg, libcfit, libctable,
seglibfit). Without arguments (or with `-h`) a command prints its help. The decoding it shares with odis and the
others is in `host/tools/z8k.py` (`decode_range`, `decode_image`, `norm_text`) and `host/tools/sout.py` (`load_program`).

### The way of a program

1. **Which library.** `setup.py` runs the walk (`walk`): from the end of the own code each libc-vN and the shipped
   /lib/libc.a are laid over the program, member by member (addresses masked); a library that covers all is LIBC.
2. **Gaps.** A member that no library has in that version, or two libraries that each cover only a part: `place`
   names the members the program needs with every version that fits, per library the collisions (a member in another
   version) and the missing members, the order its users force, and the SCCS stamps. `host/LIBC_MEMBERS.md` (`table`)
   gives the position of every member in every user: the order a library needs is read off there, not tried.
3. **Can it share.** Before a new library: `groups -u PROG,PROG` says whether programs can share one library and gives
   its member order; `groups` alone the lowest number of libraries and the groupings.
4. **A member no library has.** `fit SOURCE.c MODULE` (or `fit -a` for all sources) finds the C source and the compiler
   that make it; when none does, `cut` cuts it from the original as `NAME/0_n.s` (`cut -s` for a segmented program,
   `cut -d` adds the data of the segmented libc part).
5. The link and `cmp` decide; then `table` again (the generated tables, HOWTO_reconstruct.md step 5).

### Pitfalls

- **Members equal with their constants masked** carry one name in the walk: index and strchr, getpwuid and getgrgid
  0_1, a module that holds two functions (toupper 0_1: toupper and tolower). An order conflict or a collision of such a
  member is checked first with `nm` of a trial build: grpck needed strchr, not index (2026-12-05).
- **The table** lists only programs whose COVERAGE row names a libc; the library column can name several libraries
  (`libtermlib-v1.a, libc-v11.a`); ex stands there as bin/edit (a hard link is one row). A row with `src/?` in COVERAGE (coverage.py found no source, e.g. a program built in a subdirectory under another rule name: SOURCE and LINKOF in coverage.py) is missing too, and its constraints with it (ex2.13preserve, 2026-12-05). A program newer than the table:
  the comment at the head of `src/lib/oldlibc/Makefile` (the line of its library) and `place`.
- **What the walk cannot see**: members without code (data, ctype_, errlst) and very small ones (`__callex`, the
  `_cleanup` of exit) are not in the table and not in an order; a library the analysis proposes is confirmed only by
  linking and `cmp`.
- **A module directory that holds only what is built** is not in git and not in the copy of checkall: its rule makes it
  (`mkdir -p`).

### The commands

| Command | What it does | Typical use |
|---|---|---|
| `walk PROG OWNEND [LIBDIR]` | lays every `libc-vN.a` of LIBDIR (default `src/lib`) and the shipped /lib/libc.a over the text of PROG from OWNEND (hex), at each place the member whose code fits (addresses masked, the most equal bytes win); prints per library the bytes it covers and for the best one the members and the gaps | the LIBC of a new program (setup.py calls it) |
| `members [-a LIB] [-o OWNEND] PROG ...` | the members a linked program contains and their revision against a library (`-g`: variant groups over several programs, `--catalog`: a markdown catalogue) | which revision of a member a program has |
| `place [-u vN=PROG,..] PROG [START]` | the members PROG needs (every module version of oldlibc and the shipped objects that fit), per libc-vN the collisions and the missing members, for the libraries without collision the order its users force (their original binaries walked; `-u` sets the users), the SCCS stamps | the library of a program the walk leaves with gaps |
| `table [-o FILE]` | `host/LIBC_MEMBERS.md`: per reconstructed program (COVERAGE exact or partial, with a libc or slibc) the dates of its sources and crt0, per member its position and version; behind it the member order of every library the build makes | after a change of a library (with checkall -b, coverage.py) |
| `groups [-n TRIES] [-s] [-u PROG,..]` | how few libc-vN the programs need: the lower bound (pairwise incompatible programs), groupings by date and at random, the fit of every program against the libraries of the build; `-s` the slibc; `-u`: one library for these programs, and its member order | before a new or regrouped library |
| `cut SPEC PROG OUTDIR OWNOBJ.o ...` | cuts the libc part of a nonsegmented program into assembler modules `OUTDIR/NAME/0_n.s` (cas syntax) as SPEC describes (one line per module: `NAME old START END DATASIZE [dstart=HEX] [text:SYM=HEX ...] [SYM=HEX ...] [comm:SYM=HEX:SIZE ...]`, `noown`, `tsym SYM=HEX`; the help has the format); `host/tools/datafix.py` makes pointer words of the data symbolic | a member no source and compiler give |
| `cut -s PROG START END NAME OUTDIR [EXTNAMES.json]` | the same for one module of a segmented program (E611): calls outside the range become symbols, branches inside local labels; assembles it again and compares (verify) | slibc members of sld, cas, gopt |
| `cut -d SEGDIR` | the data words of the segmented libc part of /bin/sld into the module sources of SEGDIR (`_dXXXX` spans, a `.data` section) | after `cut -s` of sld |
| `fit [-v] [-c COMPILER] SOURCE.c MODULE ...` | compiles SOURCE with every compiler (shipped cc, ccv1, ccv1l, ccv1j, ccv1r, ccv0, ccv0p; -O and not; the headers of the guest and oldv7) and compares with the modules (`NAME/0_n` of oldlibc, `oldcc:NAME/0_n`, `shipped:NAME`): instructions and bytes that differ, EXACT at 0 | whether a cut `.s` can become C (fgets 0_3: ccv1j, 0_4: ccv1l) |
| `fit -a [-o OUT] [SOURCE ...]` | the same for every source of src/lib/libc and of System III against every member: which source and compiler give which object | a survey; `fit` reads its objects (LIBC_TMP, default /tmp/wega_libc) |
| `fit -s [-v] PROGRAM SEG:ADDR SOURCE.c [-D ...]` | every segmented compiler (scc, sccvc, sccv1, sccv1c, sccvk, sccvl) against the code of PROGRAM at SEG:ADDR | the compiler of a segmented member |

The data `table` and `groups` need, in this order:

1. The objects of the libraries: `make -C src/lib/oldlibc` and `make -C src/lib/oldslibc` (the module versions
   `NAME/0_n.o`, the shipped members of `src/lib/libc/build/nonseg` and `seg`, `oldslibc/tmp`: extracted from /lib/slibc.a
   with ar); `make -C host wbin` must have run (the tools under the emulator).
2. `src/COVERAGE.md` with the libc column of the build: `WEGA=... CHECK_NAME=cov sh host/tools/checkall.sh -b`, then
   `INSTALL=/tmp/wega_check.cov/install python3 host/tools/coverage.py`.
3. `host/OLDCC_DATES.md` (the crt0 stamps and the SCCS dates of the sources): `python3 host/recon/datemap.py -m`.
4. The original binaries below the WEGA root (`WEGA=`, default `tmp/wega31_root`).
   On macOS the root of the checkout lacks getty/GETTY/init/INIT (case-insensitive file system): `host/tools/wegaroot.sh`
   prints the complete root (a copy on the case-sensitive work volume); `libc.py table`, `checkall.sh` and `host/Makefile`
   (`WEGAABS`) take it from there. The tools of `wbin.sh` run the emulator through `host/tools/guestenv.sh` (macOS: the guest /tmp on the case-sensitive
   volume, no setting of yours). All paths (root, old root, scratch, the work volume) come from `host/tools/paths.sh` / `paths.py`; the
   environment overrides them. Steps 1 to 4 and the table in one go: `make -C host libmembers`.

Then:

    python3 host/recon/libc.py table                       # host/LIBC_MEMBERS.md (about 40 s)
    python3 host/recon/libc.py groups                      # the analysis of the libc table (markdown on stdout)
    python3 host/recon/libc.py groups -s                   # the same for slibc
    python3 host/recon/libc.py groups -u labelit,more,init # one library for these? its member order

How the table is made: the libc part of each original binary (from OWN_LIM of `compare/NAME/progcfg.py`, else the
start the walk finds) walked with every module version; the version of a member is the one of the library the build
links (COVERAGE), `s` for a member of the shipped library; equal code under two names (index, strchr) takes the name
the linked library has at that place. A hard link is one row. What the walk cannot see (members without code, very
small ones) is not in the table: a library that the analysis proposes is confirmed only by linking and `cmp`.

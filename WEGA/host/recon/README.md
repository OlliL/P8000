# host/recon: shared tools for reconstructing a binary

Used by the programs of `src/cmd` with a `tools/` directory. The layout of such a directory is the same for all of them:

- `progcfg.py`: the configuration (NAME, ORIG, OWN_LIM, ... see `progcfg.py` here); the corpus is `corpus.py` beside it;
- `findings.json`: per function file, orig, size_orig, status, and a note only for an odd source form, a guessed name,
  dead code; `FINDINGS.md` is generated from it (`findings.py NAME`);
- `SYSIII.md` (where it exists): what the source has that System III has not, what is WEGA's.

Nothing in `tools/` runs: the scripts are here and take the program by name (`RECON_PROG=NAME`, a name or a
directory); `host/tools/corpus.sh NAME` runs the corpus of a program, `oldcc.sh` the work on the old compilers. No
Makefile of `src` refers to `tools/` or `host/`, so `src` can go to a WEGA system without them.

| Script | Purpose |
|---|---|
| `progcfg.py` | loads the program configuration |
| `findings.py PROG` | `findings.json`: `compiler`, `measured_at`, per function `file`, `orig`, `size_orig`, `status` from strictcmp, `note` by hand, writes `FINDINGS.md`; through `oldcc.sh findings PROG` |
| `odis.py NAME` / `odis.py LO HI` | disassemble the original code of a function (NAME: orig and size_orig in findings.json) |
| `callcmp.py OLD NEW NM` | call-trace comparison of two emulator traces (the functions of findings.json) |
| `zcode.py` | instruction lists and the two normal forms (masked, strict) of the comparison |
| `strictcmp.py [-m] [-v NAME]` | (`STRICT_CTX=n`: lines of context for -v) every function of our linked program against the original; strict: only code addresses masked (the authority; `-m` is the old masked form) |
| `paramreload.py BINARY [-v]` | in each function of a nonsegmented binary (no source needed) the reads of a parameter's frame home while its register still holds it (R; `-v` also the reads of the register, K), with the predecessors of the place; the scan that found `OLD_D3K2` |
| `reloaddiff.py BINARY OBJ...` | per function of our objects (located in the original by its first instructions) the R events of paramreload against the original's: where our compiler and the original disagree about a parameter reload |
| `fncheck.py DRAFT LO HI` | a draft compiled alone against a range of the original (masked, a first look) |
| `d12model.py` | our modules linked under the data layout of the old cc (strings at the end of each file, unpadded); data compared; the input of strictcmp |
| `rename.py OLD NEW ...` | rename everywhere: sources, tables, findings.json, the .md files of the tools and of the project |
| `inventory.py`, `own_table.py` | function starts and call graph of an original (nonsegmented or segmented), the first `findings.json` |
| `libcplace.py [-u vN=a,b] PROG [START]` | manual libc assignment (nonsegmented): the members the program needs, member and order collisions per libc-vN against the original binaries of its users, the SCCS stamps (HOWTO_reconstruct.md, step 5) |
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

# 165 The switch matrix for every compiler version

## Status

done (2026-11-29; owner's go 2026-11-29, planned 2026-11-24). Step 1 built (2026-11-29, `host/recon/matrixfind.py`, the build log
`host/tools/wlog.py`); its report checked by hand against `OLDCC.md` and the two tables of today (below, "Step 1: what
the discovery found"); Step 2 built (2026-11-29, `host/recon/matrixstage.py`): the baseline through the store and the runner is the build,
byte for byte (below, "Step 2: the store and the runner"). Steps 3 and 4 built (2026-11-29, `host/recon/matrixrun.py`,
`oldcc.sh matrix log|VERSION|check`): the tables `host/OLDCC_SWITCHES_<VERSION>.md` of all 16 versions with switches
replace `OLDCC_SWITCHES.md` and `OLDCC_SWITCHES_VC.md` (below, "Steps 3 and 4"). Done when: holds. Open for the owner:
the witnesses written in `OLDCC.md` against the new tables (they differ from the old ones, see there).

## Goal

For every old compiler version (v0, v0a, v0p, v1, v1q, v1r, v1c, vk, vc, vl, the segmented ones) a table of its switches and
their witnesses: each switch that is active in the build of that version, taken out alone, measured on every program and
library module built with that version, function by function. So it can always be seen which switch has which witnesses
(and which has none in a version), and `matrix check` notices when a switch, a program or a version changes without the
table. Today only v0p (on the passes, `OLDCC_SWITCHES.md`) and vc (on cas, `OLDCC_SWITCHES_VC.md`) have such a table; the
witnesses of the switches of v0, v0a, v1r ... are only text in `OLDCC.md`, measured by hand, and not checked.

A version inherits switches (v0a: v0 and its own; v1r: v1q's and `OLD_D1R`, `OLD_D67`). All of them are measured in each
version, not only the new ones: a switch can have witnesses in v0p and none in v0a.

## Done when

- One script run per version writes `host/OLDCC_SWITCHES_<VER>.md` (generated, like the two tables of today).
- `oldcc.sh matrix check` compares, for every version, the switches and programs found now with its table.
- `OLDCC.md` points to the tables for the witnesses; `HOWTO_reconstruct.md` ("Evidence rules") says when to rerun.

## Read first

- `../../CLAUDE.md`; `host/OLDCC.md` (versions, switches); `host/HOWTO_reconstruct.md` ("Evidence rules").
- `host/recon/oldcc.sh` (matrix, matrix check), `host/recon/switchmatrix.py` (the v0p matrix: models of the passes),
  `host/tools/coverage.py` (which Makefile rule builds a file with which compiler and libc), the corpus store of
  `host/recon/corpusrun.py` (keys from contents, the pattern for the cache below).

## What the script finds by itself (nothing by hand)

Every list below is computed from the sources at the start of each run; a run on another commit gives other lists.

1. **The versions and their passes.** The driver `src/cmd/cc/cc.c` names, per `OLD_V*`, the pass binaries it runs
   (ccv0a: `/lib/v0a/codgen` and the cparse and popt of v0) and the assembler (the old cas `/lib/old/cas` or `/bin/cas`).
   The build dirs of each pass are in its Makefile (`src/cmd/cc/{cpp,cparse,codgen,popt}/Makefile`, `build/nonsegv1r` ...).
   So a version is a tuple of pass builds; a pass build can belong to several versions (the cparse of v0 serves v0 and v0a).
2. **The switches of a pass build.** Not only `oldcc.h`: the CFLAGS of the rule of the build dir in the pass Makefile define
   switches too (`-DOLD_V1R`, `-DOLD_D3 -DOLD_D14Q -DOLD_D1R -DOLD_D67` for codgen v1r; `-DOLD_D12`, `-DOLD_D8L` ... for
   cparse). The set: the host cpp with `-dM` on the headers of the pass (`codgen/oldcc.h`, the cparse header, popt's) with
   exactly the -D of that rule; every `OLD_*` defined then. (The make variables are expanded as make does: `make -n -p`.)
3. **Where a switch acts.** The sources of each pass are scanned for `#if`/`#ifdef`/`#ifndef`/`defined()` of the switch. The
   shared files of `mip/` count for a pass only in the branch that pass compiles: `common.2.5` has codgen's part under
   `# ifdef PASS3` (defined in codgen's `mfile3`) and cparse's in the `# else`, `manifest` has `ONEPASS`; the scanner keeps
   the stack of these conditions and evaluates them per pass (with the pass's own defines), so a switch inside a `PASS3`
   branch belongs to codgen only. A switch that is defined but that no pass compiled in that version asks for is listed
   as "defined, not used". A switch whose removal does not build (it needs another one: `OLD_D2V` without `OLD_D2R`) is
   listed as "does not build alone", with the error line.
4. **The programs and libraries of a version.** From the Makefiles, as `coverage.py` reads them (the rule of the object,
   `$(CCV1R)` ..., the `.c.o` rule, also `src/lib/oldlibc/*/Makefile` and its libraries `libc-vN.a`, `src/cmd/*/Makefile`
   of the programs with their own directory); the shared function, not a copy. Only what `checkall` says is exact or
   partial.

## How a measurement goes

- **Baseline** per version: every program and module built with all switches; per function the result against the
  original (exact, or the number of differing lines). The functions come from the unstripped baseline build itself (its
  symbols); for an exact program its addresses are those of the original, so no `findings.json` is needed; a variant is
  compared function by function in that order. A library module the same way through its object.
- **Variant** per switch: only the pass build(s) where the switch acts are rebuilt without it (the -D taken out of the
  CFLAGS, or the `#define` of `oldcc.h` taken out by an `#undef` after the include, never by editing the sources in place);
  the other passes are those of the baseline. Then the programs of the version, as below.
- **Result** per switch: lost (exact with all switches, not without it), gained (exact only without it), the change of the
  differing lines; per version and switch the witnesses by name (program function, library module function).

## Cache: what is computed once

Compiling under the emulator is the cost. A pass is a function of its input and its binary, so its output is stored under
a key of contents: hash(pass binary) + hash(input file) + the options -> the output file. Nothing is marked "does not
change" by hand or by a guess; a key either matches bytes or it does not.

- The input of cparse is the output of cpp (the same for every cparse and codgen switch); the input of codgen is the
  output of cparse, and so on. A codgen switch therefore starts from the stored cparse output of the baseline.
- Every stage is looked up with the binary the variant really runs there: the variant's pass build where the switch acts,
  the baseline's elsewhere. A hit only spares that stage. A switch that acts in cparse and in codgen gets a hit in cparse
  and still runs its own codgen (another key). The run of a module may stop early only from the first stage on behind
  which every stage uses the baseline binary.
- When a variant's pass output is byte-equal to one stored before (of the baseline or of any earlier switch: the key of
  the next pass is then the same), every later stage is taken from the store: the function results of that module too.
  Example: switch B acts in cparse only and its cparse output of module m equals that of switch A (A also acts in cparse
  only), so m without B is m without A from there on: no codgen, popt, cas, ld, no compare.
- A changed switch, a changed pass source or a new pass binary gives a new hash: nothing stale can be hit. The store is
  pruned like the corpus store (what a full run did not use goes).
- A program is linked from its modules; when every module object of a variant equals the baseline's, the program result is
  the baseline's without a link.

## Workers

- N worker slots (default: the cores, as `CHECK_CORPORA`; `-j N`). A first stage builds the pass variants (one rebuild per
  switch and pass build, shared by all programs) in parallel; a pass build that fails ends that switch, not the run.
- Then the work is handed out per program: one worker takes all switches of one program (a large program such as ex can be
  split by module: one worker per module and all switches), so its stage outputs stay at hand for the reuse above (in the
  store and in its work directory). The order of the programs: the largest first (from the last run's times), so the run
  does not end with one long program alone.
- Order of the switches inside a worker: grouped by the pass they act in, the later pass first (popt, then codgen, then
  cparse): a popt switch reuses the stored cparse and codgen outputs of the baseline, a codgen switch the cparse output.
  Within a group, the switches whose output most often equals another's (measured in the last run) come first, so their
  outputs are in the store for the rest. To be measured whether this order matters; the store makes the result the same
  in any order.
- Each worker writes one result file per program; the table is written at the end from all of them, so a run that breaks
  can be continued (the finished programs and the store stay).

## Output and check

- Per version the data as JSON (`host/recon/matrix/<VER>.json`), and generated from it `host/OLDCC_SWITCHES_<VER>.md`:
  - table A, one row per switch: switch | pass(es) | lost (count) | gained (count) | lines | measured (commit);
    beside it "defined, not used" and "does not build alone";
  - table B, one row per witness: switch | program or module | function | lost or gained | lines;
  - the programs and modules of the version with their baseline.
  No lists in running text: table B can be filtered and sorted (which switches hang on a function, which functions on a
  switch).
- The tables of today (`OLDCC_SWITCHES.md` of v0p, `OLDCC_SWITCHES_VC.md`) are replaced by the tables of this script and
  their measurement (the programs themselves, not the models of the passes).
- `matrix check`: for every version, the switch set and the program list found now against the table; a switch, program or
  version not in its table, or a row whose switch or pass source changed since its commit, is reported.

## Steps

1. The discovery (versions, pass builds, switch sets with the Makefile -D, pass of each switch with the PASS3/ONEPASS
   branches, programs and modules per version) as its own script with a printed report; checked by hand against
   `OLDCC.md` before anything is measured.
2. The store and the stage runner (cpp, cparse, codgen, popt, cas, ld under the emulator, keys of contents).
3. The workers and the scheduling.
4. v1r end to end; then v0a; then all other versions, the segmented ones the same way (scc, scparse, scodgen, spopt, the
   segmented libraries); `matrix check`; the old tables replaced; the documents.

## Step 1: what the discovery found (2026-11-29)

`python3 host/recon/matrixfind.py [--log DIR] [VERSION ...]`; the build log of `--log` comes from `checkall.sh -b` with
`WBIN_LOG` and `WBIN_STORE` (`host/tools/wbin.sh`: each tool through `wlog.py`; 5.7 min, the log 2711 calls).

- 18 versions (the drivers of `src/cmd/cc`): cc, scc and ccv0 ccv0a ccv0p ccv1 ccv1c ccv1l ccv1q ccv1r ccvl ccvm ccvz
  sccv1 sccv1c sccvc sccvk sccvl; their passes as `cc.c` names them. The old cas (`/lib/old/cas`, `src/cmd/cas/old`) is a
  pass of v0, v0a, v0p, vc with switches of its own: `OLD_CAS`, `OLD_D13` (-D of the rule). gopt is in every tuple; it
  runs only with an -O level (cc.c: optlev), none of the logged builds asks for one.
- The switch sets agree with `OLDCC.md` (sampled: v1r, v1c, vk; the blocks of `oldcc.h`), with three differences to the
  tables of today: `OLD_D2QI` is not defined in v0p and vc (`#ifndef OLD_V0P`), `OLD_D3KC` not in vc (`#ifndef OLD_VC`):
  their rows in `OLDCC_SWITCHES.md` and `OLDCC_SWITCHES_VC.md` measured a switch the build does not have. In vc,
  `OLD_D18` and `OLD_D6R` are defined but no branch vc compiles tests them ("defined, not used").
- `OLD_V0`, `OLD_V0A`, `OLD_V0P`, `OLD_VC`, `OLD_VK`, `OLD_VL` are tested only in `oldcc.h` (the version blocks): listed
  as version selectors, not as switches. `OLD_D2QF` is derived (defined under `OLD_D2Q` or `OLD_D2M`). `OLD_ENTBLK`,
  `OLD_ENTMAX` of cas are constants (a value).
- Programs: 191 installed files traced to their modules (158 by sha1, 25 archives by their members, 6 programs patched
  after the build by name); the members taken by each link checked against the names of code of the program: all
  agree. Not traced: `/bin/fse` (changed by fsepar, a guest program outside the log) and `/usr/sys/conf/u.o`.
  Modules per version (sources; a source compiled into several objects counts once): cc 137, ccv0 55, ccv0a 28,
  ccv0p 69, ccv1 212, ccv1c 14, ccv1l 6, ccv1q 7, ccv1r 16, ccvl 102, ccvm 25, ccvz 1, scc 95, sccv1 82, sccv1c 14,
  sccvc 58, sccvk 12, sccvl 103.

## Step 2: the store and the runner (2026-11-29)

`python3 host/recon/matrixstage.py check --log DIR`: every module of the log compiled again stage by stage, every other
call of the log (ar, ld, sld, gld, sldo, cas, as, strip, the scripts run by `sh`) run again on the rebuilt inputs; each
output against the build. Result: all equal (883 modules of the old compilers, 996 of cc and scc, each with the driver links; 204 ld, 8 sld, 128
strip ...); archives equal in their members (ar keeps the date of a member: a replay gives its inputs one fixed date).
The first run 1:46 min on all cores, a second one 16 s (every stage from the store).

- A module: one compile call of the log. Its commands are those the driver prints with `-:z` (cc.c `zflag`: every line
  of callsys) for its options on an empty file of the same name; the scratch name `/tmp/cc.PID` is `/tmp/cc.1` in every
  run (the objects do not depend on it: all modules equal).
- A stage runs under the emulator in a private /tmp (`Z8K_OVERLAY`); a variant's pass lies in the overlay under its
  guest path. Key: sha1 of the binary that runs, its args, stdin and stdout names, every file of its /tmp. cpp runs in
  the directory of the module; its key is the source and the options, its entry the sha1 of every header its # lines
  name, taken only while they are the same. A source the build removed (x.c of ex) is put back from the store for the
  run (one at a time per path).
- The other calls run in a scratch tree of the shape of their directory; their inputs from the rebuilt files, their key
  the tool, args and inputs. A call whose inputs are those of the build is not run (its output stays): a program whose
  modules equal the baseline's is not linked again. A driver that compiles and links (`ccvz -o local local.c`): its
  object stage by stage, then its ld line; ld writes the name of the scratch object into the symbols, so it gets the
  name of the build (`/tmp/cc.PID.o`, read off the program).
- The build log has the scripts a Makefile runs with `sh` (`wbin.sh`: an `sh` that goes through wlog.py; make's own
  shell is /bin/sh): `shrink.sh` of ex runs again on the .s of a variant. Three scripts read a file their arguments do
  not name (`macrunch` of `cmd/text/macros.d`: NAME.src): they are text, no variant changes their arguments.
- Smoke test: /bin/dd rebuilt with another codgen under the guest path `/lib/v1r/codgen`: another program; the second
  time from the store (0.01 s).

## Steps 3 and 4: the variants, the workers, the tables (2026-11-29)

- The variants: for each version its switches (not the selectors, not the derived `OLD_D2QF`, not the "defined, not
  used"); a switch that acts in several pass builds of a version is taken out of all of them (owner). A -D switch: the
  compile calls of its pass build without that -D; a switch of `oldcc.h`: the compile calls in a copy of the files the
  pass build reads (`WEGA/.matrix/tree/KEY`), the header there without the line of the #define. The pass binary of the
  variant comes out of the build graph like any file. 254 variants (one per switch and set of pass builds), 7 do not
  build alone: `OLD_D2V` (v0, v0a, vc: ld fails, it needs `OLD_D2R`), `OLD_D3K` (v0, v0a, v0p, vc: reader3.c
  `d3jdead undefined`).
- The modules of a version: the objects a link, ar or an archive script (mklib.sh, mkar.sh of LIB1, LIB2) takes in,
  made by a compile call of that version, reached from an installed file (a patched program by its name, an archive
  with the dates of the original by its members); a driver that compiles and links gives its own object. 833 modules.
  Not measured, as they reach no installed file: the cas model of checkall (sccvc), libc members no installed program
  links (ccv1r: 7).
- The comparison (owner 2026-11-29): each module's cas input assembled once more with every function label global, so
  the static functions (codgen delay1) have a symbol; a word with a relocation into the module shows its kind only, a
  word with an external relocation its name, a relative jump or call to another function that function and the offset
  in it (moved data and moved functions are no change of the code); the data of a module are the row "(data)". Lines:
  the instructions (data: words) that differ. Checked: every module whose cas input changes under `OLD_D2N` (v0p) is a
  witness; `OLD_D3L` changes no cas input of v0p at all (no witness).
- The graph finds the call of an input by its path (the regallo3.o of v1r and v1l are byte-equal: by contents alone
  the variant of v1r went to the call of v1l); a replay keeps its outputs relative to its directory (crt0.o of dc and bc).
- Against the old tables (v0p): 30 switches equal, the others differ: the old matrix compared linked programs without
  masking (a cparse switch that moves data lost every function of the program: `OLD_D6D` 320 then, 4 now), named static
  functions through findings.json, and was measured at e5487b63 (`OLD_D3L`, `OLD_D2N`: functions that no longer change).
- The run: 16 versions in 734 s the first time (all cores), 47 s from the store; `matrix check` clean.

## Decisions

- Claude 2026-11-29 (confirmed by the owner 2026-11-29): the programs and modules of a version come from a logged build (`wlog.py`, the sha1
  of every input and output), not from reading the Makefiles as `coverage.py` does: the Makefiles hide what the shell
  does (ex: mkstr, xstr, shrink.sh, mv; the libraries through `mklib.sh`; fse); the log gives each module with its
  exact command, which step 2 reruns with the pass of a variant.
- Claude 2026-11-29 (confirmed by the owner 2026-11-29): the version selectors (`OLD_V*`) and the derived `OLD_D2QF` are not measured alone.
- Claude 2026-11-29 (confirmed by the owner 2026-11-29): the switches of the old cas are measured like those of the passes (the cas stage).
- Open, for step 2: a switch defined in `oldcc.h` is taken out by an `#undef` after the include; a switch derived from
  it (`OLD_D2QF` from `OLD_D2Q`) then stays defined. Proposal: the variant reads `oldcc.h` without the `#define` of that
  switch (a copy of the header in the work directory of the variant, not the tree), so the derived ones follow.
  A switch given by -D in the rule of the pass build (cparse, popt, the codgen of v1 ...) is taken out of that compile
  line; what is derived from it follows by itself.
- Owner 2026-11-29: cc and scc (the shipped drivers) are not measured: their pass builds have no switch. They stay in
  the discovery, so that `matrix check` notices a switch that comes to them.

## Open questions

1. Do we need to distinguish the passes for Table B as well? Measured by the discovery (2026-11-29): a switch acts in
   more than one pass build of a version only in v0, v0a, v0p and vc: `OLD_D22` and `OLD_D6T` (cparse and codgen),
   in vc also `OLD_D13` (cparse, codgen, popt, cas). (The example of v1r was wrong: there `OLD_D1R` and `OLD_D67` act
   in codgen only; the popt of v1r has no switch.) Proposal (Claude, open): no pass column in table B; the variant takes
   the switch out of every pass where it acts at once (one mechanism: the double in rq4 of `OLD_D22` must agree between
   cparse and codgen; taken out of one pass only it is a compiler that never existed), so a witness belongs to the
   switch; table A names the passes. A variant per pass only if the owner wants it.
   Owner 2026-11-29: agreed, no pass column.

## Log

- 2026-11-29: step 1, the discovery (`host/recon/matrixfind.py`, `host/tools/wlog.py`, `host/tools/wbin.sh`: WBIN_LOG).
- 2026-11-29: step 2, the store and the stage runner (`host/recon/matrixstage.py`; `wbin.sh`: sh through wlog.py).
- 2026-11-29: steps 3 and 4 (`host/recon/matrixrun.py`, the tables of 16 versions; switchmatrix.py, goptmodel.py and the two old tables gone).
- 2026-11-29: the switches without a witness removed, four moved (owner; 64e659eb, proven by checkall -b); `OLD_D2TC`
  back: without it gopt does not compile, which the matrix had counted as no witness and checkall did not see (the loops
  of src/cmd/Makefile went on behind a failed directory). The matrix counts such a module as a witness now ("e").


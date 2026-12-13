# What a difference looks like, and what fixed it

One entry per symptom: what is seen in the comparison with the original (bincmp, odis, fnc, strictcmp), why, and the
source forms that fixed it, in the order to try. Search it first, before a trace: `grep -i WORD host/SYMPTOMS.md`
(the `Keywords:` line of each entry has the words of the diff and their synonyms) or
`python3 host/tools/symptoms.py find WORD ...` (also the notes of every `compare/*/findings.json`).

What is not here: the mechanism of a switch of the old compilers (`OLDCC.md`, section 3), facts of the tools and of the
system (`KNOWLEDGE.md`), the history of the attempts (`OLDCC_LOG.md`), the state of a function (`compare/NAME/findings.json`).
The order of the remedies (`HOWTO_reconstruct.md`, "Evidence rules"): source forms first, then an existing switch, a new
switch last.

Upkeep: every difference that is solved adds to the entry of its symptom (a remedy, a limit, a keyword) or opens a new
entry; its findings.json note names the entry: `"symptoms": ["S-..."]`. The line `Examples:` is generated
(`python3 host/tools/symptoms.py write`: every function whose note names the entry), do not edit it by hand.
`symptoms.py check` reports a note that names an unknown entry and an entry without an example. The first names of the
notes (2026-11-29) were set by patterns over the note texts: a note under a wrong entry is corrected when it is met.
The source forms found in `OLDCC_LOG.md` and `KNOWLEDGE.md` up to 2026-11-29 are taken into the entries (named by
program and function).

When no entry fits, in this order: the compiler or the stdio.h of the wrong time (S-COMP-VERSION: the neighbour version
before anything else); wrong types, parameter order and declaration order, which most register differences are (S-REG-ARGS,
S-REG-VARS, S-REG-SCRATCH); the statement forms (S-EXPR-ORDER, S-IF-LAYOUT, S-SWITCH); the frame (S-FRAME-SIZE,
S-FRAME-ORDER); plain forms first, odd forms last (S-ODD-FORM).

Areas: [compiler](#compiler) · [frame](#frame) · [registers](#registers) · [expressions](#expressions) ·
[control flow](#control-flow) · [data](#data) · [library and link](#library-and-link) · [the original itself](#the-original-itself)

<a id="compiler"></a>
## The compiler

### S-COMP-VERSION  many functions differ in the same way
Keywords: compiler, version, ccv0, ccv0z, ccv1, ld r7,r7, move to itself, wrong compiler, neighbour version, stdio.h, oldv7, dating, crt0,
  packed strings, tight frame, loose frame, every function, all functions, D1, D12
Seen: differences in nearly every function of a program, of the same kinds (frame size, return temporary, string order).
Cause: the compiler or the stdio.h of another time (`OLDCC.md`, section 2, "Dating"; `OLDCC_DATES.md`).
Remedy:
  1. The version whose time the date of the program lies in (`OLDCC_DATES.md`), then its neighbours; measure all of them.
  2. The stdio.h of the time (`src/head/oldv7`: `char *_ptr`, the V7 getc/putc).
  3. A program of the shipped compiler with an old libc: the libc first (S-LIB-MEMBER).
  Also: segmented (yacc 06/83): sccv1 gives the packed strings and the code length; the getc/putc functions (setup,
  gettok, cpyact, cpycode, cpyunion, skipcom) became equal only with the old stdio.h (`-I src/head/oldv7`). Under the
  emulator an absolute host path in -I is not seen (only ROOT and the working directory): copy the header directory
  next to the source when compiling elsewhere.
  The Zilog programs of 1981 (plz, uimage, the C part of /bin/as): a parameter still in its argument register passed by
  `ld r7,r7`, which every v0 build drops: ccv0z (v0 and OLD_D2Z).
Examples (21, generated): acctcms ccmp, acctcms kcmp, acctcms print, acctcon2 _inflt, dd match, diff3prog getline,
  diff3prog duplicate, ex2.13recover f0042, file english, od putn, pcat getdict, plz addobj, plz run, plz newsuf, plz
  zname, plz addsuf, ps getmmu, regcmp regcmp, sh await, uimage readn, unpack getdict

### S-COMP-SWITCH  a difference that no source form gives
Keywords: switch, OLD_, no source form, compiler rule, codgen, cparse, popt, scparse, scodgen, spopt, cas, trace, KDBG,
  candidate, K1, cluster
Seen: the source forms are exhausted (written down in findings.json), the same kind of difference in several functions.
Cause: a rule of the old compiler: see the switches of the version in `OLDCC_SWITCHES_<VERSION>.md` and their mechanism in
  `OLDCC.md`, section 3.
Remedy: collect the kind in `compare/NAME/SWITCH_CANDIDATES.md` (`HOWTO_reconstruct.md`, Phase B), a trace of the pass
  (`KDBG` printf in a copy), an existing switch extended, a new switch last; `oldcc.sh matrix VERSION` and checkall after.
Examples (108, generated): acctwtmp fseek, cas iputexpr, cas opmatch, cas yylex, cas main, cas escape, cas symreloc, cas
  stabp, cas itabp, cas stenter, cas exprreloc, cas ohdrinit, cas symtype, cas stabout, cas asmword, cas error, cas jpr,
  cas jprange, cas jpput, cas jrput, cas optim, cas jdeps, cas jiter, cas lstsync, chkout wfprintf, chkout readchk,
  chkout getat, chkout setnames, code main, codgen sortsyms, codgen special, codgen notoff, codgen freeparm, codgen
  rclass, codgen usable, codgen rsinsert, codgen scmd, codgen optim, codgen rmconv, cparse defid, cparse optim, cparse
  oalloc, cpp subst, csh Dword, date main, dd match, eqn setsize, ex getone, ex setty, ex gTTY, ex dosub, gopt asgfold,
  gopt tmpsearch, gopt initallist, gopt addallist, gopt pralvars, gopt domspace, gopt initopts, gopt islive, gopt
  setlbit, gopt clrlbit, gopt linkreachdefs, gopt solvereach, gopt solvelive, gopt constfold, gopt canopt, gopt
  clearblocks, gopt marklpblocks, gopt liveonexit, gopt orderbl, gopt ceval, gopt insrtstmpmove, gopt mkconstopnd, gopt
  insrtopstmp, gopt insrtlpdef, gopt nodeno, gopt prcgraph, mkstr f0042, neqn setsize, od cput, od putn, paste main,
  popt xjump, popt backjmp, regcmp regcmp, scodgen sortsyms, scodgen special, scodgen notoff, scodgen freeparm, scodgen
  rclass, scodgen usable, scodgen rsinsert, scodgen scmd, scodgen optim, scodgen rmconv, scparse defid, scparse optim,
  scparse oalloc, sh copy, sh assign, sh await, spopt xjump, spopt backjmp, time main, units main, units convr, units
  init, units getflt

### S-COMP-LIMIT  the old compiler stops, or a name goes missing
Keywords: Symbol table out of space, Symbol redefined, empty label, /*~~:*/, _::, 8 characters, identifier length,
  same symbol, register jam, Compiler error, split the file
Seen: the build stops ("Symbol table out of space", "Symbol redefined", "register jam", "Compiler error"), or the `.s`
  has an empty label (`/*~~:*/`, `_::`), or two names act as one.
Cause: the limits of the old compilers (`KNOWLEDGE.md`, "sld: limits of the old compiler for the work file"): only 8
  characters of an identifier count (an external name is `_` + 7), the symbol table of scc holds about 560 global names,
  and near that limit a function loses its name (which one is chaotic).
Remedy:
  1. Names equal in the first 8 characters renamed (`compare/sld/check_names.py`).
  2. A large file split into the C files of the program, each compiled alone (sld); `accept.py` looks for empty labels.
  3. A jam on one expression: the expression reduced to the smallest case, then the form changed (codgen regargs: the
     cast of a long quotient on the left of a compare went away; cas: `(char *)STAB + idx` needed OLD_D13 in vc).
Examples: (generated) none yet

<a id="frame"></a>
## Frame

### S-FRAME-SIZE  the frame of the original is larger (or smaller)
Keywords: frame, frame size, dec r15, sub r15, unused local, spare, unused word, frame word, frame bytes, ldm,
  saved registers, register variable unused, D1, D1S, sfldc, symbol entries, spare words, int unused, int spare, dummy,
  block local, nested call, segmented member, pointer spare, int u
Seen: `dec r15,#n` differs; the offsets of the locals are shifted by a constant; the original saves a register it never uses.
Cause: the original declares a local (or a register variable) that nothing uses; or the compiler gives frame words of its own
  (vm: the stale sfldc of OLD_D1S; v1: OLD_D1 gives a register variable a frame place at its declaration).
Remedy:
  1. An unused local of the size of the gap, at the place the offsets say (the first declared has the lowest offset); a
     register variable that the original saves but never uses: an unused `register` declaration (Plexus and PCC have them).
  2. v1 (OLD_D1): move the `register` declaration to the free word (date main, time main).
  2a. v1 (OLD_D87): one word more above the autos, the code equal: an && without a call on the left of a || in a
     condition with a call reserves a temporary it does not use (awk cgotofn); no source form.
  3. vm (ccvm, crt0 11/16/83 or 11/18/83): the count of symbol entries in front of the function, not a spare
     (`OLDCC.md`, vm; `OLDCC_REGSLOTS.md`). A word in the wrong function (one gains it, another loses it): K extra
     `extern int` lines at the top (0 .. 40, real builds) give the count; then a declaration of a name the file does not
     use otherwise (a name used later makes its entry anyway and does not count), e.g. expr `char *ltoa();` of System III.
     Headers the file does not use count too (flow: `<sys/types.h>`, `<sys/stat.h>`; a declaration of calloc, mktemp,
     strcpy, strcat at the top does not, they are used later). A word that one K gives and another K takes from a
     function before it: move a declaration in that function (flow mktrace: the `static` behind the register locals
     gives first its word, no spare); search K and that move together.
  4. A frame smaller than ours: one local too many, or one variable used for two purposes in the original.
  5. Frame words that are no variables: a block local shares the word of a temporary outside its block (codgen cbranch
     `int t`), a nested call as an argument takes a temporary (codgen expand `rfind(.., rclass(..))`), a return
     temporary (S-FRAME-TEMP); count these before adding a spare.
  6. Two compilers that agree on an extra word (ld and sld index16) point to an unused local of the common source
     (guess); spare words that match the number of register locals point to D1 (v1) or D1S (vm; sld, kernel lock.c).
  7. The segmented copy of a member shows the type of a spare (a pointer takes 4 bytes there) where the nonsegmented
     one cannot tell (libc ctime).
  8. The extra word is used: a loop of its own counts with it (units init: the copy loop of the dimensions with a
     fourth int `j`, the offsets told which loop; bincmp masks frame offsets, `cmp` finds it; 2026-12-09).
  9. vm, the counts per function (whois, 2026-12-09): measure with a strict per-function compare (frame offsets kept)
     and N dummy `extern int` in front of each function in turn; then replace the dummies by forward declarations of
     functions defined later, unused headers, or a local that removes a word (oldname: `copy(buf, dirname(path))`).
     What no plain form gives stays as unused externs or an unused local (an odd form, increment 171).
Examples (100, generated): LOAD cksum, LOAD dsum, acctcon2 _inflt, acctwtmp fseek, adb chkget, adb printregs, awk
  cgotofn, bcheck check, cas asmrel, chkout putline, codgen p2init, codgen oreg2, codgen readsyms, codgen eread, codgen
  cbgen, cparse defid, cparse psavel, cparse argdebug, cparse buildtree, cparse efcode, cparse ncopy, cparse tyreduce,
  cparse lookup, csh echo, date main, datem date, datem tim, expr advance, flow mktrace, flow tmprm, gopt eread, gopt
  talloc, gopt wrtree, gopt setposition, gopt optflow, gopt rm_deadblks, gopt pushblk, gopt checkloop, gopt initopts,
  gopt setsymtable, gopt countreachdefs, gopt initreach, gopt confluence, gopt indupdate, gpasswd catlist, gpasswd main,
  ld index16, ld main, make eqstr, passwd main, plz suffix, popt findcopy, popt adrlen, popt regof, ps access, scodgen
  p2init, scodgen oreg2, scodgen readsyms, scodgen eread, scodgen cbgen, scparse defid, scparse psavel, scparse
  argdebug, scparse buildtree, scparse efcode, scparse ncopy, scparse tyreduce, scparse lookup, sed fcomp, sed execute,
  sed dosub, sh await, sh e3, shut broadcast, sld lookloc, sld table16_entry, sld flush, sld list_move_after, sld
  swab12, sld index16, sld load2arg, sld load2, sld load2td, sld readhdr, sld slookup, sld pslookup, spopt findcopy,
  spopt regof, time main, ttyconfig main, ttyconfig readdev, uimage putsym, whois newuser, whois init, whois lower,
  whois oldname, whois find, whois setfield, whois setstr, whois update

### S-FRAME-ORDER  the locals lie at other offsets
Keywords: frame order, offsets, declaration order, mirrored, swapped, inner block, block local, temporary, paroff, ~L1,
  chain, q = last = x, framemap, case block, behind the autos
Seen: the same frame size, the locals permuted; a mapping that mirrors when two declarations are swapped.
Cause: the frame layout (`KNOWLEDGE.md`, "codgen fidelity": arguments area, saved register parameters, locals in declaration
  order, locals of inner blocks, temporaries, saved registers).
Remedy:
  1. The declaration order (x declared in front of c ...); `host/recon/framemap.py` gives new -> orig per function.
  2. A local into an inner block (sibling blocks share places) or out of it.
  3. A chain or statement order: `q = last = x` against `last = q = x`, or two statements.
  4. A local declared in a case block shares its place with the temporaries of codgen (cparse falloc `s`, clocal `long
     val`); a local of an inner block lies behind all autos, where a temporary would be (adb exform `THEN POS t; t =
     get(..);`).
  5. The temporaries start behind the declarations of the last block: `case QUEST: { int a1, a2, a3; ... }` (cparse
     buildtree, an odd form).
Examples (22, generated): bcheck check, chkin header, csh main, date main, daytime main, dfilter main, gopt main, gopt
  asgop2, gopt operand, gopt eread, gopt addblk, gopt clearflags, gopt betainit, gopt orderbl, gopt chkcalls, gopt
  setedges, gopt savecolors, gopt nodeno, ps przom, time main, uimage putentry, whois gmatch

### S-FRAME-TEMP  a value goes through a temporary of the frame (or not)
Keywords: temporary, return temporary, return value, frame temporary, nested call, call value, ld r2 from frame, D1R,
  D53, D14L, D14T, return(f()), slookup, return(e), return temporary per block, lookup, dead store, per statement,
  f(g()), return(yyparse()), single statement, tcc form, tccscan, v1l, inner block, behind the autos
Seen: the original stores a value into a frame slot and loads it again (or keeps it in r2 where we store it).
Cause: return temporaries (OLD_D1R, OLD_D53), the value of `&&`/`||` (OLD_D14L), the temporaries of call arguments (OLD_D14T).
Remedy:
  1. `return (f(x));` against `f(x); return;` or a variable: the form decides the temporary (adb frsize, slookup).
  2. A nested call as argument against a variable first (kpseek, setnames).
  3. The compiler of the time (v1r, v1j: no return temporary; v1l: with it).
  4. A frame of exactly the autos rules out a `return (e)` in that block: the shipped codgen takes a return temporary
     behind the autos of the block for every return with a value (adb frsize: `frsize(&b); return;`).
  5. `return (lookup());` through a function that returns the value itself: the spare word of the frame was its return
     temporary (ld and sld slookup, pslookup).
  6. `p = f(p); p = g(p);` takes no temporary (popt drops the store into the overwritten register), `g(f(p))` takes one
     (codgen order, expand); the temporaries of an expression are reset only per statement (gopt initopts).
  7. Dead code that popt deleted leaves its store: `i = 0;` behind the last return, `if (0) a = 0;` (S-REG-RELOAD).
  8. `f(g())` keeps the result of g in a frame temporary, and the temporaries of nested calls get their slots in a
     fixed order (cat, savestr: single statements); `return(yyparse());` reserves the 2-byte return slot, `yyparse();`
     none (liby main).
  9. The value of `&&`/`||` stored by `tcc` into a frame temporary and tested from there (`test @fp; jpr ne`; lex: 36
     places): the compiler v1l (`OLD_D14L`, `OLDCC.md`, v1l). `host/recon/tccscan.py` finds the binaries with this form:
     acctcom, shut, error, units, not built yet (units getflt alone with ccv1l -S has the form of the original: a hint).
  10. The return temporary lies behind the autos of the block of the return: a local that only an inner block without
     a return uses goes into that block, the frame ends at the autos (bcheck chkindex `{ long n; n = countbits(..); }`,
     ccv1p, OLD_D53).
Examples (14, generated): adb frsize, bcheck chkindex, cparse buildtree, gopt initopts, ld slookup, popt toofar, ps
  kpseek, regcmp regcmp, scparse buildtree, sld slookup, sld pslookup, spopt toofar, str getseq, str parse

### S-FRAME-ZERO  `@fp` against `0(fp)` (a frame operand at offset 0)
Keywords: @fp, 0(fp), ~L1, offset 0, frame operand, lda rN,~L1(fp), ld rN,fp, shrink.sh, D18, D18A
Seen: `ld r2,@fp` where ours has `ld r2,0(fp)` (2 bytes shorter), or the other way round.
Cause: the old compilers write the frame operand at offset 0 as `0(fp)` (OLD_D18), ex has `@fp` for the stores of the
  parameters (OLD_D18A) and shrink.sh of WEGA turns the rest into `@fp` (`OLDCC.md`, D18; `src/cmd/ex/shrink.sh`).
Remedy: the compiler of the version; for ex the rules of shrink.sh (`~L1+0(fp)` is left alone).
Examples (3, generated): ex listchar, ex normchar, ex vgotab

<a id="registers"></a>
## Registers

### S-REG-VARS  the register variables are other registers
Keywords: register variable, r14, r13, r12, rr12, declaration order, register parameter, ldm, saved registers, procopt,
  leaf, scratch pair, rename, saves r14, no home, procopt rename, ld r1,r7, unused register
Seen: r14 where we have r13; another `ldm` set; a parameter kept in its register in the original, spilled by ours.
Cause: register variables go from r14 (scc: r13) down in the order of declaration, a pointer of scc takes a pair, a
  `register` parameter comes first; popt `procopt` renames the registers of leaf functions.
Remedy:
  1. The declaration order and the types (long, pointer: a pair).
  2. A parameter that is not spilled is `register`; a copy `ldl rr12,rr6` of a spilled parameter is a local
     `register char *p; p = a;`.
  3. An incremented register is the pointer, not a counter.
  4. `ld r1,r7`, `ld r3,r6` in a leaf function: a register variable that procopt renamed; the source has `register`
     there, also unused (codgen ncopy, chk, init; cparse argdebug `register a;`).
  5. The original saves r14 and gives a parameter no home: a `register` parameter (cparse fhashv, vfdzero, defalign);
     it uses r7 and saves nothing: not `register` (cparse cisreg).
  6. A list walked through a register copy declared first, `for (j = 0, p = q; ...)` with q a plain parameter: the
     prologue stores all parameters by ldm and procopt renames p (cas opmatch).
  7. In a leaf function with `register y; y = yr;` (procopt: y in r4) the original uses r7 in a few places: there the
     source names the parameter, not its copy (cal jan1: `if(yr > 1800) d -= (yr-1701)/100;`, `cp r7,#%0708`).
Examples (21, generated): LOAD rdword, LOAD cksum, LOAD dsum, cal jan1, cas opmatch, cas putrow, cas pstlook, cas
  ohdrinit, codgen tsuffix, gopt initopts, gopt prgraph, nroffv7 main, objhdr basename, plz suffix, popt regof, ps
  kvtop, scodgen tsuffix, spopt regof, troff main, troffv7 main, whois hasmeta

### S-REG-ARGS  the arguments are in other registers or spill slots
Keywords: argument, parameter, rr6, rr4, r5, r3, r7, spill, spilled offsets, parameter order, type, long, int, callee
Seen: the spill of the arguments at other offsets; the caller loads other registers.
Cause: the first argument in rr6 (r7), the second in rr4 (r5), a word after them in r5 or r3: a wrong parameter order or type.
Remedy: the order and the types from the callers (mput(stream, data, n)); `long` against `int`; a struct for a mixed record.
Examples (12, generated): codgen notoff, gopt tprint, gopt addaffect, gopt checkalias, objdu main, plz addobj, plz run,
  plz newsuf, plz zname, plz addsuf, scodgen notoff, uimage readn

### S-REG-SCRATCH  the same code with another scratch register (r2 against r3, rr2 against rr4)
Keywords: scratch register, r0, r1, r2, r3, rr0, rr2, rr4, rl2, rl3, register choice, pair, getreg, allocreg, idle,
  weight, D2, parentheses, grouping, &&, ||, nested if, comma, switch value, RKTEMP, r2 busy, stored last, early return,
  else break, empty then, goto, jump out, temp of the switch, float register, f0, f1, f2, f3, flds, float copy,
  consecutive stores, member of a global, struct member, symuse, D75, local array element, argument, ld r7,@r2, D5A,
  split a pair, rr6 before rr4, D2WS, gswitch, libscreen
Seen: one instruction or a few take another register; the rest is equal.
Cause: the register choice of codgen (`OLDCC.md`, D2) and what codgen still knows of a register at that point.
Remedy, in this order:
  1. Wrong types, parameter order, declaration order first (most register differences are these).
  2. The grouping of a condition: `a ORF (b ORF (c ORF d))` (adb getreg), `rel && (rel == r && lev == l)` (readchk);
     nested `if` where `&&` gives the registers back (lay_out, chk_ranlib).
  3. The statement form: a copy into a variable, the call as argument, the value kept in x first (p2tag).
  4. The switches of the version (D2: OLD_D2*): `OLDCC_SWITCHES_<VERSION>.md`.
  5. A copy by the comma: `x = (t = expr, t);` gives `ld r2,r0` (gopt setsymtable), `prev = t = bucket[i]` none; `l =
     lab = getlab()` and then `fprintf(..., l)`: rmove takes r2 for the slot stored last (cparse prtdcon).
  6. The switch value stays busy in r2 across the arms: `switch (lock) { case 0: ...; case ISLOCK: break; default: ...
     }` in place of nested ifs (libcisam isread); the switch temporary (`ld r2,r13` before the dispatch) stays until the
     first call, so a block reached by goto from the cases and placed behind the `break` of another case gets other
     registers (doprnt conv_int). An index computed beside the switch value (`switch (sels[j].type)`, the first case)
     takes rr0 with the TEMP in r2, rr2 in the original: no source form (an if chain, (int), +0, *&); v0 `OLD_D2PT`
     (zmprint main, m4 yyparse).
  7. `... ANDF (off-(base=...) < ... ANDF off >= base)` keeps off in its pair (adb stfind, findsym); `if ((a || b) &&
     c) ... else if` (perror 0_2).
  7a. sccv1 (yacc, 2026-12-09): behind `!(x & m)` as the condition of an if or a term of its && chain the registers of
     the test go back (OLD_D80: rr2 for the next pair; `ld r6,tab(r7)` behind `mult rr6`).
     v1 too (2026-12-12): without the `!` for a one-bit test (`bit`), only the registers the test loaded (awk relop,
     assign; lint2 chkcompat in its System III form `(q->decflag&LDI) && (...)`, its odd `if (!...) ; else if` gone).
  8. A conditional jump out of the block in place of a nested block or `&&` (v1): the register the condition
     loaded is free again, while its value stays known (the next value takes r2, the name is copied out first):
     `if (arg[1] != 0) return(0); { switch ... }` for `if (arg[1] == 0) { switch ... }` (backend setopt: the switch
     value in r2); `if (!a) ; else if (b)` (or a goto past it) for `if (a && b)`; the other way round
     `if (*p) { ... } else break;` for `if (*p == 0) break;` keeps p known in r2 (backend dostty). Try both directions;
     the neighbour version (v1c: D2CT, D3H) shows the same picture in one function but breaks others.
     A label in front of the statement frees the registers too (acctdusg makdlst: `goto set; ... set: dl = dp;`,
     `while (0);` the same; lint1 lprt: `lnp->lid = id; flgs: lnp->flgs = (uses&VALADDR)?0:...;` an unreferenced label
     makes codgen forget that r2 holds lnp: the value of the `?:` takes r2 and lnp is loaded again into r3, as the
     original has it; `lnp[0].flgs` and `(*lnp).flgs` change nothing).
     Solved only by the switch OLD_D3N (lint1 opact): `if ((!(a & M)) & (!(b & M)))` has the value of the second `!` in r2 as the first
     in the original (`and r2,r2`, the first value lost), r3 and `and r2,r3` in ccv1; tried without change: `&&`, operands
     swapped, `== 0` forms, nested ifs, `& 1`, `!` without parentheses, an unreferenced label in front of the statement.
  9. Float registers, consecutive stores to members of one global (v1j): `tb.ta_cpu[0] = ub[i].ut_cpu[0];
     tb.ta_cpu[1] = ...; tb.ta_kcore[0] = ...` take f0, f1, f2, f3 in the original, f0, f1, f0, f1 here: the store to a
     NAME made codgen forget every register that held that name (symuse), also an idle float register that held another
     member. No source form changes it; v1j `OLD_D75` (match3.c asg, regs3.c symuse: only the register that holds the
     same member, the same offset, is forgotten; acctprc2 output).
  10. An argument loaded from an element of a local array (`f(a[i])`, also `_filbuf` of `getc(a[i])`): the original
     computes the address in r2 and loads into r7 (`add r2,r15; ld r7,@r2`), v0 the address in r7 (`ld r7,@r7`): no source
     form; `OLD_D5A` (v0, v0a, v0p; paste main, cparse dclargs).
  11. rr4 against rr6 for a word that splits a pair (v0): a word request with r0 .. r3 busy and rr4, rr6 free takes r4 or
     r5 here, r6 or r7 in the original (libscreen-v1 wsavescrn `ld r6,%0012(r6)`). About 144 source forms, loops,
     parameter orders and file orders without change; v0 `OLD_D2WS` (getreg, d2vfirst; not in the dispatch of a switch, gswitch: that one keeps rr4).
  12. rr0 and rr6 against rr2 for a new pair right behind a store (v0): the original keeps no name in a word register after
     an assignment, so the register of the stored value is plain idle and rr2 is taken (eqn shift2, bshiftb `VERT(...)`);
     v0 `OLD_D2NW` (rnassign; v0a has it for globals only, `OLD_D2NS`; 2026-12-09).
Examples (72, generated): acctdusg makdlst, acctdusg charge, acctprc2 output, adb stfind, adb getreg, adb findsym, at
  makeuday, awk relop, awk assign, awk instat, cas opmatch, cas symtype, cas asmword, chkin readchk, chkin apply, chkout
  wfprintf, chkout readchk, chkout getat, code main, codgen sortsyms, codgen mapnm, eqn funny, eqn shift2, gopt asgfold,
  gopt clrmat, gopt tmpsearch, gopt initallist, gopt addallist, gopt pralvars, gopt setlbit, gopt clrlbit, gopt
  linkreachdefs, gopt solvereach, gopt solvelive, gopt clearblocks, gopt marklpblocks, gopt liveonexit, gopt orderbl,
  gopt ceval, gopt mkconstopnd, gopt nodeno, gopt prcgraph, join output, ld chk_ranlib, lint1 opact, lint1 lprt, lint2
  chkcompat, lp_nf setopt, m4 yyparse, nroff ptout1, paste main, scodgen sortsyms, scodgen mapnm, sld lay_out, text
  setopt, text dostty, text_nf setopt, text_nf dostty, troff mesg, troff caseso, troff casedi, troff atoi1, troff quant,
  troff donum, troff chkpn, troff setov, vls getwd, vls wsavescrn, vnews wsavescrn, yacc setup, yacc hideprod, zmprint
  main

### S-REG-RELOAD  a value is loaded again from the frame (or kept in its register)
Keywords: reload, loaded again, from the frame, home, parameter, label, unreferenced label, unused label, goto label,
  forgets, if (0), dead code, D3, D3J, D3K, D3B, knowledge, known in register, loop label, type of the use, cast,
  regforsym, (unsigned)
Seen: the original reloads a parameter or a variable from its frame home (`ld r2,%0000(r15)`) where ours uses the
  register, or the other way round.
Cause: what codgen knows of a register at a statement: at a label no jump names the old compiler forgets the parameters
  (OLD_D3K), at a label of several jumps it keeps only what all of them knew (OLD_D3J); behind `&&`, `||`; behind a store.
Remedy:
  1. An unreferenced label in front of the statement (readmems, rwprint, subst, slookup, mkstr, chkout main, dd main).
  2. Dead code that keeps a parameter in the frame: `if (0) a = 0;` at the start (mkleaf, deledge, qmkstore).
  3. A block reached by goto: `if (0) { L: ... }` (the code behind a label is entered without the knowledge).
  4. `(p = expr)->field = 0;` reloads p behind it (mkhash, mkdomtree).
  5. A goto label clears what codgen knows, a loop label does not (sld main, read_symbols, scan_options).
  6. A use with another type than the name is reloaded (regforsym misses it): `q = (char *)p` with q a `char *` (ld
     chk_ranlib), `(unsigned char *)dictp` (libcisam open), `long *l; p = (int *)l` (longswap); kept in its register:
     `sr[0].sr_seg` in place of `sr->sr_seg` (slibc segmon); v1 wants the very type: `unsigned num; int size;` (calloc
     0_2).
  7. vc: a cast of an int parameter loads it from its home: `switch ((unsigned)n)`, `a[(unsigned)sub]` (cas error,
     optim).
  8. v0 behind `&&`/`||` (OLD_D3K2): only the first two parameters stay known, and those the condition names (neqn
     integral `if (p1 != 0 && p2 != 0) shift2(p, p1, p2)`: p2 in r5; 2026-12-08).
  9. v1l, `k++` of a parameter (OLD_D76): the register it came in stays known, its copies are forgotten; the original
     tests the old k (acctcom __getrnge, a bug of the original; 2026-12-09).
  10. v0 behind the `?:` (OLD_D3KQ): the first parameter stays known, the second unless the statement names it outside
     the `?:` (eqn move: amt from its home), and those the `?:` names; the others are forgotten (eqn paren: `rightc` from
     its home and r5 a scratch register; max, bshiftb, nrwid, m4; 2026-12-09).
Examples (102, generated): LOAD puthex, SEND substr, SEND getn, acctcom __advance, acctcom __getrnge, acctdusg inblks,
  adb stfind, adb exform, adb findsym, apropos apropos, at makeuday, bcheck chkdict, chkout main, codgen readmems,
  codgen notoff, codgen freeparm, codgen rclass, codgen rwprint, codgen rsinsert, codgen scmd, codgen rmconv, col emit,
  cpp slookup, cpp subst, crpost get, dd main, eqn setfile, eqn move, eqn paren, eqn shift2, ex2.13preserve mknext,
  ex2.13preserve notify, getNAME getfrom, getopt getopt, gopt cmwalk, gopt denorm, gopt prquad, gopt readmems, gopt
  mkhash, gopt mkleaf, gopt aliasm, gopt testbit, gopt checkops, gopt initaffect, gopt initallist, gopt addallist, gopt
  deledge, gopt mkdomtree, gopt domspace, gopt islive, gopt vnumber, gopt canopt, gopt qmkstore, gopt clropt, gopt
  fillindvar, gopt chklpdefs, gopt buildgraph, gopt setedges, gopt canshare, ld chk_ranlib, lp main, lp sitefile, lp_ban
  main, lp_ban sitefile, m4 lookup, mkstr f0042, neqn integral, neqn setfile, scodgen readmems, scodgen notoff, scodgen
  freeparm, scodgen rclass, scodgen rwprint, scodgen rsinsert, scodgen scmd, scodgen rmconv, sh assign, sld chk_ranlib,
  spellprog s, spellprog an, spellprog ize, spellprog y_to_e, spellprog ily, spellprog bility, spellprog skipv, troff
  mesg, troff hseg, troff findr, troff roman, troff roman0, troff abc, troff quant, troff getcw, troff setfont, troff
  setfield, upost get, vls readdir, vls makename, vnews print_item, whatis whatis, whois getline, whois setstr

<a id="expressions"></a>
## Expressions

### S-EXPR-FOLD  a constant folded by us and computed by the original (or the other way round)
Keywords: fold, folded, OFFSET, offsetof, ldk r5,#0, sub r2,r2, constant, sizeof, x - x, zero, + 0, add r2,#0, negate, subl, cast, pointer cast, (char *), ldk,
  constant switch, optim, D23, D65, ?:, then arm, ldk r2,#0, && value, long mask, high word, & 7, ~0xfff8
Seen: the original computes at run time what ours has as a constant (`subl rr4,rr4; subl rr4,#20`), or keeps `add r2,#0`.
Cause: cparse folds a cast of an integer constant to a pointer only in optim (`OLDCC.md`, v1, folding); codgen optim
  drops x - x and a zero addend (or not: OLD_D23, OLD_D65).
Remedy:
  1. A pointer cast in the chain keeps the constant: `-(long)(char *)sizeof(x)` (login utscan), `ctob((long)(char *)USIZE)`.
  2. `(rv >> 8) - 1 + 1` keeps the zero addend (usable, OLD_D23). `0 - x` gives `neg r2; add r2,#0` where `-x` gives `neg` alone
     (eqn bshiftb, shift2: `0 - VERT(...)`).
  3. `braslist[i & 0177777]` keeps the difference of two arrays (more re_exec); `eht[i]-ebase[i & 0177777]` the difference
     of two array elements at one index, which is folded to 0 as well (neqn, ten places; KNOWLEDGE.md quirks of /bin/cc); a constant switch
     `switch (sizeof(x))` keeps the load of its value (cas igetaddr, putrow).
  4. `t == STRTY ? (int)dimtab[s+1] : 0` (the conversion in the then arm; cparse instk); if/else in place of `?:` for
     constants written to the frame (`ld 8(r15),#1`, `clr`; codgen); `return (a && b)` gives the `ldk r2,#0` of the
     value (cparse treeeq).
  5. Solved by a compiler (dqueuer, 2026-12-01, OLDCC.md D68, ccvq) after no source form did it: the original has `ld r2,#K; sub r2,r2; ld r5,r2; exts rr4` for `OFFSET(s, m)` of the
     FIRST member of a frame struct (x - x of two equal frame ICONs, the left load stays), every other member gives
     `ld r2,#K+n; sub r2,#K` (as ours). All our compilers (shipped cc, ccv0, v0p, v0a, v1, v1c, v1j, v1l, v1r, vc, vl, vm, vz) fold
     the equal pair to `ldk r5,#0`; no form of about 250 measured does it: `(char *)&s.m - (char *)&s` with every cast
     (int, long, unsigned, char *, int *), a struct or array first member, `&s.a.b` through a typedef struct, pointer or
     array bases, `+ 0`, a variable on both sides. Only `int *` operands give a late `sub r4,r4; sra r4,#1`. The macro of the
     original is OFFSET of `<spool.h>` (`(off_t)((char *)&(struct.item) - (char *)&struct)`), the structs Dstat and ippid.
     The `sub r2,r2` is popt's form of `sub r2,#K` (no -O: `ld r2,#K; sub r2,#K`): the codgen of the original does not
     fold ICON K - ICON K; a test codgen without the x-x rule for ICONs gives setstat, not the register pair of
     `(long)OFF(s, first) + off` (`OLDCC_LOG.md`, 2026-12-01). With `OLD_D68` and the offset on the right of the
     long addend (`off + (long)OFF(s, first)`) every place is exact.
  6. A long ANDed with a small constant gets `ldk r2,#0` for its high word (`and r2,#0`, popt); the original has none:
     the mask has the high word 0xffff, whose and codgen leaves out: `n & ~0xfff8` (also `0xffff0007L`, `~0xfff8L`)
     for `n & 7` (bcheck tstbit; setbit and clrbit beside it have `n & 7`). Casts, `7L`, `7 & n` change nothing.
Examples (37, generated): bcheck tstbit, cas igetaddr, cas putrow, cas ohdrinit, codgen usable, codgen optim, cparse
  defid, cparse optim, dqueuer backmgr, dqueuer summary, dqueuer setstat, eqn diacrit, eqn eqnbox, eqn fromto, eqn
  putout, eqn matrix, eqn boverb, eqn lpile, eqn bshiftb, ex dosub, fsdb bcomp, gopt vnumber, login utscan, more
  re_exec, neqn diacrit, neqn eqnbox, neqn fromto, neqn putout, neqn matrix, neqn boverb, neqn lpile, neqn sqrt, ps
  prcom, scodgen usable, scodgen optim, scparse defid, scparse optim

### S-EXPR-BYTE  byte against word, signed against unsigned
Keywords: byte, word, char, unsigned, signed, extsb, sign extension, logical shift, sra, srl, compare without sign, rl2,
  ldb, (unsigned char), &= 0377, -=, int arithmetic, D8, tcc, extsb r2, (char)(a == b), daddr_t, (long) cast, cpb,
  ldb rl,rh, ule, ugt, zero extension, exts, PLZ, BYTE constant, mult, ldb immediate
Seen: `ldb`/`extsb` where ours has `ld`; an arithmetic shift for a logical one; a byte subtraction.
Cause: the types of the source (`OLDCC.md`, D8).
Remedy:
  1. The type: `unsigned` parameter (putbits), `unsigned` char (asmimm), `register unsigned i`.
  2. `code = code - 0x3C` (int) against `code -= 0x3C` (byte) (asmfield); `(unsigned char)5` as argument (opsub).
  3. `c1 &= 0377` on a char loads and stores it back (bcmp); a char compared with 0x80 is a byte compare with -128 (file).
  4. `(char)(a == b)` gives `tcc; extsb r2` in front of a word store (tail, ctime tzset); `(char)n + '0'` narrows
     before the add (popt findbyte).
  5. A compare signed in the original where the type is unsigned: `(long)` casts (df alloc against `daddr_t`).
  6. `(char)f(x) == 'c'` gives `cpb`; `x >> 8` on an int gives `ldb rl,rh; extsb` (an additional `(int)(char)` gives a
     second `extsb`, dqueuer backmgr); `putc((int)*str++, f)` gives `extsb
     r6; ld r7,r6`; `if ((c = *str++) < '0' || c > '9')` keeps c in rl3 (doprnt).
  7. Struct fields declared `unsigned` give `ule`/`ugt` branches; `(unsigned)x` in `long += x` gives `ldk r4,#0` (zero
     extension), a plain int `exts` (sld).
  8. PLZ/SYS: a constant times a BYTE variable: `16 * b` gives `ldb rl6,#%10; xorb rh6,rh6; mult rr6,r6`, `b * 16`
     gives `sllb`, `WORD b * WORD (BYTE 16)` gives `ld r6,#%0010`, `BYTE 16 * b` loads the constant first (as oseek).
Examples (26, generated): adb within, bcmp main, cas opoff, cas opsub, cas opadd, cas ohdrinit, cas asmfield, cas
  asmimm, cas putbits, df alloc, file english, gopt aliasm, icheck check, icheck chk, icheck duped, icheck makefree,
  more checkf, more readch, od cput, ps within, setlp number, sld setupout, tbl makeline, units get, whois oldname,
  whois gmatch

### S-EXPR-BIT  `bit` against `and; test`, and other test forms
Keywords: bit, and, test, tcc, testl, comparison, != 0, == 0, mask, flag test, cp, compare as statement, testb, addl,
  !*b++, testb rl2, testb @r14, & 0xff00, precedence
Seen: `bit rN,#k` where the original has `and; test` (or the other way round), or a `tcc`.
Remedy: `if ((p[4] & 0x80) != 0)` gives `and; test`, `if (p[4] & 0x80)` gives `bit` (chk_ranlib); `(x >> 2 & 1) == 0`
  (mapregs); `ferror(fp) != 0` gives the tcc of the original; `if (s == 0) ;` for a lone `cp` without jump (symreg).
  Also: `if (!*b++)` gives `testb @r2`, `*b++ == 0` gives `ldb; testb` (popt equstr); no `!= 0` behind an `addl` (the
  flags are used directly, the comparison writes `testl`; codgen); `(x & m) != 0` (ranlib); `if (x) ; else {...}`
  (libcisam isexit).
  Also: `if ((a[i] = *cp) != 0) cp++;` gives `testb rl2`, `a[i] = *cp; if (*cp) cp++;` gives `testb @r14` (ar); `if
  ((ch = *s) & 0x80)` avoids a copy (sld unpack_run); `cursym.sseg << 8` without a mask, `if ((w12 = ...) & 0xff00)`,
  `if (!(a & b & c))` give the `and` forms (sld load2td); `!c & 0x20` (a precedence bug of the original) gives `ldk 1/0;
  bit` (sld warn_sym_redef).
  Also: a long `&` as the condition of an `if` is copied through a new pair in ccv1 (`ldl rr4,rr2; and r4,r6; and r5,r7;
  ldl rr2,rr4; testl rr4`), the original ands in place (`and r2,r6; and r3,r7; testl rr2`, `ldl rr2,lastcon; ldk r3,#0;
  testl rr2`): write the comparison, `if (c <= 0 || (c & (c - 1)) != 0)`, `if ((lastcon & ~0177777L) != 0)` (lint1 ispow2,
  yylex; no driver gives it, 12 drivers measured).
Examples (11, generated): chkin copyfile, chkout wfprintf, codgen mapregs, codgen symreg, gopt sameopnd, lint1 yylex,
  lint1 ispow2, scodgen mapregs, scodgen symreg, troff ptps, upkeep modify

### S-EXPR-ORDER  the operands, the address arithmetic or the stores in another order
Keywords: operand order, order of evaluation, commutative, address arithmetic, index, base, (char *)TAB + offset,
  one expression, chain, a = b = c, two statements, store order, D19, D19P, D19K, D5, assignment in an argument,
  increment, postfix, max, min, .extern, first use, multiplication order, struct on the stack, constant offsets, row,
  post-increment
Seen: the same instructions with the operands swapped; the index added before the base; two stores in another order.
Cause: the order of the operands in the source (`OLDCC.md`, D19), the address forms of codgen (D5).
Remedy:
  1. The operand order of the source: `q == defs[*pk]`, `betatbl[x].x1 == betatbl[q].x1` (initreach, srchdflist).
  2. An element of an array of arrays stays in its plain form `a[i][j]`, `p->a[i][j]`: the order of row, column and
     address is the compiler's, not a source form (OLD_D5G: global (column + row) + address, behind a pointer pointer +
     (row + column); OLD_D5GR, v0: global (row + column) + address; OLD_D2M: the product in the pair of the index
     register; banner, cb, join 2026-12-05). Do not bend it (`p->a[0][i*N+j]`, `(tab + g * 5)[k]`, `*(int *)((char *)tab
     + ...)`): such forms of older work (cas stalloc, gopt initlive) are candidates to be written plainly again.
     The address as one expression `(char *)TAB + offset` only where the source has a byte offset.
  3. A chain `x = y = z` against two statements (deltmplpdefs, fixtemp, newnode).
  4. The store order is the source order: `p->type` before `p->rval` (cparse conval), `r = t = talloc()`; the chains
     `p->left = l = l->left` against `l = p->left = l->left` (cparse clocal, all 8 combinations measured).
  5. An assignment inside an argument is evaluated first: `sectfull(DATA, size = X)`, `block(SCONV, q = p->left, ...)`,
     `ncopy(t = talloc(), ...)` (cparse).
  6. Increments: the right one of a statement first (`taglist[ntaglist++] = ...dimtab[i++]`); `++cnt[x]` against
     `cnt[x]++` (the postfix form computes the address twice); `for (i = 0; c > 1; ++i) c >>= 1`; `n += 1; n &= ~1`
     (inc, res); `} while ((i = i + 1) <= *nsegs);` (load, add, store).
  7. `max`/`min` as macros in PCC's argument order (the harder side first gives the turned compare; codgen sucomp); the
     mask as a statement of its own (`wx &= 0x7fffffff;`, adb exform); `if ((i = a - b) < c)` against two statements
     (libcisam itpress); a comma inside a switch or if expression (cparse yylex).
  8. The `.extern` list of the original object names the externals in the order of their first use: the order of the
     statements (libcisam isaddindex).
  9. `BLOCKS * disks` gives `ld r3,BLOCKS; mult rr2,disks`, `disks * BLOCKS` the reverse (tar); `x = n; x >>= 1;` gives
     `ld r9,r5; sra r9,#1` (sld mget).
  10. A stack array read with constant offsets (`|C|(r15)`) is a struct in the source, not a `char tmp[16]` with casts
     (sld load2seg, put_sym, read_entry_hdr); a row of a table is a struct field `reslist[x].d`, not `*(int *)(tab + x *
     8)`; the offset of a field is `(char *)&h.f - (char *)&h` (sld patch_hdr).
  11. `return *(*(int **)(q + 6))++;` keeps the old value in a local; `if (--*(int *)(q + 4) < 0)` is the pre-decrement
     test (sld get).
  12. `x = a + b; x /= 8;` against `x = (a + b) / 8` (codgen efcode: `sz = parmax + maxoff; sz /= 8;` gives the sum in
     rr2 and the move to rr6, as PCC writes `spoff /= SZCHAR`).
  13. `lseek(fd, boff + (long)OFF(req, rq_state), 0)` with a long global `boff` gives `ld r3,#K; sub r3,#M; ld r5,r3; exts
     rr4; addl rr4,boff` (the long on the left, the cast sum in rr4); `(long)OFF(...) + boff` goes via rr6 and `ldl rr4,rr6`
     (dqueuer backmgr).
  Limit: an assignment operator (`x += e`) takes the address of x first when its need su is larger than that of e
     (codgen setasop `sul > sur`); a float e loaded from memory has su 0, so `ub[i].f += (double)l/c` cannot get the
     right side first by a source form (acctprc2 enter).
Examples (38, generated): banner banfil, banner banset, banner banprt, cas stalloc, cas italloc, cas namalloc, cas
  stabp, cas itabp, cas exprval, cas symadjust, cas jsymadj, chkout setnames, codgen argplace, codgen rsmerge, codgen
  endline, dqueuer backmgr, ex getone, gopt almap, gopt dfs, gopt initlive, gopt killdefs, gopt initreach, gopt
  clearflags, gopt srchdflist, gopt deltmplpdefs, join output, objdu main, objdu dump, objhdr main, objhdr lookup, objsu
  objsu, plz doload, scodgen argplace, scodgen rsmerge, scodgen endline, sprof main, whois setfield, whois prefix

### S-EXPR-CALL  a call, its arguments and its value
Keywords: call, argument, call as argument, variable, temporary, ?: argument, one call, return value, r2, no return,
  falls off the end, stack arguments, printf, five arguments, nested call, assignment in an argument, widened result,
  undeclared, implicit int, cut to int, K&R argument, putc
Seen: an extra copy before a call, two calls where the original has one, a value left in r2.
Remedy:
  1. The call as argument instead of a variable (setnames); `flag ? "a" : "b"` as argument gives one call (tcreat).
  2. The copy of the parameter as argument: `r = p; ... getfile(r)` (load1arg).
  3. No `return` at the end leaves r2 as it is (put_pad, sgetnode, domloops).
  4. An assignment inside an argument (S-EXPR-ORDER); a nested call as argument takes a temporary, a variable in
     between does not (codgen expand `p = argprep(p, c); p = canon(p);`); `defalign(talign(..))` without a local the
     original does not store (cparse beginit, endinit); `(long)(unsigned)(idx = f(..)) == 0` widens the result from r2
     into rr0 (cas yylex).
  5. A function that returns a long or a pointer and is not declared: the result is cut to an int (cas.h: symreloc,
     italloc, stalloc, namalloc, mkseg); an argument must have the type of the parameter (K&R: `(long)(unsigned)` for a
     long; cas asmins); the segmented member shows `index()` not declared `char *` and `execl(..., (char *)0)` (libc
     execvp, popen, system).
  6. A `?:` as the argument of a call can give the call in both arms (tail merge brings one back): `if`/`else` with two
     calls (sld); the stdio macro as an expression statement, `--p->cnt < 0 ? f(c, p) : (int)(*p->ptr++ = c)`, not an
     `if`/`else` (sld printf core).
Examples (6, generated): adb frsize, chkout setnames, gopt dotree, gopt domloops, gopt markall, more printf

<a id="control-flow"></a>
## Control flow

### S-POPT-MOVE  popt moves a block (or keeps it) other than the original
Keywords: popt, codemove, block, moved, moved up, moved down, behind, in front of, exit, ret, return, tail, common tail,
  jpr, jump to the next label, goto, label, comjump, xjump, tend, D20, D45, D49, D50, D51, D52, merge, loop inversion,
  raw code, every popt, return (v), workaround, cold block, error block, goto lib, done(2), v1r, v1p, ccv1p, poptrace
Seen: the same instructions in another order; a block (often a `return`) stands behind the exit in one and in front of
  it in the other; an error block in a gap behind a `break`.
Cause: codemove of popt moves a block behind a jump to the site of a jump to it (`OLDCC.md`, D20; the old popt: OLD_D20,
  OLD_D20S, OLD_D45 ... OLD_D52).
Remedy, in this order:
  1. Whether a jump stands in front of the target decides: `if (c) goto L; L:` leaves `jpr L2; L:` and codemove takes
     the block, `if (!c) { L: ... }` does not.
  2. A block reached by goto: `if (0) { L: ... }` behind the code it belongs in front of (gopt checkops, clropt, aliasm).
  3. The goto skeleton of the original's physical order (codgen match, getreg, regjam).
  4. The combinations by script, not by hand (codgen sucomp); the version's popt switches.
  5. Whether a label has a jump in front of it decides between xjump (merge) and codemove (move): the common tail
     inside the last case, the other cases `goto` it (codgen getreg, regjam); the then part jumps into the call of the
     else part when the label behind the else part holds no jump, behind `break` or `goto` the jump is followed first:
     `x += n; return;` in place of `break` (cparse cinit); a case falls into the next in place of a `goto` (popt rmove).
  6. `if (a || b) goto x;` directly in front of a label that the code at x names goes to the loop inversion branch of
     codemove (z21.c, within 24 nodes); a label inside the block without a goto from there: `else if (...) { zapright:
     ... return; }` (optim).
  7. Cases that end with `return (v)` in place of `break` (cas symreloc: else the return block behind the switch is
     moved); `default: error(...); break;` as the first case (cas exprtype, evalint).
  8. Method: the raw codgen output (`-S` without -O) through every popt (v0, v0p, shipped, v1 with and without its
     switches): the popt that gives the layout names the pass (od putn, dd match). An odd form found against a popt rule
     can hide a rule that is too wide: sh getch `goto dq`, inout `break` and csh Dword became plain forms when OLD_D20
     was narrowed (`OLDCC_LOG.md`, 2026-11-28). prs printflags and objsu longsym (v1, 01/83 and 03/83): byte-identical
     with the popt of v1r, the driver ccv1p (`OLDCC.md`, v1p; `host/recon/poptrace.sh` PV=v1, IN=file.s; 2026-12-08).
     The same for odd forms that were made for ccv1: bcheck chkdict (a plain for with break), error substitute (ccv1l
     was taken for the file), lint1 chkstr (the three `return( 1 )` of System III) are plain forms by ccv1p; OLD_D20 is
     what moves them (popt built with OLD_D20 or OLD_D52 alone, 2026-12-08).
  8b. A `return` that the original has behind an `exit(1)` of a usage check: the rest of the function in the else
     part, `if (bad) { fprintf(...); exit(1); } else { ... }`; the jump behind exit(1) takes the return block there and
     changes the layout of the loops behind it (quot main, 2026-12-08).
  9. A cold block at the end of the loop body: `if (s[0] != '-') goto lib; ... lib: call; next: i++` puts the loop head
     and the dispatch behind the entry jump (sld main, endload); popt moves an error block into the gap behind an
     earlier `break` and shares its tail with the other error calls (sld scan_m_opt: a goto stub gives the code but puts
     the string in the wrong place of the pool).
  10. A `goto` or `done(n)` written in several places is not merged: the shared `done(2)` comes from `if (...) { ...;
     goto writeblock; } done(2);` (tar writearchiv); a `goto` into an `if` chain (libc fltioc, odd form).
  12. The order of the moves decides: `if (A || B) x++; else if (C) {...}` keeps the later `x++` (the last arm falls into
     the label) and the chain inline; with `} else ;` behind the chain the first `x++` stays and the chain goes behind
     the next jump, but a codemove in the first iteration can spoil a loop inversion that needs the exit label behind
     the back jump (`goto next` to a step in front of the body keeps it: dqueuer dispatch; trace: popt with -DTRACE, the
     CM lines per iteration).
  11. Two error blocks `fprintf(...); exit(-1);` in a row are merged (xjump/comjump: the second jumps into the tail of the
     first, `exit(-1)` shares the `call exit` of `exit(0)`) only when written as `if {A; exit(-1);} else {...; if (k) {B;
     exit(-1);} else exit(0);}`; a `return;` after `exit(-1)` in the other error blocks keeps them separate (dqueuer main).
  13. comjump keeps the EARLIER of two equal tails (the later copy becomes a jump into it), so a `return (1);` written in
     several places stays at the first one, in front of the loop, and the other blocks move around it. To get the copy at the
     END of the function (the original has `ldk r2,#1` falling into the epilogue, the other returns jump to it), write the
     early ones as `goto yes;` and put `yes: return (1);` behind the last `return (0);`: the return of 0 then moves up
     behind the call that jumps to it (codemove, D20: a block of one instruction that runs into the exit stays only when
     it has no jump of its own) and the dispatch of a switch inside the loop stays in front of the case bodies. Its only
     witness, lint1 chkstr, is gone: with the popt without OLD_D20 (ccv1p) the plain returns of System III fit
     (2026-12-08); check the popt of the version before using this form.
  14. A statement behind a switch that the breaks of the cases share (`found = 1;` of man manual) is the target codemove
     takes to the FIRST break: the block with it, the increment and the jump back of a loop move there, and the jumps
     xjump leaves dead behind the merged increment invert the loop. The statement written in each case (behind the
     -w printfs, behind `if (!nocat) showcat(tmp);` of the default, behind case 0) keeps the loop with its test on top
     (man manual, 2026-12-08). Method when no form is found: every block order of the raw `cc -S` output through the
     shipped popt (a script; the orders that come out exact show what the input must have), then source forms by
     script; a popt with a print at the loop inversion (z21.c, behind `n = 24` the CJP found) shows which jump turns it.
Tools: `host/recon/poptrace.sh PROG FUNC` (the CM trace: `tend 1xxxx`). For ccv1: build popt of v1 with `-DTRACE -DOLD_D20
  -DOLD_D52` in a copy of src/cmd/cc/popt/build/nonsegv1 (CFLAGS as in src/cmd/cc/popt/Makefile, a `head` link for
  `-I../../../../../head/oldv7`), run it on the raw `ccv1 -S` (without -O) of the function cut out from `_f::` to `/* _f */`.
  A `-I` of the old cc must be RELATIVE to the working directory (the guest does not see host paths: an absolute path
  silently takes the stdio.h of the WEGA root, scan.c then differs everywhere).
Examples (52, generated): adb doprnt, adb runpcs, cas yylex, cas exprreloc, cas igetexpr, cas jpr, cas lstsync, chkout
  nextcmd, chmog change, codgen mainp2, codgen tsuffix, codgen setbin, codgen argscan, codgen match, codgen optim,
  cparse defid, cparse optim, cparse oalloc, csh main, csh Dword, csh execute, csh donice, dd match, dqueuer main,
  dqueuer dispatch, error substitute, gopt clropt, man manual, objsu longsym, od putn, popt xjump, popt backjmp, prs
  printflags, quot main, scodgen mainp2, scodgen tsuffix, scodgen setbin, scodgen argscan, scodgen match, scodgen optim,
  scparse defid, scparse optim, scparse oalloc, sh copy, spellprog vowel, spopt xjump, spopt backjmp, ttyconfig lookup,
  upkeep change, vls command, whois modify, zmprint phelp

### S-LOOP-LAYOUT  the loop tests at the bottom (or at the top)
Keywords: loop, while, for, do, test at the bottom, test on top, loop inversion, inverted, goto skeleton, body, test, dead jump, xjump, break target,
  continue, back jump, D7, D49, D50, for (;;), while (c) continue, goto done, break label, rotated, without -O
Seen: `jr test; body; test: ...; jr cc,body` against `jr ncc,end; body; jr top`.
Cause: the loop layout of the compiler and the loop inversion of popt (`OLDCC.md`, D7, D49, D50).
Remedy:
  1. A goto skeleton: `goto test; body: ...; test: if (c) goto body;` (str chktype: the original keeps `jpr eq,out; jpr
     body` at the bottom, no popt makes that of a while). Try the plain while/for first: the skeletons of ld (ccv1) and
     sld (shipped scc) were plain loops all the time (2026-12-08).
  2. `while (p = p->back) { if (c) continue; break; }`: the continue keeps the back jump (popt xjump, backjmp).
  3. `for (;;)` with the break on top is turned by the compiler; a `top:` label with `goto end` keeps the order.
  4. for against while: another target for continue (rsmerge).
  5. `for (; c; )` against `while (c)` (the entry jump, the test behind the body; codgen mainp2); `while (c) continue;`
     against `while (c) ;` (two jumps in front of the label); `i = 0; goto t; n: i++; t: if (...) goto n;` (libcisam
     itpress).
  6. `for (p = list; ; p = p->next) { if (p == 0) goto done; ... } done:`: the break label is named by no jump (cas
     jpr).
  7. A loop that goes back behind a statement: that statement stands in front of the loop head (adb command); `for
     (;;)` with the end test as its first statement and a copy in each arm (doscopy dosout); `for (;;) { while (c) {...}
     if (!flag) break; ... }` for a goto skeleton (sld main).
  8. With -O the loops with the test at the head (while, for, goto) are turned; without -O the head stays on top.
  9. An error path that sets the loop variable and jumps into the store of the step (`subl rr2,rr2; jr` to the `ldl
     off,rr2` of `off = p->next`), then through the test: `while (off) { ...; if (bad) { ...; off = 0; continue; } ...;
     off = p->next; }`, not `for (; off; off = p->next)` with `off = 0; break;` (popt merges the two stores; dqueuer
     dispatch).
  10. The step in front of the body: `if (skip) { next: off = p->next; continue; }` at the top of the body, the step at
     the loop end merges into it; a block that ends with `goto next` jumps there without a copy of its own (`off =
     p->next; continue;` there takes rr4, no merge). Found by script over about 120 forms (dqueuer dispatch).
  11. A loop entered at its end (`goto start; do { ... start: i = 0; } while (c);`, cc: "loop not entered at top"),
     with `return;` behind the loop: no jump stands in front of the loop head, so popt inverts the loop where the
     block of the loop end lands instead of moving the loop head (codemove); the explicit return gives that block an
     end jump, so it moves behind the first jumps of the switch (upkeep change).
  12. No form of the file turns it: the neighbour compiler for that one file (error errorsubr.c by ccv1l: substitute's
     `while (*cp)` keeps its test at the top, every other function of the file is the same by ccv1 and ccv1l; as auxf
     of the SCCS block by ccv1l).
Examples (33, generated): cas putrow, chkout keyword, codgen mainp2, codgen argplace, codgen freereg, codgen rsmerge,
  codgen optim, cparse defid, cparse optim, csh main, csh donice, dd match, dqueuer main, dqueuer dispatch, gopt
  chkcalls, local main, make lookarch, man manual, popt xjump, popt backjmp, quot main, scodgen mainp2, scodgen
  argplace, scodgen freereg, scodgen rsmerge, scodgen optim, scparse defid, scparse optim, spopt xjump, spopt backjmp,
  str chktype, upkeep change, zmprint phelp

### S-SWITCH  the switch is dispatched or laid out otherwise
Keywords: switch, case, default, jump table, table, cpir, compares, dispatch, case order, case values, empty case,
  holes, range check, constant switch, fall through, D6, D29, default first, bodies in front of the dispatch, dense,
  6 labels, merged case, swcmp
Seen: a jump table where the original compares one by one (or cpir), the bodies in another order, an extra range check.
Cause: the switch forms of codgen (`OLDCC.md`, D6, D29).
Remedy:
  1. The real case values (`switch (ep[4])` with 0x20.. instead of `switch (ep[4] - 0x20)`); case order is code order.
  2. Explicit empty cases for the holes of a table, default only for values out of range (nxwork).
  3. Cases jumping by goto to bodies behind the switch (sld endload, argscan); a case falls through (opact).
  4. The case order of the source decides the code (cparse clocal, usesreg; popt dest: 30 orders measured; codgen
     tshape); default first (codgen expand) or `default: error(...); break;` first (cas exprtype).
  5. Cases that fall through give the jump table where separate arms make popt move a block: `case 10: w12 = swap(w12);
     case 9: case 11: flag++; break;` (ld load2td).
  6. The bodies in front of the dispatch, reached by `goto sw` (cparse argregs, odd form); the switch head behind the
     bodies (codgen mapregs).
  7. The shipped cc: a switch of 6 or more labels in a dense range gets a jump table, fewer or sparse ones a `cpir`
     search; with three case constants `cpir` and a jump table, the tests ascending, the bodies in source order (sld). A
     case body equal to an earlier one is merged by popt: the later copy stays for `if` arms with a shared then block,
     the earlier one for `goto` targets.
  8. The case labels of a switch with a jump table are read from the table (`tools/swcmp.py` compares the switches of
     two programs); the table of a switch follows the switch in the data.
  9. A dead `cp r2,#1; jr END` in front of the exit comes from `switch (mode) { case 0: ...; break; case 1: break; }`
     in place of `if (mode == 0) {...}`: the case 1 jump is turned into a plain jump, the compare stays (dqueuer summary).
Examples (95, generated): adb frsize, adb exform, adb doprnt, adb runpcs, cas igetaddr, cas iputexpr, cas putins, cas
  putrow, cas yylex, cas symreloc, cas setsym, cas exprreloc, cas p2tag, cas seekout, cas igetexpr, cas sgetnode, cas
  jpr, cas jpput, chkin apply, chkout apply, clist main, codgen mainp2, codgen cbranch, codgen oreg2, codgen upput,
  codgen special, codgen sucomp, codgen lmuldiv, codgen argscan, codgen tshape, codgen match, codgen newnode, codgen
  regjam, codgen rsfreeall, codgen nxwork, codgen clocal, codgen buildstar, codgen conval, cparse buildtree, cparse
  opact, cparse argregs, csh Dword, csh search, dqueuer summary, gopt main, gopt operand, gopt map, gopt propnd, gopt
  writeil, gopt mktree, gopt mkleaf, gopt wrtree, gopt treeeq, gopt setposition, gopt almap, gopt initopts, gopt setsym,
  gopt bitpos, gopt vnumber, gopt chkfamindvar, local argcat, ls _doprnt, more xprintf, nm main, popt dest, ps main,
  scodgen mainp2, scodgen cbranch, scodgen oreg2, scodgen zzzcode, scodgen upput, scodgen special, scodgen sucomp,
  scodgen lmuldiv, scodgen argscan, scodgen tshape, scodgen match, scodgen newnode, scodgen regjam, scodgen rsfreeall,
  scodgen nxwork, scodgen clocal, scodgen buildstar, scodgen conval, scparse buildtree, scparse opact, scparse argregs,
  sld endload, sld ins_block, spopt dest, spopt movedat, uusend main, uusend makedir, whois gmatch, zmprint main

### S-IF-LAYOUT  the arms of an if/else stand in another order
Keywords: if, else, then part, else part, arm, block order, else if, chain, return, nested, condition, negated, D15,
  ELIF, written out, bad:, error branch
Seen: the then and the else part swapped in the code, or a block in front of a test.
Cause: the block layout of if/else (`OLDCC.md`, D15) and what popt does with it.
Remedy:
  1. The arm order: the short case last (oreg2), the error first or last; `if (A) { both: ... } else if (B) goto both;`
     (oalloc).
  2. else chain against returns (sucomp); if/else if/else against goto (regargs, allocreg).
  3. An ELIF of its own so that popt merges its tail (adb runpcs).
  4. The case written out in place of an inner test: `IF a THEN .. ELIF b THEN .. ELSE .. FI` (adb runpcs: comjump
     merges the tails); `if (A) { zapleft: ... } if (B) goto zapleft;` (optim); `bad:` inside the error branch (libcisam
     btdelitem).
  5. The same skip block after several conditions of a loop (`d = d->next; close(fd); continue;`): the original keeps the
     first copy, one `if (A) {skip} else if (B) {skip} else if (C) {skip}` chain gives that; `A || B || C` or a goto lay it out
     elsewhere (dqueuer sched); also chmog change: `if (A && chmod()) perror; else if (chown()) perror; else continue;`.
Examples (31, generated): adb stfind, adb runpcs, adb findsym, cas iputexpr, cas rangechk, cas lstsync, chmog change,
  codgen oreg2, codgen rddata, codgen regargs, codgen shtemp, codgen conput, codgen sucomp, codgen allocreg, cparse
  oalloc, csh execute, dqueuer sched, gopt map, gopt prmat, gopt checkops, gopt vnumber, scodgen oreg2, scodgen rddata,
  scodgen regargs, scodgen shtemp, scodgen conput, scodgen sucomp, scodgen allocreg, scparse oalloc, sh assign, sld
  ins_block

### S-TAIL  a common tail is shared (or kept twice)
Keywords: tail merging, common tail, shared tail, merged, copy, which copy stays, comjump, xjump, rmove, D11,
  return (p), goto ret, cross-jump
Seen: one copy of a tail where ours has two, or the other copy stays.
Cause: tail merging of popt: which copy stays depends on iterate, comjump, rmove (`OLDCC.md`, D11, D20).
Remedy: the number of jumps behind a statement decides (sucomp); `m->reg = n->reg = x` merges behind the first load
  (newnode); the combinations by script.
  Also: `p = l; return (p);` and `p = f(..); return (p);` in the arms cross-jump to the common return (cparse clocal);
  `goto ret` into the last case without a default (codgen rsfreeall); `for (;;)` with a copy in each arm: comjump keeps
  the earlier copy (doscopy dosout).
Examples (16, generated): adb runpcs, cas setsym, codgen tsuffix, codgen sucomp, codgen argscan, codgen newnode, dqueuer
  dispatch, gopt operand, gopt bsize, gopt settmptable, gopt vnumber, look main, scodgen tsuffix, scodgen sucomp,
  scodgen argscan, scodgen newnode

### S-JUMP-FORM  jp against jr, call against calr
Keywords: jp, jr, call, calr, long jump, short jump, old cas, module, file, another file, reach, D17, module boundary,
  defined in the same file, jr against jp, scc
Seen: `jp` where ours has `jr`, `call` where `calr` would reach.
Cause: the old cas (`/lib/old/cas`, D17) decides the long forms; `calr` reaches only a function of the same assembly file.
Remedy: the cas of the version (v0, v0a, v0p, vc: the old one); a backward `call` in reach means another file: split the
  module (sputc, typeof).
  The other way round: a `calr` across what looked like a module boundary means the boundary lies elsewhere (cas makes
  calr only for a label of the same assembly, `jpr.c`; cas takes one source file, and two `static sccsid` cannot share
  one C file): move the functions between the files. Functions without data (no strings, no statics) can sit on either
  side of the sccsid of the next module (dqueuer: seqno, getlkpid, signalq belong to icom.c, found by delreq's calr).
  Also: scc: whether a variable is defined in the same file changes a `jr` into a `jp` in some places (sld, `ext.c`);
  the file that defines a variable can be found by this.
Examples (10, generated): bc xbundle, cparse yylex, cparse sputc, dqueuer delreq, gopt itfind, login typeof, popt rmove,
  scodgen zzzcode, scparse yylex, spopt rmove

<a id="data"></a>
## Data

### S-DATA-STRINGS  the strings (or the initialized data) lie in another order
Keywords: strings, string literals, string pool, data order, data, order of the strings, duplicate, merged, usage[],
  initialized array, sccsid, padding, D12, statement order, SCCS string, module of a function, pointer initialiser,
  yacc, end of the module, token numbers, %token, %union, YYSTYPE, yypv
Seen: the data of a module in another order; one string where we have two; a string at the start of the data; the yacc
  tables and a table of token values differ in a few bytes.
Cause: the compiler emits the literals of a file in source order and does not merge equal ones (`OLDCC.md`, D12;
  `KNOWLEDGE.md`, sld strings).
Remedy:
  1. The statement order of the source (the k-th literal of a function is its k-th string address).
  2. An initialized global array instead of a literal (`usage[]`, `ddname[] = "dd"`), used by name.
  3. One literal where the original has one (error called from one place).
  4. Reordering the statements to the order of the strings improves the code too (sld scan_m_opt 145 to 49 lines,
     scan_options, load2td); a function belongs to the file whose strings it uses, the SCCS strings start the data of
     each file in link order (`compare/sld/module_map.py`).
  5. The initialized variables of a file come first, in the order of their definition, then the strings of the
     functions; a pointer initialized with a string is followed by its string, an array of pointers by its strings;
     `static char nullstr[]` declared behind the function that uses it (doprnt).
  6. The shipped scc puts the strings of a function in front of the data that follow, the old one at the end of the
     module (cas parser.c, yacc output).
  7. The same literal several times in one module, each in a function of its own with the same body: the original has
     copies of a function (yacc: "\n fatal error: " four times: error() of System III split by the type of the
     argument, pointer, int, char, two ints, because a pointer is 32 bits in the segmented model); the callers choose
     the copy by their argument (count the calls of each copy against the source).
  8. yacc: the token numbers follow the order of the `%token` lines (read them from a table of token values, as expr's
     `op[]`); a token with a type (`%token <s> A_STRING`) on a line of its own moves to the end. `yyval = yypv[1]` of
     yyparse as `lda; ld @` (a copy of a struct) instead of one `ld`: YYSTYPE is a `%union` (expr).
Examples (9, generated): SEND getch, chkin main, chkout main, chkwhat main, dd chkres, dqueuer summary, expr yyparse,
  gopt setsym, yacc error

### S-DATA-BSS  the globals lie at other addresses
Keywords: bss, globals, common, .comm, order of the globals, first mention, link order, declaration order, static,
  address distance, array size, initialised, = 0 is data, forward extern, last segment, 8 characters, symbol order,
  PLZ order, hash order, slot, -H, PLZ variable, old cas, v0, v0p, increasing runs
Seen: the variables of the bss in another order; an array size off.
Cause: commons are allocated in the order of first mention in link order (`KNOWLEDGE.md`, sld layout).
Remedy: the declarations in the order of the bss of the original (dcheck, sum, mkstr); array sizes are address distances;
  a static with an initialiser goes to the data, not the bss (chkin header, more initterm).
  Also: Initialised globals (also with 0) are data, uninitialised ones bss: a `= 1` adds a data word and moves the bss
  (tar disks); a forward `extern char buf[];` in front of a pointer initialiser keeps buf last; the order of the `.comm`
  lines of a module matters (cc: `_rc` before `__pfile`; doprnt: `_pfile` declared between `_align` and `_doprnt`).
  Also: sld fills the commons from the last segment of the chain on (segment 2 first, then segment 1); two names equal
  in the first 8 characters are one symbol (`compare/sld/check_names.py`); two bytes used apart can be one 2-byte
  variable.
  Measured 2026-11-29 (dcheck, cpp): cparse (ccv0 too) writes a `.comm` at each declaration, cas (old and shipped) keeps that
  order in the symbol table of the object (`nm -p`), and ld allocates the commons in the order of its symbol table (the
  shipped ld; V7 ld.c and Plexus ld.z8000.c do the same by their source). The odd orders of the originals (dcheck, the
  57 commons of cpp) follow none of: the declaration order of any historical source (24 dcheck.c, every cpp.c of the
  unix-history-archive, Plexus, System III), the first use in our byte-identical code, the hash order of cparse (sum of
  the characters), of cas (subr.c hash, 1000 and 503) or of ld (V7 and WEGA, every table size), cpy.o in front of cpp.o.
  The rule is the assembler: the PLZ assembler /bin/as writes the symbols in the slot order of its hash table, and so did
  the assembler of many programs of v0 and v0p: the old cas `-H` (`PLZ` of the Makefiles; OLDCC.md D17).
  Remedy for those: the historical declaration order and `$(PLZ)` in the rule (dcheck, cpp, pwd, tail, file, find, mkstr,
  whereis, bc, chmod, clri, sum, cron); `host/recon/asorder.py FILE.s NAMES` tells the order a source gives. A program whose
  bss is not the PLZ order in any layout (more increasing runs of slots than modules: ranlib, chkout, clist, cparse,
  codgen, popt) keeps the declarations in the order of the original, without `-H`.
  Also: every variable of the commons segment (segmented: segment 2) 4 bytes lower than in the original, the rest equal:
  the original has the common `_environ` (4 bytes, `/lib/scrt0.o`) first there, where the start-up code stores the
  environment (`ldl <<2>>%0000,rr2`); the scrt0 template has `.comm 4,_environ` since 2026-12-05 (yacc; sld had it as
  `spare0`, ps and pstat stay identical). A segment whose data+bss end is not a multiple of 256 where the original's is
  (yacc segment 1: 0xD0A6 against 0xD100): an older sld pads the segment that a bss block (the commons) does not fit
  behind; sldo (src/cmd/sld, make old) has it as OLD_SLDP, yacc is linked by it (2026-12-09).
Examples (13, generated): adb printtrace, chkin header, clist main, dcheck main, gopt readmems, mkstr f0042, more
  initterm, pcat getdict, script main, split main, sum main, talk main, unpack getdict

<a id="library-and-link"></a>
## Library and link

### S-LIB-MEMBER  a libc function differs, or the library code is at other addresses
Keywords: libc, library, member, libc-vN, oldlibc, libc.py, walk, place, printf, doprnt, _doprnt, link order, gap,
  common pulls member, crt0, call target, C name, fegcvt, archive order, member sizes
Seen: the own code exact, the library part not; a member missing or one too many.
Cause: the libc of the time (`HOWTO_reconstruct.md`, step 5; `src/lib/oldlibc`); ld takes a member for an undefined name,
  not for a common (`KNOWLEDGE.md`, ld).
Remedy: `host/recon/libc.py walk`, `host/recon/libc.py place PROG`; the printf/_doprnt of the program's own time (ls, csh,
  adb have their own).
  Also: A call target differs: the C name of the callee (`fegcvt` against `_fegcvt`, adb doprnt).
  Also: The member sizes of the library fill the address gaps of the original exactly (`compare/sld/libc_names.txt`);
  ld takes members in archive order, so a real library (`src/lib/oldlibc`) also gives the original order of the members.
  Also (segmented, oldslibc): a member of a library cut from another program can carry its neighbours: malloc 0_2
  (from cas) has calloc and cfree in front, so a program without calloc gets 108 bytes too many; the original's own
  version is cut with `host/recon/libc.py cut -s` (verify: 0 differing words) and its data addresses become D labels
  with the data block of the member (malloc 0_4 from yacc, 2026-12-05). A program longer than the original by a whole
  member: look for that member in the original first (it may be missing there, the code segment padded with zeros to 256).
  Also: the floating point output: codgen writes `.extern __fltuse` for a module that uses floats, so the real fltioc
  must stand in front of the members that reference the dummy (units: fltioc 0_4 first in libc-v3).
Examples (20, generated): acctcms _fltuse, acctdusg fgets, acctmerg _fltuse, acctprc1 _fltuse, acctprc2 _fltuse, adb
  printf, adb doprnt, adb acnvt, ex printf, ex _align, fwtmp fgets, gopt f4_0000, gopt nullfn, makekey main, mkstr
  f0000, mkstr f0010, mkstr f0018, mkstr f0042, sh e3, wtmpfix ftell

<a id="the-original-itself"></a>
## The original itself

### S-ODD-FORM  only an odd form gives the bytes
Keywords: odd form, goto, dead code, if (0), unused label, unused variable, forced form, guess, not plain
Seen: no plain form fits; the bytes need a goto, a dead statement, an unused label or variable.
Remedy: plain forms first; an odd form that fits is recorded as such in findings.json (and stays possible to replace by a
  plainer form or a switch later). See S-REG-RELOAD, S-POPT-MOVE, S-LOOP-LAYOUT for the forms that recur.
Examples (154, generated): LOAD puthex, LOAD cksum, LOAD dsum, SEND substr, SEND getn, acctdusg makdlst, bcheck chkdict,
  bcheck tstbit, cas yylex, cas jpr, codgen p2init, codgen cbranch, codgen rddata, codgen readnums, codgen readmems,
  codgen eread, codgen efcode, codgen zzzcode, codgen gencall, codgen cbgen, codgen argscan, codgen match, codgen
  freereg, codgen rwprint, codgen reclaim, codgen regjam, codgen getreg, codgen rsreturn, codgen rsmatch, codgen
  parminit, codgen mapregs, codgen nxwork, codgen symreg, codgen gswitch, codgen clocal, codgen optim, cparse defid,
  cparse psavel, cparse buildtree, cparse argregs, cparse optim, cparse oalloc, cpp slookup, cpp subst, csh main, dd
  main, dfilter main, eqn diacrit, eqn eqnbox, eqn fromto, eqn putout, eqn setfile, eqn matrix, eqn boverb, eqn lpile,
  eqn bshiftb, eqn shift2, ex2.13preserve mknext, ex2.13preserve notify, fsdb bcomp, gopt cmwalk, gopt deledge, gopt
  tstlbit, ld index16, ld chk_ranlib, ld main, login main, login utscan, lp main, lp sitefile, lp_ban main, lp_ban
  sitefile, lp_nf setopt, ls main, m4 lookup, make eqstr, neqn diacrit, neqn eqnbox, neqn fromto, neqn putout, neqn
  setfile, neqn matrix, neqn boverb, neqn lpile, neqn sqrt, nroff caserr, nroff casenr, passwd main, popt rmove, popt
  usesreg, ps prcom, ps access, ps l_lseek, ps przom, ps kpseek, scodgen p2init, scodgen cbranch, scodgen rddata,
  scodgen readnums, scodgen readmems, scodgen eread, scodgen efcode, scodgen gencall, scodgen cbgen, scodgen argscan,
  scodgen match, scodgen freereg, scodgen rwprint, scodgen reclaim, scodgen regjam, scodgen getreg, scodgen rsreturn,
  scodgen rsmatch, scodgen parminit, scodgen mapregs, scodgen nxwork, scodgen symreg, scodgen clocal, scodgen optim,
  scparse defid, scparse psavel, scparse buildtree, scparse argregs, scparse optim, scparse oalloc, script main, sed
  fcomp, sed execute, sed dosub, sld endload, sld setupout, sld ins_block, sld lay_out, sld chk_ranlib, strings main,
  tbl makeline, text setopt, text dostty, text_nf setopt, text_nf dostty, troff mesg, troff hseg, troff findr, troff
  roman, troff abc, troff getcw, troff setfield, uimage putsym, uimage readhdr, uimage setsects, uimage process, upkeep
  readc, uusend makedir, whois gmatch

### S-QUIRK  the original has a bug
Keywords: bug, quirk, kept, sic, typo, uninitialized, dead code, never true, original behaviour
Seen: the original does something wrong or useless; the right code would differ.
Remedy: rebuild the bug and enter it in "Bugs and quirks of the originals" (`KNOWLEDGE.md`); fixed only when the owner
  says so.
Examples (96, generated): acctcom _zregex, adb readsym, adb frsize, adb setsym, adb chgdmap, bc yyinit, bcmp main, bd
  main, cas opoff, cas sgetnode, chkin doit, chkin newfile, chkwhat main, chkwhat dowhat, codgen eread, codgen efcode,
  codgen rsinsert, codgen regjam, codgen tcopy, codgen clocal, cpio chartobin, csh texec, csplit compile, ctags pfnote,
  ctags yylex, cu main, datem main, datem date, daytime main, df getnmount, error unquote, ex dosub, expr rel, expr
  compile, file plzcom, file english, getNAME getfrom, getfile main, gopt main, gopt pr, gopt prtbl, gopt delquad, gopt
  readsyms, gopt tfree1, gopt cleartrees, gopt clrbit, gopt setsymtable, gopt bitpos, gpasswd main, head copyout, kdb
  main, look main, ls lsprintf, m4 doshift, more checkf, more re_exec, nm datasize, nroffv7 dilook, passwd main, plz
  main, plz doload, plz mv, plz rm, plz salloc, popt dest, ps within, ps kvseek, quot main, quot getnmount, scodgen
  eread, scodgen efcode, scodgen rsinsert, scodgen regjam, scodgen tcopy, scodgen clocal, script main, sh rplnode, sh
  execscr, spopt dest, spopt movedat, strings main, talk main, troff casefp, troff ptps, troffv7 casefp, troffv7 dilook,
  uimage readhdr, uimage setsects, uimage process, uimage args, whois cpfile, whois modify, whois field, whois any,
  whois update, whois unlock

# Groups of odd source forms

Work list of increment 171: forms of the base our compilers do not turn into the bytes of the original, so that the source
was bent. One section per group; `increments/171-odd-forms.md` says how it is kept and worked on.

A group goes by the difference in the bytes; every group here is **provisional** (2026-12-15), made from the notes of the
`findings.json` and from the list "Known" increment 171 had, before any source was compared with its base. Merge, split or drop
them as the facts come in. Since 2026-12-16 the functions of 1.2 stand in the `deviations` of the
`findings.json`; `host/recon/baserec.py check` prints every group with them (the lists below name also those of step 2). A function and its segmented copy (codgen/scodgen, cparse/scparse, eqn/neqn, popt/spopt) count once. "Where": 1.2 has a
base to compare with, 2 has none (the steps of 171).

When a group is solved: its rule to `OLDCC.md`, the remedy of its symptom in `SYMPTOMS.md` to the switch, the section here out.

Not yet sorted: 89 functions of 39 programs whose notes name a goto, an unused local or label, `if (0)` or a special source form
without S-ODD-FORM (a search over the notes, 2026-12-15).

## The groups by the driver

Made by `python3 host/recon/baserec.py groups -w` from the `deviations` of the findings (the functions with a base; those of step 2
are named in the sections only). Driver: what the Makefile compiles the source with today, not a fact about the original.

<!-- baserec.py groups: begin -->
| Group | Driver | Functions | Where |
|---|---|---:|---|
| G-REG-SLOT (31) | `scc` | 12 | ps/ps.c access; uts/sys/alloc.c getfs, update; uts/sys/fio.c falloc; uts/sys/iget.c iput, tloop, maknode; uts/sys/nami.c schar; uts/sys/slp.c swtch, newproc, expand; uts/sys/text.c xfree |
|  | `ccvl, sccvl` | 7 | libc/common/gen/ctime.c gmtime, asctime, tzset; libc/common/gen/getgrent.c getgrent; libc/common/gen/qsort.c qs1; libc/common/stdio/doscan.c _instr, _getccl |
|  | `sccvk` | 5 | uts/sys/sig.c issig, procxmt; uts/sys/sys1.c wait, fork; uts/sys/sys3.c dup |
|  | `cc` | 2 | adb/access.c chkget, chkmap |
|  | `ccv1m` | 2 | text/roff.d/n4.c caserr, casenr |
|  | `ccv0p` | 1 | cc/cparse/pftn1.c defid |
|  | `ccv1` | 1 | sh/test.c e3 |
|  | `ccvm` | 1 | make/files.c eqstr |
| G-ARRAY-DIFF (16) | `ccv0` | 15 | text/eqn.d/diacrit.c diacrit; text/eqn.d/eqnbox.c eqnbox; text/eqn.d/fromto.c fromto; text/eqn.d/io.c putout; text/eqn.d/matrix.c matrix; text/eqn.d/over.c boverb; text/eqn.d/pile.c lpile; text/neqn.d/diacrit.c diacrit; text/neqn.d/eqnbox.c eqnbox; text/neqn.d/fromto.c fromto; text/neqn.d/io.c putout; text/neqn.d/matrix.c matrix; text/neqn.d/over.c boverb; text/neqn.d/pile.c lpile; text/neqn.d/sqrt.c sqrt |
|  | `ccv1` | 1 | more/regex.c advance |
| G-STATIC-LOCAL (12) | `ccv0` | 12 | col.c emit; cref/crpost.c get; cref/upost.c get; m4/m4.c lookup; screen/vls.c readdir, makename; screen/vnews.c print_item; text/eqn.d/io.c setfile; text/neqn.d/io.c setfile; text/troff.d/n1.c mesg; text/troff.d/n4.c findr; text/troff.d/n9.c setfield |
| G-PARAM-HOME (11) | `ccv0` | 6 | apropos.c apropos; ex/expreserve.c mknext, notify; getNAME.c getfrom; spell/spell.c ily; whatis.c whatis |
|  | `ccv0p` | 5 | cc/codgen/allo3.c rwprint; cc/cpp/cpp.c slookup, subst; find.c scomp; mkstr.c main |
| G-CONST-FOLD (6) | `ccvm` | 4 | fsdb.c put, getblk, puta, bcomp |
|  | `ccv1` | 1 | login.c utscan |
|  | `scc` | 1 | ps/ps.c prcom |
| G-GOTO-LAYOUT (5) | `ccv0p` | 2 | cc/codgen/reader3.c cbranch; cc/cparse/pftn1.c defid |
|  | `ccv1` | 2 | csh/sh.c main; ls.c _doprnt |
|  | `ccvm` | 1 | make/files.c lookarch |
| G-HEADER-TYPE (5) | `ccv1` | 4 | icheck.c check, chk, duped, makefree |
|  | `ccvm` | 1 | fsck.c setup |
| G-TRUTH-BYTE (5) | `ccvl, sccvl` | 2 | libc/common/gen/ctime.c tzset; libc/common/stdio/endopen.c _endopen |
|  | `ccv1, sccv1` | 1 | libPW/regex.c __advance |
|  | `ccvm` | 1 | text/tbl.d/tu.c makeline |
|  | `sccvk` | 1 | uts/sys/sig.c core |
| G-NOT-ZERO (3) | `ccv1p` | 2 | lint/mip/optim.c ispow2; lint/mip/scan.c yylex |
|  | `ccv1, sccv1` | 1 | libm/pow.c pow |
| G-REG-KNOWN (3) | `ccv0` | 1 | text/troff.d/t6.c getcw |
|  | `ccv1p` | 1 | lint/lint.c lprt |
|  | `ccv1r` | 1 | dd.c main |
| G-ADDR-OFFSET (2) | `ccv0` | 2 | cref/crpost.c put; cref/upost.c put |
| G-DIGIT-TEST (2) | `ccv1` | 2 | csh/sh.sem.c execute; csh/sh.wait.c donice |
| G-FRAME-OTHER (2) | `ccv0p` | 2 | cc/cparse/trees1.c buildtree, tymatch |
| G-NEG-ZERO (2) | `ccv0` | 2 | text/eqn.d/shift.c bshiftb, shift2 |
| G-REGISTER (2) | `cc` | 1 | adb/main.c main |
|  | `ccvm` | 1 | fsdb.c main |
| G-WHILE-AND (2) | `ccv0p` | 2 | cc/popt/z21.c xjump, backjmp |
| G-ASSIGN-ORDER (1) | `ccv1` | 1 | sccs/lib/putline.c xrm |
| G-CAST (1) | `ccv1j` | 1 | acct/acctdusg.c swapd |
| G-DECL-ORDER (1) | `ccv1j` | 1 | write.c main |
| G-IF-NEST (1) | `ccv0` | 1 | spell/spell.c s |
| G-IF-VALUE (1) | `ccv1` | 1 | rm.c main |
| G-PARAM-COPY (1) | `ccv0` | 1 | cal.c jan1 |
| G-PTR-DIFF (1) | `ccv0p` | 1 | ex/exrecover.c enter |
| G-STRING-COND (1) | `ccv0p` | 1 | ex/exrecover.c main |

By driver: `ccv0` 40, `ccv0p` 14, `ccv1` 13, `scc` 13, `ccvl, sccvl` 9, `ccvm` 9, `sccvk` 6, `cc` 3, `ccv1p` 3, `ccv1, sccv1` 2, `ccv1j` 2, `ccv1m` 2, `ccv1r` 1; together 117.
<!-- baserec.py groups: end -->

How the suspects were sorted (1.3, 2026-12-16): by the difference in the bytes, then by the driver, and by what the functions have in common
where the same version has counter-examples or none.

## G-STATIC-LOCAL  a parameter is forgotten in a function with a static local (v0)

Symptom: S-REG-RELOAD. Where: 1.2. Status: open, the best candidate for a rule: one driver, one condition, no counter-example.
Problem: the original loads a parameter from its frame home (`ld r1,0(r15)`) at its first use, ours takes it from its register. Our form: a
label no goto names in front of that statement (`st: s1 = str;`): the compiler forgets the parameters there (`OLD_D3K`).
Functions: the table; troff hseg (its entry stands under `(n3.c)`) belongs to them.
Measured (2026-12-16): in the programs of v0 every function with a static local that uses a parameter in its first statements needs the label.
A large array in the frame is not the cause: 28 functions with one (at main, bc bundle, cut main, troff ptout, ...) are exact without a label.
Explanation (a guess): cparse writes the label of the static (`L15:`) in front of the function, and the old codgen took it for a label
no jump names. Only v0: ccv0p loads a parameter from its frame home again with and without a static (upkeep show).
Known: m4 lookup: `if (0) str = 0;` gives the bytes too; `char str[]`, a cast, a blank line do not.

## G-PARAM-HOME  the same difference without a static local

Symptom: S-REG-RELOAD. Where: 1.2, some 2. Status: open; not one cause.
- behind a branch that returns (`if (...) return(...);`, then the parameter): spell ily, troff roman and abc (v0), find scomp (v0p)
- at the first statement, no static: apropos, whatis, getNAME getfrom (v0), mkstr main (v0p, the same by v0), ex2.13preserve mknext, notify (v0
  without -O). All are programs of Berkeley. Not the array in the frame (see above).
- v0p: codgen rwprint, cpp subst (both with a static local, but v0p), slookup
- step 2: chkout main, getopt (v0), codgen readmems, lp main, sitefile (v0p), LOAD puthex, ld chk_ranlib (v1), quot main (vm)
Known: the knowledge of parameters is `OLD_D3K` (with D3K2, D3KQ, D3KC: OLDCC.md, D3); look there first. at makeuday had such a label
without need (2026-12-16).

## G-REG-KNOWN  a register is forgotten that is not a parameter

Where: 1.2. Status: open; three places, three versions, one form.
- dd main (v1r): `if (ibc != ibs) ... ibc = ibs;`, both globals. The original takes r2, where ibc stands, for the value of ibs, as if
  the old value of the assigned variable were forgotten first (a guess, not tested).
- lint1 lprt (v1p): the register of lnp is free. troff getcw (v0): i is not known at the label g0.

## G-CONST-FOLD  a cast that keeps a constant from being folded

Symptom: S-EXPR-FOLD. Where: 1.2. Status: open.
Problem: the original computes a constant expression at run time, our cparse folds it. Our form: a pointer cast in the chain.
Functions: fsdb bcomp, put, getblk, puta `~(long)(char *)ADRMSK`; login utscan `-(long)(char *)sizeof(wtmp)`; ps prcom `ctob((long)(char *)USIZE)`.
Known: near `OLD_D82` (v1m, nroff: a cast of an integer constant is folded only by optim).

## G-ARRAY-DIFF  the difference of two arrays at one index

Symptom: S-EXPR-FOLD. Where: 1.2 (System III has the plain form). Status: open.
Problem: `eht[i]-ebase[i]` is folded to 0, the original computes it. Our form: `eht[i]-ebase[i & 0177777]`.
Functions: eqn diacrit, eqnbox, fromto, putout, matrix, boverb, lpile (v0); the same in neqn, there sqrt too; more regex.c advance (v1, `braelist[i] - braslist[i]`).
Known: `OLD_D65` (v0a) keeps the difference of two address constants for ex; whether it or a wider rule serves v0 is not
measured.

## G-NEG-ZERO  0 - x in place of -x

Symptom: S-EXPR-FOLD. Where: 1.2 (System III has `-VERT(...) - b2`). Status: open; found in the trial of 171 (2026-12-16).
Problem: the original negates and then adds the constant 0 (`neg r2; add r2,#0`), ours for `-x` negates only. Our form: `0 - x`.
Functions: eqn bshiftb, shift2 (v0).

## G-HEADER-TYPE  a type of the headers the program was built with

Where: 1.2. Status: open; no question of the compiler (a guess): the headers.
Problem: V7 and System III declare with `daddr_t`, the original compares and divides signed; in the headers we build with daddr_t is
unsigned. Our form: `long` and casts. Functions: icheck check, chk, duped, makefree (v1); fsck setup (vm, `ino_t`). To try: the source of the
base with a signed daddr_t in `head/oldv7`.

## G-DECL-ORDER  a declaration at another place

Where: 1.2. Status: open. Problem: the declaration of the base gives another place in the frame or in the data.
Functions: write main (`struct stat stbuf`), write.c (`int signum[]`) (v1j).

## G-NOT-ZERO  a condition compared with 0

Where: 1.2. Status: open. Problem: the condition written as a value or as a compare with 0 gives different bytes.
Functions: lint1 ispow2, yylex (v1p): `(c&(c-1)) != 0` where the base has `c&(c-1)`, the & of the long stays in its pair; libm pow `(l & 1) != 0` (v1): the same with a long;
codgen mapregs has it too (step 2). One rule perhaps: the & of a long as a condition.

## G-ADDR-OFFSET  a constant taken off the address or off the index

Where: 1.2. Status: open. Problem: `&obuf[fil][optr[fil]] -1` of the base is computed from the address, the original takes the 1 off the index:
`&obuf[fil][optr[fil]-1]`. Functions: cref upost put, crpost put (v0). A change of WEGA is possible: both have the same text.

## G-TRUTH-BYTE  the value of a compare as a byte

Where: 1.2. Status: open; several witnesses of one kind in four sources (2026-12-16), a good candidate for a rule.
Problem: where the value of a compare is stored or passed (`rw = mode[1] == '+'`), the original extends it from a byte (`tcc; extsb`),
ours has the word at once. Our form: `(char)(a == b)`. Functions: libc endopen, tzset (vl); libPW __advance, three times (v1); tbl makeline (v0); kernel sig core (vk).
Known: the copy of regex.c in acct (v1j) has the same three places and needs no cast there, with v1 it does: the rule differs between v1 and v1j.

## G-CAST  a cast the base has not

acctdusg swapd `(int)` (v1j). Status: open, single.

## Single places of 1.2

- G-IF-VALUE, rm main (v1): `!yes()` where the base has `yes() == 0` (it can be a change of WEGA).
- G-PARAM-COPY, cal jan1 (v0): the base uses the register copy y of the parameter yr throughout; the original uses r7 in two places.
- G-REGISTER, fsdb main (v1): four register variables in the base, one in the original; adb main (cc): the parameter argc is no register variable.
- G-IF-NEST, spell s (v0): one condition with && in the base, two ifs in the original.
- G-ASSIGN-ORDER, sccs putline xrm: `Xiop = Xcreate = 0` in the base, the two names the other way round in the original.
- G-STRING-COND, exrecover main (v0p): `eq(argv[1], "-r")` in an &&: our compiler jumps on the string constant without a test.
- G-PTR-DIFF, exrecover enter (v0p): the size as a difference of pointers in the base, multiplied out in ours.

## G-WHILE-AND  a while with an assignment and a test

Symptom: S-LOOP-LAYOUT. Where: 1.2. Status: open. Problem: `while ((p = p->back) && (test)) ;` of the base puts the blocks in another order.
Our form: `while (p = p->back) { if (test) continue; break; }`. Functions: popt xjump, backjmp, the same in spopt (v0p).

## G-DIGIT-TEST  the test for a digit stands behind the next jump

Symptom: S-POPT-MOVE. Where: 1.2. Status: open. Functions: csh donice, execute (v1), details under G-GOTO-LAYOUT.

## G-GOTO-LAYOUT  loops, switches and blocks written with goto

Symptoms: S-LOOP-LAYOUT, S-POPT-MOVE, S-SWITCH, S-IF-LAYOUT. Status: open; surely several groups, to be split by the bytes.
Problem: the blocks of the original stand in an order the plain loop or switch does not give. Our form: goto skeletons, blocks
entered by goto, `if (0) { L: ... }`.
Functions to check first, the plain form by the own compiler, then against the popts v0, v1, `OLD_D20`, `OLD_D52`:
- 1.2, as far as the code is of the base: csh main (v1), ls _doprnt (v1; the same text in csh); make lookarch (vm); cparse defid, optim,
  oalloc (v0p); codgen cbranch, setbin, argscan, match, optim (v0p)
- no base looked for yet: ttyconfig lookup (vm); dqueuer main, dispatch (vq); upkeep change (v0p: `goto start; do ... start: ...
  while`, "loop not entered at top"); chkout nextcmd, keyword (v0); zmprint phelp (v0); man manual; str chktype; bcheck check
  (`if (0) { nofile: ... }`: the same by ccv1 and ccv1p)
- 2: cas yylex, jpr; gopt clropt, chkcalls (vc) and more of gopt
Known:
- A skeleton is not a proof of a rule: nine in ld (ccv1), six in sld (shipped scc) and bcheck ask were plain while/for by
  their own compiler. Try the plain loop first.
- It can be the version: bcheck chkdict, error substitute, lint1 chkstr were bent until ccv1p (the popt of v1r) was taken;
  the popt of v1 (`OLD_D20`, `OLD_D52`) was too much for them.
- The other direction, the popt without switches (shipped, v0p, v1r) against the popt of v1, `OLD_D20` alone, `OLD_D52` alone
  (2026-12-08, `OLDCC_LOG.md`): man manual (13 plain forms) and str chktype (while, for) do not change with any. The original
  of str keeps `jpr eq,out; jpr body` at the bottom: no popt makes that of a while.
- `OLD_D20L` and `OLD_D20C` were dropped in favour of the forms of cparse and codgen optim, oalloc (`OLDCC_LOG.md`).
- csh donice and execute (v1, 2026-12-16): the plain conditions (`*v == 0 && digit(*cp) || *v == 0 && any(cp[0], "+-")`;
  `any(cp[0], "-") && (digit(*++cp) || any(cp[0], "+-"))`) give the code of the original but for the place of one run of blocks:
  in the original the test for the digit stands behind the next unconditional jump. Two witnesses of one kind in one program.
- cas yylex and jpr are exact with `OLD_D49`, `OLD_D50`, `OLD_D51` and still odd.

## G-MEMBER-OFFSET  a member of an element of a global array, by its byte offset

Symptom: S-EXPR-ORDER (remedy 2: gopt initlive). Where: 2. Status: open; one program only.
Problem: the order of the address arithmetic for a member of an element of a global array of structures.
Our form (gopt beta2.c, lpinv2.c, reg2.c, live2.c; vc): `BBIT(j, n)` as `*(int *)((char *)betatbl + ((j) * 10 + 8))`, `PY(i)` as
`*(int *)((char *)edges + ((i) * 4 + 2))`, `GF(i, o, t)` as `*(t *)((char *)gnodes + ((i) * 10 + (o)))`, the stores
`*(int *)((char *)betatbl + (i * 10 + 8)) &= ~4096` (lpinv2). Plain: `betatbl[j].f`, `edges[i].y`, `gnodes[i].f`.
Known: `OLD_D5S` has the v0 form "(index*size + member + index) + address". Solved neighbours: arrays of arrays in banner, cb
and join (`OLD_D5G`, `OLD_D5GR`, `OLD_D2M`).

## G-REG-SLOT  unused words in the frame, as many as register locals have

Symptoms: S-FRAME-SIZE, S-FRAME-ORDER. Where: 1.2 and 2. Status: open; the largest group, over eight drivers. It holds the former G-VM-WORDS
and most of G-FRAME-UNUSED.
Problem: the frame of the original has words no plain source gives. Our form: an unused local, for vm also unused declarations in front.
Found (2026-12-16): all 31 functions have register locals, and the unused words are never more than these locals would need in the
frame; their number is always the size of some of them (2 bytes an int, a pointer 2 or 4):

| Register locals | Unused bytes | Functions |
|---|---|---|
| all of them | the whole size | schar 2, maknode 4, tloop 10 (2+4+4), xfree 8 (4+4), unlock 8 (4+4), deadlock 4, libc _getccl 4 |
| some of them | a part | getfs 4 of 8, update 4 of 12, falloc 4 of 6, dup 6 of 12, wait 4 of 6, fork 4 of 12, swtch 6 of 10, libc asctime 2 of 6 |

That is the picture of `OLD_D1S` (OLDCC.md, "vm"; `OLDCC_REGSLOTS.md`): a register local gets a frame word by a stale entry of the cparse
heap, and how many do depends on the symbols in front of the function, so on the headers. It fits, it is no proof: small sizes are
easily the sum of some locals.
- The unused locals of alloc, fio, iget and slp stand already in the sources of the WEGA developers (one with the comment "not necessary, byte
  compatibility"): their compiler did not give these bytes either.
- Tried 2026-11-28 (`OLDCC_LOG.md`): a segmented scparse with `OLD_D1S` (sccvm). sld came nearer but not exact, lock.c kept the frames of
  the shipped scc. Both have no base, so their symbols in front of a function are a guess. Not tried: the kernel files and libc with a base.
- Measured: none of scc, sccv1, sccv1c, sccvc, sccvk, sccvl gives nami, sig, subr or sys3 without these locals.
- vm: whois find (`int unused;`), update (twelve unused `extern int w0, ..., w11;` in front: 12 or more entries, 11 do not), five unused headers;
  sed execute, dosub (two unused structs of 11 members), fcomp (two function declarations); make eqstr (no count gives its word). v1m: nroff
  caserr, casenr. Kept by the owner's decision (2026-12-09) until a rule is found.
- Step 2, not compared with the register locals: passwd main, dfilter main, LOAD cksum, dsum, codgen p2init, eread, cbgen. ld index16 (v1) has no register local: it is
  none of this group.

## G-FRAME-OTHER  the place of a temporary, a register variable more

cparse buildtree (three unused ints in inner blocks), tymatch (an unused register variable; Plexus has it) (v0p). Status: open.

## G-MEMREG  single: popt memreg

Symptom: none named. Where: 1.2 or 2. Status: last.
`atoi(&regs[TL + i][len] + 1)` (v0p): tried 2026-12-05 against `OLD_D5GR`, plain forms do not give the bytes. The form is
plain enough.

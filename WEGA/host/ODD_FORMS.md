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

## G-PARAM-HOME  a label no goto names, in front of a statement

Symptom: S-REG-RELOAD. Where: 1.2, some 2. Status: open; the group with the most programs.
Problem: the original loads a parameter from its frame home (`ld r1,0(r15)`), ours takes it from its register. Our form: an
unused label in front of the statement, mostly the first one (`st: s1 = str;`): the compiler forgets the parameters there.
Functions (37 by their notes, found by a search, not each one read):
- v0: SEND substr, getn; apropos; chkout main; col emit; crpost get; eqn setfile; getNAME getfrom; getopt; m4
  lookup; mkstr; spellprog ily; troff mesg, hseg, findr, roman, abc, getcw, setfield; upost get; vls readdir, makename; vnews
  print_item; whatis. ex2.13preserve mknext (no -O)
- v0p: codgen readmems, rwprint; cpp slookup, subst; lp main, sitefile
- others, perhaps another cause: dd main (v1r), lint1 lprt (v1p), ld chk_ranlib (v1), quot main (vm), LOAD puthex
Known:
- The knowledge of parameters is `OLD_D3K` (with D3K2, D3KQ, D3KC: OLDCC.md, D3); look there first.
- troff: the four functions with a static local (mesg, findr, hseg, setfield) all load the parameter at their first
  statement: does the compiler of 07/82 forget at the label of the static? m4 lookup has no such cause noted.
- dd main (v1r) is no parameter: `if (ibc != ibs) ... ibc = ibs;`, both globals. The original takes r2, where ibc stands, for the
  value of ibs, as if the old value of the variable that is assigned were forgotten first (a guess, not tested).
- at makeuday had such a label without need (2026-12-16): the object is the same without it.
- m4 lookup: `if (0) str = 0;` gives the bytes too; `char str[]`, a cast, a blank line do not.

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
codgen mapregs has it too (step 2). One rule perhaps: the & of a long as a condition. Apart from it rm main (v1): `!yes()` where the base has
`yes() == 0` (it can be a change of WEGA).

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

- G-PARAM-COPY, cal jan1 (v0): the base uses the register copy y of the parameter yr throughout; the original uses r7 in two places.
- G-REGISTER, fsdb main (v1): four register variables in the base, one in the original; adb main (cc): the parameter argc is no register variable.
- G-IF-NEST, spell s (v0): one condition with && in the base, two ifs in the original.
- G-ASSIGN-ORDER, sccs putline xrm: `Xiop = Xcreate = 0` in the base, the two names the other way round in the original.
- G-STRING-COND, exrecover main (v0p): `eq(argv[1], "-r")` in an &&: our compiler jumps on the string constant without a test.
- G-PTR-DIFF, exrecover enter (v0p): the size as a difference of pointers in the base, multiplied out in ours.

## G-GOTO-LAYOUT  loops, switches and blocks written with goto

Symptoms: S-LOOP-LAYOUT, S-POPT-MOVE, S-SWITCH, S-IF-LAYOUT. Status: open; surely several groups, to be split by the bytes.
Problem: the blocks of the original stand in an order the plain loop or switch does not give. Our form: goto skeletons, blocks
entered by goto, `if (0) { L: ... }`.
Functions to check first, the plain form by the own compiler, then against the popts v0, v1, `OLD_D20`, `OLD_D52`:
- 1.2, as far as the code is of the base: csh main, Dword, execute, donice (v1); make lookarch (vm); cparse defid, optim,
  oalloc (v0p); codgen setbin, argscan, match, optim (v0p)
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

## G-VM-WORDS  unused declarations for the frame words of ccvm

Symptom: S-FRAME-SIZE. Where: 1.2 and 2 (whois). Status: open; kept by the owner's decision (2026-12-09) until a rule is found.
Problem: a register local gets a frame word by the stale entries of the cparse heap (`OLD_D1S`; OLDCC.md, "vm"), which depend on
the number of symbol entries in front of the function. Our form: unused declarations that make up the number.
Functions: whois find (`int unused;`), update (twelve unused `extern int w0, ..., w11;` in front of it: any 12 or more entries
in front of any, prefix or update; 11 do not); sed execute, dosub (two unused structs of 11 members), fcomp (two function
declarations); make eqstr (`int unused`: no count gives its word).
Known: whois also needs five unused headers, the declarations in front of setstr and `copy(buf, dirname(path))` in oldname;
they are plain. Plain would be a rule that gives the stale words without the entries, or the headers the original had.

## G-FRAME-UNUSED  an unused local for the size or the places of the frame

Symptoms: S-FRAME-SIZE, S-FRAME-ORDER. Status: open; not a single cause, to be split.
Problem: the frame of the original has words no plain source gives. Our form: an unused local.
Functions, examples: passwd main (4 bytes), ld index16, main (v1), dfilter main, LOAD cksum, dsum, ps access, nroff caserr,
casenr (v1m, `OLD_D1S`), cparse defid, codgen p2init, eread, cbgen.
Known: an unused local can stand in the base (then it is none of this group).

Step 1 (2026-12-16): the largest group, 30 functions with a base, and most of them in two places only: the members of libc (vl: ctime gmtime,
asctime, tzset; getgrent; qsort qs1; doscan _instr, _getccl) and the kernel (vk and files the shipped scc gives too: alloc getfs, update; fio
falloc; iget iput, tloop, maknode; nami schar; sig issig, procxmt; slp swtch, newproc, expand; sys1 wait, fork; sys3 dup; text xfree; without
a base break_handler, deadlock, unlock). Both come from Zilog. Measured: none of scc, sccv1, sccv1c, sccvc, sccvk, sccvl gives nami, sig, subr or
sys3 without these locals. To try first (a guess): `OLD_D1S` of vm (a register local gets a frame word that is not used) was never measured in
the segmented versions (OLDCC.md): perhaps vk and vl need it, and the locals go.

## G-MEMREG  single: popt memreg

Symptom: none named. Where: 1.2 or 2. Status: last.
`atoi(&regs[TL + i][len] + 1)` (v0p): tried 2026-12-05 against `OLD_D5GR`, plain forms do not give the bytes. The form is
plain enough.

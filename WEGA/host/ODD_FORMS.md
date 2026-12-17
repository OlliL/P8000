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
| G-REG-SLOT (6) | `cc` | 2 | adb/access.c chkget, chkmap |
|  | `ccv1m` | 2 | text/roff.d/n4.c caserr, casenr |
|  | `ccv1` | 1 | sh/test.c e3 |
|  | `scc` | 1 | ps/ps.c access |
| G-REG-KNOWN (2) | `ccv0` | 1 | text/troff.d/t6.c getcw |
|  | `ccv1p` | 1 | lint/lint.c lprt |
| G-CONST-FOLD (1) | `scc` | 1 | ps/ps.c prcom |
| G-FRAME-OTHER (1) | `ccv0p` | 1 | cc/cparse/trees1.c buildtree |
| G-PARAM-COPY (1) | `ccv0` | 1 | cal.c jan1 |

By driver: `cc` 2, `ccv0` 2, `ccv1m` 2, `scc` 2, `ccv0p` 1, `ccv1` 1, `ccv1p` 1; together 11.
<!-- baserec.py groups: end -->

How the suspects were sorted (1.3, 2026-12-16): by the difference in the bytes, then by the driver, and by what the functions have in common
where the same version has counter-examples or none.

## G-PARAM-HOME  a label no goto names, in front of a statement

Symptom: S-REG-RELOAD. Where: 2. Status: step 1 solved (2026-12-16): `OLD_D3SL`, `OLD_D3KR`, the return of a call in `OLD_D3K2`, and the wrong driver (apropos, whatis, getNAME, ex2.13preserve are of
ccv0p, mkstr of ccv0).
Step 2, still with the label: comm.d SEND (v0, two `l:`, no plain form found).

## G-CONST-FOLD  a cast that keeps a constant from being folded

Symptom: S-EXPR-FOLD. Where: 1.2. Status: solved by `OLD_D82` for login and fsdb (2026-12-16); one place left.
ps prcom (the shipped scc): `ctob((long)(char *)USIZE)`. With a scparse with `OLD_D82` (and `OLD_D1S`), the shipped scodgen and spopt, `ctob((long)USIZE)` gives the
bytes: a segmented vm? Against it: the unused word of access (G-REG-SLOT) comes with no number of declarations in front (0 .. 36, 10 forms of the function).

## G-GOTO-LAYOUT  loops, switches and blocks written with goto

Symptoms: S-LOOP-LAYOUT, S-POPT-MOVE, S-SWITCH, S-IF-LAYOUT. Status: step 1 solved (2026-12-16), no rule of the compiler among them; step 2 open.
Solved, all by a plain form found by script over the natural spellings: make lookarch, cparse defid, codgen cbranch (the form of the base), csh main, donice, execute, ls and csh
_doprnt. What was taken for proven by "the plain forms do not give it" was a handful of forms tried by hand.
Step 2, to be done the same way:
- no base looked for yet: ttyconfig lookup (vm); dqueuer main, dispatch (vq);
  chkout nextcmd (v0); man manual; str chktype
- codgen setbin, argscan, match, optim, cparse optim, oalloc (v0p); cas yylex, jpr (exact with `OLD_D49`, `OLD_D50`, `OLD_D51` and still odd); gopt clropt, chkcalls (vc) and more of gopt
Known:
- The forms to vary: for, while, for (;;), do; the step in the head or in each arm (`if (c) { ...; i++; } else i++;`); `;` or `continue;` as the empty body; a compare and its
  negation, `&&` split or not; the code of two places written twice (popt merges it: the cases O, X of _doprnt) or once with a goto; the place of the block (at the end, as the base has it).
- A goto label is an entry of the symbol table: with `OLD_D1S` it moves the unused frame words of the functions behind it (make: lookarch without its label, and eqstr
  needs no unused local any more).
- It can be the version: bcheck chkdict, error substitute, lint1 chkstr were bent until ccv1p (the popt of v1r) was taken; the popt of v1 (`OLD_D20`, `OLD_D52`) was too much for them.
- The other direction, the popt without switches (shipped, v0p, v1r) against the popt of v1, `OLD_D20` alone, `OLD_D52` alone (2026-12-08, `OLDCC_LOG.md`): man manual (13
  plain forms) and str chktype (while, for) do not change with any. The original of str keeps `jpr eq,out; jpr body` at the bottom.

## G-MEMBER-OFFSET  a member of an element of a global array, by its byte offset

Symptom: S-EXPR-ORDER (remedy 2: gopt initlive). Where: 2. Status: open; one program only.
Problem: the order of the address arithmetic for a member of an element of a global array of structures.
Our form (gopt beta2.c, lpinv2.c, reg2.c, live2.c; vc): `BBIT(j, n)` as `*(int *)((char *)betatbl + ((j) * 10 + 8))`, `PY(i)` as
`*(int *)((char *)edges + ((i) * 4 + 2))`, `GF(i, o, t)` as `*(t *)((char *)gnodes + ((i) * 10 + (o)))`, the stores
`*(int *)((char *)betatbl + (i * 10 + 8)) &= ~4096` (lpinv2). Plain: `betatbl[j].f`, `edges[i].y`, `gnodes[i].f`.
Known: `OLD_D5S` has the v0 form "(index*size + member + index) + address". Solved neighbours: arrays of arrays in banner, cb
and join (`OLD_D5G`, `OLD_D5GR`, `OLD_D2M`).

## What is left of step 1

Tried for every one (2026-12-16): the form of the base with the 15 nonsegmented or 6 segmented drivers, then source forms; for the frame words 0 .. 74 declarations in front.

| Function | Driver | Ours | Known |
|---|---|---|---|
| adb chkget, chkmap | cc | an unused INT | built by ccvm (D1S; the sources are of 08/83 and 09/83) access.c has one wrong at best (chkget, with 1 or 2 more declarations), all others of adb fit with 4 or 5: a lead, no proof |
| nroff caserr, casenr | ccv1m | int j; int k | without both casenr is right and only caserr wrong, so k is needed for j alone; 16 other declarations of caserr do not help |
| sh e3 | ccv1 | INT unused | traced before (`OLDCC_LOG.md`, 2026-11-28) |
| ps access | scc | char *wp | no number of declarations with D1S |
| ps prcom | scc | (long)(char *)USIZE | see G-CONST-FOLD |
| troff getcw | ccv0 | an unused label | i (r7) is forgotten at g0, a label one goto and the code in front reach |
| lint1 lprt | ccv1p | an unused label | `lnp->lid = id; lnp->flgs = ...`: the value takes r2, where lnp stood |
| cparse buildtree | ccv0p | three unused ints | the temporary of case QUEST lies three words higher |
| cal jan1 | ccv0 | yr for y in two places | the original compares r7 (yr) right behind `y = yr`, later r4 (y): as if the codgen knew for one statement that r7 holds y too |

popt memreg (no base): `atoi(&regs[TL + i][len] + 1)` is plain; the rule of `OLD_D19P` for a subscript is only for the value of a pointer, or memreg differs (16 other forms tried).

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
- libc solved (2026-12-16): `OLD_D1S` in vl, the unused locals gone; slibc calloc keeps `int spare`.
- The kernel solved (2026-12-16): `OLD_D1S` in vk, all its modules of Zilog by sccvk, no unused local left (`OLDCC_REGSLOTS.md`).
- Left with a base: adb chkget, chkmap (cc), ps access (scc), sh e3 (v1), nroff caserr, casenr (v1m).
- vm: whois find (`int unused;`), setstr, update (eleven unused `extern int w0, ..., w10;` in front of find; no plain header fits), five unused headers;
  sed execute, dosub (two unused structs of 11 members), fcomp (two function declarations); make eqstr (no count gives its word). v1m: nroff
  caserr, casenr. Kept by the owner's decision (2026-12-09) until a rule is found.
- Step 2, not compared with the register locals: passwd main, dfilter main, LOAD cksum, dsum, codgen p2init, eread, cbgen. ld index16 (v1) has no register local: it is
  none of this group.

## Step 2: solved without a new rule

| Function | Odd form | Plain form |
|---|---|---|
| lp, lp_ban main | label `top:` | none needed: the driver is ccv0, not ccv0p |
| upkeep change | goto into a do loop | `for (;;)` with the test and the return inside, `i = 0` in front and at the end |
| bcheck check | `if (0)` around the error exits | the exits written out, one `goto bad` |
| LOAD puthex | label `l:` | `if (digits == 0) return;` |
| chkin, chkout keyword | a loop of gotos (loop, next, test) | `for (p = line; *p; )` with `continue` and one `goto next`; the same form by ccv0 and cc |
| zmprint phelp | goto again, page, out | two nested `for (;;)`, the return (1) twice |
| ld, sld chk_ranlib | label `known:` | `if (q2 == 0) continue;` |
| sld load2td | 14 labels, 17 gotos (the jumps of the binary) | `for (;;)` with two switches, `break` and `continue` |
| sld main, scan_options, load2, copy_blocks, mlist_add | goto next, optchar, lib, skip2, head, done, insmid | loops with `continue` and `break`, if and else |
| libc symscan | `goto lname`, `goto found` | if and else with two do loops, `break` |
| libc _fegcvt | gotos one, digits, zeros, tail into blocks | one if chain for `i`, then `if (i <= 0) ... else ...` |
| libc _doprnt | nonsegmented: the cases O, X, D, U inside the else-if chain of `l` | the cases written out in front, as segmented; popt merges them, one text for both |
| ex _doprnt | `zpad:` between the cases, `lo`, `lx`, the case D inside an if | the test of `dot` around both widths, the cases O, X, D in front of l, as in the libc |
| libcisam bfread, isbuild, isopen, allocrec | gotos into an error or allocation block | the block written out at each place (popt merges them) |
| libcisam btdelitem, lkopenlock, itpress, isaddindex, wrtrecord | loops by goto, `done:` in the loop | while, for with `break`; wrtrecord with one `goto again`, as its neighbour rewrecord |
| libcisam kposition | `goto bad` into the next if | none needed: iserrno is set |
| kernel exece, getxfile | 13 and 5 `goto bad` back into the block of the first error | error and `goto bad1`, `goto out` written out at each place (popt merges them) |
| kernel wakeup | label `restrt:` | none needed |
| kernel debug | `sad = ..., (*sad)();`, case labels in a block of their own | two statements, plain cases |
| popt rmove | a dispatch switch of gotos to 17 labels, 20 more labels inside the bodies | one switch with the bodies in the cases, SRL and AND fall through; error ends and tails written out where they end a case (popt merges them) |
| popt usesreg | `out0` inside the case EXTS | behind the loop |
| popt regof | unused register `unused` | `register int r; r = isreg(...); return r;` |
| codgen match | 31 gotos: the switch tail and the search loop in the order of the binary | a switch (LTYPE, UTYPE, BITYPE) and the `for` of the PCC with `continue` |
| codgen getreg, regjam | the split loop inside the first loop, reached by goto from behind it | the loops behind one another, name and return written out at each place |
| codgen freereg, symreg, rsmatch | found code in front of its test, the step in front of the loop | returns written out; rsmatch leaves the inner loop by `goto next` |
| codgen upput | `goto ac` to a block behind the last break | if and else, acon written out |
| cparse argregs | the bodies in front of the dispatch, `goto sw` | one switch with `break` and `return( 0 )` behind it |
| cparse clocal, oalloc | `flt`, `settype`, `paint`, `both` inside blocks | written out (popt merges them) |
| gopt aliasm, initaffect, buildgraph | `if (0) { l: block; continue; }` in front of the test that jumps to it | the block behind its test, every arm of the loop body with a `continue;` of its own |
| gopt vnumber | the same with c60 (QCOPY) and idt | an else-if chain, one `continue;` behind it; the end shared by `goto cu` |
| gopt chkcalls, cmwalk | loops by goto; `if (0) goto e1;` | two for loops and `goto found`; `return;` at the end of the first branch |
| gopt qmkstore, operand, mkleaf | `if (0) q = 0;` at the start | none needed any more (found superfluous 2026-12-17) |
| gopt identop | `goto L7` into an if | written out |
| LOAD dsum | unused local `j` | none needed: the driver is ccvm, not cc (11/18/83, as the other programs of vm) |

The unused locals of adb (delbp, setbp, symcopy, printtrace, chkmap) and 30 more are the authors': the sources of Plexus, V7 or BSD declare them too (`oddscan.py` leaves them out).
Unused locals without such a source that no driver and no number of symbol entries (0 .. 36, vm) makes superfluous stay: dfilter main, flow readtrace, gpasswd catlist, man runcmd, quot main,
shut broadcast, LOAD cksum, problems (str, getfield). problems getfield alone would do by ccvm with 6 entries, but str.c of the same program and day is not of vm.

Looked at and kept: dqueuer dispatch (`goto next` into the step and the empty `else ;`: of about 110 forms without them the nearest, `off = best.rq_next = req.rq_next; continue;`, differs in the target of one jump,
which goes to the load of the step in the original: the authors' goto); zmenu main (the block `submenu:` stands behind the branch of the `!` command in the original too; the label `top:` is needed for the numbers in
the symbol table); nroff caserr, casenr (0 .. 39 entries in front of 12 functions: in front of caserr 32, 34, 35, 36 give caserr, 33 casenr, none both).
codgen: argscan (1900 forms with one switch, the nearest 48 lines apart), reclaim (`done` in front of the code for a register result; as the only form of about 100), the unused register variables. cparse and codgen optim: the MINUS
loop (30 forms, the nearest, `else if`, 18 lines apart); `zapleft`, `zapright` are in the PCC. cparse getpreg `gotreg` (18 lines apart).
gopt (2026-12-17; the nearest form, lines apart): deledge 2 (without the dead `if (0) v = 0;` 8), tstlbit 5, updatelooplist 2, genquads 4, insrtlive 16, fillindvar 22, ind 30, setsym 37, chklpdefs 57, almap 58, clropt 59, mktree 201;
checkops 44 (its label m1 alone: 12). The unused locals and labels of gopt, cas, codgen and cparse taken out one by one by script (149 trials): only `j` of gopt initopts is superfluous. cas: jpr 24, yylex 214. cc.c compile 11.
A pattern among them: argscan (v0p), setsym, insrtlive (vc) and compile (the shipped cc) keep the first copy of the common return and jump back to it, ours keeps the last one. As the shipped cc is among them it is a source
form, not a missing rule; a `break`, `return`, `exit` or `;` behind the last return does not give it.
popt: rmove `cp_tst` (inside the block behind `goto cp_chk`, 17 other orders of the blocks) and `del` (a label in the first if: written out there it is 94 lines apart); usesreg `out1` and `dflt` (at the end 118
and 70 lines apart); findcopy `unused` and toofar `n`.
kernel: mkseg (`loop:` with i, j: three loops without it are 21 lines apart at least); canon (`goto mret` back into the block of IEXTPROC: five forms, popt merges the block written twice at the end, the original
has it in front); break_handler `foo1`, `foo2` and iput `i_unbenutzt` (registers are kept free for them: about 60 declarations); debug `goto Mdisplay` between the cases; sioopen `baud` (in the developers' siok.c too);
xalloc `loop:` is in System III.
libcisam freerec (`goto new` into the block of the first if: the block written twice or behind the if is 55 lines apart at least); libcisam ldlong (`if (l == 0) l = l;`: the load is in the original,
fourteen other forms, only `l = (long)l` gives it too); slibc segmon (`(i = i + 1) <= *nsegs`: twelve other loops); slibc calloc `int spare`.
sld endload (the bodies behind the switch) and ins_block (`goto gotblk`, `goto setdat` in front of case 3: 21 other forms, the nearest 12 lines apart) keep their gotos; the unused locals of sld stay
(sccvk, sccvl with 0 .. 39 entries: none right for a whole file).

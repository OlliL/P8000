# 168 The programs of /usr/lib

## Status

done 2026-12-04 (part of 160; after 167; checkall ALL OK 2026-12-04 with all corpora; COVERAGE: usr/lib exact except libp.a and plzcg2, plzcg2d, plzcg3, plzcg3d, which belong to PLZ, increment 170). Last program: uucico

## Goal

Every file of `usr/lib` that COVERAGE shows as `source`, `sys3` or `todo` byte-identical from source, each program with a
corpus (120 pattern); PLZ excepted (increment 170).

## Done when

- Every entry of the list below ticked (exact, or its state in `findings.json`); COVERAGE shows `usr/lib` without
  `source`, `sys3`, `todo` except PLZ.
- checkall ALL OK on the last commit; `src/COVERAGE.md` regenerated.

## Read first

- `../../CLAUDE.md`, `host/HOWTO_reconstruct.md` (setup.py, phase A, source forms, "No source").
- `161-bin-phase-a.md`, "Rules of this run" (they apply here, unless the owner decides otherwise).
- `host/OLDCC.md` section 2 (which compiler a dating points to), `host/OLDCC_DATES.md`.

## Known

- The list from `src/COVERAGE.md` (2026-11-30, on 4b10d342), ordered by status (`source` and `sys3` first, then
  `todo`, as the owner set it 2026-11-30), within a status by the size of the original (bytes; kind E707/E711/...).
- Copies: the identical files of the root (md5), noted in the list.
- Not in the list (PLZ, 170): plzcg2, plzcg2d, plzcg3, plzcg3d, libp.a (the PLZ runtime: PLZ.IO.N.o, bstream.o ...).
- usr/lib/font and usr/lib/termv7: tables (E711 with data only, code size 0, measured on ftR and tab37); System III has sources of the same names.

## Steps

The list, in this order. Ticked = worked on, no statement whether exact.

### source (2: a source is in src, nothing built from it yet)
- [x] spell (9800, E707) -- exact (2026-12-03): V7 spell.c + sccsid, System III spell.h, ccv0 (-:a-H), libc-v1; source forms: `s` (nested `if`), `an` (`return(0)` in braces), `ily` (unused label); ccv0 rules: `OLD_D3K` also for `++`/`--` of a parameter in the statement (ize, y_to_e, bility) and for the REG under an indirection (skipv), `OLD_D6S` also for v0 (vowel)
- [x] text (16948, E711) -- exact (2026-12-02): backend.c -DTEXT, ccv1, libc-v9; phase B source forms: setopt `if (arg[1] != 0) return(0);` in front of the switch, dostty `if (*p) { ... } else break;`

### sys3 (57: a file of the name in tmp/sys3)
- [x] font/ftB (264, E711) -- exact (2026-12-01): V7 troff/font/ftB.c, cc -c, ld -i -s
- [x] font/ftBC (264, E711) -- exact (2026-12-01): V7 troff/font/ftBC.c, cc -c, ld -i -s
- [x] font/ftC (264, E711) -- exact (2026-12-01): V7 troff/font/ftC.c, cc -c, ld -i -s
- [x] font/ftCE (264, E711) -- exact (2026-12-01): V7 troff/font/ftCE.c, cc -c, ld -i -s
- [x] font/ftCI (264, E711) -- exact (2026-12-01): V7 troff/font/ftCI.c, cc -c, ld -i -s
- [x] font/ftCK (264, E711) -- exact (2026-12-01): V7 troff/font/ftCK.c, cc -c, ld -i -s
- [x] font/ftCS (264, E711) -- exact (2026-12-01): V7 troff/font/ftCS.c, cc -c, ld -i -s
- [x] font/ftCW (264, E711) -- exact (2026-12-01): V7 troff/font/ftCW.c, cc -c, ld -i -s
- [x] font/ftG (264, E711) -- exact (2026-12-01): V7 troff/font/ftG.c, cc -c, ld -i -s
- [x] font/ftGI (264, E711) -- exact (2026-12-01): V7 troff/font/ftGI.c, cc -c, ld -i -s
- [x] font/ftGM (264, E711) -- exact (2026-12-01): V7 troff/font/ftGM.c, cc -c, ld -i -s
- [x] font/ftGR (264, E711) -- exact (2026-12-01): V7 troff/font/ftGR.c, cc -c, ld -i -s
- [x] font/ftI (264, E711) -- exact (2026-12-01): V7 troff/font/ftI.c, cc -c, ld -i -s
- [x] font/ftL (264, E711) -- exact (2026-12-01): V7 troff/font/ftL.c, cc -c, ld -i -s
- [x] font/ftLI (264, E711) -- exact (2026-12-01): V7 troff/font/ftLI.c, cc -c, ld -i -s
- [x] font/ftPA (264, E711) -- exact (2026-12-01): V7 troff/font/ftPA.c, cc -c, ld -i -s
- [x] font/ftPB (264, E711) -- exact (2026-12-01): V7 troff/font/ftPB.c, cc -c, ld -i -s
- [x] font/ftPI (264, E711) -- exact (2026-12-01): V7 troff/font/ftPI.c, cc -c, ld -i -s
- [x] font/ftR (264, E711) -- exact (2026-12-01): V7 troff/font/ftR.c, cc -c, ld -i -s
- [x] font/ftS (264, E711) -- exact (2026-12-01): V7 troff/font/ftS.c, cc -c, ld -i -s
- [x] font/ftSB (264, E711) -- exact (2026-12-01): V7 troff/font/ftSB.c, cc -c, ld -i -s
- [x] font/ftSI (264, E711) -- exact (2026-12-01): V7 troff/font/ftSI.c, cc -c, ld -i -s
- [x] font/ftSM (264, E711) -- exact (2026-12-01): V7 troff/font/ftSM.c, cc -c, ld -i -s
- [x] font/ftUD (264, E711); a copy of font/ftFD (rule 3 of 161: ln/cp, no program of its own) -- exact (2026-12-01): V7 troff/font/ftUD.c, cc -c, ld -i -s
- [x] font/ftXM (264, E711) -- exact (2026-12-01): V7 troff/font/ftXM.c, cc -c, ld -i -s
- [x] termv7/tablp (1188, E711) -- exact (2026-12-01): V7 troff/term/tablp.c, cc -c, strip
- [x] termv7/tabtn300 (1198, E711) -- exact (2026-12-01): V7 troff/term/tabtn300.c, cc -c, strip
- [x] termv7/tab37 (1312, E711) -- exact (2026-12-01): V7 troff/term/tab37.c, cc -c, strip
- [x] termv7/tab300s-12 (1454, E711) -- exact (2026-12-01): V7 troff/term/tab300s-12.c, cc -c, strip
- [x] termv7/tab832 (1456, E711) -- exact (2026-12-01): V7 troff/term/tab832.c, cc -c, strip
- [x] termv7/taba1 (1456, E711) -- exact (2026-12-01): V7 troff/term/taba1.c, cc -c, strip
- [x] termv7/tab300-12 (1458, E711) -- exact (2026-12-01): V7 troff/term/tab300-12.c, cc -c, strip
- [x] termv7/tab300s (1458, E711) -- exact (2026-12-01): V7 troff/term/tab300s.c, cc -c, strip
- [x] termv7/tab450 (1458, E711) -- exact (2026-12-01): V7 troff/term/tab450.c, cc -c, strip
- [x] termv7/tab300 (1460, E711) -- exact (2026-12-01): V7 troff/term/tab300.c, cc -c, strip
- [x] termv7/tab450-12 (1464, E711) -- exact (2026-12-01): V7 troff/term/tab450-12.c, cc -c, strip
- [x] acct/acctwtmp (2654, E707) -- exact (2026-12-02): System III source + sccsid, ccv1j (before ccv1), libc-v10 extended (its missing members cut from the originals as .s); corpus 4 cases (shipped build)
- [x] makekey (3284, E707) -- exact (2026-12-02): System III makekey.c + sccsid, ccv0, libc-v1 with crypt 0_2 (cut from the original as .s)
- [x] acct/acctdisk (4824, E707) -- exact (2026-12-01): System III source + sccsid, ccv1j (before ccv1r), libc-v10 extended (owner); corpus 4 cases
- [x] cref/upost (5188, E707) -- exact (2026-12-01): System III upost.c + sccsid, two source forms (findings.json), ccv0, libc-v1; corpus 9 cases
- [x] cref/crpost (5260, E707) -- exact (2026-12-01): System III crpost.c + sccsid, the two source forms of upost (findings.json), ccv0, libc-v1; corpus 9 cases
- [x] calprog (5540, E707) -- exact (2026-12-01): System III calprog.c + sccsid, the egrep pattern of the original, ccv0, libc-v1; corpus 7 cases
- [x] acct/accton (5718, E707) -- exact (2026-12-01): System III accton.c + sccsid + three perror calls, ccv1j (before ccv1r), libc-v10 extended (owner); corpus 5 cases
- [x] diff3prog (7726, E707) -- exact (2026-12-01): System III diff3prog.c + sccsid, ccv0, oldv7 stdio.h, libc-v1; corpus 17 cases
- [x] acct/acctcon2 (7998, E707) -- exact (2026-12-02): System III source + sccsid, ccv1j (before ccv1r), libc-v10 extended (its missing members cut from the originals as .s); corpus 4 cases (shipped build)
- [x] diffh (8350, E707) -- exact (2026-12-01): System III diffh.c + sccsid + the changes of WEGA 1.3 (exit status, output without value, no debug), ccv1, libc-v4; corpus 16 cases
- [x] acct/wtmpfix (8952, E707) -- exact (2026-12-02): System III source + sccsid, ccv1j (before ccv1q), libc-v10 extended (its missing members cut from the originals as .s); corpus 8 cases (shipped build)
- [x] acct/fwtmp (9200, E707) -- exact (2026-12-02): System III source + sccsid, ccv1j (before ccv1r), libc-v10 extended (its missing members cut from the originals as .s); corpus 8 cases (shipped build)
- [x] uucp/uuclean (9752, E707) -- exact (2026-12-01): 32V uuclean.c and sdmail.c (also 3BSD, 4BSD) with the uucp modules of the tree, shipped cc, /lib/libc.a; corpus 9 cases
- [x] acct/acctdusg (9808, E707) -- exact (2026-12-02): System III source (back to its form: `switch((int)p)`, sccsid), ccv1j, lib/a.a, libc-v10
- [x] acct/acctcms (11162, E707) -- exact (2026-12-02): System III source, ccv1j, lib/a.a, libc-v10
- [x] acct/acctprc2 (11710, E707) -- exact (2026-12-03): ccv1j with `OLD_D75` (a store to a member of a global keeps a float register that holds another member: `tb.ta_cpu[0] = ..; tb.ta_cpu[1] = ..` take f0 .. f3)
- [x] acct/acctmerg (12086, E707) -- exact (2026-12-02): System III source, ccv1j, lib/a.a, libc-v10
- [x] lp (15116, E711) -- exact (2026-12-02): src/cmd/backend/backend.c (written from the binary; bsopt, pr1, pr2, banner of V7addenda lpr/lpd.c, chrtab.c of V7addenda), ccv0p, libc-v17, two unreferenced labels (S-REG-RELOAD)
- [x] acct/acctprc1 (15904, E707) -- exact (2026-12-02): System III source, ccv1j, lib/a.a (pnpsplit `thisyear = 1983`, as its header asks each year), libc-v10
- [x] uucp/uuxqt (21770, E707) -- exact (2026-12-02): 3BSD uuxqt.c with the changes of WEGA (cmdok reads /usr/lib/uucp/L-cmd; PATH /z/bin; notify only for status != 0; stcico, sleep(5); fprintf) and the uucp modules in the order of the 3BSD makefile, shipped cc, /lib/libc.a; corpus 4 cases
- [x] acct/acctcon1 (23968, E707) -- exact (2026-12-02): System III acctcon1.c + sccsid 1.4 with WEGA's valid() (' ' and '.' in names) and output format (%-9s), ccv1; lib/a1.a (03/83: every module ccv1q, pnpsplit2.c = WEGA's pnpsplit reading /usr/lib/acct/holidays, drafted from the binary; no source in the unix-history-archive fits: SunOS/OpenSolaris have the S5R3 form); libc-v9 extended (errlst behind malloc); corpus 7 cases (shipped build)

### todo (14: no source)
- [x] font/ftFD (264, E711) -- exact (2026-12-01): V7 troff/font/ftUD.c (a copy, cp)
- [x] font/ftH (264, E711); a copy of font/ftG (rule 3 of 161: ln/cp, no program of its own) -- exact (2026-12-01): V7 troff/font/ftG.c (a copy, cp)
- [x] font/ftHI (264, E711); a copy of font/ftGI (rule 3 of 161: ln/cp, no program of its own) -- exact (2026-12-01): V7 troff/font/ftGI.c (a copy, cp)
- [x] termv7/tab450-12-8 (1470, E711) -- exact (2026-12-01): V7 troff/term/tab450-12-8.c, cc -c, strip
- [x] uucp/uusetty (9740, E707) -- exact (2026-12-02): setty.c written from the binary (WEGA, D. Gierth 02/22/89; not stripped: the names of the functions, globals and object are the original ones), uucpdefs.h with version in lower case, shipped cc, /lib/libc.a; corpus 5 cases (no case runs /etc/init)
- [x] ex2.13preserve (10124, E707) -- exact (2026-12-02): src/cmd/ex/expreserve.c (Plexus, WEGA sccsid), ccv0 without -O, libc-v11 (extended), two unreferenced labels (S-REG-RELOAD)
- [x] atrun (10128, E707) -- exact (2026-12-04): V7 atrun.c with the WEGA changes, ccv0 with `OLD_D3AR` (main: the sixth argument of sscanf in place), libc-v1 with doscan 0_5.s (v0 without OLD_D3K2: innum keeps its parameters in registers; owner)
- [x] ex2.13recover (exact 2026-12-04: exrecbss.c puts pkill behind nb, to be analysed in 172) -- (11170, E707) -- partial (2026-12-04): src/cmd/ex/exrecover.c (Plexus) + sccsid, ccv0p -O, the new libc-v18 (cuexit < ctime 0_2 < getenv, qsort 0_4 = qsort 0_1.c by ccv0 -O behind isatty; libc-v11 cannot: ex needs getenv < cuexit, libc-v1 cannot: tolower 0_2 alone for atrun/spell against ex's toupper 0_1, cuexit < getenv for six users; host/recon/libcplace.py); the whole libc part is identical, (update: all instruction blocks exact since 68069d9c, only 7 bytes of bss order (nb) open) formerly 4 instruction blocks of the own code differed: (1) `eq(argv[1], "-r")` (every compiler jumps to false for the string constant in `&&`, the original calls strcmp, both "-r" in its data: phase B, owner 2026-12-02), (2) the index `ld r2,r13; add r2,r13` of the original, (3) `sub r3,#1D18` against `add r2,#1D18`; ccv0 reloads parameters in 6 functions
- [x] lp_nf (16488, E711) -- exact (2026-12-02): backend.c -DNF, ccv1, libc-v4; setopt as text
- [x] text_nf (16948, E711) -- exact (2026-12-02): backend.c -DTEXT -DNF, ccv1, libc-v9; setopt and dostty as text
- [x] lp_ban (17082, E711) -- exact (2026-12-02): backend.c -DBANNER, ccv0p, libc-v17
- [x] lint2 (19094, E711) -- exact (2026-12-02): System III lint pass 2, ccv1, libc-v9; chkcompat: the multiply-declared test as `if( !(q->decflag&LDI) ) ; else if( ... )`
- [x] uucp/uucico (51186, E707) -- exact (2026-12-04): base 3BSD (cico conn cntrl pk0 pk1 gio pkon anlwrk gnsys gnxseq imsg sysacct systat + the modules of uux, the order of the 3BSD makefile; setret.h for setjmp.h), shipped cc, /lib/libc.a; all 129 functions equal masked in phase A, byte-identical in phase B by source forms alone (no compiler change). The changes of WEGA: uusetty/LCK.INIT/GET.<tty> (gettty, cleanup, the inline block in main; Initflg, tspeed, tname), TZ environment of the slave (/etc/profile, default TZ=MEZ-1 as the global Tzdef), -g/-G, setret alarm in startup (stalarm), DLE (0x10) framing in gio.c with Pkdrvon (the DLE search is `if (Pkdrvon) while (read...)`; grddata reads through the uninitialised pointer dlep: an original bug), 7-bit masks in imsg/expect, PKDEBUG lines (level 7) in every pk function, Pkrr/Pkidle (pk0.c), RETRYTIME 0, MAXCHARTIME 20, GETRIES 8, genbrk(fn, bspeed, bnulls), the send tokens CTRL/Z and NL, XUUCP with Optns (cntrl), chmod 0440 of SQFILE (cmtseq), gdial without the dial codes, the speeds 2400 and 19200 in the table spds, no sccs strings of cico/cntrl/conn/anlwrk, a dead logent("INIT", "FAILED") after the return of direct; unused locals kept where the frames need them (cleanup, direct, expect, pkcget, main). Phase B: (1) the original has TWO index functions: the own one of uucp (index.c, 0x53f2, called by 11 places) and the libc member index.o (0x974e, called by main for the TZ search); the own one is named uucpindex in the source (index.c and its callers chkpth cntrl conn expfile getprm uucp uux versys; uusend has its own index and is unchanged), so only the TZ search in cico.c calls the libc index and the libc member is linked. (2) The bytes of two places are placeholders measured, not known: the original pk.h (header of the pk driver of uucp) has 2 bytes more in struct pack between p_ipool and p_xcount (short p_unk) and 4 bytes of bss between pkactive and pkdebug (pkunk[2]); both are in the local src/cmd/uucp/pk.h, a copy of sys/pk.h (the shipped header has neither), included by pk0.c pk1.c gio.c. Their names and real types are not known; to be analysed again with all witnesses. (3) tname is 50 bytes (a 34 byte gap measured; the real split of the gap is not known); Stbuf is declared at the top of cntrl.c (before Rdmsg), dcname in conn.c behind Codebuff. Wired: Makefile (all, install, clean), compare/CORPORA + compare/uucico/corpus.py (2 cases: flag and unknown system; both identical with the original), COVERAGE exact
- [x] lint1 (63820, E711) -- exact (2026-12-04): chkstr, yylex, ispow2, lprt by source forms (odd ones, compare/lint1/findings.json); opact by the switch OLD_D3N (codgen v1, one witness, owner exception)

## Decisions

- 2026-12-01 (owner): acctwtmp: the source goes into the tree and its findings into compare/acctwtmp, but no Makefile
  rule and no libc extension. Measured: the libc part of the original is libc-v10 (rmdir, write 01/05/83) with three
  members more: time (time.o of the shipped libc, exact), strncpy (ccv1r from common/gen/strncpy.c, exact; the members
  0_1, 0_2 are ccv0p, ccv1), fseek (fseek/0_3, ccv1q: the code exact, the frame 0x16 against 24: an unused word at the
  end of the frame that no source form removes; ccv1r has the frame but other code). v10 could take the three without
  a change for rmdir and write (they cannot reference what v10 lacks). Open: fseek needs a compiler question (a v1q
  without that word), not allowed by rule 1 of this run. The other acct programs (01/83) probably need the same libc.
- 2026-12-01 (owner): libc-v13 extended by strncpy 0_3 (ccv1r) in front of strrchr: acctdisk byte-identical; shut and dd
  cannot reference strncpy (v13 lacked it).
- 2026-12-01 (owner): libc-v13 extended by acct (after access), getuid (after fstat), setuid (after read), the order of
  the original accton: accton byte-identical; the users of v13 before (dd, shut, acctdisk) cannot reference them.
- 2026-12-01 (owner): acctcon2 as acctwtmp: source and findings into the tree, no Makefile rule, no libc extension.
  Measured: libc-v13 plus fltioc (in front of rdwr: the program references `__fltuse`) and atof, ecvt, pow10 (shipped
  objects, exact, after ungetc). fltioc: common/stdio/fltioc.c, ccv1l, oldv7 stdio.h, three source forms (findings.json)
  give its size and code; each of its four frames is 2 bytes larger (a return temporary the original lacks; ccv1r has
  none but other code). Open: a compiler question, as acctwtmp's fseek.
- 2026-12-01 (owner): the rule for the acct programs: when the libc of the original needs a member that exists in no
  exact version, the program goes as acctwtmp (source and findings into the tree, no Makefile rule, no libc extension),
  without asking again. First case: wtmpfix (ctime+getenv 1286 bytes against 1270, calloc 92 against 96).

- 2026-12-01 (owner): extending a library whose users do not lose ALWAYS comes before a new library (checked with
  host/LIBC_MEMBERS.md: a user loses when a member it links would change its version). Groups by measurement (whichlibc
  against trial archives holding each member once):
  - group 2, the acct programs of 01/04/83 (acctdisk, accton, acctwtmp, acctcon2, wtmpfix, fwtmp, acctdusg, acctcms,
    acctprc2, acctmerg, acctprc1): libc-v10 (write, rmdir 01/05/83: no loser). acctdisk and accton moved from libc-v13 to
    libc-v10, extended by the members they take (byte-identical, so are write and rmdir); libc-v13 lost strncpy 0_3, acct,
    getuid, setuid again (dd, shut byte-identical). Still to add with the other programs: atof, ecvt, pow10, ftell 0_2,
    freopen 0_1, qsort 0_1, getpid, time (exact); ctime 0_1.c by ccv1r; getenv (100 bytes), calloc (92), strncmp (78),
    fgets (122), mktemp (122, wtmpfix), fltioc (frames), fseek (frame).
  - lp_nf (01/24/83): libc-v4 (12 users, no loser): ftell 0_3, fdopen 0_3 (cut from lp_nf as .s), scanf, doscan 0_1,
    ungetc, tolower added.
  - group 4, text, text_nf, acctcon1 (03/83 .. 05/83): libc-v9 (9 users, no loser): fseek 0_1, ftell 0_3, fdopen 0_3,
    ctime 0_1 added; text and text_nf have no gap left (whichlibc); acctcon1 had gaps (whichlibc extracts a trial archive with `ar x`, one version per name survives); with every version: fltioc 0_3 (cut), the rest exact (2026-12-02).
  - group 1, lp and lp_ban (11/22/82): every library of the time has losers (libc-v11: cat, mkstr, echo); a new library,
    libc-v17: libc-v7 with fdopen 0_2, doprnt 0_7, endopen 0_3, ffltioc 0_1, ctime 0_3 (cut from lp), strncpy 0_1; lp and
    lp_ban have no gap left (whichlibc).
- 2026-12-02 (owner): one new compiler for the programs of crt0 01/04/83, with natural sources: ccv1j (host/OLDCC.md v1j,
  D69 D70 D72 D73 D74); the ten acct programs and lib/a.a (but copyn, tmless, tmsecs: ccv0) built by it. Next: widen the
  date window step by step (01/05, 01/07, 01/14 ...).

## Not part of it

PLZ: increment 170.

## Log

- 2026-12-02: ccv1j; acctdusg, acctcms, acctmerg, acctprc1 exact, acctwtmp, acctdisk, acctcon2, wtmpfix, fwtmp moved to it
  (still exact); acctprc2 open (output; exact 2026-12-03, OLD_D75). checkall -b ALL OK (oldcc.sh matrix log); matrix of every version regenerated.
- 2026-12-04: uucico (the last open program) byte-identical, 51186 bytes, by source forms alone, no compiler change: phase A
  (c0470bce) the 3BSD sources with the changes of WEGA, phase B the bytes. The original links two index functions (the own
  of uucp and the libc member index.o called by main for the TZ search): the own one is uucpindex in the source. Placeholders
  measured, not known: p_unk and pkunk[2] in src/cmd/uucp/pk.h, the size of tname (50). The whole uucp family stays exact.
  wegaroot.sh (macOS) copies with ditto (hard links kept), so LIBC_MEMBERS.md has no rows for the names of hard links.

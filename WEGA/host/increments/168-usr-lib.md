# 168 The programs of /usr/lib

## Status

active 2026-12-01 (part of 160; after 167)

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
- [x] spell (9800, E707) -- open (2026-12-01): V7 spell.c (unix-history-archive, owner), ccv0, libc-v1, compare/spellprog; 6 functions open (findings.json), in OPEN (owner); libc-v1: tolower 0_2 in place of toupper 0_1 (owner); corpus 10 cases
- [ ] text (16948, E711)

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
- [x] acct/acctwtmp (2654, E707) -- open (2026-12-01): source in the tree (System III), not built, not installed (owner): its libc is libc-v10 + fseek, strncpy, time, and fseek of the original is not reachable by source forms (Decisions)
- [x] makekey (3284, E707) -- open (2026-12-01): System III source in the tree, not built (as acctwtmp): crypt of the original is in no libc and no compiler gives its sizes (findings.json)
- [x] acct/acctdisk (4824, E707) -- exact (2026-12-01): System III source + sccsid, ccv1r, libc-v13 + strncpy 0_3 (owner); corpus 4 cases
- [x] cref/upost (5188, E707) -- exact (2026-12-01): System III upost.c + sccsid, two source forms (findings.json), ccv0, libc-v1; corpus 9 cases
- [x] cref/crpost (5260, E707) -- exact (2026-12-01): System III crpost.c + sccsid, the two source forms of upost (findings.json), ccv0, libc-v1; corpus 9 cases
- [x] calprog (5540, E707) -- exact (2026-12-01): System III calprog.c + sccsid, the egrep pattern of the original, ccv0, libc-v1; corpus 7 cases
- [x] acct/accton (5718, E707) -- exact (2026-12-01): System III accton.c + sccsid + three perror calls, ccv1r, libc-v13 + acct, getuid, setuid (owner); corpus 5 cases
- [x] diff3prog (7726, E707) -- exact (2026-12-01): System III diff3prog.c + sccsid, ccv0, oldv7 stdio.h, libc-v1; corpus 17 cases
- [x] acct/acctcon2 (7998, E707) -- open (2026-12-01): source in the tree (System III + sccsid), not built (owner, as acctwtmp): main equal masked (ccv1r); its libc is libc-v13 + fltioc, atof, ecvt, pow10, and fltioc has frames 2 bytes larger than the original (findings.json)
- [x] diffh (8350, E707) -- exact (2026-12-01): System III diffh.c + sccsid + the changes of WEGA 1.3 (exit status, output without value, no debug), ccv1, libc-v4; corpus 16 cases
- [x] acct/wtmpfix (8952, E707) -- open (2026-12-01): source in the tree (System III + sccsid), not built (owner, the acct rule): own code equal masked (ccv1q); its libc is libc-v10 + ftell, ctime, getenv, calloc, ctype_, mktemp, getpid, and ctime+getenv and calloc exist in no fitting version (findings.json)
- [x] acct/fwtmp (9200, E707) -- open (2026-12-01): source in the tree (System III + sccsid), not built (owner, the acct rule): own code equal masked (ccv1r); its libc is libc-v13 + fgets (122 bytes) and ctime+getenv (1286), both in no fitting version (findings.json)
- [x] uucp/uuclean (9752, E707) -- exact (2026-12-01): 32V uuclean.c and sdmail.c (also 3BSD, 4BSD) with the uucp modules of the tree, shipped cc, /lib/libc.a; corpus 9 cases
- [x] acct/acctdusg (9808, E707) -- open (2026-12-01): source in the tree (System III + sccsid + a cast in swapd), not built (owner, the acct rule): own code equal masked (ccv1r) but inblks; its libc is libc-v13 (endopen 0_5) + fgets, calloc, strncmp, none in a fitting version (findings.json)
- [x] acct/acctcms (11162, E707) -- open (2026-12-01): source in the tree (System III + sccsid, lib/expand.c), not built (owner, the acct rule): KCORE for the Z8000 not known, ccmp, kcmp, print differ; its libc has the fltioc of acctcon2 and a 78-byte strncmp, in no fitting version (findings.json)
- [x] acct/acctprc2 (11710, E707) -- open (2026-12-01): source in the tree (System III + sccsid), not built, not compared (owner, the acct rule): its libc has the fltioc of acctcon2 and a 78-byte strncmp (findings.json)
- [x] acct/acctmerg (12086, E707) -- open (2026-12-01): as acctprc2 (fltioc, 78-byte strncmp)
- [ ] lp (15116, E711)
- [x] acct/acctprc1 (15904, E707) -- open (2026-12-01): as acctprc2 (fltioc, 78-byte strncmp), and fgets of 122 bytes as fwtmp
- [ ] uucp/uuxqt (21770, E707)
- [ ] acct/acctcon1 (23968, E707)

### todo (14: no source)
- [x] font/ftFD (264, E711) -- exact (2026-12-01): V7 troff/font/ftUD.c (a copy, cp)
- [x] font/ftH (264, E711); a copy of font/ftG (rule 3 of 161: ln/cp, no program of its own) -- exact (2026-12-01): V7 troff/font/ftG.c (a copy, cp)
- [x] font/ftHI (264, E711); a copy of font/ftGI (rule 3 of 161: ln/cp, no program of its own) -- exact (2026-12-01): V7 troff/font/ftGI.c (a copy, cp)
- [x] termv7/tab450-12-8 (1470, E711) -- exact (2026-12-01): V7 troff/term/tab450-12-8.c, cc -c, strip
- [ ] uucp/uusetty (9740, E707)
- [ ] ex2.13preserve (10124, E707)
- [ ] atrun (10128, E707)
- [ ] ex2.13recover (11170, E707)
- [ ] lp_nf (16488, E711)
- [ ] text_nf (16948, E711)
- [ ] lp_ban (17082, E711)
- [ ] lint2 (19094, E711)
- [ ] uucp/uucico (51186, E707)
- [ ] lint1 (63820, E711)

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

## Not part of it

PLZ: increment 170.

## Log

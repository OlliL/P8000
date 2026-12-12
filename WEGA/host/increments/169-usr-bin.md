# 169 The programs of /usr/bin

## Status

done 2026-12-12 (part of 160)

## Goal

Every file of `usr/bin` that COVERAGE shows as `source`, `sys3` or `todo` byte-identical from source, each program with a
corpus (120 pattern); PLZ excepted (increment 170).

## Done when

- Every entry of the list below ticked; an entry is ticked only when its program is exact (a partial one stays
  unticked, its state in the entry and in `findings.json`); COVERAGE shows `usr/bin` without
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
- Not in the list (PLZ, 170): plz, plzsys, plzcg.

## Steps

The list, in this order. Ticked = worked on, no statement whether exact.

### source (5: a source is in src, nothing built from it yet)
- [x] xstr (9794, E707); the source is here: src/cmd/xstr.c -- byte-identical (ccv0p, $(PLZ), oldv7, libc-v11 with fseek/ftell behind fgets, 2026-12-05)
- [x] units (11258, E707); only the table is here (src/cmd/units: unittab.sh, Makefile), not the program; System III has units.c (tmp/sys3/usr/src/cmd/units.c) -- exact (2026-12-09): src/cmd/units/units.c, ccv1l (OLD_D62, OLD_D69, OLD_D77), libc-v3 (+ fltioc 0_4 cut from units); init's copy loop with a fourth int (the frame; bincmp had masked it); corpus 15/15
- [x] news (12074, E707); only the items are here (src/cmd/news), not the program; System III has news.c (tmp/sys3/usr/src/cmd/news.c) -- exact: src/cmd/news/news.c (the items moved to items/), the shipped cc and libc.a
- [x] cref (12646, E707); only the tables and the helpers upost, crpost, mtab, mign are here (src/cmd/cref), not the program cref; System III has usr/src/cmd/cref (tmp/sys3) -- exact: dr.c, put.c, acts.c with the WEGA changes, the shipped cc and libc.a
- [x] yacc (37224, E611; exact 2026-12-09: sccv1 OLD_D80, linked by sldo with OLD_SLDP); only the skeleton yaccpar is here (src/cmd/yacc), not the program; System III has usr/src/cmd/yacc (y1.c .. y4.c, dextern, files; tmp/sys3) -- started 2026-12-05:
  y1.c .. y4.c, dextern, files of System III (= Plexus cmd/yacc; no other yacc of the unix-history-archive fits) with the
  WEGA sccsids in src/cmd/yacc, not built yet. Measured on the original: strings packed (an old scc: sccv1 is the
  candidate, 06/83, S-COMP-VERSION); the limits are HUGE with NTERMS 200 and NSTATES 1200 (yacc -v); a third segment of
  64000 bytes bss (the commons of y1.c: our sld makes it the same); error() of y1.c is there four times by the type of its argument
  (0x7e0 a pointer, 0x842 an int, 0x8a4 a char, 0x908 two ints: the segmented pointer is 32 bits), each call of y1..y4
  must take its variant; y2.c: errorii("Illegal use of $%d, off = %d", j+offset, offset). State 2026-12-05 (sccv1 -O
  with src/head/oldv7; the four error functions error (a1 char *), errori, errorc, errorii, names guessed; HUGE with
  NTERMS 200, NSTATES 1200): 13 bytes differ from the original, the registers of one && test in setup and of hideprod
  (S-REG-SCRATCH: grouping and nested if tried, no change: phase B, the register choice of sccv1). Needed besides, each
  a decision of the owner:
  (a) the library: slibc-v11 (cas) with malloc 0_4 (cut from yacc, src/lib/oldslibc/malloc/0_4.s: malloc, free,
      realloc without the calloc of 0_2) gives the library part exactly; cas needs malloc 0_2 there: a new slibc-vN;
  (b) solved: the template scrt0.s.in has `.comm 4,_environ` (as /lib/scrt0.o); sld's `long spare0` was that common
      (removed); sld, ps, pstat identical, the host corpus of sld 92 of 92 (KNOWLEDGE.md, start-up code);
  (c) the header: the original rounds data+bss of segment 1 to 256 (0xD100), our sld leaves 0xD0A6 (sld itself and cas
      are rounded by our sld; why not here is not found yet: segment 2 is 64000 in both, every variable of segment 1
      is at its address, nothing references the 90 bytes; sld ld.c rounds a size only for a -M..t option).
      2026-12-09 (the code of yacc exact now; segment 1: data 8224, bss 45190 against 45280): the bss block (the bss of
      the files and 64000 bytes of commons) runs on from segment 1 into segment 2; the original pads segment 1 to 0xD100
      at that step, our sld (byte-identical with /bin/sld: alloc_segment pads only a segment it allocates, here segment
      2) does not. Linked again with -Mb1, -Md1, -Mt0, -M1, -Mb2 and with sldo: none pads segment 1 (-Mb2 pads the data
      of a segment of its own). Solved (owner 2026-12-09: build the old sld): sldo with OLD_SLDP (ldm.c ins_block marks
      the segment a bss block does not fit behind, lay_out pads it to 256 when all blocks are placed); yacc is linked by
      sldo and byte-identical.
  How it was measured (to go on): build in src/cmd/yacc: `sh ../../lib/libc/nonseg/crt/mkcrt0.sh yacc > scrt0.s; cas -u
  -o scrt0.o scrt0.s; sccv1 -O -I../../head/oldv7 -c y1.c ... y4.c; sld -i -z -e start scrt0.o y1.o y2.o y3.o y4.o LIB -o
  yacc` with LIB = an archive of the LIBv11 list of src/lib/oldslibc/Makefile with malloc/0_4.o for malloc/0_2.o
  (`sh mklib.sh ../test.a ar LIST` in src/lib/oldslibc); compare: `sdis.py -l` of both stripped files, `nm -n yacc`,
  `host/recon/seglstcmp.py ORIG.lst NEW.lst NEW.nm compare/yacc/findings.json [-v FUNC]`; the 13 bytes by a byte compare
  of the images (host/tools/sout.py SOut.image).
  The setup of the tools: compare/yacc/progcfg.py, findings.json (the functions named, the blocks of own_table_seg2 as part_of).

### sys3 (62: a file of the name in tmp/sys3)
- [x] reset (364, E707) -- exact; corpus, findings.json, SYSIII.md (2026-12-05)
- [x] line (400, E707) -- exact; corpus, findings.json, SYSIII.md (2026-12-05)
- [x] tabs (3536, E707) -- exact; corpus, findings.json, SYSIII.md (2026-12-05)
- [x] cut (3596, E707) -- exact; corpus, findings.json, SYSIII.md (2026-12-05)
- [x] paste (4198, E707) -- exact: ccv0 (OLD_D5A now in v0, owner), oldv7, libc-v1 (fputs 0_1 in front of fopen); corpus 20/20 (2026-12-05)
- [x] tty (4316, E707) -- exact: ccv0, libc-v1 unchanged; corpus 5/5, findings.json, SYSIII.md (2026-12-05)
- [x] xargs (4368, E707) -- exact: ccv1, libc-v4 (fakcu behind atoi); WEGA's cat of libPW (register arguments); quirk: lcall
  always -1 (clrb sets no flags); corpus 19/19, findings.json, SYSIII.md (2026-12-05)
- [x] getopt (4900, E707) -- exact: ccv0, libc-v1 with getopt 0_2 (label form, ccv0) and fputc 0_2 (ccv0) in front of fputs;
  corpus 11/11, findings.json, SYSIII.md (2026-12-05)
- [x] cal (4952, E707) -- exact: ccv0, libc-v1; jan1 source form (yr for y in two places); corpus 8/8, findings.json,
  SYSIII.md (2026-12-05)
- [x] pcat (5004, E707) -- exact: ccv0p (not ccv0 as setup.py proposed: OLD_D2W6), $(PLZ), libc-v1; setjmp.h -> setret.h,
  env as int[9] (18 bytes, guess on the header of 07/82); corpus 8/8 (.z by the original pack), findings.json, SYSIII.md (2026-12-05)
- [x] code (5022, E707) -- exact: WEGA's own (no System III source), written from the binary: ccv0 (OLD_D66 now in v0, owner),
  oldv7, libc-v1; corpus 4/4, findings.json (2026-12-05)
- [x] wc (5110, E707) -- exact: V7 wc.c (not System III: stdio, "can't open"), ccv0, oldv7, libc-v1; corpus 9/9,
  findings.json, SYSIII.md (2026-12-05)
- [x] logname (5198, E707) -- exact: System III logname.c + WEGA's "LOGNAME not set", ccv1, libPW (logname), libc-v4;
  corpus 4/4, findings.json, SYSIII.md (2026-12-05)
- [x] banner (5242, E707) -- exact: System III banner.c, ccv0 (OLD_D5G for p->alpha[i][j]), libc-v1; corpus 6/6, findings.json,
  SYSIII.md (2026-12-05)
- [x] unpack (5302, E707) -- exact: ccv0p, $(PLZ), libc-v1 (utime added); setret and env[9] as pcat; corpus 9/9,
  findings.json, SYSIII.md (2026-12-05)
- [x] mesg (5368, E707) -- exact: ccv0, libc-v1 (strcpy in front of strchr; getopt 0_2 with -:a-H); corpus 5/5 (console),
  findings.json, SYSIII.md (2026-12-05)
- [x] split (5372, E707) -- exact: WEGA's split written from the binary on System III (-c, long count, Bad key character,
  zz append), ccv0, oldv7, $(PLZ), libc-v1; corpus 10/10, findings.json, SYSIII.md (2026-12-05)
- [x] spellin (5404, E707) -- exact: System III spellin.c (no notusedVER, fprintf of the messages), ccv0, oldv7, libc-v1,
  built in src/cmd/spell (it makes the hash tables, still identical); corpus 4/4, findings.json, SYSIII.md (2026-12-05)
- [x] spellout (5536, E707) -- exact: ccv0, oldv7, libc-v1 (getopt, fputc, fputs moved in front of rdwr); corpus 5/5,
  findings.json, SYSIII.md (2026-12-05)
- [x] hyphen (5680, E707) -- exact: ccv1, libc-v4 with putchar 0_2 (ccv1, oldv7) in front; corpus 5/5, findings.json,
  SYSIII.md (2026-12-05)
- [x] pwck (6054, E707) -- exact: ccv0, $(PLZ), libc-v1; corpus 7/7, findings.json, SYSIII.md (2026-12-05)
- [x] crypt (6148, E707) -- exact: ccv0p, oldv7, libc-v11 with getpass 0_2 (V7 getpass.c) and strncpy 0_1; corpus 5/5,
  findings.json, SYSIII.md (2026-12-05)
- [x] checkeq (6314, E707) -- exact: ccv1, oldv7, libc-v3 with fgets 0_4 in front of fopen (cut from checkeq: 0_3 with a frame word more, as fltioc 0_4 of units); corpus 15/15
- [x] what (6462, E707) -- exact: System III sccs/src/what.c in src/cmd/sccs (macros.h: Statbuf in the bss), ccv1, oldv7, libPW (any), libc-v4; corpus 11/11
- [x] expand (6536, E707) -- exact: 2BSD expand.c (System III has none) with the WEGA sccsid, ccv0 $(PLZ), oldv7, crt0 stamp1, libc-v11; corpus 12/12
- [x] col (6720, E707) -- exact: System III col.c with the WEGA sccsid, ccv0 $(PLZ), oldv7, libc-v1; emit: label st: (S-REG-RELOAD); corpus 13/13
- [x] whatis (7044, E707) -- exact: 2BSD whatis.c (System III has none) with the WEGA sccsid, ccv0 $(PLZ), oldv7, crt0 stamp1, libc-v11 with toupper 0_2 and tolower 0_2 as two modules (ex unchanged); whatis(): label st: (S-REG-RELOAD); corpus 8/8
- [x] grpck (7050, E707) -- exact: System III grpck.c with the WEGA sccsid, ccv0 $(PLZ), oldv7, libc-v1 with getpwnam 0_2 (ccv0); corpus 11/11
- [x] join (7102, E707) -- exact: System III join.c, ccv0 ($(PLZ), oldv7; OLD_D5G, OLD_D5GR, OLD_D2M for ppi[olistf[i]][olist[i]]), libc-v1; corpus 16/16
- [x] comm (7110, E707) -- exact: System III comm.c, ccvm, the shipped libc; corpus 14/14
- [x] cb (7190, E707) -- exact: System III cb.c, ccv0 ($(PLZ), oldv7; OLD_D5G, OLD_D5GR for spflg[..][..]), libc-v1 (its own puts); corpus 14/14
- [x] checkcw (7472, E707) -- exact: System III checkcw.c, ccv1, oldv7, libc-v9; corpus 15/15
- [x] help (8076, E707) -- exact: System III sccs/src/help.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; corpus 6/6
- [x] fgrep (8954, E707) -- exact: System III fgrep.c with the -e test of WEGA in main, ccvm, the shipped libc; corpus 19/19
- [x] id (9030, E707) -- exact: System III id.c, ccv1, oldv7, libc-v6 (getgid, getegid, geteuid added); corpus 3/3
- [x] tsort (9264, E707) -- exact: System III tsort.c, ccvm, the shipped libc (its own index); corpus 9/9
- [x] uniq (9320, E707) -- exact: System III uniq.c, ccvm, the shipped libc; corpus 12/12
- [x] ptx (9566, E707) -- exact: System III ptx.c with DEFLTX /usr/lib/cref/eign, ccv0 ($(PLZ), oldv7), libc-v1 (calloc, mktemp added); corpus 21/21
- [x] pack (9888, E707) -- exact: System III pack.c with maskshuff in the Z8000 byte order, ccv0p ($(PLZ), oldv7), libc-v1 (fltioc 0_5 cut from pack in front; atof, ecvt, pow10 added); corpus 11/11
- [x] man (9894, E707) -- exact (2026-12-08: manual with found = 1 in each case of the section loop, S-POPT-MOVE remedy 14): WEGA's own man.c (no source anywhere: compare/man/SOURCE.md), reconstructed from the binary, the shipped cc, libc-v12; corpus 8/8
- [x] sdiff (10064, E707) -- byte-identical (2026-12-09): System III sdiff.c, ccv0 ($(PLZ), oldv7), libc-v1 (popen 0_2 in front, dup2); _odes in place by EXT, one of the names EXT, FOR in the table of the old cas (-H, OLDCC.md D17; dc with the System III dc.h the second witness); corpus 16/16
- [x] val (10436, E707) -- exact: System III sccs/src/val.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; corpus 10/10
- [x] prof (10744, E707) -- exact (2026-12-09, v0p OLD_D63, OLD_D78, OLD_D79, D22 narrowed): V7 prof.c (not System III) with the s.out of WEGA (s_exec, s_nlist, N_CODE, no address division, valcmp three-way), ccv0p ($(PLZ), oldv7), libc-v1 (fltioc 0_5 in front, qsort 0_4); corpus 4/4 (messages only)
- [x] bdiff (10948, E707) -- exact: System III sccs/src/bdiff.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; corpus 8/8
- [x] expr (11342, E707) -- exact: V7 expr.y (System III has a hand parser) with a %union (A_STRING on a %token <s> line of
  its own), operators[], LEQ fixed, the unused char *ltoa(); of System III (the ccvm word in compile, not advance),
  yacc, ccvm, the shipped libc; corpus 43/43
- [x] csplit (11834, E707) -- exact: System III csplit.c with the WEGA sccsid, ccvm, the shipped libc; corpus 27/27
- [x] timex (13198, E707) -- exact: System III sa/timex.c with nlist.h of WEGA (/wega), disk3, struct iostat of elog.h in the file; ccv1, oldv7, libc-v9; corpus 5/5 (the counters of the machine do not move: increment 175)
- [x] cw (13272, E707) -- exact: System III cw.c with the WEGA sccsid, the shipped cc, libc-v12; corpus 19/19
- [x] m4 (14070, E707) -- exact (2026-12-08): V7 m4.c and m4y.y (System III has the later m4) in src/cmd/m4/, the WEGA sccsids, wega for unix; ccv0 ($(PLZ), oldv7), libc-v1; yyparse by OLD_D2PT in v0, lookup by an unreferenced label st: (str from its frame home, S-REG-RELOAD remedy 1); corpus 33/33
- [x] ct (15610, E707) -- exact: System III ct.c with the Hayes characters in legal[], Lbuf[128], setret.h; ccv1, oldv7, libc-v9 (getgrgid, getgrent, getopt, fputc, strchr, setpgrp added, gets in front of ungetc); corpus 9/9
- [x] cu (16606, E707) -- exact: Plexus cu.c (System III with the ddt traces) with the changes of WEGA 3.6 (legal[] of a Hayes modem, sflag, the lock file with login and tty, K numbers dialled over the line, CSTOPB, CS8, TCSETAF in die), -Dddt, the shipped cc, libc-v15; corpus 15/15
- [x] deroff (18760, E707) -- exact: System III deroff.c with the WEGA sccsid (xxxvers kept), ccv0 ($(PLZ), oldv7), libc-v1 (puts behind ffltioc, strchr behind strlen); corpus 20/20
- [x] unget (19352, E707) -- exact: System III sccs/src/unget.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; sact is a link of it; corpus 9/9
- [x] comb (21326, E707) -- exact: System III sccs/src/comb.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; corpus 9/9
- [x] error (23850, E707) -- exact (2026-12-08): the error of 4BSD (System III has none) in src/cmd/error/ with richieccom of 4.1cBSD and unquote of WEGA, the WEGA sccsids; ccv1p (the popt of v1r; errorsubr.c no longer by ccv1l, 2026-12-08), oldv7; libc-v16 with getpwuid, rdwr, getlogin, ttyslot, qsort, freopen in front of fgets; every function exact; libc-v16 with index behind stty (init, which seemed to need index behind strlen, calls strchr as System III and links libc-v9; owner 2026-12-08); corpus 16/16
- [x] acctcom (24880, E707) -- byte-identical: System III acctcom.c with the WEGA sccsid and getgrnam, ccv1, lib/a1.a (cat, regex, regcmp, substr now WEGA's of libPW, regex.c as of 01/83 with debug printf), libc-v4 (7 members added); byte-identical (2026-12-09, __getrnge by the v1l switch OLD_D76); corpus 35/35
- [x] rmchg (25488, E707) -- exact: System III sccs/src/rmchg.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; cdc and rmdel are links of it; corpus 8/8
- [x] prs (25864, E707) -- exact (2026-12-08, ccv1p: the popt of v1r): System III sccs/src/prs.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; printflags open (popt keeps the _flsbuf block behind; findings.json); corpus 10/10
- [x] admin (26502, E707) -- exact: System III sccs/src/admin.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; corpus 19/19
- [x] lpr (28762, E711) -- a hard link of /usr/bin/nq (one inode), not System III's lpr: made by make install of src/cmd/queuer (ln of nq), see nq
- [x] get (30466, E707) -- exact: System III sccs/src/get.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, the shipped libPW, libc-v9 (07/83); corpus 16/16
- [x] delta (32524, E707) -- exact: System III sccs/src/delta.c in src/cmd/sccs (SCCS block: comobj in sccs/lib by ccv1, auxf ccv1l), ccv1, oldv7, libPW-v1, libc-v4; corpus 11/11

### todo, a possible source in the archive (24: see "Templates in the unix-history-archive" below)
- [x] users (5844, E707) -> [3BSD](#3bsd) -- exact: 4BSD users.c (not 3BSD: temp[NMAX] = 0 in putline) with the WEGA sccsid in place of the Berkeley one, ccv0 ($(PLZ), oldv7), libc-v1; corpus 5/5
- [x] daytime (5940, E707) -> [2BSD](#2bsd) -- exact: 2BSD daytime.c (System III has none) with the WEGA sccsid, twelve quadrants of five minutes ((min+3)/5), `int *t` behind tv; ccv0 ($(PLZ), oldv7), libc-v1; corpus 17/17
- [x] getNAME (6196, E707) -> [3BSD](#3bsd) -- exact: 2.9BSD getNAME.c (no -t; not 3BSD) with the WEGA sccsid, ccv0 ($(PLZ), oldv7), crt0 stamp1 (new in crt0.list), libc-v11; getfrom: label st: (S-REG-RELOAD, as whatis); corpus 11/11
- [x] talk (6766, E707) -> [4.2BSD](#42bsd) -- exact: not the talk of 4.2BSD: V7 write.c with the WEGA sccsid and a handshake (Please wait, CBREAK, ready, one character, ^D, ESC; the ! escape gone, ex dead), ttybuf/oflags guessed by the PLZ bss order; ccv0 ($(PLZ), oldv7), libc-v1; corpus 13/13
- [x] apropos (6808, E707) -> [3BSD](#3bsd) -- exact: 3BSD apropos.c with the WEGA sccsid, "appropriate"; ccv0 ($(PLZ), oldv7), crt0 stamp1 (new in crt0.list), libc-v11; apropos(): label st: (S-REG-RELOAD, as whatis); corpus 7/7
- [x] whoami (7412, E707) -> [2BSD](#2bsd) -- exact: 4BSD whoami.c with the WEGA sccsid, uid in a variable, "/etc/passwd file is corrupt"; ccvm, -lc; corpus 5/5
- [x] head (7750, E707) -> [3BSD](#3bsd) -- exact: 3BSD head.c with the WEGA sccsid, ccvm, -lc; corpus 11/11
- [x] look (7798, E707) -> [V7](#v7) -- exact: V7 look.c with the WEGA sccsid and changes (binary search with fold, the last loop with the options and an end by the first letter; ofold, odict, c1, c2 guessed); ccv1, oldv7, libc-v9 with puts 0_2 (ccv1) behind ffltioc; corpus 13/13
- [x] script (9028, E707) -> [3BSD](#3bsd) -- exact: 3BSD script.c with the WEGA sccsid and changes (shell from /etc/passwd by getpw, execlp with IGNOREEXIT=1, no nested test, no -n -s, mode 0644); ccv0 ($(PLZ), oldv7), libc-v1 with getpw 0_1 (ccv0), execlp 0_1 (old execlp.s), execvp in front of ctime, rindex 0_2 (ccv0p); an unused `struct sgttyb ttyb` for the 6 bytes of bss between ttn and tty (owner 2026-12-06); corpus 9/9
- [x] strings (9476, E707) -> [3BSD](#3bsd) -- exact: 3BSD strings.c for s.out (s_exec and two segt, N_MAGIC1/3/4, `sep = ... == N_MAGIC3 ? 0 : 0`: always segment 0) with the WEGA sccsid; ccvm, -lc; corpus 13/13
- [x] at (10094, E707) -> [V7](#v7) -- exact: V7 at.c with the WEGA sccsid and changes (first line # makes a csh script: setenv; the memo file 0440 at the end); makeuday: label nw: (S-REG-SCRATCH); ccv0 ($(PLZ), oldv7), crt0 stamp1 (new in crt0.list), libc-v11 with cuexit < ctime 0_2 < getenv and chmod (ex links no cuexit: no conflict); corpus 16/16
- [x] quot (14180, E707) -> [V7](#v7) -- exact (2026-12-08: main as if (usage) {...; exit(1);} else {...}, an unreferenced int behind nfiles): V7 quot.c with the WEGA sccsid and changes (getopt, NUID 1000 by uid, /etc/mnttab with getnmount of df, messages on stderr); ccvm, -lc; every function but main exact; open: main's popt layout (no source form; a switch of popt? owner) and 2 unreferenced bytes of bss behind nfiles; corpus 9/9
- [x] whois (14384, E707) -> [4.1cBSD](#41cbsd) -- byte-identical (2026-12-09): not the network whois of BSD and no source anywhere (sys3, plexus, the archive): written from the binary (whois.c 2.5 11/18/83, 30 functions, the names guessed); ccvm, -lc (/lib/libc.a, no gap), crt0 3.2 11/18/83; the vm words by the cparse entries in front: five unused headers, the forward declarations in front of setstr, an unused local in find and twelve unused externs in front of update (odd forms, increment 171); corpus 14/16 (the two cases read what the original leaves undefined)
- [x] sed (16734, E707) -> [V7](#v7) -- exact: System III sed (sed0.c, sed1.c, sed.h with <regexp.h>; V7 has its own RE code and another layout) with the WEGA sccsids 1.2 11/18/83; ccvm, /lib/libc.a, crt0 3.2 11/18/83; the frame words of ccvm by symbol entries: `int rline(), cmp();` in sed0.c (2), two unused structs of 11 members in sed1.c (12 behind <regexp.h>, 12 in front of dosub; S-ODD-FORM); corpus 10/10
- [x] ctags (18462, E707) -> [3BSD](#3bsd) -- exact: a binary of Zilog (ZEUS 3.21 the same): 3BSD ctags.c 1.2 03/06/83 with -w in the usage, the -u lines of 4BSD and sort, `char line[4096]`, the Fortran branch (isfortran .f/.r, F_funcs, pfnote); ftags.lex 1.1 (no source known: written from the lex tables, the DFA decoded with a script and compared state by state) and yywrap.c 1.1; ccv1 (-I oldv7), libc-v9 with system 0_2 added; lex of the tree in host/tools/wbin.sh; corpus 7/7
- [x] rmdel (25488, E707) -- exact: a link of rmchg (src/cmd/sccs)
- [x] neqn (27314, E711) -> [V7](#v7) -- exact (2026-12-08: integral by OLD_D3K2 narrowed, setsize by the v0 parameter rule narrowed): System III text/neqn.d (e.y and 20 files; pile.c from V7, the System III file is a manual page) with the WEGA sccsids 1.1 07/23/82 in src/cmd/text/neqn.d; ccv0 (oldv7, $(PLZ): the commons in the PLZ order since 2026-12-12, bss.c gone; increment 172), libc-v1, ld -i; `eht[i]-ebase[i & 0177777]` for the difference every compiler here folds to 0 (S-EXPR-FOLD), setfile: label sv: (S-REG-RELOAD); 56 of 58 functions exact (move by OLD_D2MO of codgen, not for r1, 2026-12-07); integral, setsize exact (2026-12-08); corpus 18/18
- [x] eqn (30016, E711) -> [V7](#v7) -- byte-identical (2026-12-09): System III text/eqn.d (its own files, 13 differ from neqn.d) with the WEGA sccsids 1.1 07/23/82 in src/cmd/text/eqn.d; ccv0 (oldv7, $(PLZ): the PLZ order since 2026-12-12, bss.c gone; increment 172), libc-v1, ld -i; `eht[i]-ebase[i & 0177777]` (S-EXPR-FOLD), `0 - VERT(...)` in bshiftb and shift2, setfile: label sv:; 53 of 58 functions exact (the mult behind `div rr0` in a new pair: OLD_D2MO of codgen, not for r1, 2026-12-07); funny (OLD_D2W6 in v0) and setsize (the v0 parameter rule narrowed) exact since 2026-12-08; paren, move and shift2 exact since 2026-12-09 by the v0 switches OLD_D3KQ (the parameters behind a ?:) and OLD_D2NW (no name after a word store); corpus 18/18
- [x] tbl (36424, E711) -> [V7](#v7) -- exact: System III text/tbl.d (t..c and 22 files) with the WEGA sccsids of 11/18/83 in src/cmd/text/tbl.d; ccvm, /lib/libc.a, crt0 3.2 11/18/83, ld -i; makeline: `(char)(a == b)` (S-EXPR-BYTE); corpus 15/15
- [x] nroffv7 (39066, E711) -> [V7](#v7) -- exact: V7 troff (n1.c ... suftab.c) with the WEGA sccsids in src/cmd/text/roffv7.d, -DNROFF -DBIG=511; WEGA's changes: setret for setjmp, BLKBITS 0, main without register i, j, /usr/lib/termv7, ptinit reads the table as an s.out file (compare/nroffv7/SYSIII.md); ccvm, /lib/libc.a, crt0 3.2 09/20/83, ld -i; corpus 14/14
- [x] troffv7 (42446, E711) -> [V7](#v7) -- exact: the same sources with t6.c, t10.c, tab3.c, without NROFF and BIG, ni.c 1.2; casefp: struct s_exec and an lseek to 26 (quirk: the font tables lie at 40); ccvm, libc-v9, crt0 3.2 09/09/83, ld -i; corpus 13/13
- [x] troff (42600, E711) -> [V7](#v7) -- exact: V7 troff with the WEGA sccsids 1.1 07/26/82 in src/cmd/text/troff.d (the build before troffv7: setret, main without register i, j, casefp with struct s_exec already there); ccv0 (its cparse with OLD_D85), the old cas -H ($(PLZ)), oldv7, libc-v1, ld -i; labels for parameters from their frame homes (mesg, findr, hseg, setfield, roman, abc, getcw), ptps of V7 by v0 OLD_D84 (quirk); the commons by three fitted mechanisms (OLDCC.md D17, D85; troff their one witness); corpus 13/13; the shipped build has dilook in steps under SHIPPED (the shipped cc, as ccv1 and later, loses the column index of
  `t[..][(j = ..)/2]`; nroffv7 and troffv7 keep that fault of their ccvm: KNOWLEDGE.md, /lib/codgen)
- [x] awk (50302, E711) -> [V7](#v7) -- exact (2026-12-12): V7 awk (not System III's) with the WEGA sccsids 1.1 03/11/83 in src/cmd/awk
  (getsval prints a whole number with %.20ld), proctab.o in front of awk.g.o; ccv1 (oldv7), libm, libc-v6 with 15 members
  added, popen 0_3 cut from awk (owner 2026-12-07); relop, assign, instat by OLD_D80 in v1 (a one-bit test without `!`
  too; lint2 chkcompat back to its System III form by it), cgotofn by OLD_D87 (a reserved temporary; host/OLDCC.md D80,
  D87); corpus 9/9 shipped (usage: the *NR of a null pointer fixed under SHIPPED)
- [x] nroff (55202, E711) -> [V7](#v7) -- byte-identical (2026-12-12): not V7 but the nroff of System III (nroff: 1.115) with the WEGA
  sccsids 2.1 07/08/83 in src/cmd/text/roff.d (setret, a printf in main, suftab.o linked as dead data); ccv1m (the passes of
  v1 with the cparse v1m: OLD_D82 the cast of a constant folded by optim only, the HASH of the v_* registers at run time;
  OLD_D83 a string ends at its first null byte), libc-v9 with abs added, crt0 3.2 07/08/83; sjbuf of three words (quirk),
  stdio.h and ctype.h in n1.c and two unused locals in n4.c for the register slots (odd forms); corpus 15/15, shipped 15/15

### todo, no source found (20: not in System III, not in the archive by name)
- [x] SEND (5194, E707) -- exact: written from the binary (send.1: the memory of the P8000 emulator as an s.out file) in src/cmd/comm.d (the WEGA-Kommunikationspaket, COMM in Dienstprogramme A ch. 4; a binary of Zilog, ZEUS 3.21 the same but for the SCCS trailer): SEND.c 1.2 07/23/82 and a second module without an SCCS line (getch.c: `call` from SEND.c, its two buffers behind the strings of SEND.c), ccv0 (oldv7; substr, getn: an unreferenced label, S-REG-RELOAD), libc-v1; corpus 14/14, shipped 14/14 (2026-12-07)
- [x] dfilter (8116, E707) -- exact: written from the binary in src/cmd/dfilter.c, the names from its symbol table (not stripped); the shipped cc without -O, linked as cc -o (ld -X drops the section names of the PLZ/ASM members) with an older /lib/crt0.o (crt0.list: kind old); the PID of the scratch object (cc.1315.o) and the malloc stamp of its older libc.a ("WEGA2 187") patched in as for putud (owner 2026-12-07); main: an unused first local, a continue, goto into an else; corpus 8/8, shipped 8/8 (2026-12-07)
- [x] LOAD (8130, E707) -- exact: a binary of Zilog (ZEUS 3.21 the same but for the SCCS lines and "Z8000", which WEGA blanked or changed), written from the binary in src/cmd/comm.d beside SEND: LOAD.c (1.3 11/18/83 in ZEUS), the shipped cc, libc.a; crt0 of kind blank (crt0list.py, mkcrt0.sh); the blanked sccsid of malloc.c patched into the linked program (dd, as putud; not in make shipped, owner 2026-12-07); puthex: a label in the if (S-REG-RELOAD), cksum, dsum: register parameters and an unused local (S-REG-VARS, S-FRAME-SIZE); corpus 14/14, shipped 14/14 (2026-12-07)
- [x] objhdr (8246, E707) -- exact: a binary of Zilog (objhdr.c 1.5 11/18/83; ZEUS 3.21 has a later build of it), written from the binary in src/cmd/objhdr.c; ccvm, the shipped libc.a; basename: the register parameter as the result, lookup: the -1 first, the flag word assigned in the printf (S-REG-VARS, S-EXPR-ORDER); corpus 10/10, shipped 10/10 (2026-12-07)
- [x] objsu (9710, E707) -- exact (2026-12-08, ccv1p: the popt of v1r): a binary of Zilog (objsu.c 1.3 03/25/83, ZEUS 3.21 the same), written from the binary in src/cmd/objsu.c; ccv1 (oldv7), libc-v9 with goodmagic 0_1 added (owner 2026-12-07); 6 of 7 functions exact, the libc part exact; open: longsym, popt moves the block behind the read check (S-POPT-MOVE, findings.json); corpus 6/6, shipped 6/6 (2026-12-07)
- [x] objdu (10212, E707) -- exact: a binary of Zilog (objdu.c 1.3 11/18/83, ZEUS 3.21 the same), written from the binary in src/cmd/objdu.c; ccvm, the shipped libc.a; the offsets assigned in the arguments of dump, w & 0177777 in the printf (S-EXPR-ORDER); corpus 13/13, shipped 13/13 (2026-12-07)
- [x] sprof (10774, E707) -- exact (2026-12-09, as prof): a binary of Zilog (sprof.c 2.1 11/01/82, ZEUS 3.21 the same), prof.c for the mon.out of segmon(3) (src/cmd/sprof.c, derived from our prof.c; not an ifdef of it: its own SCCS file, no -v, long segmented values, a table of segment buffers); ccv0p as prof, libc-v11 (owner 2026-12-08: 5 members added, doprnt 0_7 with its ret; the libc part exact); corpus 10/10 with a mon.out made by hand (the emulator has no segmon), shipped 10/10 (2026-12-07)
- [x] mmchek (14508, E711) -- exact: System III cmd/text/mmchek (chekl.l, chekmain.c with the WEGA sccsid 1.1 08/19/83) in src/cmd/text/mmchek; lex, the shipped cc, libl, libc-v8, split I/D; corpus 21/21, shipped 21/21 (2026-12-07)
- [x] flow (16192, E707) -- exact: a binary of Zilog (flow.c 2.3 11/18/83; ZEUS 3.21 has 2.4), no source known: written from the binary in src/cmd/flow.c; ccvm, the shipped libc.a; the register slots of tmprm and mktrace by the unused headers <sys/types.h>, <sys/stat.h> and the static of mktrace behind its register locals (OLDCC_REGSLOTS.md); corpus 18/18 (PID of the cpp temp name masked), shipped 18/18 (2026-12-07)
- [x] zmprint (16796, E711) -- byte-identical (2026-12-09; code and data since 2026-12-08 by OLD_D2PT in v0; the symbol table by `long time(); char *ctime(); int atou(), ttyslot(), ungetc();` in front of phelp (with D85 of v0, 2026-12-12) and the members of libc-v1 by v0, v0p and the assembler sources with -H, doprnt 0_3 with `.extern __fltuse`): no source known (no SCCS lines), written from the binary in src/cmd/zmenu/zmprint.c beside zmenu.c (a sibling: menopn, atou, getmen as there), the names from its symbol table; ccv0 -:a-H, oldv7 stdio, split I/D, libc-v1 (no curses); crt0.o of kind old, symcut; the names of the symbol table and their order as the original (G7); corpus 9/9, shipped 9/9 (2026-12-07; under SHIPPED ap[2] = 0)
- [x] str (18082, E707) -- exact: a binary of Zilog (str.c 1.3, getfield.c 1.1, 09/12/83), no source known: written from the binary in src/cmd/problems (beside the files of /usr/lib/problems); the shipped cc, libc-v12, stripped; byte-identical, corpus 6/6, shipped 6/6 (2026-12-07; fixed time and process numbers)
- [x] sact (19352, E707) -- exact: a link of unget (src/cmd/sccs)
- [x] vnews (22772, E707) -- exact (2026-12-08: libscreen-v1 wsavescrn by the v0 switch OLD_D2WS, owner: the copy of the window takes r6 for scrn->_y[i]): vnews.c 1.2 07/26/82, no source known: written from the binary in src/cmd/screen/vnews.c (news.c of System III for read_dir, print_item; sorted by name); ccv0 -:a-H, oldv7 stdio, stripped; owner 2026-12-08 allowed the old library: src/lib/oldscreen makes libscreen-v1.a from the sources of src/lib/libscreen by ccv0 (wsavescrn by OLD_D2WS); libcurses-v1 gained overwrite.o (written from the binary, behind newwin.o; zmenu does not pull it); libc-v1: umask.o behind stat.o, strncmp.o before strcpy.o (no other user of libc-v1 has both; zmenu, zmprint unchanged); corpus 15/15, shipped 15/15 (2 with fixed: the cursor motion of the 4.2BSD curses)
- [x] cdc (25488, E707) -- exact: a link of rmchg (src/cmd/sccs)
- [x] vls (25886, E707) -- exact (2026-12-08: libscreen-v1 wsavescrn as vnews by OLD_D2WS; getwd by OLD_D66 narrowed (not for an argument): the copy of the struct argument of cat takes r1): vls.c 1.2 07/26/82, no source known: written from the binary in src/cmd/screen/vls.c (4BSD ucbls.c, V7 ls.c pmode/select, V7 pwd.c getwd/cat); ccv0 -:a-H, oldv7 stdio, stripped; the names of the globals are guesses chosen for the order of the bss by the hash of the PLZ as (host/recon/asorder.py): savex, savey, intty, dirname, firstdir and two unused struct sgttyb sgsave, ttystate; libscreen-v1, libcurses-v1, libc-v1 as vnews; corpus 17/17, shipped 17/17 (machine: console)
- [x] xq (27214, E711) -- byte-identical (2026-12-08): xq.c 2.1 11/18/83, no source known: written from the binary in src/cmd/queuer/xq.c (main, parseopt, devstat, qstat, opendest; the names guessed); ccvq, split I/D, the shipped libc (-lc); the modules acfdigest, summary, icom, misc of dqueuer with their stamps of 11/18/83 under -DNQXQ (objects in xqmod/; summary.c: "wega Printer Spooler"); install 4751; corpus 9/9, shipped 9/9: the cases start the original dqueuer (its child stays behind, the runner ends it), requests by the original nq; the exit status is not compared (main ends without exit); not measured: the locks between processes (increment 175)
- [x] nq (28762, E711) -- byte-identical (2026-12-08): nq.c 2.6 11/18/83, no source known: written from the binary in src/cmd/queuer/nq.c (main, parseopt, onintr, mkcopy, copy, stdinreq; the names guessed); ccvq, split I/D, the shipped libc (-lc); the modules acfdigest, icom, misc of xqmod/ (-DNQXQ) as xq; queuer.h: rq_xb4 is the working directory of 130 bytes; install 4751, lpr a hard link; corpus 14/14, shipped 14/14: the cases start the original dqueuer, the requests are shown by the original xq and the request files (the working directory in them masked: a directory of the host); not measured: the locks between processes (increment 175)
- [x] zmenu (28998, E711) -- byte-identical (2026-12-09: the symbol table by the forward declarations without ctime, the members of libc-v1 and libtermlib-v1 with -H, cr_put.c of libcurses-v1 with the two tests of plod as two ifs): no source known (no SCCS lines), written from the binary in src/cmd/zmenu (beside mkmenu.sh), the names from the symbol table the original keeps; ccv0 -:a-H, the curses of 4BSD/4.1BSD as libcurses-v1.a (src/lib/oldcurses, new), libtermlib-v1, libc-v1 (getlogin 0_2, ttyslot 0_2 of V7, strncat 0_2 added, ttyname and ctype_ moved); linked -X with crt0.o (kind old), the names cut by symcut; image and every symbol entry as the original, the order of the entries open; corpus 16/16, shipped 16/16 (2026-12-07; under SHIPPED: ap[2] = 0 in zmenu, _sprintw of libcurses with `char *` arguments)
- [x] bcheck (33048, E707) -- exact (2026-12-08: the magic of chkdict as isopen of libcisam, tstbit `n & ~0xfff8`, and three frames bincmp had masked: check, chkdict, chkindex): the C-ISAM B-tree checker 1.00 of Informix (no SCCS lines, crt0 3.1 03/06/83), ccv1p (2026-12-08), no source known: written from the binary in src/cmd/bcheck.c; ccv1, the shipped libcisam (identical from 0x1660), libc-v9 (lkdata, unlk added); corpus 9/9 (C-ISAM files made by compare/bcheck/data/mkisam.c and damaged copies), shipped 9/9 (2026-12-07)

### Templates in the unix-history-archive (~/git/unix-history-archive), by system

Best guess from a search by name only (nothing compiled, nothing compared; a template may miss or differ). Grouped by the
system chosen as the first try; "also" lists the other systems of the period (V6 to 4.2BSD, PWB1, 2.11BSD) that have a
source of the name and could hit as well (the dates of the original decide, host/OLDCC_DATES.md). Not considered: 4.3BSD and
later, Net2, SunOS, NetBSD (too new). Paths are below the archive directory of the system.

#### V7
Below V7/usr/src/cmd.
- at: at.c; also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- awk: awk (directory); also V7M, V7addenda, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- sed: sed (directory); also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- look: look.c; also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- quot: quot.c; also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD (usr/src/etc), 2.11BSD
- eqn: eqn (directory); also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, PWB1 (type/eqn), 2.11BSD
- neqn: neqn (directory); also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, PWB1 (sys/source/s7/neqn), 2.11BSD
- tbl: tbl (directory); also V6, V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, PWB1 (sys/source/s7/tbl), 2.11BSD
- troff: troff (directory: t*.c troff, n*.c nroff); also V7M, 32V, 2.9BSD, 3BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- troffv7: the same directory (the name suggests the V7 troff); also the systems of troff
- nroffv7: the same directory (n*.c); also the systems of troff
- nroff: the same directory (n*.c; the size 55202 against nroffv7 39066 points to a later version); also 4.2BSD (usr.bin/nroff), 2.11BSD, and the systems of troff

#### 3BSD
Below 3BSD/usr/src/cmd.
- apropos: apropos.c; also 2BSD (src/apropos.c), 4BSD and 4.1cBSD (apropos.sh, a shell script)
- getNAME: getNAME.c; also 2BSD, 2.9BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- head: head.c; also 1BSD, 2BSD, 2.9BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- script: script.c; also 2.9BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- strings: strings.c; also 2BSD, 2.9BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- users: users.c; also 2.9BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD
- ctags: ctags.c; also 2BSD (ctags.sh), 2.9BSD, 4BSD, 4.1cBSD, 4.2BSD, 2.11BSD

#### 2BSD
Below 2BSD/src.
- daytime: daytime.c; also 2.9BSD (usr/src/ucb/daytime.c)
- whoami: whoami.c; also 1BSD, 2.9BSD (usr/src/ucb/whoami.c), 4.2BSD (usr/src/ucb/whoami.c), 2.11BSD; 4BSD and 4.1cBSD matched by name only (not looked at); in 3BSD only the whoami of pi and pxp

#### 4.1cBSD
- whois: usr/src/ucb/netser/misc/whois.c; also 2.9BSD (usr/net/local/whois.c), 4.2BSD (usr/src/ucb/whois.c), 2.11BSD

#### 4.2BSD
- talk: usr/src/ucb/talk (talk.c); also 2.11BSD; the WEGA talk is V7 write (usr/src/cmd/write.c) with a handshake, not this one

#### PWB1
Below PWB1/sys/source/sccs4/cmd.
- rmdel: rmdel.c (an older SCCS than that of System III; PWB1 has no cdc.c); rmdel here is a copy of cdc, so this is at most a hint for cdc

## The partial programs: groups and order (2026-12-08)

The 23 partial entries of the list, grouped by what is open (the entries themselves keep the details). Worked on in
this order: the cheap and the decisions first, then the groups where one finding helps several programs, the big
ones last. The goal of every program is exact (owner 2026-12-08: "stays partial" was only a state on the way); a group
is ticked when every program in it is exact.
Rules as in 161: source forms first (at most about 6 attempts a block), no compiler switch without the owner.

- [x] G1 the library (done 2026-12-08: error exact; the library parts of yacc and sprof exact, the rest of them in G5
  and G4; no reconstruction work left in the open part; per program: another library that fits first,
  `host/recon/libc.py place`/`groups` and LIBC_MEMBERS.md, then the alternatives for the owner):
  - error: done, exact (owner 2026-12-08). The conflict was not real: init calls strchr (as System III; our init.c had
    index, equal with the addresses masked), strchr of libc-v9 lies behind strlen as in ct of the same day; init links
    libc-v9 unchanged, libc-v16 (error, labelit, more of 02/83..03/83) has index behind stty. Dropped on the way: init to
    libc-v9 with index moved (login, csh, nroff, ld), to libc-v6 (cp, mv, chmog: strrchr).
  - yacc (measured 2026-12-08): malloc 0_4 is in no slibc (v9 shipped, v11 0_2 for cas, v12 0_3 for gopt); every other
    member of yacc is that of slibc-v11. Done (owner 2026-12-08): slibc-v13 = slibc-v11 with malloc 0_4; the libc part is
    exact, 13 bytes left (G5) and the header (c).
  - sprof (measured 2026-12-08): libc-v11 (the libc of the 11/01/82 programs apropos, at, getNAME ...; sprof.c is
    11/01/82) has every member but fltioc 0_5, atof, ecvt 0_1, pow10 0_1, qsort 0_4 (no collision). With them added and
    doprnt 0_7 with its final ret (the cut of 2026-11-03 gave that ret to the four-stub ffltioc 0_1; sprof links no
    ffltioc and has the ret: doprnt 0_7 + the shipped ffltioc are the same bytes for v2, v11, v17, v18) the libc part of
    sprof is exact; its own code keeps the EPU places of G4. Done (owner 2026-12-08): libc-v11 extended, doprnt 0_7 with
    its ret, the shipped ffltioc in v2, v11, v17, v18 (ffltioc/0_1 removed); sprof links libc-v11.
- [x] G2 popt layout (the code is right, popt places or inverts a block): prs and objsu exact (2026-12-08: the popt of
  v1r, driver ccv1p, owner; poptrace.sh measured OLD_D20 of the popt of v1); quot exact (2026-12-08: a source form);
  man exact (2026-12-08: found = 1 in each case; before: Measured 2026-12-08: man does not change with any popt (v0, v1,
  OLD_D20 alone, OLD_D52 alone); in the first iterate codemove moves the block found = 1, step, jump back to the first
  jump to it (the wflag break) and the loop is inverted before xjump has joined the first c = *s++ with the step; the
  original keeps the loop with its test on top (the entry jumps to the step). Way: the raw codgen output by hand
  through the shipped popt (tmp/tmp/g2/man/tryS.sh, a popt with a trace of the inversion: tmp/tmp/g2/pt) until the
  layout of the original comes out, then the source form for that input).
- [x] G3 a few bytes of codgen register choice in one or two functions:
  - [x] zmprint main and m4 yyparse (2026-12-08: the switch index in rr2 by OLD_D2PT in v0; zmprint's symbol order to G7).
  - [x] m4 lookup (2026-12-08: `st:` in front of the first statement, str from its frame home).
  - [x] vnews and vls (2026-12-08: vls getwd by OLD_D66 narrowed, wsavescrn by the new v0 switch OLD_D2WS).
  - [x] bcheck (2026-12-08: chkdict, tstbit; the frames of check, chkdict, chkindex).
  - [x] acctcom (2026-12-09: __getrnge, the stale k in r5, a bug of the original v1l; the new v1l switch OLD_D76 by the owner's exception: one witness, no counter-witness in all originals).
  - [x] neqn (2026-12-08: integral, setsize by narrowed v0 rules).
- [x] G4 floating point (EPU code), done 2026-12-09: prof and sprof (v0p OLD_D63, OLD_D78, OLD_D79, OLD_D22 forgets the
  register of a compare); units (OLD_D62, OLD_D69, OLD_D77 in v1l; init's frame).
- [x] G5 sccv1 scratch registers, done 2026-12-09: yacc setup and hideprod by OLD_D80 of sccv1; the code
  of yacc is byte-identical; the header (segment 1 padded to 256) by sldo with OLD_SLDP.
- [x] G6 ccvm frame words, done 2026-12-09: whois byte-identical by the count of cparse entries in front of each
  function; the twelve externs in front of update stay an odd form (increment 171). The register slots of ccvm in
  nroff (G8) are the same compiler.
- [x] G7 the order of names (symbol table, commons, the PLZ hash; increment 172): sdiff (done 2026-12-09: EXT, FOR in
  the table of the old cas), zmenu and zmprint (done 2026-12-09: labels and -H of the library members), troff (done 2026-12-12: v0 OLD_D85, ~L without a slot, a name in slot 1861; fitted), neqn and eqn (done 2026-12-12:
  bss.c gone, -H); quot done (2026-12-08: an unreferenced int behind nfiles). Worked on with 172; the code of these programs is not touched by it.
- [x] G8 big, many clusters (register choices of codgen; phase B, owner): eqn (done 2026-12-09; funny, setsize 2026-12-08),
  awk (done 2026-12-12: v1 OLD_D80, OLD_D87), troff (done 2026-12-12: v0 D2U, D5A, D2M, D3K2, D84; the commons by G7), nroff (done 2026-12-12: ccv1m). The
  smaller first; what G3 finds is tried here.

## Decisions

- superseded (2026-12-08: exact is the goal, G1), error: no libc of its own (owner 2026-12-06): error stays partial on libc-v16 (index behind strlen as
  init needs it; error's original has it in front of strcat).
- done (2026-12-08, the owner's night rules: existing switches), units: v1l (the compiler of its day, lex) with OLD_D62 and OLD_D69 of v1j makes main, convr, init
  exact (measured one by one in a copy of the codgen; compare/units/SWITCH_CANDIDATES.md, OLDCC_LOG.md). Taken into v1l.
  getflt (2026-12-09): the new v1l switch OLD_D77 (the float need orders a float operator).
- open (2026-12-05), yacc: (a) the library: a new slibc-vN = slibc-v11 with malloc 0_4 (cut from yacc) in place of
  malloc 0_2 (cas needs 0_2): owner. (c) the rounding of segment 1 in the header: not found yet.

- done (2026-12-05), spellout: getopt 0_2, fputc 0_2, fputs 0_1 moved in front of rdwr 0_3 in libc-v1 (readsym < rdwr <
  system < fopen of ranlib and atrun kept; LIBC_MEMBERS.md); every user of libc-v1 unchanged.
- done (2026-12-05), code: OLD_D66 moved into v0 (owner); in the block of v0 and v0a only (v0p loses 2 cparse functions).
- done (2026-12-05), xstr: the original links fgets 0_2 right behind freopen (in front of fseek); ex2.13preserve needs
  fgets behind getpwent. Both fit when fseek and ftell move behind fgets (freopen, getpwuid, getpwent, popen, fgets,
  fseek, ftell): libc.py groups -u over all v11 users. ex2.13preserve was missing from LIBC_MEMBERS.md (coverage.py
  found no source for the helpers of src/cmd/ex; fixed with the usr/lib/term tables), so the conflict looked real.

## Not part of it

PLZ: increment 170.

## Log

- 2026-12-12: done: every entry ticked (awk last, b19c2612); COVERAGE: usr/bin all exact except the PLZ files
  plz, plzcg, plzsys, uimage (170); checkall -b ALL OK (1183 identical).

- 2026-12-05: reset, line, tabs, cut (exact by the owner): findings.json (names from nm, status exact), progcfg.py
  (OWN_LIM, CC), corpus (tests.txt; identical against the build and the shipped build), SYSIII.md, quirks in KNOWLEDGE.md.
  checkall of the batch still to run.
- 2026-12-05: checkall b169 (xstr, units, news, cref, yacc, reset, line, tabs, cut): three findings, none of the build:
  tmpclash took the second step of a news case (.news_time written again after the first step ended) for a clash
  (fixed: a creat over a file of a finished tree is no clash); cref's status is the low byte of an address (exit()
  without a value) and moves in the shipped build (RC_UNDEFINED); uucp writes the wall clock into LOGFILE (machine:
  time fixed). paste: own code 5 bytes open, then exact by OLD_D5A in v0 (owner), corpus 20/20.
- 2026-12-05: checkall b169b (tty, xargs, getopt, cal, pcat; libc-v1, libc-v4): two findings, none of the build: the corpus
  of xargs compares the garbage of ermsg (the frame behind its first string), which moves in the shipped build (cut by
  after_step of compare/xargs/corpus.py); "z8k-emu tests" failed because checkall.sh was edited during the run (bash
  reads the script lazily; the tests pass).
- 2026-12-05: checkall b169c failed in make cmds at hyphen only: the run copied the working tree while hyphen was half
  done (putchar not yet in libc-v4); run again on the committed state.
- 2026-12-05: checkall b169d (up to pwck): one finding, of the corpus: the case new-table of spellin piped ls -l and od
  into cut, grep and head (the status of the pipe and the date of ls are not stable); now single steps. Everything else ok.
- done (2026-12-05), codgen: arrays of arrays (banner, cb, join): OLD_D5G in v0 (also behind a pointer), OLD_D5GR new (v0,
  v0a: the row first), OLD_D2M for a factor loaded through an even index register
  (OLDCC.md, OLDCC_LOG.md); SYMPTOMS S-EXPR-ORDER remedy 2: no bent forms for an array of arrays.

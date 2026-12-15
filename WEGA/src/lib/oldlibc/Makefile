# oldlibc: the libraries libc-vN.a of the time of the old programs, in ..
#
# Each original program was linked from a libc of its time. Their modules are here in the versions the originals hold:
# NAME/0_n, from C with the compiler of the rule (a source of ../libc or NAME/...) or, where a compiler or a source is still
# missing, from NAME/0_n.s; the other members are those of ../libc. The order of a library is the order of the members in
# the original programs, ld takes what is referenced. Version numbers of the modules are invented.
#
#   libc-v1.a  dc, ranlib, chmod, env, gets, kill, nohup, pwd, sleep, tail, bc (07/82; mkdir partial; pipe for bc);
#              chkout (getpwuid, getpwent, fgets 0_2, rewind, fdopen 0_2, ctime 0_2, getenv in front of atoi); echo2,
#              printenv, whereis (07/82); link, unlink, sync (07/82; before libc-v6 and the shipped libc.a): fakcu
#              behind cuexit added (the _cleanup of exit without stdio; the other users take flsbuf's first and stay
#              identical; owner 2026-11-30); spellprog /usr/lib/spell (07/82): tolower 0_2 alone in place of toupper
#              0_1, which no other user calls (owner 2026-12-01); makekey (07/82): crypt 0_2 behind cuexit (cut from
#              makekey as .s; no other v1 user links crypt; 2026-12-02); atrun /usr/lib/atrun (07/82, open): scanf 0_3
#              and doscan 0_5 (both ccv0) in front of printf, nice in front of open, setgid in front of setuid (no other
#              v1 user links them; doscan 0_5 not exact in innum, phase B; 2026-12-02); line /usr/bin/line (07/82); tabs
#              /usr/bin/tabs (07/82): ttyname 0_3 (ccv0p) behind getenv, fakcu moved behind it (2026-12-05; the other
#              users: checkall of the batch); cut /usr/bin/cut (07/82): fgetc 0_1 (ccv0) in front of fopen (2026-12-05);
#              paste /usr/bin/paste (07/82): fputs 0_1 in front of fopen (the other users unchanged, measured
#              2026-12-05); tty /usr/bin/tty (07/82, as it is); getopt /usr/bin/getopt (07/82): getopt 0_2 (libc's
#              getopt.c with an unreferenced label in front of the first statement, ccv0, oldv7; also in mesg and
#              deroff) and fputc 0_2 (ccv0, oldv7) in front of fputs (no other user links them; every user of libc-v1
#              unchanged, measured 2026-12-05); cal /usr/bin/cal (07/82, as it is); pcat /usr/bin/pcat (07/82, ccv0p, as
#              it is); code /usr/bin/code (07/82, as it is); wc /usr/bin/wc (07/82, V7 wc.c, as it is); banner
#              /usr/bin/banner (07/82, as it is); unpack /usr/bin/unpack (07/82, ccv0p): utime added behind unlink (no
#              other user links it; every user unchanged, 2026-12-05); mesg /usr/bin/mesg (07/82): strcpy 0_2 moved in
#              front of strchr 0_1, getopt 0_2 built with -:a-H (optarg in front of optopt; getopt unchanged); every
#              user unchanged (2026-12-05); split /usr/bin/split (07/82, as it is); spellin /usr/bin/spellin (07/82, as
#              it is); pwck /usr/bin/pwck (07/82, as it is); spellout /usr/bin/spellout (07/82): getopt 0_2, fputc 0_2,
#              fputs 0_1 moved in front of rdwr 0_3 (fputs < rdwr; readsym < rdwr < system < fopen of ranlib and atrun
#              kept, LIBC_MEMBERS.md; every user unchanged, 2026-12-05); cron (07/82): puts 0_1 behind fputs, setuid
#              behind read added (owner 2026-11-30); echo (08/82): putchar 0_1 in front of freopen added (no other v1
#              user links it; owner 2026-12-03); grpck /usr/bin/grpck (07/82):
#              getpwnam 0_2 (ccv0) in front of getpwent (no other v1 user links it; 2026-12-05); ptx (07/82): calloc
#              0_1 behind length, mktemp 0_2 behind isatty (as in libc-v11; no other v1 user links them; 2026-12-06)
#              pack (07/82, ccv0p): fltioc 0_5 in front (cut from pack: pack.o references __fltuse, as units in
#              libc-v3), atof, ecvt 0_1, pow10 0_1 behind ungetc (no other v1 user links them; 2026-12-06)
#              sdiff (07/82): popen 0_2 in front (behind fltioc 0_5), dup2 behind dup (no other v1 user links them;
#              2026-12-06); prof (07/82): qsort 0_4 behind mktemp (no other v1 user links it; 2026-12-06)
#              deroff (07/82): puts 0_1 behind ffltioc, strchr 0_1 (of getopt 0_2) behind strlen (no v1 user forces the old places;
#              2026-12-06)
#              script (07/82): getpw 0_1 (ccv0) in front of rew, execlp 0_1 (the execlp.s before 2.2) and execvp 0_1
#              in front of ctime, rindex 0_2 (ccv0p) behind index (no other v1 user links getpw, execlp, rindex; nohup
#              and env, the users of execvp, link no ctime; 2026-12-06)
#              zmenu, zmprint (no date, ccv0): getlogin 0_2 (ccv0) behind getenv, ttyslot 0_2 (V7, ccv0) behind sleep, ttyname 0_3 and
#              fakcu moved behind ttyslot (the order of v4, v6, v16; troff has sleep < ttyname, tabs ttyname < fakcu, no
#              user links ttyname or fakcu with atoi), strncat 0_2 (ccv0) behind strcat (no user links it), ctype_ moved behind stty
#              (no member between references __ctype, only goodmagic has data and its user ranlib links no ctype_: the
#              image of every user stays; zmenu's symbol table has it there); owner 2026-12-07
#   libc-v2.a  cpp (12/82), clist
#   libc-v3.a  size (01/83; the members of od added, od not started); lex (01/83: atoi 0_3 (ccv1l) behind cuexit, calloc
#              0_2 behind length); units (01/83, open): fltioc 0_4 in front (cut from units: units.o references
#              __fltuse, so the real fltioc is the first member it takes), ungetc, atof, ecvt 0_2, pow10 0_1, strcpy
#              0_1, ctype_, signal added (no other v3 user links them; 2026-12-05); the places for units: fltioc 0_4 in
#              front, ungetc, atof, ecvt 0_2, pow10 0_1 behind ffltioc, strcpy 0_1 behind stty, ctype_ in front of brk,
#              signal behind read; checkeq (01/83): fgets 0_4 (cut from checkeq: 0_3 with a frame word more, as fltioc 0_4) in front of fopen (no other v3 user links it)
#   libc-v4.a  strip (01/83), su (02/83; the members of passwd too), nice (01/83: fputs 0_2, execvp 0_2, sleep 0_3,
#              setret, index, alarm, nice, pause), time (01/83: fork, times 0_1, wait); ed (01/83: fakcu, strncpy 0_2,
#              chown, dup, pipe, execlp (in front of execvp) added, mktemp in front of setret; checkall unchanged,
#              2026-11-25); tee (01/83, before: the shipped libc.a; the date of v4, measured byte-identical 2026-11-30);
#              lp_nf (01/24/83): ftell 0_3 behind fseek, fdopen 0_3, scanf, doscan 0_1 behind fopen, ungetc behind
#              ffltioc, tolower behind stty added (ftell, fdopen cut from lp_nf as .s; no v4 user links any of them;
#              owner 2026-12-01); fgets in front of fseek and ftell (the order of lp_nf; the pw members of passwd/su
#              stay in front of fgets, fseek in front of rdwr for strip: no user loses; 2026-12-02); xargs
#              /usr/bin/xargs (01/83): fakcu moved behind atoi 0_2 (it was behind sleep 0_3; chroot, devnm, diffh, nice,
#              passwd, regcmp, strip, su, tee, time, chkwhat, lp_nf, ed unchanged, measured 2026-12-05); logname
#              /usr/bin/logname (01/83, libPW in front: logname); hyphen /usr/bin/hyphen (01/83): putchar 0_2 (ccv1,
#              oldv7) added in front (no other user links putchar; all users unchanged, 2026-12-05); the SCCS commands of
#              01/83 (../../cmd/sccs: admin, bdiff, comb, delta, help, prs, rmchg, unget, val): fputs 0_2 moved in front of
#              fseek, rew in front of rdwr, getlogin and perror 0_2 in front of sleep 0_3 (passwd: getlogin < perror); gets 0_1 behind ungetc, abort behind sleep,
#              getgid in front of getpid, kill behind ioctl added (the order from host/LIBC_MEMBERS.md: no v4 user forces
#              another; 2026-12-05)
#              acctcom /usr/bin/acctcom (01/83): getgrnam 0_1, getgrent 0_1 in front of getpwnam, fltioc 0_3 and freopen
#              behind getpwent, atof, ecvt 0_2, pow10 0_1 behind ungetc (no other v4 user links them; 2026-12-06)
#   libc-v5.a  codgen, scodgen, popt, spopt
#   libc-v6.a  rm, mv, cp, ln (05/83 .. 07/83), chgrp, chown, sort, touch (02/83 .. 03/83), uname, test (01/83), tr
#              (05/83), dog (03/83: freopen, setbuf, ttyname 0_2, strcat 0_1, fcntl, fstat); fakcu (for test, which has
#              no stdio); ls (02/83: getgrgid 0_1, getpwuid 0_1, rdwr 0_2, calloc 0_2, qsort 0_1 (V7: one unused local
#              in qs1), strncat 0_1 added, atoi behind getenv); df (04/83: nlist 0_1, strncmp, sync added; before in
#              v9); more (03/83: freopen before fputs, fseek 0_1, ungetc, setret, dup added; ctime before getenv, getenv
#              before perror, sleep before ttyname, creat before execl, _exit before fcntl, fstat behind fork: orders no
#              user forced, measured with host/recon/libc.py place; owner 2026-11-26); mount (03/83: the stub mount
#              behind lseek added; owner 2026-11-30); more moved to libc-v16 (2026-11-30): the members added only for it
#              (fseek 0_1, ungetc, setret, dup) went out again, freopen stays (dog); link, unlink went to libc-v1;
#              icheck (03/11/83, the day of chgrp and chown: atol 0_1 behind atoi, l3 0_2 behind isatty added; the 16
#              other users stay identical; owner 2026-11-30); datem (03/03/83, the day of date and mount: clrerr behind
#              flsbuf added; the other users stay identical; owner 2026-11-30); id (05/05/83): getgid, getegid in
#              front of getuid, geteuid behind it (no other v6 user links them; 2026-12-06); awk (03/11/83, the day of icheck
#              and chown: popen 0_3 (cut from awk), fltioc 0_3 in front of rdwr, fdopen 0_3, scanf, doscan 0_1 behind fopen, ungetc, atof, ecvt,
#              pow10 behind gets, getlogin 0_1 behind getenv, ttyslot 0_1 behind sleep, tolower behind stty, rindex 0_1
#              behind strlen, dup2 behind creat, pipe behind pause added; owner 2026-12-07)
#   libc-v7.a  cparse, scparse, find (10/83); upkeep (11/22/83: system 0_3 (0_1.c), scanf 0_2, doscan 0_4 (0_1.c with
#              the stdio.h of oldv7), clrerr 0_1, calloc 0_3 (0_1.c), mktemp 0_2, qsort 0_3 (0_2 without foo2, owner
#              2026-12-01), tolower 0_2, all ccv0p; abort, access, chown, getpid, unlink; the other users and the old
#              cparse passes stay identical; owner 2026-12-01)
#   libc-v8.a  cc, scc; fsdb (09/83: fseek, ungetc, filbuf, setbuf, ctime 0_1, getenv 0_2, l3 0_2 (ccv1, a new object of
#              oldlibc/l3), setret, read added at the places of the original; cc and scc stay identical; owner
#              2026-11-30); kdb (08/31/83, ccvm as fsdb: perror 0_2 behind abort, errlst 0_2 behind malloc, nlist 0_1
#              behind isatty, strncmp behind strcmp added; cc, scc, fsdb stay identical; owner 2026-11-30)
#   libc-v9.a  ld (07/83); sh (08/83: atol 0_1 (ccv1), fakcu behind it, setret, dup, execve, fcntl, fork, geteuid, pipe,
#              profil, times (the long one of ../libc), wait; owner 2026-11-26; ld and login stay identical); csh
#              (08/83: perror 0_2, errlst 0_2, abort, dup2, _exit, getgid, getuid; owner 2026-11-26); its order
#              conflicts with v6, its versions do not; login (07/83: getpass, getpwnam, getpwent, fgets, fputs 0_2, rew,
#              fopen, setbuf, endopen 0_2, findiop 0_1, execlp, execvp 0_2, getenv 0_2, sleep, ttyname 0_2, atoi 0_2,
#              crypt 0_1, index, strcmp, strlen 0_1, strrchr 0_2, a64l 0_1 and the system calls added; data 0_1 behind
#              findiop). One archive for ld, login and mv is not possible: mv has strrchr in front of strcmp, login
#              behind strlen, ld rindex (the same code) in front of tolower. mv, ld and login have the same crt0
#              (07/26/83 00:05:04: the crt0 of nearly every original says 00:05, made at night, so it gives the day of
#              the link); text (03/83), text_nf (05/83): fseek 0_1, ftell 0_3 behind fgets, fdopen 0_3 behind fopen,
#              ctime 0_1 behind cuexit added (no v9 user links them; owner 2026-12-01); acctcon1: fltioc 0_3 (cut as .s)
#              and freopen behind getpwent, rdwr 0_2 behind rew, atof, ecvt, pow10 behind ungetc, errlst 0_2 behind
#              malloc (2026-12-02; acctcon1 byte-identical with lib/a1.a of ccv1l and WEGA's pnpsplit,
#              src/cmd/acct/lib/pnpsplit2.c); lint1 (05/83): strncat 0_1 behind strcat (no other v9 user links it;
#              2026-12-02); lint2 (05/83) as it is (acctcon1: mknod and csh, the users of perror, stay identical)
#              get /usr/bin/get (07/83, the shipped libPW): fputs 0_2 moved in front of fseek; getpwuid 0_1 in front of
#              getpwent, gets 0_1 in front of filbuf, kill behind ioctl added (no v9 user links them; 2026-12-05)
#              ct /usr/bin/ct (07/83): getgrgid 0_1 and getgrent 0_1 in front of getpwent, strchr behind strlen, getopt 0_1 and fputc 0_1 behind it, setpgrp behind
#              setgid added, gets 0_1 moved in front of ungetc (no v9 user forces that order; 2026-12-06)
#              look /usr/bin/look (04/83): puts 0_2 (puts.c of ../libc by ccv1; 0_1 is ccv0p) behind ffltioc added
#              (no other v9 user links puts; 2026-12-06)
#              ctags /usr/bin/ctags (03/83): system 0_2 behind rdwr 0_2 (in front of fopen) added (no other v9 user
#              links system; 2026-12-06)
#              nroff /usr/bin/nroff (07/83): abs (../libc) behind ttyname 0_2 added (no other v9 user links abs; owner
#              2026-12-07); objsu /usr/bin/objsu (03/83): goodmagic 0_1 in front of swap 0_1 added (no other v9 user links
#              goodmagic; owner 2026-12-07); bcheck /usr/bin/bcheck (03/83): the system calls lkdata behind kill and unlk
#              behind unlink added (no other v9 user links them; owner 2026-12-07: an extension without losers)
#              init /etc/init (07/83; owner 2026-12-08): unchanged (init.c calls strchr, as System III)
#   libc-v10.a write, rmdir (01/05/83); acctdisk, accton (01/04/83): scanf 0_1, doscan 0_3 behind fopen, ungetc 0_2
#              behind ffltioc, ctype_ behind isatty, tolower 0_1 behind stty, strncpy 0_3 in front of strrchr, acct
#              behind access, getuid behind fstat, setuid behind read added; write, rmdir stay byte-identical (owner
#              2026-12-01: extending a library whose users do not lose comes before a new one); the other acct programs
#              of 01/83 (acctwtmp, acctcon2, wtmpfix, fwtmp, acctdusg, acctcms, acctprc2, acctmerg, acctprc1,
#              2026-12-02): the shipped getpwuid, getpwent 0_3, fltioc 0_2, freopen 0_2, fseek 0_4, fgets 0_3, the
#              shipped rew and ftell 0_4 in front of rdwr, the shipped atof, ecvt 0_2, pow10 0_1 behind ungetc, ctime
#              0_4, getenv 0_3, atoi 0_4 behind cuexit, calloc 0_4 behind length, mktemp 0_3 and qsort 0_1 behind
#              isatty, strncmp 0_2 in front of strcpy, strncpy in front of strlen, getpid behind fstat, time behind
#              stat; the fourteen new versions are cut from the originals as .s; acctwtmp, acctcon2, wtmpfix, fwtmp are
#              byte-identical with it (src/lib/oldlibc/README.md); write, rmdir, acctdisk, accton stay byte-identical
#   libc-v11.a cat (10/82), mkstr (11/82), ex (10/82; extended by its 23 members, 2026-11-24); ex2.13preserve (10/82):
#              getpwuid 0_2, getpwent 0_2, popen 0_2 (popen.c by ccv0 -O: the 0_1 of ccv0p reloads a parameter in
#              pclose) in front of fgets 0_2, fdopen 0_2 behind fopen, atoi 0_1 behind perror, chown, dup2 added (no v11
#              user links them; 2026-12-02). ex2.13recover does not fit: it links __callex in front of rdwr
#              (libc.py place; ex links no cuexit, so cuexit < getenv is no conflict, see at below); xstr (11/82): mktemp 0_2 in front of setret,
#              fseek 0_2 and ftell 0_1 behind fgets 0_2 (xstr: freopen < fgets < fseek, ex2.13preserve: getpwent <
#              popen < fgets; libc.py groups -u over all v11 users gives this order; 2026-12-05); ex: its members as in libc-v1, but length 0_3; crypt (10/82):
#              getpass 0_2 (V7's getpass.c, ccv0p) in front, strncpy 0_1 behind stty (no other v11 user links them; cat,
#              mkstr, ex unchanged, xstr as before; 2026-12-05); whatis (11/82): toupper 0_2 (toupper.c alone, ccv0)
#              and tolower 0_2 as two modules in place of toupper 0_1 (toupper and tolower in one): ex calls both, so it
#              takes both in the same order and stays identical (2026-12-05)
#              at (11/82): cuexit moved in front of getenv, ctime 0_2 between them, chmod behind brk (ex links
#              __callex, getenv, sleep and no cuexit, ctime, chmod; the other users link no getenv; 2026-12-06)
#              sprof (11/82): fltioc 0_5 in front of fseek, the shipped atof, ecvt 0_1, pow10 0_1 behind ungetc, qsort
#              0_4 behind isatty (no v11 user links them; libc.py place; owner 2026-12-08)
#              doprnt 0_7 (here, in libc-v2, v17, v18) ends with its ret, the shipped ffltioc behind it: the cut of
#              2026-11-03 had given that ret to a four-stub ffltioc 0_1 (the same bytes for every user that links
#              both; sprof links doprnt 0_7 without ffltioc; 2026-12-08)
#   libc-v12.a chkin (09/83): the shipped libc.a with printf and doprnt 0_4 in their places (ar r); newgrp (09/83), mail
#              (11/83)
#   libc-v13.a dd (12/82): libc-v10 with open 0_1 (two arguments; write and rmdir have the open of three); shut
#              (11/24/82: scanf 0_1, doscan 0_3 (0_3.s: the codgen of v1l with OLD_D1R), ungetc 0_2, setbuf, sleep 0_3,
#              setret, ctype_, tolower 0_1, pause added; endopen 0_6 (0_3.c, the source of the programs of 10/82 ..
#              11/82 (cat, mkstr), by ccv1r) in place of 0_5, which no user of v13 takes; dd stays identical; owner
#              2026-12-01) (acctdisk and accton went to libc-v10 on 2026-12-01, with strncpy 0_3, acct, getuid, setuid)
#   libc-v14.a local (02/84): the shipped libc.a with data 0_2, filbuf 0_5 (both _NFILE 40, src/head/oldnfile40), doscan
#              0_2, printf 0_8, doprnt 0_9, malloc 0_7 in their places (ar r): the members of the libc.a of ZEUS 3.21
#   libc-v15.a stty (12/83): the shipped libc.a with doprnt 0_10 in its place (ar r): the shipped doprnt.c with base =
#              0; val.l = 0; after fpn = 0; (two more locals set to 0, a version after 11/83); no other libc-vN has the
#              members of stty in its versions (printf of the shipped libc.a)
#   libc-v16.a labelit (02/83), more (03/83), error (02/83); until 2026-12-08 init (07/83): libc-v9 with printf, doprnt 0_2 (labelit), freopen and fseek
#              0_1 (more), ctime 0_1, the stubs kill and setpgrp, index and rindex behind strlen, exit before fcntl,
#              ctype_ behind errlst (init); found with host/recon/libc.py groups (the three are compatible; 17 libraries
#              are the lower bound), measured byte-identical for all three; it replaces the libc-v16 of labelit alone
#              and keeps init from a libc-v17 (owner 2026-11-30)
#              error /usr/bin/error (02/83): getpwuid 0_1 behind getpwnam, freopen in front of fgets, rdwr 0_2 behind rew,
#              getlogin 0_1 behind getenv, ttyslot 0_1 behind sleep, qsort 0_1 behind mktemp (init, labelit, more unchanged;
#              2026-12-06); index behind stty, in front of strcat (error; labelit and more link no index): init, which
#              seemed to need it behind strlen, calls strchr (as System III) and links libc-v9 (owner 2026-12-08)
#   libc-v17.a lp, lp_ban (11/22/82): libc-v7 with fdopen 0_2, doprnt 0_7, endopen 0_3, the shipped ffltioc in place of the v7
#              members, ctime 0_3 (cut from lp as .s: the size of ctime/0_1.c by ccv0, other code) behind cuexit,
#              strncpy 0_1 behind strcpy; every library of the time has a user that would lose (libc-v11: cat, mkstr,
#              echo), so a new one (owner 2026-12-01)
#   libc-v18.a ex2.13recover (10/82): the members of its libc part only, cuexit < ctime 0_2 < getenv, qsort 0_4 (qsort
#              0_1.c by ccv0 -O; the registers of the parameters as in the original) behind isatty. No other library
#              takes it: libc-v11 has __callex behind findiop, libc-v1 has tolower 0_2 alone (atrun, spell; ex has toupper
#              0_1 with tolower) and cuexit < getenv (six users); measured with host/recon/libc.py place and by linking
#              ex with v1 (_tolower multiply defined; 2026-12-04)
#   libc-v19.a the libc of the PLZ programs (Zilog, 11/81 and 12/81; uimage, plz): only the members of their libc parts, as libc-v1.a
#              but perror 0_3 behind cuexit and brk behind read (both programs; the place of an older member sbrk.o), and
#              length 0_5 (i<=256); fakcu (an empty __cleanup for programs without stdio) behind perror, for plzsys.
#   libc-v20.a the libc of /bin/as (Zilog, 05/82): libc-v19.a with length 0_2 (i<=512) and execve between creat and getpid
#              (owner 2026-12-13: two libraries, as one archive holds one length); also plzcg with its passes (Zilog,
#              11/81): ctime 0_5, ftime and time for plzcg3 (owner 2026-12-15).
#              No other library takes them: brk moved in libc-v1.a breaks 66 of its users (checkall -b), every other
#              libc-vN collides (host/recon/libc.py place; owner 2026-12-12)
#   make        (needs ../libc made, and ccv1, ccv0, ccv0p)
#   make clean

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas
# the symbol order of the PLZ assembler (-H of the old cas, OLDCC.md D17) for the members by v0 and v0p and the assembler
# sources: their objects list their symbols as those of the original (zmenu, zmprint keep their symbol tables;
# 2026-12-09). The .s by the old cas through ccv0 (it writes NAME.o of NAME.s, the -o of the rules is the same name);
# the code is that of cas.
PLZ = -:a-H
CASH = $(CCV0) $(PLZ) -c
AR = ar

LIBS = ../libc-v1.a ../libc-v2.a ../libc-v3.a ../libc-v4.a ../libc-v5.a ../libc-v6.a ../libc-v7.a ../libc-v8.a ../libc-v9.a ../libc-v10.a ../libc-v11.a ../libc-v12.a ../libc-v13.a ../libc-v14.a ../libc-v15.a ../libc-v16.a ../libc-v17.a ../libc-v18.a ../libc-v19.a ../libc-v20.a

all: $(LIBS)

LIBv1 = fltioc/0_5.o popen/0_2.o putchar/0_1.o freopen/0_1.o getpwuid/0_2.o getpwnam/0_2.o getpwent/0_2.o fgets/0_2.o fseek/0_2.o ftell/0_1.o getpw/0_1.o rew/0_1.o readsym/0_1.o getopt/0_2.o fputc/0_2.o fputs/0_1.o rdwr/0_3.o system/0_1.o fgetc/0_1.o fopen/0_1.o fdopen/0_2.o scanf/0_3.o doscan/0_5.o printf/0_3.o doprnt/0_3.o \
	 ../libc/build/nonseg/ffltioc.o puts/0_1.o ungetc/0_1.o ../libc/build/nonseg/atof.o ecvt/0_1.o pow10/0_1.o gets/0_2.o filbuf/0_3.o setbuf/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o \
	 ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o crypt/0_2.o ../libc/build/nonseg/abort.o execlp/0_1.o execvp/0_1.o ctime/0_2.o \
	 abs/0_1.o getenv/0_1.o getlogin/0_2.o sleep/0_1.o ttyslot/0_2.o ttyname/0_3.o ../libc/build/nonseg/fakcu.o atoi/0_1.o atol/0_2.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_2.o calloc/0_1.o malloc/0_3.o errlst/0_2.o isatty/0_1.o mktemp/0_2.o qsort/0_4.o \
	 l3/0_1.o  ../libc/build/nonseg/setret.o stty/0_1.o ../libc/build/nonseg/ctype_.o swab/0_1.o tolower/0_2.o index/0_1.o rindex/0_2.o strcat/0_2.o strncat/0_2.o strcmp/0_1.o strncmp/0_1.o strcpy/0_2.o strncpy/0_1.o strlen/0_2.o strchr/0_1.o \
	 goodmagic/0_2.o swap/0_2.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o \
	 ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o \
	 ../libc/build/nonseg/execv.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o \
	 ../libc/build/nonseg/getgid.o ../libc/build/nonseg/getuid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/kill.o \
	 ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/mknod.o ../libc/build/nonseg/nice.o open/0_1.o \
	 ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setgid.o ../libc/build/nonseg/setuid.o ../libc/build/nonseg/sync.o ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/umask.o \
	 ../libc/build/nonseg/time.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/utime.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o \
	 ../libc/build/nonseg/cerror.o
# ccv0 ccv0p; for vnews (src/cmd/screen): umask.o behind stat.o, strncmp.o before strcpy.o (no other user has both)
../libc-v1.a: objs
	sh mklib.sh $@ $(AR) $(LIBv1)

LIBv2 = fputs/0_1.o fopen/0_1.o printf/0_5.o doprnt/0_7.o ../libc/build/nonseg/ffltioc.o filbuf/0_3.o setbuf/0_1.o data/0_1.o flsbuf/0_2.o \
	 endopen/0_3.o findiop/0_2.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o atoi/0_1.o cnvt/0_2.o ../libc/build/nonseg/decimal.o \
	 length/0_3.o malloc/0_3.o isatty/0_2.o stty/0_3.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strncpy/0_1.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o \
	 open/0_1.o ../libc/build/nonseg/read.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0p
../libc-v2.a: objs
	sh mklib.sh $@ $(AR) $(LIBv2)

LIBv3 = fltioc/0_4.o ../libc/build/nonseg/freopen.o fseek/0_3.o rdwr/0_1.o fgets/0_4.o ../libc/build/nonseg/fopen.o printf/0_1.o doprnt/0_1.o ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/atof.o ecvt/0_2.o pow10/0_1.o filbuf/0_1.o flsbuf/0_1.o \
	 endopen/0_1.o findiop/0_1.o ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o atoi/0_3.o cnvt/0_1.o \
	 ../libc/build/nonseg/decimal.o length/0_1.o calloc/0_2.o malloc/0_1.o ../libc/build/nonseg/isatty.o ../libc/build/nonseg/stty.o strcpy/0_1.o ../libc/build/nonseg/strcmp.o \
	 ../libc/build/nonseg/swab.o goodmagic/0_1.o swap/0_1.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o \
	 ../libc/build/nonseg/creat.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/open.o ../libc/build/nonseg/read.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv1 ccv1l
../libc-v3.a: objs
	sh mklib.sh $@ $(AR) $(LIBv3)

LIBv4 = putchar/0_2.o cuserid/0_1.o getpass/0_1.o putpwent/0_1.o getgrnam/0_1.o getgrent/0_1.o getpwnam/0_1.o getpwuid/0_1.o getpwent/0_1.o fltioc/0_3.o ../libc/build/nonseg/freopen.o \
	 fgets/0_1.o fputs/0_2.o fseek/0_1.o ftell/0_3.o ../libc/build/nonseg/rew.o rdwr/0_2.o ../libc/build/nonseg/fopen.o fdopen/0_3.o ../libc/build/nonseg/scanf.o doscan/0_1.o printf/0_2.o doprnt/0_2.o \
	 ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/atof.o ecvt/0_2.o pow10/0_1.o gets/0_1.o filbuf/0_2.o ../libc/build/nonseg/setbuf.o flsbuf/0_1.o endopen/0_2.o findiop/0_1.o \
	 ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ../libc/build/nonseg/execlp.o execvp/0_2.o ctime/0_1.o getenv/0_2.o getlogin/0_1.o perror/0_2.o sleep/0_3.o ../libc/build/nonseg/abort.o \
	 ttyslot/0_1.o ttyname/0_2.o atoi/0_2.o ../libc/build/nonseg/fakcu.o cnvt/0_1.o ../libc/build/nonseg/decimal.o \
	 length/0_1.o crypt/0_1.o malloc/0_2.o errlst/0_2.o ../libc/build/nonseg/isatty.o mktemp/0_1.o ../libc/build/nonseg/setret.o \
	 ../libc/build/nonseg/stty.o ../libc/build/nonseg/tolower.o ../libc/build/nonseg/index.o ../libc/build/nonseg/swab.o strcat/0_1.o ../libc/build/nonseg/strcmp.o \
	 ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o goodmagic/0_1.o swap/0_1.o strlen/0_1.o rindex/0_1.o a64l/0_1.o l64a/0_1.o \
	 ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chroot.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/execl.o \
	 ../libc/build/nonseg/execv.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getgid.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/getuid.o \
	 ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/kill.o ../libc/build/nonseg/lkdata.o ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/nice.o \
	 ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setgid.o ../libc/build/nonseg/setuid.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/time.o times/0_1.o ../libc/build/nonseg/umask.o \
	 ../libc/build/nonseg/unlink.o ../libc/build/nonseg/unlk.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv1
../libc-v4.a: objs
	sh mklib.sh $@ $(AR) $(LIBv4)

LIBv5 = freopen/0_1.o fseek/0_2.o ftell/0_2.o rdwr/0_3.o fopen/0_1.o printf/0_5.o doprnt/0_5.o \
	 ../libc/build/nonseg/ffltioc.o getw/0_1.o ungetc/0_1.o filbuf/0_3.o setbuf/0_1.o flsbuf/0_2.o endopen/0_4.o \
	 findiop/0_2.o ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o perror/0_1.o atoi/0_1.o \
	 cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o malloc/0_3.o errlst/0_1.o isatty/0_2.o stty/0_3.o \
	 ../libc/build/nonseg/ctype_.o strrchr/0_1.o strcat/0_2.o strncmp/0_1.o strcpy/0_2.o strlen/0_2.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o \
	 ../libc/build/nonseg/open.o ../libc/build/nonseg/read.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0p
../libc-v5.a: objs
	sh mklib.sh $@ $(AR) $(LIBv5)

LIBv6 = system/0_2.o getgrnam/0_1.o getgrgid/0_1.o getgrent/0_1.o getpwuid/0_1.o getpwnam/0_1.o getpwent/0_1.o fgets/0_1.o ../libc/build/nonseg/rew.o popen/0_3.o fltioc/0_3.o rdwr/0_2.o \
	 getopt/0_1.o fputc/0_1.o ../libc/build/nonseg/freopen.o fputs/0_2.o ../libc/build/nonseg/fopen.o fdopen/0_3.o ../libc/build/nonseg/scanf.o doscan/0_1.o printf/0_6.o doprnt/0_6.o \
	 ../libc/build/nonseg/ffltioc.o gets/0_1.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/atof.o ../libc/build/nonseg/ecvt.o ../libc/build/nonseg/pow10.o filbuf/0_2.o ../libc/build/nonseg/setbuf.o flsbuf/0_1.o ../libc/build/nonseg/clrerr.o endopen/0_2.o findiop/0_1.o \
	 ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_1.o getenv/0_2.o getlogin/0_1.o perror/0_2.o \
	 ../libc/build/nonseg/sleep.o ttyslot/0_1.o ttyname/0_2.o atoi/0_2.o atol/0_1.o cnvt/0_1.o ../libc/build/nonseg/decimal.o \
	 length/0_1.o calloc/0_2.o malloc/0_2.o errlst/0_2.o ../libc/build/nonseg/fakcu.o ../libc/build/nonseg/isatty.o l3/0_2.o nlist/0_1.o qsort/0_1.o ../libc/build/nonseg/stty.o ../libc/build/nonseg/tolower.o strcat/0_1.o strncat/0_1.o strrchr/0_2.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o strlen/0_1.o rindex/0_1.o ../libc/build/nonseg/access.o \
	 ../libc/build/nonseg/alarm.o ../libc/build/nonseg/strchr.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup2.o \
	 ../libc/build/nonseg/execl.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fcntl.o ../libc/build/nonseg/getgid.o ../libc/build/nonseg/getegid.o ../libc/build/nonseg/getuid.o ../libc/build/nonseg/geteuid.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o \
	 ../libc/build/nonseg/ftime.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/link.o \
	 ../libc/build/nonseg/lseek.o ../libc/build/nonseg/mount.o ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/read.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/setuid.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/sync.o ../libc/build/nonseg/stime.o \
	 ../libc/build/nonseg/time.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/uname.o ../libc/build/nonseg/unlink.o \
	 ../libc/build/nonseg/wait.o ../libc/build/nonseg/utime.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv1
../libc-v6.a: objs
	sh mklib.sh $@ $(AR) $(LIBv6)

LIBv7 = popen/0_1.o fgets/0_2.o fputs/0_1.o fltioc/0_1.o fseek/0_2.o ftell/0_2.o rdwr/0_3.o system/0_3.o fopen/0_1.o fdopen/0_1.o scanf/0_2.o doscan/0_4.o \
	 printf/0_5.o doprnt/0_5.o ../libc/build/nonseg/ffltioc.o ungetc/0_1.o ../libc/build/nonseg/atof.o ecvt/0_1.o \
	 ../libc/build/nonseg/pow10.o puts/0_1.o filbuf/0_3.o data/0_1.o setbuf/0_1.o flsbuf/0_2.o endopen/0_4.o findiop/0_2.o clrerr/0_1.o \
	 ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ../libc/build/nonseg/abort.o perror/0_1.o execvp/0_1.o getenv/0_1.o sleep/0_2.o \
	 atoi/0_1.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o calloc/0_3.o malloc/0_3.o errlst/0_1.o isatty/0_2.o mktemp/0_2.o qsort/0_3.o \
	 ../libc/build/nonseg/setret.o stty/0_3.o tolower/0_2.o index/0_1.o strcat/0_2.o strcmp/0_1.o strncmp/0_1.o strcpy/0_2.o strlen/0_2.o \
	 strrchr/0_1.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o \
	 ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/execv.o ../libc/build/nonseg/exit.o \
	 ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o \
	 ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/read.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/time.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o \
	 ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0p
../libc-v7.a: objs
	sh mklib.sh $@ $(AR) $(LIBv7)

LIBv8 = ../libc/build/nonseg/freopen.o ../libc/build/nonseg/fopen.o ../libc/build/nonseg/fseek.o printf/0_4.o doprnt/0_4.o ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/filbuf.o ../libc/build/nonseg/setbuf.o \
	 ../libc/build/nonseg/flsbuf.o ../libc/build/nonseg/endopen.o ../libc/build/nonseg/findiop.o ../libc/build/nonseg/data.o \
	 ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_1.o getenv/0_2.o ../libc/build/nonseg/abort.o perror/0_2.o cnvt/0_1.o ../libc/build/nonseg/decimal.o \
	 length/0_1.o malloc/0_4.o errlst/0_2.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/isatty.o nlist/0_1.o l3/0_2.o ../libc/build/nonseg/setret.o ../libc/build/nonseg/stty.o strcat/0_1.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strlen/0_1.o ../libc/build/nonseg/access.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chmod.o \
	 ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/execv.o ../libc/build/nonseg/fork.o \
	 ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/open.o ../libc/build/nonseg/read.o ../libc/build/nonseg/signal.o \
	 ../libc/build/nonseg/stat.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o \
	 ../libc/build/nonseg/cerror.o
# ccv1
../libc-v8.a: objs
	sh mklib.sh $@ $(AR) $(LIBv8)

LIBv9 = getpass/0_1.o getpwnam/0_1.o getpwuid/0_1.o getgrgid/0_1.o getgrent/0_1.o getpwent/0_1.o getopt/0_1.o fputc/0_1.o fltioc/0_3.o ../libc/build/nonseg/freopen.o fgets/0_1.o fputs/0_2.o fseek/0_1.o ftell/0_3.o ../libc/build/nonseg/rew.o rdwr/0_2.o system/0_2.o ../libc/build/nonseg/fopen.o fdopen/0_3.o \
	 ../libc/build/nonseg/scanf.o doscan/0_1.o printf/0_6.o doprnt/0_6.o ../libc/build/nonseg/ffltioc.o puts/0_2.o gets/0_1.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/atof.o ../libc/build/nonseg/ecvt.o ../libc/build/nonseg/pow10.o \
	 filbuf/0_2.o ../libc/build/nonseg/setbuf.o flsbuf/0_1.o endopen/0_2.o findiop/0_1.o data/0_1.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_1.o \
	 ../libc/build/nonseg/execlp.o execvp/0_2.o getenv/0_2.o perror/0_2.o ../libc/build/nonseg/sleep.o ../libc/build/nonseg/abort.o ttyname/0_2.o ../libc/build/nonseg/abs.o atoi/0_2.o atol/0_1.o ../libc/build/nonseg/fakcu.o cnvt/0_1.o \
	 ../libc/build/nonseg/decimal.o length/0_1.o crypt/0_1.o calloc/0_2.o malloc/0_2.o errlst/0_2.o ../libc/build/nonseg/isatty.o nlist/0_1.o mktemp/0_1.o ../libc/build/nonseg/setret.o ../libc/build/nonseg/ctype_.o \
	 ../libc/build/nonseg/stty.o ../libc/build/nonseg/index.o ../libc/build/nonseg/swab.o rindex/0_1.o ../libc/build/nonseg/tolower.o strcat/0_1.o strncat/0_1.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o strlen/0_1.o ../libc/build/nonseg/strchr.o strrchr/0_2.o a64l/0_1.o goodmagic/0_1.o swap/0_1.o ../libc/build/nonseg/access.o \
	 ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chroot.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/execv.o ../libc/build/nonseg/execve.o ../libc/build/nonseg/fcntl.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getgid.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/geteuid.o ../libc/build/nonseg/getuid.o \
	 ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/kill.o ../libc/build/nonseg/lkdata.o ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/mknod.o ../libc/build/nonseg/nice.o ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/profil.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setgid.o ../libc/build/nonseg/setpgrp.o ../libc/build/nonseg/setuid.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/sync.o ../libc/build/nonseg/time.o ../libc/build/nonseg/times.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/umount.o ../libc/build/nonseg/uname.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/unlk.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0p ccv1
../libc-v9.a: objs
	sh mklib.sh $@ $(AR) $(LIBv9)

LIBv10 = ../libc/build/nonseg/getpwuid.o getpwent/0_3.o fltioc/0_2.o freopen/0_2.o fseek/0_4.o fgets/0_3.o ../libc/build/nonseg/rew.o ftell/0_4.o rdwr/0_4.o fopen/0_2.o scanf/0_1.o doscan/0_3.o printf/0_7.o \
	 doprnt/0_8.o ../libc/build/nonseg/ffltioc.o ungetc/0_2.o ../libc/build/nonseg/atof.o ecvt/0_2.o pow10/0_1.o filbuf/0_4.o flsbuf/0_3.o endopen/0_5.o \
	 findiop/0_3.o ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_4.o getenv/0_3.o atoi/0_4.o \
	 perror/0_4.o ttyname/0_1.o cnvt/0_3.o ../libc/build/nonseg/decimal.o length/0_4.o calloc/0_4.o malloc/0_6.o errlst/0_2.o isatty/0_3.o mktemp/0_3.o \
	 qsort/0_1.o ../libc/build/nonseg/ctype_.o stty/0_4.o tolower/0_1.o strcat/0_3.o strcmp/0_2.o strncmp/0_2.o strcpy/0_3.o strncpy/0_3.o strlen/0_3.o \
	 strrchr/0_3.o ../libc/build/nonseg/access.o ../libc/build/nonseg/acct.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/execl.o \
	 ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/getuid.o ../libc/build/nonseg/ioctl.o \
	 ../libc/build/nonseg/lseek.o ../libc/build/nonseg/open.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setuid.o ../libc/build/nonseg/signal.o \
	 ../libc/build/nonseg/stat.o ../libc/build/nonseg/time.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/wait.o \
	 ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv1r
../libc-v10.a: objs
	sh mklib.sh $@ $(AR) $(LIBv10)

# dd (12/82): libc-v10 with the open of two arguments (open 0_1); write and rmdir have the one of three
# shut (11/82): scanf, doscan 0_3 (the codgen of v1l with OLD_D1R, as 0_3.s), endopen 0_6, ungetc and tolower of ccv1r
LIBv13 = rdwr/0_4.o fopen/0_2.o scanf/0_1.o doscan/0_3.o printf/0_7.o doprnt/0_8.o ../libc/build/nonseg/ffltioc.o ungetc/0_2.o filbuf/0_4.o \
	 ../libc/build/nonseg/setbuf.o flsbuf/0_3.o endopen/0_6.o \
	 findiop/0_3.o ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o sleep/0_3.o perror/0_4.o ttyname/0_1.o cnvt/0_3.o \
	 ../libc/build/nonseg/decimal.o length/0_4.o malloc/0_6.o errlst/0_2.o isatty/0_3.o ../libc/build/nonseg/setret.o ../libc/build/nonseg/ctype_.o stty/0_4.o tolower/0_1.o strcat/0_3.o strcmp/0_2.o \
	 strcpy/0_3.o strlen/0_3.o strrchr/0_3.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/fork.o \
	 ../libc/build/nonseg/fstat.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o open/0_1.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/read.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/wait.o \
	 ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
../libc-v13.a: objs
	sh mklib.sh $@ $(AR) $(LIBv13)

LIBv11 = getpass/0_2.o putchar/0_1.o freopen/0_1.o getpwuid/0_2.o getpwent/0_2.o popen/0_2.o fgets/0_2.o fltioc/0_5.o fseek/0_2.o ftell/0_1.o rew/0_1.o rdwr/0_3.o fopen/0_1.o fdopen/0_2.o printf/0_3.o doprnt/0_7.o ../libc/build/nonseg/ffltioc.o \
	 ungetc/0_1.o ../libc/build/nonseg/atof.o ecvt/0_1.o pow10/0_1.o filbuf/0_3.o setbuf/0_1.o data/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_2.o getenv/0_1.o sleep/0_1.o  \
	 perror/0_3.o atoi/0_1.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o calloc/0_1.o malloc/0_3.o errlst/0_1.o isatty/0_1.o qsort/0_4.o mktemp/0_2.o ../libc/build/nonseg/setret.o stty/0_1.o strncpy/0_1.o \
	 swab/0_1.o toupper/0_2.o tolower/0_2.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strlen/0_2.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fork.o \
	 ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/getuid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o open/0_1.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o \
	 ../libc/build/nonseg/read.o ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/time.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0 (putchar, perror, rew, calloc)
../libc-v11.a: objs
	sh mklib.sh $@ $(AR) $(LIBv11)

# the shipped library with two members replaced (ar r keeps their places)
../libc-v12.a: objs ../libc/build/nonseg/libc.a
	rm -rf v12.d ; mkdir v12.d ; cp printf/0_4.o v12.d/printf.o ; cp doprnt/0_4.o v12.d/doprnt.o
	rm -f $@ ; cp ../libc/build/nonseg/libc.a $@
	cd v12.d ; $(AR) r ../../libc-v12.a printf.o doprnt.o
	rm -rf v12.d

# local (02/84): the shipped library with six members replaced (the libc of ZEUS 3.21 has the same members; _NFILE 40)
../libc-v14.a: objs ../libc/build/nonseg/libc.a
	rm -rf v14.d ; mkdir v14.d ; cp data/0_2.o v14.d/data.o ; cp filbuf/0_5.o v14.d/filbuf.o ; cp doscan/0_2.o v14.d/doscan.o
	cp printf/0_8.o v14.d/printf.o ; cp doprnt/0_9.o v14.d/doprnt.o ; cp malloc/0_7.o v14.d/malloc.o
	rm -f $@ ; cp ../libc/build/nonseg/libc.a $@
	cd v14.d ; $(AR) r ../../libc-v14.a data.o filbuf.o doscan.o printf.o doprnt.o malloc.o
	rm -rf v14.d

# stty (12/83): the shipped library with doprnt 0_10
../libc-v15.a: objs ../libc/build/nonseg/libc.a
	rm -rf v15.d ; mkdir v15.d ; cp doprnt/0_10.o v15.d/doprnt.o
	rm -f $@ ; cp ../libc/build/nonseg/libc.a $@
	cd v15.d ; $(AR) r ../../libc-v15.a doprnt.o
	rm -rf v15.d

# labelit (02/83), more (03/83), init (04/83 .. 07/83): libc-v9 with printf, doprnt 0_2, freopen, fseek 0_1, ctime 0_1,
# the stubs kill and setpgrp, index and rindex behind strlen, exit before fcntl, ctype_ behind errlst (owner 2026-11-30)
LIBv16 = getpass/0_1.o getpwnam/0_1.o getpwuid/0_1.o getpwent/0_1.o ../libc/build/nonseg/freopen.o fgets/0_1.o fputs/0_2.o \
	 fseek/0_1.o ../libc/build/nonseg/rew.o rdwr/0_2.o ../libc/build/nonseg/fopen.o ../libc/build/nonseg/scanf.o doscan/0_1.o \
	 printf/0_2.o doprnt/0_2.o ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o filbuf/0_2.o \
	 ../libc/build/nonseg/setbuf.o flsbuf/0_1.o endopen/0_2.o findiop/0_1.o data/0_1.o ../libc/build/nonseg/__callex.o \
	 ../libc/build/nonseg/cuexit.o ../libc/build/nonseg/execlp.o execvp/0_2.o ctime/0_1.o getenv/0_2.o getlogin/0_1.o perror/0_2.o \
	 ../libc/build/nonseg/sleep.o ttyslot/0_1.o ../libc/build/nonseg/abort.o ttyname/0_2.o atoi/0_2.o atol/0_1.o \
	 ../libc/build/nonseg/fakcu.o cnvt/0_1.o ../libc/build/nonseg/decimal.o length/0_1.o crypt/0_1.o calloc/0_2.o \
	 malloc/0_2.o ../libc/build/nonseg/isatty.o nlist/0_1.o mktemp/0_1.o qsort/0_1.o ../libc/build/nonseg/setret.o \
	 ../libc/build/nonseg/stty.o ../libc/build/nonseg/index.o ../libc/build/nonseg/swab.o ../libc/build/nonseg/tolower.o strcat/0_1.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o strlen/0_1.o \
	 rindex/0_1.o strrchr/0_2.o a64l/0_1.o errlst/0_2.o ../libc/build/nonseg/ctype_.o \
	 swap/0_1.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chroot.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o \
	 ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/dup2.o \
	 ../libc/build/nonseg/execl.o ../libc/build/nonseg/execv.o ../libc/build/nonseg/execve.o ../libc/build/nonseg/exit.o \
	 ../libc/build/nonseg/fcntl.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getgid.o \
	 ../libc/build/nonseg/getpid.o ../libc/build/nonseg/geteuid.o ../libc/build/nonseg/getuid.o \
	 ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/kill.o ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o \
	 ../libc/build/nonseg/mknod.o ../libc/build/nonseg/nice.o ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o \
	 ../libc/build/nonseg/pipe.o ../libc/build/nonseg/profil.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setgid.o \
	 ../libc/build/nonseg/setpgrp.o ../libc/build/nonseg/setuid.o ../libc/build/nonseg/signal.o \
	 ../libc/build/nonseg/stat.o ../libc/build/nonseg/sync.o ../libc/build/nonseg/time.o ../libc/build/nonseg/times.o \
	 ../libc/build/nonseg/umask.o ../libc/build/nonseg/umount.o ../libc/build/nonseg/uname.o \
	 ../libc/build/nonseg/unlink.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
../libc-v16.a: objs
	sh mklib.sh $@ $(AR) $(LIBv16)

# lp, lp_ban (11/22/82): libc-v7 with fdopen 0_2, doprnt 0_7, endopen 0_3, the shipped ffltioc, ctime 0_3 (cut from lp), strncpy 0_1
LIBv17 = popen/0_1.o fgets/0_2.o fputs/0_1.o fltioc/0_1.o fseek/0_2.o ftell/0_2.o rdwr/0_3.o system/0_3.o fopen/0_1.o fdopen/0_2.o scanf/0_2.o doscan/0_4.o \
	 printf/0_5.o doprnt/0_7.o ../libc/build/nonseg/ffltioc.o ungetc/0_1.o ../libc/build/nonseg/atof.o ecvt/0_1.o \
	 ../libc/build/nonseg/pow10.o puts/0_1.o filbuf/0_3.o data/0_1.o setbuf/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o clrerr/0_1.o \
	 ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_3.o ../libc/build/nonseg/abort.o perror/0_1.o execvp/0_1.o getenv/0_1.o sleep/0_2.o \
	 atoi/0_1.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o calloc/0_3.o malloc/0_3.o errlst/0_1.o isatty/0_2.o mktemp/0_2.o qsort/0_3.o \
	 ../libc/build/nonseg/setret.o stty/0_3.o tolower/0_2.o index/0_1.o strcat/0_2.o strcmp/0_1.o strncmp/0_1.o strcpy/0_2.o strncpy/0_1.o strlen/0_2.o \
	 strrchr/0_1.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o \
	 ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/execv.o ../libc/build/nonseg/exit.o \
	 ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o \
	 ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/read.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/time.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o \
	 ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0p
../libc-v17.a: objs
	sh mklib.sh $@ $(AR) $(LIBv17)

# ex2.13recover (10/82): ccv0p; the stdio group, cuexit < ctime < getenv, qsort behind isatty
LIBv18 = rdwr/0_3.o fopen/0_1.o printf/0_3.o doprnt/0_7.o ../libc/build/nonseg/ffltioc.o filbuf/0_3.o setbuf/0_1.o data/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o \
	 ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_2.o getenv/0_1.o perror/0_3.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o malloc/0_3.o \
	 errlst/0_1.o isatty/0_1.o qsort/0_4.o stty/0_1.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strlen/0_2.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/fstat.o \
	 ../libc/build/nonseg/getuid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o open/0_1.o ../libc/build/nonseg/read.o ../libc/build/nonseg/unlink.o \
	 ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
../libc-v18.a: objs
	sh mklib.sh $@ $(AR) $(LIBv18)

# the programs of Zilog of 1981 (uimage, plz): the members their libc parts link, in the order of libc-v1.a but
# perror 0_3 behind cuexit and brk behind read (the place of a member sbrk.o); length 0_5
LIBv19 = putchar/0_1.o printf/0_3.o doprnt/0_3.o ../libc/build/nonseg/ffltioc.o flsbuf/0_2.o \
	../libc/build/nonseg/data.o ../libc/build/nonseg/cuexit.o perror/0_3.o ../libc/build/nonseg/fakcu.o cnvt/0_2.o ../libc/build/nonseg/decimal.o \
	length/0_5.o malloc/0_3.o errlst/0_2.o isatty/0_1.o mktemp/0_2.o stty/0_1.o rindex/0_2.o strcmp/0_1.o strlen/0_2.o \
	../libc/build/nonseg/access.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o \
	../libc/build/nonseg/execv.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o \
	../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o open/0_1.o ../libc/build/nonseg/read.o \
	../libc/build/nonseg/brk.o ../libc/build/nonseg/signal.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o \
	../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
../libc-v19.a: objs
	sh mklib.sh $@ $(AR) $(LIBv19)

# /bin/as (Zilog, 05/82) and plzcg with its passes (11/81): libc-v19 with length 0_2 and execve between creat and getpid;
# ctime 0_5, ftime and time for plzcg3 (owner 2026-12-15)
LIBv20 = putchar/0_1.o printf/0_3.o doprnt/0_3.o ../libc/build/nonseg/ffltioc.o flsbuf/0_2.o \
	../libc/build/nonseg/data.o ../libc/build/nonseg/cuexit.o ctime/0_5.o perror/0_3.o cnvt/0_2.o ../libc/build/nonseg/decimal.o \
	length/0_2.o malloc/0_3.o errlst/0_2.o isatty/0_1.o mktemp/0_2.o stty/0_1.o rindex/0_2.o strcmp/0_1.o strlen/0_2.o \
	../libc/build/nonseg/access.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o \
	../libc/build/nonseg/execv.o ../libc/build/nonseg/execve.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/ftime.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o \
	../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o open/0_1.o ../libc/build/nonseg/read.o \
	../libc/build/nonseg/brk.o ../libc/build/nonseg/signal.o ../libc/build/nonseg/time.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/unlink.o \
	../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
../libc-v20.a: objs
	sh mklib.sh $@ $(AR) $(LIBv20)

# the modules: each directory makes its objects with its own Makefile
objs:
	cd toupper ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd puts ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd popen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd ttyslot ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd putpwent ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd l64a ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getpwuid ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getpass ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getlogin ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd cuserid ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd crypt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd a64l ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd abs ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd qsort ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strncat ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getgrgid ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd atoi ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd calloc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd cnvt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd ctime ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd data ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd doprnt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd doscan ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd ecvt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd pow10 ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd endopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd errlst ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd times ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd nlist ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd execvp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fdopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd filbuf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd findiop ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd flsbuf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fltioc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fputc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fputs ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd freopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fseek ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd ftell ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fgetc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd fgets ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getenv ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd gets ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getw ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getgrent ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getgrnam ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getpwent ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getpwnam ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getopt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd goodmagic ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd index ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd isatty ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd length ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd malloc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd atol ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd l3 ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd mktemp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd open ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd perror ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd printf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd rdwr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd readsym ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd putchar ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd rew ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd rindex ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd getpw ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd execlp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd setbuf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd sleep ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strcat ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strchr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strcmp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strcpy ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strlen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strncmp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strncpy ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd strrchr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd stty ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd swab ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd swap ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd system ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd ungetc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd scanf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd tolower ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd clrerr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs
	cd ttyname ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0) $(PLZ)' CCV0P='$(CCV0P) $(PLZ)' CAS='$(CASH)' objs

clean:
	rm -f */0_*.o */*.o $(LIBS)
	rm -rf */*.d

.PHONY: all clean objs

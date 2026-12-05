# oldlibc: the libraries libc-vN.a of the time of the old programs, in ..
#
# Each original program was linked from a libc of its time. Their modules are here in the versions the originals hold:
# NAME/0_n, from C with the compiler of the rule (a source of ../libc or NAME/...) or, where a compiler or a source is still
# missing, from NAME/0_n.s; the other members are those of ../libc. The order of a library is the order of the members in
# the original programs, ld takes what is referenced. Version numbers of the modules are invented.
#
#   libc-v1.a  dc, ranlib, chmod, pwd, kill, mkdir, sleep, tail, env, nohup, gets, bc (07/82), cron (07/82: puts 0_1 behind fputs, setuid behind read added; owner 2026-11-30),
#              link, unlink, sync (07/82: fakcu behind cuexit added, the _cleanup of exit for programs without stdio; owner 2026-11-30),
#              spellprog (07/82: tolower 0_2 alone in place of toupper 0_1, which no other user of v1 calls; owner 2026-12-01)
#              makekey (07/82: crypt 0_2 behind cuexit, cut from makekey as .s; no other user of v1 links crypt; 2026-12-02)
#              echo (08/82: putchar 0_1 in front of freopen added; no other v1 user links it; owner 2026-12-03)
#   libc-v2.a  cpp (12/82), clist
#   libc-v3.a  size, od, lex (01/83; lex: atoi 0_3, calloc 0_2); units (01/83, open): fltioc 0_4 (cut from units) in front,
#              ungetc, atof, ecvt 0_2, pow10 0_1 behind ffltioc, strcpy 0_1 behind stty, ctype_ in front of brk, signal behind read
#   libc-v4.a  strip (01/83), su (02/83; the members of passwd too), nice, time (01/83), ed (01/83: fakcu, strncpy 0_2,
#              chown, dup, pipe, execlp (in front of execvp) added, mktemp in front of setret),
#              lp_nf (01/24/83: scanf, doscan 0_1 behind fopen, ungetc behind ffltioc, tolower behind stty added; no v4 user
#              links them; ftell 0_3 behind fseek and fdopen 0_3 behind fopen, both cut from lp_nf as .s; owner 2026-12-01;
#              fgets in front of fseek and ftell for lp_nf, the pw members stay in front of fgets: 2026-12-02)
#   libc-v5.a  codgen, scodgen, popt, spopt
#   libc-v6.a  rm, mv, cp, ln (05/83 .. 07/83), chgrp, chown, sort, touch (02/83 .. 03/83), uname, test (01/83), tr (05/83), dog (03/83)
#              ls (02/83: getgrgid 0_1, getpwuid 0_1, rdwr 0_2, calloc 0_2, qsort 0_1, strncat 0_1 added; atoi behind getenv),
#              df (04/83: nlist 0_1, strncmp, sync added),
#              (more 03/83 went to libc-v16 on 2026-11-30, its members fseek 0_1, ungetc, setret, dup with it; its orders stay: ctime before getenv, getenv before perror, sleep before ttyname, creat before execl, _exit before fcntl, fstat behind fork: orders no user forced, measured with host/recon/libcplace.py; owner 2026-11-26)
#              mount (03/83: the stub mount behind lseek added; owner 2026-11-30)
#              icheck (03/11/83, the day of chgrp and chown: atol 0_1 behind atoi, l3 0_2 behind isatty added; owner 2026-11-30)
#              datem (03/03/83, the day of date and mount: clrerr behind flsbuf added; owner 2026-11-30)
#   libc-v7.a  cparse, scparse, find (10/83), upkeep (11/22/83: system 0_3, scanf 0_2, doscan 0_4, clrerr 0_1, abort, calloc 0_3,
#              mktemp 0_2, qsort 0_3, tolower 0_2 (all ccv0p), access, chown, getpid, unlink added; owner 2026-12-01)
#   libc-v8.a  cc, scc; fsdb (09/83: fseek, ungetc, filbuf, setbuf, ctime 0_1, getenv 0_2, l3 0_2 (ccv1), setret, read added;
#              cc and scc stay identical; owner 2026-11-30)
#              kdb (08/31/83, ccvm as fsdb: perror 0_2 behind abort, errlst 0_2 behind malloc, nlist 0_1 behind isatty,
#              strncmp behind strcmp added; owner 2026-11-30)
#   libc-v9.a  lint1 (05/83: strncat 0_1 behind strcat, 2026-12-02), ld (07/83), login (07/83: the members of getpass, getpwnam, fopen, execvp, crypt, ttyname, a64l etc.
#              added; data 0_1 of ld fits login too); sh (08/83: atol 0_1, setret, dup, execve, fcntl, fork, geteuid,
#              pipe, profil, times, wait and fakcu behind atol added), csh (08/83: perror 0_2, errlst 0_2,
#              abort, dup2, _exit, getgid, getuid added; owner 2026-11-26); text (03/83), text_nf (05/83): fseek 0_1, ftell 0_3
#              behind fgets, fdopen 0_3 behind fopen, ctime 0_1 behind cuexit added (no v9 user links them; owner 2026-12-01)
#              acctcon1: fltioc 0_3 (cut as .s) and freopen behind getpwent, rdwr 0_2 behind rew, atof, ecvt, pow10
#              behind ungetc, errlst 0_2 behind malloc (mknod and csh, the users of perror, stay identical); 2026-12-02
#   libc-v10.a write, rmdir (01/83); the acct programs of 01/04/83 (increment 168): acctdisk (scanf 0_1, doscan 0_3 behind
#              fopen, ungetc 0_2 behind ffltioc, ctype_ behind isatty, tolower 0_1 behind stty, strncpy 0_3 in front of
#              strrchr), accton (acct behind access, getuid behind fstat, setuid behind read); owner 2026-12-01
#              acctwtmp, acctcon2, wtmpfix, fwtmp, acctdusg, acctcms, acctprc2, acctmerg, acctprc1 (01/83): getpwuid, getpwent 0_3,
#              fltioc 0_2, freopen 0_2, fseek 0_4, fgets 0_3, rew, ftell 0_4 in front of rdwr, atof, ecvt 0_2, pow10 0_1 behind ungetc, ctime 0_4, getenv 0_3, atoi 0_4
#              behind cuexit, calloc 0_4 behind length, mktemp 0_3, qsort 0_1 behind isatty, strncmp 0_2 in front of strcpy, strncpy
#              in front of strlen, getpid behind fstat, time behind stat (the new versions cut as .s); 2026-12-02
#   libc-v11.a mkstr (11/82), cat (10/82), ex (10/82; its members as in libc-v1, but length 0_3)
#              ex2.13preserve (10/82): getpwuid 0_2, getpwent 0_2, popen 0_2 (popen.c by ccv0), fgets 0_2, fdopen 0_2, atoi 0_1,
#              chown, dup2 added (no v11 user links them; 2026-12-02)
#              xstr (11/82, open): mktemp 0_2 in front of setret (no other v11 user links it; 2026-12-05); xstr wants fgets in
#              front of fseek, ex2.13preserve behind getpwent: kept as for ex2.13preserve
#              crypt (10/82): getpass 0_2 (V7's getpass.c, ccv0p) in front, strncpy 0_1 behind stty (no other v11 user links
#              them; cat, mkstr, ex unchanged, xstr as before; 2026-12-05)
#   libc-v12.a chkin (09/83): the shipped libc.a (../libc) with printf and doprnt 0_4 in their places
#   libc-v13.a dd (12/82): libc-v10 with open 0_1 (two arguments)
#              shut (11/24/82: scanf 0_1, doscan 0_3 (0_3.s), ungetc 0_2, setbuf, sleep 0_3, setret, ctype_, tolower 0_1, pause
#              added; endopen 0_6 (0_3.c by ccv1r) in place of 0_5, which no user of v13 takes; owner 2026-12-01)
#   libc-v14.a local (02/84): the shipped libc.a (../libc) with _NFILE 40 and data, filbuf, doscan, printf, doprnt, malloc of 1984
#   libc-v15.a stty (12/83): the shipped libc.a (../libc) with doprnt 0_10 (base and val set to 0 first)
#   libc-v16.a labelit (02/83), more (03/83), init (07/83): libc-v9 with printf, doprnt 0_2, freopen, fseek 0_1, ctime 0_1,
#              kill, setpgrp; index, rindex behind strlen; exit before fcntl; ctype_ behind errlst (host/recon/libcgroups.py;
#              owner 2026-11-30)
#   libc-v17.a lp, lp_ban (11/22/82): libc-v7 with fdopen 0_2, doprnt 0_7, endopen 0_3, ffltioc 0_1 in place of the v7 members,
#              ctime 0_3 (cut from lp as .s) behind cuexit, strncpy 0_1 behind strcpy; every library of the time would lose a
#              user (libc-v11: cat, mkstr, echo), so a new one (owner 2026-12-01)
#   libc-v18.a ex2.13recover (10/82): the members of its libc part only; cuexit, ctime 0_2, getenv in this order (libc-v11 has getenv in front of
#              cuexit for ex, v1 has no ctime 0_2 and getenv in front of tolower/toupper: host/recon/libcplace.py; owner 2026-12-04)
#
#   make        (needs ../libc made, and ccv1, ccv0, ccv0p)
#   make clean

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas
AR = ar

LIBS = ../libc-v1.a ../libc-v2.a ../libc-v3.a ../libc-v4.a ../libc-v5.a ../libc-v6.a ../libc-v7.a ../libc-v8.a ../libc-v9.a ../libc-v10.a ../libc-v11.a ../libc-v12.a ../libc-v13.a ../libc-v14.a ../libc-v15.a ../libc-v16.a ../libc-v17.a ../libc-v18.a

all: $(LIBS)

LIBv1 = putchar/0_1.o freopen/0_1.o getpwuid/0_2.o getpwent/0_2.o fgets/0_2.o fseek/0_2.o ftell/0_1.o rew/0_1.o readsym/0_1.o rdwr/0_3.o system/0_1.o fgetc/0_1.o getopt/0_2.o fputc/0_2.o fputs/0_1.o fopen/0_1.o fdopen/0_2.o puts/0_1.o scanf/0_3.o doscan/0_5.o printf/0_3.o doprnt/0_3.o \
	 ../libc/build/nonseg/ffltioc.o ungetc/0_1.o gets/0_2.o filbuf/0_3.o setbuf/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o \
	 ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o crypt/0_2.o ../libc/build/nonseg/abort.o ctime/0_2.o \
	 abs/0_1.o execvp/0_1.o getenv/0_1.o ttyname/0_3.o ../libc/build/nonseg/fakcu.o atoi/0_1.o sleep/0_1.o atol/0_2.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_2.o malloc/0_3.o errlst/0_2.o isatty/0_1.o \
	 l3/0_1.o  ../libc/build/nonseg/setret.o stty/0_1.o swab/0_1.o tolower/0_2.o index/0_1.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strchr/0_1.o strncmp/0_1.o strncpy/0_1.o strlen/0_2.o \
	 goodmagic/0_2.o swap/0_2.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o \
	 ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/execl.o \
	 ../libc/build/nonseg/execv.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o \
	 ../libc/build/nonseg/getgid.o ../libc/build/nonseg/getuid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/kill.o \
	 ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/mknod.o ../libc/build/nonseg/nice.o open/0_1.o \
	 ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setgid.o ../libc/build/nonseg/setuid.o ../libc/build/nonseg/sync.o ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o \
	 ../libc/build/nonseg/time.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/utime.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o \
	 ../libc/build/nonseg/cerror.o
# ccv0 ccv0p
../libc-v1.a: objs
	sh mklib.sh $@ $(AR) $(LIBv1)

LIBv2 = fputs/0_1.o fopen/0_1.o printf/0_5.o doprnt/0_7.o ffltioc/0_1.o filbuf/0_3.o setbuf/0_1.o data/0_1.o flsbuf/0_2.o \
	 endopen/0_3.o findiop/0_2.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o atoi/0_1.o cnvt/0_2.o ../libc/build/nonseg/decimal.o \
	 length/0_3.o malloc/0_3.o isatty/0_2.o stty/0_3.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strncpy/0_1.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o \
	 open/0_1.o ../libc/build/nonseg/read.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv0p
../libc-v2.a: objs
	sh mklib.sh $@ $(AR) $(LIBv2)

LIBv3 = fltioc/0_4.o ../libc/build/nonseg/freopen.o fseek/0_3.o rdwr/0_1.o ../libc/build/nonseg/fopen.o printf/0_1.o doprnt/0_1.o ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/atof.o ecvt/0_2.o pow10/0_1.o filbuf/0_1.o flsbuf/0_1.o \
	 endopen/0_1.o findiop/0_1.o ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o atoi/0_3.o cnvt/0_1.o \
	 ../libc/build/nonseg/decimal.o length/0_1.o calloc/0_2.o malloc/0_1.o ../libc/build/nonseg/isatty.o ../libc/build/nonseg/stty.o strcpy/0_1.o ../libc/build/nonseg/strcmp.o \
	 ../libc/build/nonseg/swab.o goodmagic/0_1.o swap/0_1.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/close.o \
	 ../libc/build/nonseg/creat.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/open.o ../libc/build/nonseg/read.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
# ccv1 ccv1l
../libc-v3.a: objs
	sh mklib.sh $@ $(AR) $(LIBv3)

LIBv4 = putchar/0_2.o cuserid/0_1.o getpass/0_1.o putpwent/0_1.o getpwnam/0_1.o getpwuid/0_1.o getpwent/0_1.o \
	 fgets/0_1.o fseek/0_1.o ftell/0_3.o rdwr/0_2.o ../libc/build/nonseg/rew.o ../libc/build/nonseg/fopen.o fdopen/0_3.o ../libc/build/nonseg/scanf.o doscan/0_1.o fputs/0_2.o printf/0_2.o doprnt/0_2.o \
	 ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o filbuf/0_2.o ../libc/build/nonseg/setbuf.o flsbuf/0_1.o endopen/0_2.o findiop/0_1.o \
	 ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ../libc/build/nonseg/execlp.o execvp/0_2.o ctime/0_1.o getenv/0_2.o sleep/0_3.o \
	 getlogin/0_1.o perror/0_2.o ttyslot/0_1.o ttyname/0_2.o atoi/0_2.o ../libc/build/nonseg/fakcu.o cnvt/0_1.o ../libc/build/nonseg/decimal.o \
	 length/0_1.o crypt/0_1.o malloc/0_2.o errlst/0_2.o ../libc/build/nonseg/isatty.o mktemp/0_1.o ../libc/build/nonseg/setret.o \
	 ../libc/build/nonseg/stty.o ../libc/build/nonseg/tolower.o ../libc/build/nonseg/index.o ../libc/build/nonseg/swab.o strcat/0_1.o ../libc/build/nonseg/strcmp.o \
	 ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o goodmagic/0_1.o swap/0_1.o strlen/0_1.o rindex/0_1.o a64l/0_1.o l64a/0_1.o \
	 ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chroot.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/execl.o \
	 ../libc/build/nonseg/execv.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/getuid.o \
	 ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lkdata.o ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/nice.o \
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

LIBv6 = system/0_2.o getgrnam/0_1.o getgrgid/0_1.o getgrent/0_1.o getpwuid/0_1.o getpwnam/0_1.o getpwent/0_1.o fgets/0_1.o ../libc/build/nonseg/rew.o rdwr/0_2.o \
	 getopt/0_1.o fputc/0_1.o ../libc/build/nonseg/freopen.o fputs/0_2.o ../libc/build/nonseg/fopen.o printf/0_6.o doprnt/0_6.o \
	 ../libc/build/nonseg/ffltioc.o gets/0_1.o filbuf/0_2.o ../libc/build/nonseg/setbuf.o flsbuf/0_1.o ../libc/build/nonseg/clrerr.o endopen/0_2.o findiop/0_1.o \
	 ../libc/build/nonseg/data.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_1.o getenv/0_2.o perror/0_2.o \
	 ../libc/build/nonseg/sleep.o ttyname/0_2.o atoi/0_2.o atol/0_1.o cnvt/0_1.o ../libc/build/nonseg/decimal.o \
	 length/0_1.o calloc/0_2.o malloc/0_2.o errlst/0_2.o ../libc/build/nonseg/fakcu.o ../libc/build/nonseg/isatty.o l3/0_2.o nlist/0_1.o qsort/0_1.o ../libc/build/nonseg/stty.o strcat/0_1.o strncat/0_1.o strrchr/0_2.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o strlen/0_1.o ../libc/build/nonseg/access.o \
	 ../libc/build/nonseg/alarm.o ../libc/build/nonseg/strchr.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/brk.o \
	 ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o \
	 ../libc/build/nonseg/execl.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fcntl.o ../libc/build/nonseg/getuid.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o \
	 ../libc/build/nonseg/ftime.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/link.o \
	 ../libc/build/nonseg/lseek.o ../libc/build/nonseg/mount.o ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/read.o \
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

LIBv9 = getpass/0_1.o getpwnam/0_1.o getpwent/0_1.o fltioc/0_3.o ../libc/build/nonseg/freopen.o fgets/0_1.o fseek/0_1.o ftell/0_3.o fputs/0_2.o ../libc/build/nonseg/rew.o rdwr/0_2.o ../libc/build/nonseg/fopen.o fdopen/0_3.o \
	 ../libc/build/nonseg/scanf.o doscan/0_1.o printf/0_6.o doprnt/0_6.o ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o ../libc/build/nonseg/atof.o ../libc/build/nonseg/ecvt.o ../libc/build/nonseg/pow10.o \
	 filbuf/0_2.o ../libc/build/nonseg/setbuf.o flsbuf/0_1.o endopen/0_2.o findiop/0_1.o data/0_1.o ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_1.o \
	 ../libc/build/nonseg/execlp.o execvp/0_2.o getenv/0_2.o perror/0_2.o ../libc/build/nonseg/sleep.o ../libc/build/nonseg/abort.o ttyname/0_2.o atoi/0_2.o atol/0_1.o ../libc/build/nonseg/fakcu.o cnvt/0_1.o \
	 ../libc/build/nonseg/decimal.o length/0_1.o crypt/0_1.o calloc/0_2.o malloc/0_2.o errlst/0_2.o ../libc/build/nonseg/isatty.o nlist/0_1.o mktemp/0_1.o ../libc/build/nonseg/setret.o ../libc/build/nonseg/ctype_.o \
	 ../libc/build/nonseg/stty.o ../libc/build/nonseg/index.o ../libc/build/nonseg/swab.o rindex/0_1.o ../libc/build/nonseg/tolower.o strcat/0_1.o strncat/0_1.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o strlen/0_1.o strrchr/0_2.o a64l/0_1.o swap/0_1.o ../libc/build/nonseg/access.o \
	 ../libc/build/nonseg/alarm.o ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chroot.o ../libc/build/nonseg/chmod.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/execv.o ../libc/build/nonseg/execve.o ../libc/build/nonseg/fcntl.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fork.o ../libc/build/nonseg/fstat.o ../libc/build/nonseg/getgid.o ../libc/build/nonseg/getpid.o ../libc/build/nonseg/geteuid.o ../libc/build/nonseg/getuid.o \
	 ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/link.o ../libc/build/nonseg/lseek.o ../libc/build/nonseg/mknod.o ../libc/build/nonseg/nice.o ../libc/build/nonseg/open.o ../libc/build/nonseg/pause.o ../libc/build/nonseg/pipe.o ../libc/build/nonseg/profil.o ../libc/build/nonseg/read.o ../libc/build/nonseg/setgid.o ../libc/build/nonseg/setuid.o \
	 ../libc/build/nonseg/signal.o ../libc/build/nonseg/stat.o ../libc/build/nonseg/sync.o ../libc/build/nonseg/time.o ../libc/build/nonseg/times.o ../libc/build/nonseg/umask.o ../libc/build/nonseg/umount.o ../libc/build/nonseg/uname.o ../libc/build/nonseg/unlink.o ../libc/build/nonseg/wait.o ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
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

LIBv11 = getpass/0_2.o putchar/0_1.o freopen/0_1.o fseek/0_2.o ftell/0_1.o getpwuid/0_2.o getpwent/0_2.o popen/0_2.o fgets/0_2.o rew/0_1.o rdwr/0_3.o fopen/0_1.o fdopen/0_2.o printf/0_3.o doprnt/0_7.o ffltioc/0_1.o \
	 ungetc/0_1.o filbuf/0_3.o setbuf/0_1.o data/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o ../libc/build/nonseg/__callex.o getenv/0_1.o sleep/0_1.o ../libc/build/nonseg/cuexit.o \
	 perror/0_3.o atoi/0_1.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o calloc/0_1.o malloc/0_3.o errlst/0_1.o isatty/0_1.o mktemp/0_2.o ../libc/build/nonseg/setret.o stty/0_1.o strncpy/0_1.o \
	 swab/0_1.o toupper/0_1.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strlen/0_2.o ../libc/build/nonseg/ctype_.o ../libc/build/nonseg/access.o ../libc/build/nonseg/alarm.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/chown.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/dup2.o ../libc/build/nonseg/execl.o ../libc/build/nonseg/exit.o ../libc/build/nonseg/fork.o \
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
LIBv16 = getpass/0_1.o getpwnam/0_1.o getpwent/0_1.o fgets/0_1.o ../libc/build/nonseg/freopen.o fputs/0_2.o \
	 fseek/0_1.o ../libc/build/nonseg/rew.o ../libc/build/nonseg/fopen.o ../libc/build/nonseg/scanf.o doscan/0_1.o \
	 printf/0_2.o doprnt/0_2.o ../libc/build/nonseg/ffltioc.o ../libc/build/nonseg/ungetc.o filbuf/0_2.o \
	 ../libc/build/nonseg/setbuf.o flsbuf/0_1.o endopen/0_2.o findiop/0_1.o data/0_1.o ../libc/build/nonseg/__callex.o \
	 ../libc/build/nonseg/cuexit.o ../libc/build/nonseg/execlp.o execvp/0_2.o ctime/0_1.o getenv/0_2.o perror/0_2.o \
	 ../libc/build/nonseg/sleep.o ../libc/build/nonseg/abort.o ttyname/0_2.o atoi/0_2.o atol/0_1.o \
	 ../libc/build/nonseg/fakcu.o cnvt/0_1.o ../libc/build/nonseg/decimal.o length/0_1.o crypt/0_1.o calloc/0_2.o \
	 malloc/0_2.o ../libc/build/nonseg/isatty.o nlist/0_1.o mktemp/0_1.o ../libc/build/nonseg/setret.o \
	 ../libc/build/nonseg/stty.o ../libc/build/nonseg/swab.o ../libc/build/nonseg/tolower.o strcat/0_1.o \
	 ../libc/build/nonseg/strcmp.o ../libc/build/nonseg/strncmp.o strcpy/0_1.o strncpy/0_2.o strlen/0_1.o \
	 ../libc/build/nonseg/index.o rindex/0_1.o strrchr/0_2.o a64l/0_1.o errlst/0_2.o ../libc/build/nonseg/ctype_.o \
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

# lp, lp_ban (11/22/82): libc-v7 with fdopen 0_2, doprnt 0_7, endopen 0_3, ffltioc 0_1, ctime 0_3 (cut from lp), strncpy 0_1
LIBv17 = popen/0_1.o fgets/0_2.o fputs/0_1.o fltioc/0_1.o fseek/0_2.o ftell/0_2.o rdwr/0_3.o system/0_3.o fopen/0_1.o fdopen/0_2.o scanf/0_2.o doscan/0_4.o \
	 printf/0_5.o doprnt/0_7.o ffltioc/0_1.o ungetc/0_1.o ../libc/build/nonseg/atof.o ecvt/0_1.o \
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
LIBv18 = rdwr/0_3.o fopen/0_1.o printf/0_3.o doprnt/0_7.o ffltioc/0_1.o filbuf/0_3.o setbuf/0_1.o data/0_1.o flsbuf/0_2.o endopen/0_3.o findiop/0_2.o \
	 ../libc/build/nonseg/__callex.o ../libc/build/nonseg/cuexit.o ctime/0_2.o getenv/0_1.o perror/0_3.o cnvt/0_2.o ../libc/build/nonseg/decimal.o length/0_3.o malloc/0_3.o \
	 errlst/0_1.o isatty/0_1.o qsort/0_4.o stty/0_1.o strcat/0_2.o strcmp/0_1.o strcpy/0_2.o strlen/0_2.o \
	 ../libc/build/nonseg/brk.o ../libc/build/nonseg/chdir.o ../libc/build/nonseg/close.o ../libc/build/nonseg/creat.o ../libc/build/nonseg/dup.o ../libc/build/nonseg/fstat.o \
	 ../libc/build/nonseg/getuid.o ../libc/build/nonseg/ioctl.o ../libc/build/nonseg/lseek.o open/0_1.o ../libc/build/nonseg/read.o ../libc/build/nonseg/unlink.o \
	 ../libc/build/nonseg/write.o ../libc/build/nonseg/cerror.o
../libc-v18.a: objs
	sh mklib.sh $@ $(AR) $(LIBv18)

# the modules: each directory makes its objects with its own Makefile
objs:
	cd toupper ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd puts ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd popen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ttyslot ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd putpwent ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd l64a ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getpwuid ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getpass ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getlogin ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd cuserid ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd crypt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd a64l ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd abs ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd qsort ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strncat ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getgrgid ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd atoi ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd calloc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd cnvt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ctime ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd data ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd doprnt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd doscan ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ecvt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd pow10 ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd endopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd errlst ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd times ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd nlist ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd execvp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fdopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ffltioc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd filbuf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd findiop ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd flsbuf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fltioc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fputc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fputs ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd freopen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fseek ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ftell ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fgetc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd fgets ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getenv ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd gets ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getw ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getgrent ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getgrnam ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getpwent ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getpwnam ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd getopt ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd goodmagic ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd index ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd isatty ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd length ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd malloc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd atol ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd l3 ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd mktemp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd open ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd perror ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd printf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd rdwr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd readsym ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd putchar ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd rew ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd rindex ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd setbuf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd sleep ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strcat ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strchr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strcmp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strcpy ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strlen ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strncmp ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strncpy ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd strrchr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd stty ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd swab ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd swap ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd system ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ungetc ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd scanf ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd tolower ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd clrerr ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs
	cd ttyname ; $(MAKE) CC='$(CC)' CCV1='$(CCV1)' CCV1L='$(CCV1L)' CCV1R='$(CCV1R)' CCV0='$(CCV0)' CCV0P='$(CCV0P)' CAS='$(CAS)' objs

clean:
	rm -f */0_*.o */*.o $(LIBS)
	rm -rf */*.d

.PHONY: all clean objs

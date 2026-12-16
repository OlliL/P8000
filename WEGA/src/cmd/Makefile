# cmd: WEGA system commands, in the V7 layout: a command with a single source
# file is a file here (ar.c, mv.c, size.c, ...); a command with several files, several versions or its own
# libc has its own subdirectory with its own Makefile (BOOT0, doscopy, pburn, standalone, dc, cc, cas,
# cc/cpp, cc/cparse, cc/codgen, cc/popt, ld, sld, verify, copydisk, format). Start-up variants of the commands live in
# ../lib/libc/nonseg/crt (crt0.s.in + crt0.list, made into crt0-<command>.s by mkcrt0.sh).
# cc/cc.c is the source of both drivers, cc and scc (scc is cc.c compiled with -DSCC).
#
#   make                       build everything (with the WEGA cc/scc/cas/as/ld/sld/gld/yacc)
#   make install PREFIX=dir    install below dir (default /)
#   make clean                 remove the objects and the programs

CAS = cas
SCC = scc
SLD = sld
SLIBC = ../lib/libc/build/seg/slibc.a
SCRT0 = ../lib/libc/build/seg/scrt0.o
CC  = cc
CCV0 = ccv0
CCV0P = ccv0p
CCV0A = ccv0a
# PLZ: the symbols of the object in the order of the table of the PLZ assembler (the old cas -H, through -:a of the
# driver; host/OLDCC.md D17): the programs whose original bss has that order, with their historical sources. Empty in
# make shipped (the shipped cas has no -H).
PLZ = -:a-H
CCV1 = ccv1
CCV1R = ccv1r
CCV1P = ccv1p
CCV1L = ccv1l
CCV1J = ccv1j
CCVM = ccvm
CCVQ = ccvq
YACC = yacc
LD  = ld
STRIP = strip
CFLAGS = -O
# the stdio.h of the time for the single-file commands of the old compilers (empty in make shipped)
OLDV7 = -I../head/oldv7
PREFIX = /
LIBC = /lib/libc.a
CRT = ../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
# the libc of each single-file command (the one of its time, as in its own Makefile before)
LIBC_V1 = ../lib/libc-v1.a
LIBC_V2 = ../lib/libc-v2.a
LIBC_V3 = ../lib/libc-v3.a
LIBC_V4 = ../lib/libc-v4.a
LIBC_V15 = ../lib/libc-v15.a
LIBC_V16 = ../lib/libc-v16.a
LIBC_V6 = ../lib/libc-v6.a
LIBC_V10 = ../lib/libc-v10.a
LIBC_V11 = ../lib/libc-v11.a
LIBC_V7 = ../lib/libc-v7.a
LIBC_V8 = ../lib/libc-v8.a
LIBC_V9 = ../lib/libc-v9.a
TERMLIB = ../lib/libtermlib/build/nonseg/libtermlib.a
LIBCISAM = ../lib/libcisam/build/nonseg/libcisam.a
LIBC_V12 = ../lib/libc-v12.a
LIBC_V13 = ../lib/libc-v13.a
LIBPW = ../lib/libPW/build/nonseg/libPW.a
LIBPW_V1 = ../lib/libPW-v1.a

PROGS = ar

# single-file commands, each with its own compiler and its own libc (byte-identical with the original)
SIMPLE=		mv rm rmdir write size strip ranlib sum pr cpio clist cat echo cmp chmod chgrp chown pwd kill sleep tail uname tee du env nohup gets sort touch grep nl su mkdir find mkstr test tr nice od df time date dd regcmp who diff newgrp passwd mail echo2 printenv whereis dog gpasswd egrep nm file stty ls login unlink link chroot clri devnm dcheck setmnt update cron umount wall mknod labelit ncheck mount getty mkfs init fsdb fsck icheck setlp kdb ttyconfig chmog datem UGETTY shut upkeep calprog makekey atrun diff3prog diffh reset line tabs cut xstr paste tty xargs getopt cal pcat code wc logname banner unpack mesg split hyphen pwck crypt checkeq expand col join comm cb checkcw fgrep id tsort uniq ptx pack man sdiff prof expr csplit timex cw ct cu deroff users daytime getNAME talk apropos whoami head look script strings quot at whatis grpck whois dfilter objhdr objdu objsu sprof flow bcheck

FILES=		getud putud bcmp bd dump dumpdir restor sync tar gld
CLEANFILES=	sync.o ar.o  getud.o  putud.o  bcmp.o  bd.o
SUBDIRS=	remote ps pstat csh sh adb doscopy BOOT0 pburn standalone verify copydisk format cc cas cc/cpp cc/cparse cc/codgen cc/popt cc/gopt dc ed make ld sld text sccs zsc cref spell lint ex me yacc more bc m4 error acct uucp tabset pub fse plz plz/cg plz/uimage plz/asm plz/sys units news queuer backend problems screen lex sed ctags awk comm.d zmenu

all: $(PROGS) $(FILES) $(SIMPLE) subdirs

# shipped: everything built with the shipped cc and scc and -DSHIPPED, which switches the sources to what the shipped libc and
# cc need (the old libc's readsym, sprintf value, swap_quad; the exit status of size); the headers of /usr/include (OLDV7
# empty), the start-up files of /lib (CRT0MODE: copied from /lib), the libraries of /lib and /usr/lib. /lib/libc.a,
# crt0.o, slibc.a, scrt0.o are meant to be those of `make shipped` in ../lib/libc (the shipped sources with the bugs of the
# original fixed, -DSHIPPED; checkall puts them over /lib with Z8K_OVERLAY). Without -DSHIPPED the bytes of the originals
# are rebuilt. The files of /lib are not made here: empty rules below.
SHIPFLAGS = -O -DSHIPPED
# LINTINC: the lint libraries from the headers of /usr/include.
# SHIP: -DSHIPPED for the rules that do not take CFLAGS (empty in the byte-identical build; a variable of the command
# line, so every sub-make has it)
SHIP =
SHIPCC = PLZ= OLDV7= NOOPT=-DSHIPPED SHIP=-DSHIPPED LINTINC= CCS=cc CRT0MODE=1 CC=cc CCV0=cc CCV0P=cc CCV1=cc CCV1R=cc CCV1P=cc CCV1L=cc CCV1J=cc CCVM=cc CCVQ=cc CCVZ=cc CFLAGS="$(SHIPFLAGS)" LIBC_V1=/lib/libc.a LIBC_V2=/lib/libc.a LIBC_V3=/lib/libc.a LIBC_V4=/lib/libc.a LIBC_V6=/lib/libc.a LIBC_V10=/lib/libc.a LIBC_V11=/lib/libc.a LIBC_V7=/lib/libc.a LIBC_V8=/lib/libc.a LIBC_V9=/lib/libc.a LIBC_V12=/lib/libc.a LIBC_V13=/lib/libc.a LIBC_V15=/lib/libc.a LIBC_V16=/lib/libc.a LIBPW=/usr/lib/libPW.a LIBPW_V1=/usr/lib/libPW.a TERMLIB=/usr/lib/libtermlib.a LIBCISAM=/usr/lib/libcisam.a SLIBC=/lib/slibc.a SCRT0=/lib/scrt0.o

shipped:
	$(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) $(PROGS) $(FILES) $(SIMPLE) $(SHIPCC) LIBC=/lib/libc.a
	for d in $(SUBDIRS) ; do \
		case $$d in \
		sld) X="SCC=scc LIBC=/lib/slibc.a" ;; \
		fse) X="CC=scc" ;; \
		more) X='CC=cc CFLAGS="$(SHIPFLAGS) -I." LIBC=/lib/libc.a TERMLIB=/usr/lib/libtermlib.a' ;; \
		ps) X="SCCVK=scc LIBC=/lib/slibc.a" ;; \
		pstat) X="SCC=scc SCCVK=scc LIBC=/lib/slibc.a" ;; \
		cc/gopt) X="SCC=scc SLD=sld LIBC=/lib/slibc.a" ;; \
		cas) X="SCC=scc SLIBC=/lib/slibc.a SCCFLAGS=\"$(SHIPFLAGS)\"" ;; \
		yacc) X="SCCV1=scc SLD=sld SLIBC=/lib/slibc.a SCCFLAGS=\"$(SHIPFLAGS)\"" ;; \
		cc/cpp|cc/cparse|cc/codgen|cc/popt|cc|dc|ed|bc|m4|comm.d|error|ld|sh|csh|units|sed|ctags) X="LIBC=/lib/libc.a" ;; \
		text) X="LIBC=/lib/libc.a LIBL=/lib/libl.a" ;; \
		spell) X="LIBC=/lib/libc.a SPLIT=-i" ;; \
		acct|problems) X="LIBC=/lib/libc.a" ;; \
		backend) X="LIBC_V17=/lib/libc.a" ;; \
		lex) X="LIBC=/lib/libc.a LIBY=/lib/liby.a" ;; \
		awk) X="LIBC=/lib/libc.a LIBM=/lib/libm.a" ;; \
		remote) X="LIBC_V14=" ;; \
		plz|plz/uimage|plz/sys) X="LIBC=/lib/libc.a" ;; \
		plz/asm) X="LIBC=/lib/libc.a BSS=0x7000" ;; \
		plz/cg) X="LIBC=/lib/libc.a BSS=0xaa00" ;; \
		zmenu) X="LIBC=/lib/libc.a LIBCURSES=/usr/lib/libcurses.a TERMLIB=/usr/lib/libtermlib.a" ;; \
		screen) X="LIBC=/lib/libc.a LIBSCREEN=/usr/lib/libscreen.a LIBCURSES=/usr/lib/libcurses.a TERMLIB=/usr/lib/libtermlib.a" ;; \
		ex) X="CCV0A=cc TERMLIB=/usr/lib/libtermlib.a LIBC_V18=/lib/libc.a" ;; \
		adb) X="LIBU=/usr/lib/libu8000.a" ;; \
		*) X="" ;; \
		esac ; \
		(cd $$d ; eval $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) all '$(SHIPCC)' $$X) || exit 1 ; \
	done

/lib/libc.a /lib/slibc.a /lib/scrt0.o /usr/lib/libtermlib.a /usr/lib/libPW.a /usr/lib/libcisam.a:

subdirs:
	for d in $(SUBDIRS); do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) all) || exit 1 ; done

# getud, putud, bcmp, bd (and local in remote/, fc in fse/): the name of the scratch file of the original cc is patched in at
# a fixed offset of the byte-identical build; make shipped ($(SHIP) set) has another layout, there the offset is other data
# (in bd, getud, putud the statics of malloc: the first malloc looped)
getud: getud.c
	$(CC) $(SHIP) -o $@ getud.c
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching getud with scratchfilename used in original cc (contains PID)" ; \
		dd if=getud of=getud1 bs=1 count=6975 >/dev/null 2>&1 ; \
		/bin/echo -n '524.o' >>getud1 ; \
		dd if=getud of=getud2 bs=1 skip=6980 >/dev/null 2>&1 ; \
		cat getud2 >> getud1 ; \
		mv getud1 getud ; \
		rm getud2 ; \
	fi

putud: putud.c
	$(CC) $(SHIP) -o $@ putud.c
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching putud with scratchfilename used in original cc (contains PID)" ; \
		dd if=putud of=putud1 bs=1 count=6885 >/dev/null 2>&1 ; \
		/bin/echo -n '330.o' >>putud1 ; \
		dd if=putud of=putud2 bs=1 skip=6890 >/dev/null 2>&1 ; \
		cat putud2 >> putud1 ; \
		mv putud1 putud ; \
		rm putud2 ; \
	fi

# bcmp: a WEGA program (no System III source), separate I and D (-i), not stripped: the name of its object in the symbol table
# is the scratch file of the original cc, cc.211.o (the PID)
bcmp: bcmp.c
	$(CC) -i -O $(SHIP) -o $@ bcmp.c
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching bcmp with scratchfilename used in original cc (contains PID)" ; \
		dd if=bcmp of=bcmp1 bs=1 count=6965 >/dev/null 2>&1 ; \
		/bin/echo -n '211.o' >>bcmp1 ; \
		dd if=bcmp of=bcmp2 bs=1 skip=6970 >/dev/null 2>&1 ; \
		cat bcmp2 >> bcmp1 ; \
		mv bcmp1 bcmp ; \
		rm bcmp2 ; \
	fi

# bd: a WEGA program (no System III source), not stripped: the name of its object in the symbol table is the scratch file of
# the original cc, cc.818.o (the PID)
bd: bd.c
	$(CC) -O $(SHIP) -o $@ bd.c
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching bd with scratchfilename used in original cc (contains PID)" ; \
		dd if=bd of=bd1 bs=1 count=6539 >/dev/null 2>&1 ; \
		/bin/echo -n '818.o' >>bd1 ; \
		dd if=bd of=bd2 bs=1 skip=6544 >/dev/null 2>&1 ; \
		cat bd2 >> bd1 ; \
		mv bd1 bd ; \
		rm bd2 ; \
	fi

dump.o: dump.c
	$(CC) $(CFLAGS) -c dump.c
dump: dump.o
	$(LD) -e start -o $@ /lib/crt0.o dump.o -lc

dumpdir.o: dumpdir.c
	$(CC) $(CFLAGS) -c $@ dumpdir.c
dumpdir: dumpdir.o
	$(LD) -e start -o $@ /lib/crt0.o dumpdir.o -lc

restor.o: restor.c
	$(CC) $(CFLAGS) -c $@ restor.c
restor: restor.o
	$(LD) -e start -o $@ /lib/crt0.o restor.o -lc

tar.o: tar.c
	$(CC) $(CFLAGS) -c $@ tar.c
tar: tar.o
	$(LD) -e start -o $@ /lib/crt0.o tar.o -lc

# gld: /bin/gld (segmented), the loader of the segmented programs, "wega 6/22/88 09:30 gld.c V1.0 (C) ZFT-KEAW" (its
# identification string; no SCCS stamp, no crt0 stamp). WEGA's own development; the source is the lld of the Akademie
# der Wissenschaften (contrib/lcc/cmd/lld.c, "string table version for P8000"; its later version, a guess), taken back: the
# default directories /lib, /usr/lib, /z/bin/lib, no file symbols (mkfsym, fsyms), fixed origins of data and bss, round
# with an int, signed counts in bwrite and bflush1, int sizes in load2td, the order of some cases. By the shipped scc
# without -O, the plain scrt0.o and the shipped slibc.a; sld -z as ps.
gld: gld.o $(SCRT0) $(SLIBC)
	$(SLD) -z -e start -o $@ $(SCRT0) gld.o $(SLIBC)

gld.o: gld.c
	$(SCC) $(SHIP) -c gld.c

# ccvm (CCVM): the cparse of the programs of 11/18/83 (OLD_D1S, host/OLDCC.md vm): ar, cmp, cpio, diff, du, grep,
# mail, nl, pr, who (and make and remote in their directories)
ar.o: ar.c
	$(CCVM) $(CFLAGS) -c ar.c

ar: ar.o crt0-ar.o
	$(LD) -e start -o $@ crt0-ar.o ar.o $(LIBC)

crt0-ar.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh ar > $@

crt0-ar.o: crt0-ar.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-ar.s; fi

crt0-sync.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh sync > $@

crt0-sync.o: crt0-sync.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-sync.s; fi

# sync: ccv0, libc-v1 (byte-identical with cc; make shipped: CCV0=cc)
sync.o: sync.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c sync.c
sync: crt0-sync.o sync.o $(LIBC_V1)
	$(LD) -o $@ -e start crt0-sync.o sync.o $(LIBC_V1)

# The single-file commands: each with its own compiler (as before in their own Makefiles), its own libc
# and its own start-up file crt0-NAME.o. -I../head/oldv7: the stdio.h of the time.
# mv: also cp and ln (hard links), byte-identical with the originals
mv.o: mv.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c mv.c
mv: crt0-mv.o mv.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-mv.o mv.o $(LIBC_V6)

rm.o: rm.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c rm.c
rm: crt0-rm.o rm.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-rm.o rm.o $(LIBC_V6)

rmdir.o: rmdir.c
	$(CCV1J) $(CFLAGS) $(OLDV7) -c rmdir.c
rmdir: crt0-rmdir.o rmdir.o $(LIBC_V10)
	$(LD) -e start -o $@ crt0-rmdir.o rmdir.o $(LIBC_V10)

write.o: write.c
	$(CCV1J) $(CFLAGS) $(OLDV7) -c write.c
write: crt0-write.o write.o $(LIBC_V10)
	$(LD) -e start -o $@ crt0-write.o write.o $(LIBC_V10)

size.o: size.c
	$(CCV1L) $(CFLAGS) -c size.c
size: crt0-size.o size.o $(LIBC_V3)
	$(LD) -e start -o $@ crt0-size.o size.o $(LIBC_V3)

clist.o: clist.c
	$(CCV0P) $(CFLAGS) $(OLDV7) -c clist.c
clist: crt0-clist.o clist.o $(LIBC_V2)
	$(LD) -e start -o $@ crt0-clist.o clist.o $(LIBC_V2)

# cat: ccv0p (byte-identical with ccv0 too; 10/82, 11/82 next to lp, lp_ban 11/22/82); mkstr: ccv0 (main)
cat.o: cat.c
	$(CCV0P) $(CFLAGS) $(OLDV7) -c cat.c
cat: crt0-cat.o cat.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-cat.o cat.o $(LIBC_V11)

echo.o: echo.c
	$(CCV0) $(CFLAGS) -c echo.c
echo: crt0-echo.o echo.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-echo.o echo.o $(LIBC_V1)

cmp.o: cmp.c
	$(CCVM) $(CFLAGS) -c cmp.c
cmp: crt0-cmp.o cmp.o
	$(LD) -e start -o $@ crt0-cmp.o cmp.o -lc

chmod.o: chmod.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c chmod.c
chmod: crt0-chmod.o chmod.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-chmod.o chmod.o $(LIBC_V1)

chgrp.o: chgrp.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c chgrp.c
chgrp: crt0-chgrp.o chgrp.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-chgrp.o chgrp.o $(LIBC_V6)

chown.o: chown.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c chown.c
chown: crt0-chown.o chown.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-chown.o chown.o $(LIBC_V6)

pwd.o: pwd.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c pwd.c
pwd: crt0-pwd.o pwd.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-pwd.o pwd.o $(LIBC_V1)

reset.o: reset.c
	$(CC) $(CFLAGS) -c reset.c
reset: crt0-reset.o reset.o $(LIBC)
	$(LD) -e start -o $@ crt0-reset.o reset.o $(LIBC)

line.o: line.c
	$(CCV0) $(CFLAGS) -c line.c
line: crt0-line.o line.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-line.o line.o $(LIBC_V1)

tabs.o: tabs.c
	$(CCV0) $(PLZ) $(CFLAGS) -c tabs.c
tabs: crt0-tabs.o tabs.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-tabs.o tabs.o $(LIBC_V1)

cut.o: cut.c
	$(CCV0) $(CFLAGS) -c cut.c
cut: crt0-cut.o cut.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-cut.o cut.o $(LIBC_V1)

xstr.o: xstr.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c xstr.c
xstr: crt0-xstr.o xstr.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-xstr.o xstr.o $(LIBC_V11)

# file: file.c of System III rewritten by WEGA (file.c 1.2 07/24/82: Z8000, PLZ, s.out); ccv0, libc-v1
file.o: file.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c file.c
file: crt0-file.o file.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-file.o file.o $(LIBC_V1)

kill.o: kill.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c kill.c
kill: crt0-kill.o kill.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-kill.o kill.o $(LIBC_V1)

sleep.o: sleep.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c sleep.c
sleep: crt0-sleep.o sleep.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-sleep.o sleep.o $(LIBC_V1)

tail.o: tail.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c tail.c
tail: crt0-tail.o tail.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-tail.o tail.o $(LIBC_V1)

uname.o: uname.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c uname.c
uname: crt0-uname.o uname.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-uname.o uname.o $(LIBC_V6)

unlink.o: unlink.c
	$(CCV0) $(CFLAGS) -c unlink.c
unlink: crt0-unlink.o unlink.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-unlink.o unlink.o $(LIBC_V1)

link.o: link.c
	$(CCV0) $(CFLAGS) -c link.c
link: crt0-link.o link.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-link.o link.o $(LIBC_V1)

chroot.o: chroot.c
	$(CCV1) $(CFLAGS) -c chroot.c
chroot: crt0-chroot.o chroot.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-chroot.o chroot.o $(LIBC_V4)

devnm.o: devnm.c
	$(CCV1) $(CFLAGS) -c devnm.c
devnm: crt0-devnm.o devnm.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-devnm.o devnm.o $(LIBC_V4)

dcheck.o: dcheck.c
	$(CCV0) $(PLZ) $(CFLAGS) -c dcheck.c
dcheck: crt0-dcheck.o dcheck.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-dcheck.o dcheck.o $(LIBC_V1)
# setmnt: System III setmnt.c (2.2 03/03/83)
setmnt.o: setmnt.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c setmnt.c
setmnt: crt0-setmnt.o setmnt.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-setmnt.o setmnt.o $(LIBC_V9)
# umount: System III umount.c (2.2 03/03/83)
umount.o: umount.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c umount.c
umount: crt0-umount.o umount.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-umount.o umount.o $(LIBC_V9)
# wall: V7 wall.c (1.1 07/23/82)
wall.o: wall.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c wall.c
wall: crt0-wall.o wall.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-wall.o wall.o $(LIBC_V1)
# mknod: System III mknod.c (2.2 02/24/83)
mknod.o: mknod.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c mknod.c
mknod: crt0-mknod.o mknod.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-mknod.o mknod.o $(LIBC_V9)
# labelit: System III labelit.c as WEGA changed it (2.2 02/11/83), ccv1, libc-v16 (with more and init)
labelit.o: labelit.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c labelit.c
labelit: crt0-labelit.o labelit.o $(LIBC_V16)
	$(LD) -e start -o $@ crt0-labelit.o labelit.o $(LIBC_V16)
# ncheck: System III ncheck.c with the WEGA sccsid (2.1 11/18/83), the shipped cc (ccvm adds a frame word to pname, lookup, getline) and libc, split I/D
ncheck.o: ncheck.c
	$(CC) $(CFLAGS) -c ncheck.c
ncheck: crt0-ncheck.o ncheck.o
	$(LD) -i -e start -o $@ crt0-ncheck.o ncheck.o -lc
# mount: System III mount.c as WEGA changed it (2.3 03/03/83), ccv1, libc-v6
mount.o: mount.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c mount.c
mount: crt0-mount.o mount.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-mount.o mount.o $(LIBC_V6)
# getty: Plexus getty.c as WEGA changed it (2.5 01/03/84) and ttytype.c (as login, here built by the shipped cc: gttytype.o), termcap of libtermlib, the shipped cc and libc, split I/D; GETTY a link
getty.o: getty.c
	$(CC) $(CFLAGS) -c getty.c
gttytype.o: ttytype.c
	cp ttytype.c gttytype.c ; $(CC) $(CFLAGS) -c gttytype.c ; rm -f gttytype.c
getty: crt0-getty.o getty.o gttytype.o $(TERMLIB)
	$(LD) -i -e start -o $@ crt0-getty.o getty.o gttytype.o $(TERMLIB) -lc
# UGETTY: getty without its output (prompt, echo). WEGA's binary is getty with the 8 calls of puts and putchr patched to nop:
# the byte-identical build patches the linked getty (ugetty.sh, it checks the calls first); the shipped build ($(SHIP) set)
# compiles getty.c with -DUGETTY, as its code has other offsets
UGETTY: getty ugetty.sh crt0-getty.o gttytype.o $(TERMLIB)
	if [ -n "$(SHIP)" ]; then cp getty.c ugetty.c ; $(CC) $(CFLAGS) -DUGETTY -c ugetty.c ; rm -f ugetty.c ; $(LD) -i -e start -o $@ crt0-getty.o ugetty.o gttytype.o $(TERMLIB) -lc ; else sh ugetty.sh getty $@ ; fi
# mkfs: System III mkfs.c as WEGA changed it (1.5 12/12/83), the shipped cc and libc
mkfs.o: mkfs.c
	$(CC) $(CFLAGS) -c mkfs.c
mkfs: crt0-mkfs.o mkfs.o
	$(LD) -e start -o $@ crt0-mkfs.o mkfs.o -lc
# init: System III init.c as WEGA changed it (2.5 04/14/83; strchr as System III, 2026-12-08) and ttytype.c (as login),
# termcap of libtermlib, ccv1, libc-v9 (the libc of its time: login, ct, text_nf; owner 2026-12-08); INIT a link
init.o: init.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c init.c
init: crt0-init.o init.o ttytype.o $(TERMLIB) $(LIBC_V9)
	$(LD) -e start -o $@ crt0-init.o init.o ttytype.o $(TERMLIB) $(LIBC_V9)
# fsdb: System III fsdb.c as WEGA changed it (3.2 09/01/83), ccvm, libc-v8
fsdb.o: fsdb.c
	$(CCVM) $(CFLAGS) -c fsdb.c
fsdb: crt0-fsdb.o fsdb.o $(LIBC_V8)
	$(LD) -e start -o $@ crt0-fsdb.o fsdb.o $(LIBC_V8)
# fsck: the Plexus fsck.c as WEGA changed it (1.6 11/18/83), ccvm (the shipped cc misses its frame words), libc.a
fsck.o: fsck.c
	$(CCVM) $(CFLAGS) -c fsck.c
fsck: crt0-fsck.o fsck.o
	$(LD) -e start -o $@ crt0-fsck.o fsck.o -lc
# icheck: V7 icheck.c as WEGA changed it (1.2 03/11/83), ccv1, libc-v6 (atol 0_1, l3 0_2 added for it)
icheck.o: icheck.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c icheck.c
icheck: crt0-icheck.o icheck.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-icheck.o icheck.o $(LIBC_V6)
# setlp: no source known, written from the binary (1.3 10/25/83), the shipped cc, libc-v12
setlp.o: setlp.c
	$(CC) $(CFLAGS) -c setlp.c
setlp: crt0-setlp.o setlp.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-setlp.o setlp.o $(LIBC_V12)
# kdb: no source known, written from the binary (1.1 08/31/83), ccvm, libc-v8 (perror, errlst, nlist, strncmp added for it)
kdb.o: kdb.c
	$(CCVM) $(CFLAGS) -c kdb.c
kdb: crt0-kdb.o kdb.o $(LIBC_V8)
	$(LD) -e start -o $@ crt0-kdb.o kdb.o $(LIBC_V8)
# ttyconfig: no source known, written from the binary (1.7 11/18/83), ccvm, libc.a
ttyconfig.o: ttyconfig.c
	$(CCVM) $(CFLAGS) -c ttyconfig.c
ttyconfig: crt0-ttyconfig.o ttyconfig.o 
	$(LD) -e start -o $@ crt0-ttyconfig.o ttyconfig.o -lc
# chmog: no source known, written from the binary (1.3 03/25/83), ccv1, libc-v6; chog a link
chmog.o: chmog.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c chmog.c
chmog: crt0-chmog.o chmog.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-chmog.o chmog.o $(LIBC_V6)
# datem: no source known, written from the binary (1.6 03/03/83), ccv1
datem.o: datem.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c datem.c
datem: crt0-datem.o datem.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-datem.o datem.o $(LIBC_V6)
# shut: no source known, written from the binary (1.6 11/24/82), ccv1, libc-v13
shut.o: shut.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c shut.c
shut: crt0-shut.o shut.o $(LIBC_V13)
	$(LD) -e start -o $@ crt0-shut.o shut.o $(LIBC_V13)
# upkeep: no source known, written from the binary (1.6 11/22/83), ccv0p with the shipped headers, libc-v7
upkeep.o: upkeep.c
	$(CCV0P) $(CFLAGS) -c upkeep.c
upkeep: crt0-upkeep.o upkeep.o $(LIBC_V7)
	$(LD) -e start -o $@ crt0-upkeep.o upkeep.o $(LIBC_V7)
# calprog: System III calprog.c (2.1 07/23/82) with the WEGA sccsid, the egrep pattern of the original (a tab in the class, %d/ without 0)
calprog.o: calprog.c
	$(CCV0) $(PLZ) $(CFLAGS) -c calprog.c
calprog: crt0-calprog.o calprog.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-calprog.o calprog.o $(LIBC_V1)

# makekey: System III makekey.c (1.1 07/24/82) with the WEGA sccsid, ccv0; libc-v1 with crypt 0_2 (cut from the original)
makekey.o: makekey.c
	$(CCV0) $(PLZ) $(CFLAGS) -c makekey.c
makekey: crt0-makekey.o makekey.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-makekey.o makekey.o $(LIBC_V1)

# atrun: V7 atrun.c with the edits of WEGA (1.3 07/23/82: the mode check of the at file, csh or sh by its first character,
# the close(fp) of a FILE pointer kept), ccv0; libc-v1 with scanf 0_3, doscan 0_5, nice, setgid. Open: main (the sixth
# argument of sscanf goes through a temporary in every compiler, the original loads it directly) and innum of doscan
atrun.o: atrun.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c atrun.c
atrun: crt0-atrun.o atrun.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-atrun.o atrun.o $(LIBC_V1)
# diff3prog: System III diff3prog.c (1.1 07/23/82) with the WEGA sccsid; the stdio.h of the time (oldv7: the V7 getc)
diff3prog.o: diff3prog.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c diff3prog.c
diff3prog: crt0-diff3prog.o diff3prog.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-diff3prog.o diff3prog.o $(LIBC_V1)
# diffh: System III diffh.c with the WEGA sccsid (1.3 01/26/83) and its changes: exit status 1 when the files differ, output()
# without a value (each caller returns 1), cmp without the debug print
diffh.o: diffh.c
	$(CCV1) $(CFLAGS) -c diffh.c
diffh: crt0-diffh.o diffh.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-diffh.o diffh.o $(LIBC_V4)
# update: no source known, written from the binary (1.2 03/31/83)
update.o: update.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c update.c
update: crt0-update.o update.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-update.o update.o $(LIBC_V9)
# cron: System III cron.c (2.1 07/23/82)
cron.o: cron.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c cron.c
cron: crt0-cron.o cron.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-cron.o cron.o $(LIBC_V1)

clri.o: clri.c
	$(CCV0) $(PLZ) $(CFLAGS) -c clri.c
clri: crt0-clri.o clri.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-clri.o clri.o $(LIBC_V1)

# test: V7 test.c with the operators of System III (sh/test.c: -x -c -b -u -g -k, access)
test.o: test.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c test.c
test: crt0-test.o test.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-test.o test.o $(LIBC_V6)

# tr: System III tr.c with the usage message of WEGA (fprintf), the WEGA sccsid
tr.o: tr.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c tr.c
tr: crt0-tr.o tr.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-tr.o tr.o $(LIBC_V6)
# nice: V7 nice.c with exit(2) and the WEGA sccsid (libc-v4.a: fputs 0_2, execvp 0_2, sleep 0_3)
nice.o: nice.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c nice.c
nice: crt0-nice.o nice.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-nice.o nice.o $(LIBC_V4)
# od: System III od.c with the main of WEGA (hd by argv[0], the name in the message, base per option, exit(1)), putn of base in cput; ccv1l (the compiler of 01/14/83, as lex and size)
od.o: od.c
	$(CCV1L) $(CFLAGS) $(OLDV7) -c od.c
od: crt0-od.o od.o $(LIBC_V3)
	$(LD) -e start -o $@ crt0-od.o od.o $(LIBC_V3)
# df: System III df.c as WEGA changed it: the mount table of Nmount entries (getnmount: nlist of /wega, /dev/kmem, calloc), free blocks counted from the super-block (no ustat), sync; partial: alloc, calloc
df.o: df.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c df.c
df: crt0-df.o df.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-df.o df.o $(LIBC_V6)
# login: System III login.c as WEGA changed it (the node name in the prompt, -name and a leading - for no motd, /bin/csh,
# HOME SHELL PATH LOGNAME TERM put into the environment of getty, motd by fgets, mail in /usr/spool/mail) and ttytype.c
# (the type from /etc/ttytype; getcl, not called, brings in termcap); ccv1, libc-v9, termcap of libtermlib.
# utscan: the lseek offset as -(long)(char *)sizeof(wtmp): the pointer cast keeps the constant from cparse's folding,
# so the original negates 20L at run time (compare/login/findings.json).
login.o: login.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c login.c
ttytype.o: ttytype.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c ttytype.c
login: crt0-login.o login.o ttytype.o $(TERMLIB) $(LIBC_V9)
	$(LD) -e start -o $@ crt0-login.o login.o ttytype.o $(TERMLIB) $(LIBC_V9)
# time: written from /bin/time (WEGA's own output); register p in front of the longs (its frame place, OLD_D1)
time.o: time.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c time.c
time: crt0-time.o time.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-time.o time.o $(LIBC_V4)
# date: System III date.c as WEGA changed it (-u, the usage message, ftime for the zone, asctime and printf for the output); register tzn in front of tb (its frame place, OLD_D1)
date.o: date.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c date.c
date: crt0-date.o date.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-date.o date.o $(LIBC_V6)
# dd: System III dd.c as WEGA changed it (files=, chkres: the message of reserv(1), the zero count message); ddname behind number (the place of the string), an unused label sync: (ibc = ibs in r2), libc-v13 (open 0_1)
dd.o: dd.c
	$(CCV1R) $(CFLAGS) $(OLDV7) -c dd.c
dd: crt0-dd.o dd.o $(LIBC_V13)
	$(LD) -e start -o $@ crt0-dd.o dd.o $(LIBC_V13)
# regcmp: System III regcmp.c (char %s[] = {, the WEGA sccsid), ccv1; libPW-v1.a: its regcmp 0_1 is the source of the
# libPW member (../lib/libPW/regcmp.c) built by ccv1l, the compiler of lex (host/OLDCC.md, v1l)
regcmp.o: regcmp.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c regcmp.c
regcmp: crt0-regcmp.o regcmp.o $(LIBPW_V1) $(LIBC_V4)
	$(LD) -e start -o $@ crt0-regcmp.o regcmp.o $(LIBPW_V1) $(LIBC_V4)
# who: System III who.c with -g (the group) and the WEGA messages, ccvm and libc
who.o: who.c
	$(CCVM) $(CFLAGS) -c who.c
who: crt0-who.o who.o
	$(LD) -e start -o $@ crt0-who.o who.o -lc
# diff: diff.c of Plexus (as System III) with the WEGA sccsid, ccvm (the frame words of prepare, equiv, main, stone: OLD_D1S) and libc, split I/D
diff.o: diff.c
	$(CCVM) $(CFLAGS) -c diff.c
diff: crt0-diff.o diff.o
	$(LD) -i -e start -o $@ crt0-diff.o diff.o -lc
# newgrp: V7 newgrp.c as WEGA changed it (no argument: the passwd group; root; stderr; done starts the shell as -name), the shipped cc, libc-v12.a
newgrp.o: newgrp.c
	$(CC) $(CFLAGS) -c newgrp.c
newgrp: crt0-newgrp.o newgrp.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-newgrp.o newgrp.o $(LIBC_V12)
# passwd: System III passwd.c with the lock of WEGA (lkdata/unlk of the passwd file), chmod 0644, a spare long in main (the frame); ccv1, libc-v4.a
passwd.o: passwd.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c passwd.c
passwd: crt0-passwd.o passwd.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-passwd.o passwd.o $(LIBC_V4)
# mail: System III mail.c as WEGA changed it (/usr/spool/mail, setret, ~ in getarg, setuid in system, getuid for chown; an unused <sys/dir.h> for the frame words of OLD_D1S), ccvm, libc-v12.a; rmail is a link
mail.o: mail.c
	$(CCVM) $(CFLAGS) -c mail.c
mail: crt0-mail.o mail.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-mail.o mail.o $(LIBC_V12)
# echo2: the echo of V7 on stderr (written from /bin/echo2), ccv0, libc-v1.a
echo2.o: echo2.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c echo2.c
echo2: crt0-echo2.o echo2.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-echo2.o echo2.o $(LIBC_V1)
# printenv: 2BSD printenv.c (Bill Joy) with the WEGA sccsid, ccv0, libc-v1.a
printenv.o: printenv.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c printenv.c
printenv: crt0-printenv.o printenv.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-printenv.o printenv.o $(LIBC_V1)
# whereis: 2.9BSD whereis.c as WEGA changed it, ccv0, libc-v1.a
whereis.o: whereis.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c whereis.c
whereis: crt0-whereis.o whereis.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-whereis.o whereis.o $(LIBC_V1)
# dog: written from /bin/dog (WEGA, no source), ccv1, libc-v6.a
dog.o: dog.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c dog.c
dog: crt0-dog.o dog.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-dog.o dog.o $(LIBC_V6)
# gpasswd: written from /bin/gpasswd (WEGA, after System III passwd.c), the shipped cc, libc-v12.a
gpasswd.o: gpasswd.c
	$(CC) $(CFLAGS) -c gpasswd.c
gpasswd: crt0-gpasswd.o gpasswd.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-gpasswd.o gpasswd.o $(LIBC_V12)




















# tee: libc-v4 (01/83, as the programs of its time; the shipped libc.a fits too)
tee.o: tee.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c tee.c
tee: crt0-tee.o tee.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-tee.o tee.o $(LIBC_V4)

du.o: du.c
	$(CCVM) $(CFLAGS) -c du.c
du: crt0-du.o du.o
	$(LD) -e start -o $@ crt0-du.o du.o -lc

env.o: env.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c env.c
env: crt0-env.o env.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-env.o env.o $(LIBC_V1)

nohup.o: nohup.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c nohup.c
nohup: crt0-nohup.o nohup.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-nohup.o nohup.o $(LIBC_V1)

gets.o: gets.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c gets.c
gets: crt0-gets.o gets.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-gets.o gets.o $(LIBC_V1)

sort.o: sort.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c sort.c
sort: crt0-sort.o sort.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-sort.o sort.o $(LIBC_V6)

touch.o: touch.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c touch.c
touch: crt0-touch.o touch.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-touch.o touch.o $(LIBC_V6)

grep.o: grep.c
	$(CCVM) $(CFLAGS) -c grep.c
grep: crt0-grep.o grep.o
	$(LD) -e start -o $@ crt0-grep.o grep.o -lc

# egrep: egrep.y (System III), yacc (the yaccpar of WEGA), y.tab.c -> egrep.c; ccvm (egrep.y 2.2 11/18/83)
egrep.c: egrep.y
	$(YACC) egrep.y ; mv y.tab.c egrep.c
egrep.o: egrep.c
	$(CCVM) $(CFLAGS) -c egrep.c
egrep: crt0-egrep.o egrep.o
	$(LD) -e start -o $@ crt0-egrep.o egrep.o -lc

# nm: nm.c of System III rewritten by WEGA for s.out (nm.c 2.6 11/18/83); ccvm
nm.o: nm.c
	$(CCVM) $(CFLAGS) -c nm.c
nm: crt0-nm.o nm.o
	$(LD) -e start -o $@ crt0-nm.o nm.o -lc

# stty: stty.c of System III with the WEGA speeds (stty.c 2.3 12/21/83), the shipped cc, libc-v15 (its doprnt sets two
# more locals to 0)
stty.o: stty.c
	$(CC) $(CFLAGS) -c stty.c
stty: crt0-stty.o stty.o $(LIBC_V15)
	$(LD) -e start -o $@ crt0-stty.o stty.o $(LIBC_V15)

# ls: the ls of 2BSD/Plexus (bls.c: columns, -C -F -R -m -x) with the WEGA options -D (directories only) -g -o, the names by
# getpwuid/getgrgid, -R collected in pentry, and its own printf (lsprintf) and _doprnt (integers and strings, through
# pputchar) (ls.c 1.7 02/23/83); ccv1, libc-v6
ls.o: ls.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c ls.c
ls: crt0-ls.o ls.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-ls.o ls.o $(LIBC_V6)

nl.o: nl.c
	$(CCVM) $(CFLAGS) -c nl.c
nl: crt0-nl.o nl.o
	$(LD) -e start -o $@ crt0-nl.o nl.o -lc

su.o: su.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c su.c
su: crt0-su.o su.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-su.o su.o $(LIBC_V4)

mkdir.o: mkdir.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c mkdir.c
mkdir: crt0-mkdir.o mkdir.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-mkdir.o mkdir.o $(LIBC_V1)

# find: the stdio.h of the tree (getc with --_cnt < 0 first), not oldv7
find.o: find.c
	$(CCV0P) $(PLZ) $(CFLAGS) -c find.c
find: crt0-find.o find.o $(LIBC_V7)
	$(LD) -e start -o $@ crt0-find.o find.o $(LIBC_V7)

mkstr.o: mkstr.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c mkstr.c
mkstr: crt0-mkstr.o mkstr.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-mkstr.o mkstr.o $(LIBC_V11)

strip.o: strip.c
	$(CCV1) $(CFLAGS) -c strip.c
strip: crt0-strip.o strip.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-strip.o strip.o $(LIBC_V4)

ranlib.o: ranlib.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c ranlib.c
ranlib: crt0-ranlib.o ranlib.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-ranlib.o ranlib.o $(LIBC_V1)

sum.o: sum.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c sum.c
sum: crt0-sum.o sum.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-sum.o sum.o $(LIBC_V1)

paste.o: paste.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c paste.c
paste: crt0-paste.o paste.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-paste.o paste.o $(LIBC_V1)

tty.o: tty.c
	$(CCV0) $(CFLAGS) -c tty.c
tty: crt0-tty.o tty.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-tty.o tty.o $(LIBC_V1)

xargs.o: xargs.c
	$(CCV1) $(CFLAGS) -c xargs.c
xargs: crt0-xargs.o xargs.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-xargs.o xargs.o $(LIBC_V4)

getopt.o: getopt.c
	$(CCV0) $(CFLAGS) -c getopt.c
getopt: crt0-getopt.o getopt.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-getopt.o getopt.o $(LIBC_V1)

cal.o: cal.c
	$(CCV0) $(CFLAGS) -c cal.c
cal: crt0-cal.o cal.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-cal.o cal.o $(LIBC_V1)

pcat.o: pcat.c
	$(CCV0P) $(PLZ) $(CFLAGS) -c pcat.c
pcat: crt0-pcat.o pcat.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-pcat.o pcat.o $(LIBC_V1)

code.o: code.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c code.c
code: crt0-code.o code.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-code.o code.o $(LIBC_V1)

wc.o: wc.c
	$(CCV0) $(CFLAGS) $(OLDV7) -c wc.c
wc: crt0-wc.o wc.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-wc.o wc.o $(LIBC_V1)

banner.o: banner.c
	$(CCV0) $(CFLAGS) -c banner.c
banner: crt0-banner.o banner.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-banner.o banner.o $(LIBC_V1)

unpack.o: unpack.c
	$(CCV0P) $(PLZ) $(CFLAGS) -c unpack.c
unpack: crt0-unpack.o unpack.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-unpack.o unpack.o $(LIBC_V1)

mesg.o: mesg.c
	$(CCV0) $(CFLAGS) -c mesg.c
mesg: crt0-mesg.o mesg.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-mesg.o mesg.o $(LIBC_V1)

split.o: split.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c split.c
split: crt0-split.o split.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-split.o split.o $(LIBC_V1)

hyphen.o: hyphen.c
	$(CCV1) $(CFLAGS) -c hyphen.c
hyphen: crt0-hyphen.o hyphen.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-hyphen.o hyphen.o $(LIBC_V4)

pwck.o: pwck.c
	$(CCV0) $(PLZ) $(CFLAGS) -c pwck.c
pwck: crt0-pwck.o pwck.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-pwck.o pwck.o $(LIBC_V1)

crypt.o: crypt.c
	$(CCV0P) $(CFLAGS) $(OLDV7) -c crypt.c
crypt: crt0-crypt.o crypt.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-crypt.o crypt.o $(LIBC_V11)

checkeq.o: checkeq.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c checkeq.c
checkeq: crt0-checkeq.o checkeq.o $(LIBC_V3)
	$(LD) -e start -o $@ crt0-checkeq.o checkeq.o $(LIBC_V3)

expand.o: expand.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c expand.c
expand: crt0-expand.o expand.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-expand.o expand.o $(LIBC_V11)

col.o: col.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c col.c
col: crt0-col.o col.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-col.o col.o $(LIBC_V1)
join.o: join.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c join.c
join: crt0-join.o join.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-join.o join.o $(LIBC_V1)

comm.o: comm.c
	$(CCVM) $(CFLAGS) -c comm.c
comm: crt0-comm.o comm.o
	$(LD) -e start -o $@ crt0-comm.o comm.o -lc

cb.o: cb.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c cb.c
cb: crt0-cb.o cb.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-cb.o cb.o $(LIBC_V1)

checkcw.o: checkcw.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c checkcw.c
checkcw: crt0-checkcw.o checkcw.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-checkcw.o checkcw.o $(LIBC_V9)

fgrep.o: fgrep.c
	$(CCVM) $(CFLAGS) -c fgrep.c
fgrep: crt0-fgrep.o fgrep.o
	$(LD) -e start -o $@ crt0-fgrep.o fgrep.o -lc

id.o: id.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c id.c
id: crt0-id.o id.o $(LIBC_V6)
	$(LD) -e start -o $@ crt0-id.o id.o $(LIBC_V6)

tsort.o: tsort.c
	$(CCVM) $(CFLAGS) -c tsort.c
tsort: crt0-tsort.o tsort.o
	$(LD) -e start -o $@ crt0-tsort.o tsort.o -lc

uniq.o: uniq.c
	$(CCVM) $(CFLAGS) -c uniq.c
uniq: crt0-uniq.o uniq.o
	$(LD) -e start -o $@ crt0-uniq.o uniq.o -lc

ptx.o: ptx.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c ptx.c
ptx: crt0-ptx.o ptx.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-ptx.o ptx.o $(LIBC_V1)

pack.o: pack.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c pack.c
pack: crt0-pack.o pack.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-pack.o pack.o $(LIBC_V1)

man.o: man.c
	$(CC) $(CFLAGS) -c man.c
man: crt0-man.o man.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-man.o man.o $(LIBC_V12)

sdiff.o: sdiff.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c sdiff.c
sdiff: crt0-sdiff.o sdiff.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-sdiff.o sdiff.o $(LIBC_V1)

prof.o: prof.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c prof.c
prof: crt0-prof.o prof.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-prof.o prof.o $(LIBC_V1)

# expr: V7 expr.y (System III has a hand parser) with the WEGA sccsid, a %union, operators[], LEQ fixed, the unused
# ltoa declaration of System III; yacc (the yaccpar of WEGA),
# y.tab.c -> expr.c; ccvm (expr.y 1.2 11/18/83)
expr.c: expr.y
	$(YACC) expr.y ; mv y.tab.c expr.c
expr.o: expr.c
	$(CCVM) $(CFLAGS) -c expr.c
expr: crt0-expr.o expr.o
	$(LD) -e start -o $@ crt0-expr.o expr.o -lc

# csplit: System III csplit.c with the WEGA sccsid; ccvm (csplit.c 2.1 11/18/83)
csplit.o: csplit.c
	$(CCVM) $(CFLAGS) -c csplit.c
csplit: crt0-csplit.o csplit.o
	$(LD) -e start -o $@ crt0-csplit.o csplit.o -lc

# timex: System III sa/timex.c with the WEGA sccsid, nlist.h (/wega), disk3, struct iostat of the System III elog.h;
# ccv1, oldv7, libc-v9 (timex.c 1.2 02/17/83)
timex.o: timex.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c timex.c
timex: crt0-timex.o timex.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-timex.o timex.o $(LIBC_V9)

# cw: System III cw.c with the WEGA sccsid; the shipped cc, libc-v12 (cw.c 1.1 09/13/83)
cw.o: cw.c
	$(CC) $(CFLAGS) -c cw.c
cw: crt0-cw.o cw.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-cw.o cw.o $(LIBC_V12)

# ct: System III ct.c with the WEGA sccsid (a blank in front, none before 87wega3.2); ccv1, oldv7, libc-v9 (ct.c 2.1
# 07/27/83)
ct.o: ct.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c ct.c
ct: crt0-ct.o ct.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-ct.o ct.o $(LIBC_V9)

# cu: System III cu.c with the changes of WEGA (cu.c 3.6 12/21/83); the shipped cc, libc-v15
cu.o: cu.c
	$(CC) $(CFLAGS) -Dddt -c cu.c
cu: crt0-cu.o cu.o $(LIBC_V15)
	$(LD) -e start -o $@ crt0-cu.o cu.o $(LIBC_V15)

# deroff: System III deroff.c with the WEGA sccsid; ccv0, oldv7, libc-v1 (deroff.c 1.2 07/23/82)
deroff.o: deroff.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c deroff.c
deroff: crt0-deroff.o deroff.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-deroff.o deroff.o $(LIBC_V1)

# users: 4BSD users.c (System III has none) with the WEGA sccsid; ccv0, oldv7, libc-v1 (users.c 1.1 07/24/82)
users.o: users.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c users.c
users: crt0-users.o users.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-users.o users.o $(LIBC_V1)

# daytime: 2BSD daytime.c (System III has none) with the WEGA sccsid, twelve quadrants of five minutes; ccv0, oldv7, libc-v1 (daytime.c 1.1 07/23/82)
daytime.o: daytime.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c daytime.c
daytime: crt0-daytime.o daytime.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-daytime.o daytime.o $(LIBC_V1)

# getNAME: 3BSD getNAME.c (System III has none) with the WEGA sccsid; ccv0p, oldv7, crt0 stamp1, libc-v11 (getNAME.c 1.1 11/01/82)
getNAME.o: getNAME.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c getNAME.c
getNAME: crt0-getNAME.o getNAME.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-getNAME.o getNAME.o $(LIBC_V11)

# talk: V7 write.c with the WEGA sccsid and a handshake (System III has no talk); ccv0, oldv7, libc-v1 (talk.c 1.2 07/24/82)
talk.o: talk.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c talk.c
talk: crt0-talk.o talk.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-talk.o talk.o $(LIBC_V1)

# apropos: 3BSD apropos.c (System III has none) with the WEGA sccsid, "appropriate" spelt right; ccv0p, oldv7, crt0 stamp1, libc-v11 (apropos.c 1.2 11/01/82)
apropos.o: apropos.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c apropos.c
apropos: crt0-apropos.o apropos.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-apropos.o apropos.o $(LIBC_V11)

# whoami: 4BSD whoami.c (System III has none) with the WEGA sccsid, the uid in a variable and another message; ccvm (whoami.c 1.2 11/18/83)
whoami.o: whoami.c
	$(CCVM) $(CFLAGS) -c whoami.c
whoami: crt0-whoami.o whoami.o
	$(LD) -e start -o $@ crt0-whoami.o whoami.o -lc

# head: 3BSD head.c (System III has none) with the WEGA sccsid; ccvm (head.c 1.1 11/18/83)
head.o: head.c
	$(CCVM) $(CFLAGS) -c head.c
head: crt0-head.o head.o
	$(LD) -e start -o $@ crt0-head.o head.o -lc

# look: V7 look.c (System III has none) with the WEGA sccsid; ccv1, oldv7, libc-v9 with puts (look.c 1.3 04/20/83)
look.o: look.c
	$(CCV1) $(CFLAGS) $(OLDV7) -c look.c
look: crt0-look.o look.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-look.o look.o $(LIBC_V9)

# script: 3BSD script.c (System III has none) with the WEGA sccsid; ccv0, oldv7, libc-v1 (script.c 1.2 07/24/82)
script.o: script.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c script.c
script: crt0-script.o script.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-script.o script.o $(LIBC_V1)

# strings: 3BSD strings.c (System III has none) with the WEGA sccsid; ccvm (strings.c 1.3 11/18/83)
strings.o: strings.c
	$(CCVM) $(CFLAGS) -c strings.c
strings: crt0-strings.o strings.o
	$(LD) -e start -o $@ crt0-strings.o strings.o -lc

# quot: V7 quot.c with the WEGA sccsid and changes (getopt, the mounted file systems of /etc/mnttab with getnmount of df,
# a table of 1000 users found by uid); ccvm (quot.c 2.4 11/18/83)
quot.o: quot.c
	$(CCVM) $(CFLAGS) -c quot.c
quot: crt0-quot.o quot.o
	$(LD) -e start -o $@ crt0-quot.o quot.o -lc

# at: V7 at.c with the WEGA sccsid and changes (a first line # is copied and the environment written as csh setenv,
# the file made mode 0440 at the end); ccv0, oldv7, crt0 stamp1, libc-v11 (at.c 1.3 11/01/82)
at.o: at.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c at.c
at: crt0-at.o at.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-at.o at.o $(LIBC_V11)


whatis.o: whatis.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c whatis.c
whatis: crt0-whatis.o whatis.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-whatis.o whatis.o $(LIBC_V11)

grpck.o: grpck.c
	$(CCV0) $(PLZ) $(CFLAGS) $(OLDV7) -c grpck.c
grpck: crt0-grpck.o grpck.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-grpck.o grpck.o $(LIBC_V1)

# whois: no source in WEGA 3.1 (not the network whois of BSD): written from the binary; whois.c 2.5 11/18/83, ccvm
whois.o: whois.c
	$(CCVM) $(CFLAGS) -c whois.c
whois: crt0-whois.o whois.o
	$(LD) -e start -o $@ crt0-whois.o whois.o -lc

# objhdr: a binary of Zilog (objhdr.c 1.5 11/18/83; ZEUS 3.21 has a later build of it), no source in WEGA 3.1: written
# from the binary; ccvm, the shipped libc
objhdr.o: objhdr.c
	$(CCVM) $(CFLAGS) -c objhdr.c
objhdr: crt0-objhdr.o objhdr.o
	$(LD) -e start -o $@ crt0-objhdr.o objhdr.o -lc

# objdu: a binary of Zilog (objdu.c 1.3 11/18/83, ZEUS 3.21 the same), no source in WEGA 3.1: written from the binary;
# ccvm, the shipped libc
objdu.o: objdu.c
	$(CCVM) $(CFLAGS) -c objdu.c
objdu: crt0-objdu.o objdu.o
	$(LD) -e start -o $@ crt0-objdu.o objdu.o -lc

# objsu: a binary of Zilog (objsu.c 1.3 03/25/83, ZEUS 3.21 the same), no source in WEGA 3.1: written from the binary;
# ccv1p (the popt of v1r: 03/83), libc-v9 with goodmagic 0_1
objsu.o: objsu.c
	$(CCV1P) $(CFLAGS) $(OLDV7) -c objsu.c
objsu: crt0-objsu.o objsu.o $(LIBC_V9)
	$(LD) -e start -o $@ crt0-objsu.o objsu.o $(LIBC_V9)

# sprof: a binary of Zilog (sprof.c 2.1 11/01/82, ZEUS 3.21 the same): prof.c for the mon.out of segmon(3) (segmented
# symbols, a table of segment buffers), no -v; ccv0p as prof; libc-v11 (owner 2026-12-08: the libc of the 11/82 programs)
sprof.o: sprof.c
	$(CCV0P) $(PLZ) $(CFLAGS) $(OLDV7) -c sprof.c
sprof: crt0-sprof.o sprof.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-sprof.o sprof.o $(LIBC_V11)
# flow: a binary of Zilog (flow.c 2.3 11/18/83; ZEUS 3.21 has flow.c 2.4), no source known: written from the binary;
# ccvm, the shipped libc
flow.o: flow.c
	$(CCVM) $(CFLAGS) -c flow.c
flow: crt0-flow.o flow.o
	$(LD) -e start -o $@ crt0-flow.o flow.o -lc

# bcheck: the C-ISAM B-tree checker 1.00 (Informix; no SCCS lines, crt0 3.1 03/06/83), no source known: written from the
# binary; ccv1p (the popt without OLD_D20: the loop of chkdict as a plain for), the shipped libcisam (the code of
# /usr/lib/libcisam.a from 0x1660), libc-v9 (lkdata, unlk added for it)
bcheck.o: bcheck.c
	$(CCV1P) $(CFLAGS) -c bcheck.c
bcheck: crt0-bcheck.o bcheck.o $(LIBCISAM) $(LIBC_V9)
	$(LD) -e start -o $@ crt0-bcheck.o bcheck.o $(LIBCISAM) $(LIBC_V9)

# dfilter: no source in WEGA 3.1 (the printer filter of dfilter.1): written from the binary, the names from its symbol
# table (not stripped); the shipped cc without -O, linked as cc -o links (ld -X: no section names of PLZ/ASM) with an
# older /lib/crt0.o (crt0.list: old; as dfilter.t/crt0.o, the name in the symbol table); the PID of the scratch file
# of the original cc (cc.1315.o) and the stamp of malloc.c of its libc.a ("WEGA2 187") are patched in, not in make shipped
dfilter: crt0-dfilter.o dfilter.c
	mkdir -p dfilter.t ; cp crt0-dfilter.o dfilter.t/crt0.o
	$(CC) $(SHIP) -TFdfilter.t/crt0.o -o $@ dfilter.c
	rm -rf dfilter.t
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching dfilter with scratchfilename used in original cc (contains PID) and the stamp of malloc.c" ; \
		dd if=dfilter of=dfilter1 bs=1 count=6952 >/dev/null 2>&1 ; \
		/bin/echo -n 'WEGA2 187' >>dfilter1 ; \
		dd if=dfilter of=dfilter2 bs=1 skip=6961 count=44 >/dev/null 2>&1 ; \
		cat dfilter2 >> dfilter1 ; \
		/bin/echo -n '1315.' >>dfilter1 ; \
		dd if=dfilter of=dfilter2 bs=1 skip=7010 >/dev/null 2>&1 ; \
		cat dfilter2 >> dfilter1 ; \
		mv dfilter1 dfilter ; \
		rm dfilter2 ; \
	fi

logname.o: logname.c
	$(CCV1) $(CFLAGS) -c logname.c
logname: crt0-logname.o logname.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-logname.o logname.o $(LIBPW) $(LIBC_V4)

pr.o: pr.c
	$(CCVM) $(CFLAGS) -c pr.c
pr: crt0-pr.o pr.o
	$(LD) -e start -o $@ crt0-pr.o pr.o -lc

cpio.o: cpio.c
	$(CCVM) $(CFLAGS) -c cpio.c
cpio: crt0-cpio.o cpio.o
	$(LD) -e start -o $@ crt0-cpio.o cpio.o -lc

crt0-mv.s crt0-rm.s crt0-rmdir.s crt0-write.s crt0-size.s crt0-strip.s crt0-ranlib.s crt0-sum.s crt0-pr.s crt0-cpio.s crt0-clist.s crt0-cat.s crt0-echo.s crt0-cmp.s crt0-chmod.s crt0-chgrp.s crt0-chown.s crt0-pwd.s crt0-kill.s crt0-sleep.s crt0-tail.s crt0-uname.s crt0-tee.s crt0-du.s crt0-env.s crt0-nohup.s crt0-gets.s crt0-sort.s crt0-touch.s crt0-grep.s crt0-nl.s crt0-su.s crt0-mkdir.s crt0-find.s crt0-mkstr.s crt0-test.s crt0-tr.s crt0-nice.s crt0-od.s crt0-df.s crt0-time.s crt0-date.s crt0-dd.s crt0-regcmp.s crt0-who.s crt0-diff.s crt0-newgrp.s crt0-passwd.s crt0-mail.s crt0-echo2.s crt0-printenv.s crt0-whereis.s crt0-dog.s crt0-gpasswd.s crt0-egrep.s crt0-nm.s crt0-file.s crt0-stty.s crt0-ls.s crt0-login.s crt0-unlink.s crt0-link.s crt0-chroot.s crt0-clri.s crt0-devnm.s crt0-dcheck.s crt0-setmnt.s crt0-update.s crt0-cron.s crt0-umount.s crt0-wall.s crt0-mknod.s crt0-labelit.s crt0-ncheck.s crt0-mount.s crt0-getty.s crt0-mkfs.s crt0-init.s crt0-fsdb.s crt0-fsck.s crt0-icheck.s crt0-setlp.s crt0-kdb.s crt0-ttyconfig.s crt0-chmog.s crt0-datem.s crt0-shut.s crt0-upkeep.s crt0-calprog.s crt0-makekey.s crt0-atrun.s crt0-diff3prog.s crt0-diffh.s crt0-reset.s crt0-line.s crt0-tabs.s crt0-cut.s crt0-xstr.s crt0-paste.s crt0-tty.s crt0-xargs.s crt0-getopt.s crt0-cal.s crt0-pcat.s crt0-code.s crt0-wc.s crt0-logname.s crt0-banner.s crt0-unpack.s crt0-mesg.s crt0-split.s crt0-hyphen.s crt0-pwck.s crt0-crypt.s crt0-checkeq.s crt0-expand.s crt0-col.s crt0-join.s crt0-comm.s crt0-cb.s crt0-checkcw.s crt0-fgrep.s crt0-id.s crt0-tsort.s crt0-uniq.s crt0-ptx.s crt0-pack.s crt0-man.s crt0-sdiff.s crt0-prof.s crt0-expr.s crt0-csplit.s crt0-timex.s crt0-cw.s crt0-ct.s crt0-cu.s crt0-deroff.s crt0-users.s crt0-daytime.s crt0-getNAME.s crt0-talk.s crt0-apropos.s crt0-whoami.s crt0-head.s crt0-look.s crt0-script.s crt0-strings.s crt0-quot.s crt0-at.s crt0-whatis.s crt0-grpck.s crt0-whois.s crt0-dfilter.s crt0-objhdr.s crt0-objdu.s crt0-objsu.s crt0-sprof.s crt0-flow.s crt0-bcheck.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh `echo $@ | sed -e 's/^crt0-//' -e 's/\.s$$//'` > $@

crt0-mv.o crt0-rm.o crt0-rmdir.o crt0-write.o crt0-size.o crt0-strip.o crt0-ranlib.o crt0-sum.o crt0-pr.o crt0-cpio.o crt0-clist.o crt0-cat.o crt0-echo.o crt0-cmp.o crt0-chmod.o crt0-chgrp.o crt0-chown.o crt0-pwd.o crt0-kill.o crt0-sleep.o crt0-tail.o crt0-uname.o crt0-tee.o crt0-du.o crt0-env.o crt0-nohup.o crt0-gets.o crt0-sort.o crt0-touch.o crt0-grep.o crt0-nl.o crt0-su.o crt0-mkdir.o crt0-find.o crt0-mkstr.o crt0-test.o crt0-tr.o crt0-nice.o crt0-od.o crt0-df.o crt0-time.o crt0-date.o crt0-dd.o crt0-regcmp.o crt0-who.o crt0-diff.o crt0-newgrp.o crt0-passwd.o crt0-mail.o crt0-echo2.o crt0-printenv.o crt0-whereis.o crt0-dog.o crt0-gpasswd.o crt0-egrep.o crt0-nm.o crt0-file.o crt0-stty.o crt0-ls.o crt0-login.o crt0-unlink.o crt0-link.o crt0-chroot.o crt0-clri.o crt0-devnm.o crt0-dcheck.o crt0-setmnt.o crt0-update.o crt0-cron.o crt0-umount.o crt0-wall.o crt0-mknod.o crt0-labelit.o crt0-ncheck.o crt0-mount.o crt0-getty.o crt0-mkfs.o crt0-init.o crt0-fsdb.o crt0-fsck.o crt0-icheck.o crt0-setlp.o crt0-kdb.o crt0-ttyconfig.o crt0-chmog.o crt0-datem.o crt0-shut.o crt0-upkeep.o crt0-calprog.o crt0-makekey.o crt0-atrun.o crt0-diff3prog.o crt0-diffh.o crt0-reset.o crt0-line.o crt0-tabs.o crt0-cut.o crt0-xstr.o crt0-paste.o crt0-tty.o crt0-xargs.o crt0-getopt.o crt0-cal.o crt0-pcat.o crt0-code.o crt0-wc.o crt0-logname.o crt0-banner.o crt0-unpack.o crt0-mesg.o crt0-split.o crt0-hyphen.o crt0-pwck.o crt0-crypt.o crt0-checkeq.o crt0-expand.o crt0-col.o crt0-join.o crt0-comm.o crt0-cb.o crt0-checkcw.o crt0-fgrep.o crt0-id.o crt0-tsort.o crt0-uniq.o crt0-ptx.o crt0-pack.o crt0-man.o crt0-sdiff.o crt0-prof.o crt0-expr.o crt0-csplit.o crt0-timex.o crt0-cw.o crt0-ct.o crt0-cu.o crt0-deroff.o crt0-users.o crt0-daytime.o crt0-getNAME.o crt0-talk.o crt0-apropos.o crt0-whoami.o crt0-head.o crt0-look.o crt0-script.o crt0-strings.o crt0-quot.o crt0-at.o crt0-whatis.o crt0-grpck.o crt0-whois.o crt0-dfilter.o crt0-objhdr.o crt0-objdu.o crt0-objsu.o crt0-sprof.o crt0-flow.o crt0-bcheck.o: crt0-mv.s crt0-rm.s crt0-rmdir.s crt0-write.s crt0-size.s crt0-strip.s crt0-ranlib.s crt0-sum.s crt0-pr.s crt0-cpio.s crt0-clist.s crt0-cat.s crt0-echo.s crt0-cmp.s crt0-chmod.s crt0-chgrp.s crt0-chown.s crt0-pwd.s crt0-kill.s crt0-sleep.s crt0-tail.s crt0-uname.s crt0-tee.s crt0-du.s crt0-env.s crt0-nohup.s crt0-gets.s crt0-sort.s crt0-touch.s crt0-grep.s crt0-nl.s crt0-su.s crt0-mkdir.s crt0-find.s crt0-mkstr.s crt0-test.s crt0-tr.s crt0-nice.s crt0-od.s crt0-df.s crt0-time.s crt0-date.s crt0-dd.s crt0-regcmp.s crt0-who.s crt0-diff.s crt0-newgrp.s crt0-passwd.s crt0-mail.s crt0-echo2.s crt0-printenv.s crt0-whereis.s crt0-dog.s crt0-gpasswd.s crt0-egrep.s crt0-nm.s crt0-file.s crt0-stty.s crt0-ls.s crt0-login.s crt0-unlink.s crt0-link.s crt0-chroot.s crt0-clri.s crt0-devnm.s crt0-dcheck.s crt0-setmnt.s crt0-update.s crt0-cron.s crt0-umount.s crt0-wall.s crt0-mknod.s crt0-labelit.s crt0-ncheck.s crt0-mount.s crt0-getty.s crt0-mkfs.s crt0-init.s crt0-fsdb.s crt0-fsck.s crt0-icheck.s crt0-setlp.s crt0-kdb.s crt0-ttyconfig.s crt0-chmog.s crt0-datem.s crt0-shut.s crt0-upkeep.s crt0-calprog.s crt0-makekey.s crt0-atrun.s crt0-diff3prog.s crt0-diffh.s crt0-reset.s crt0-line.s crt0-tabs.s crt0-cut.s crt0-xstr.s crt0-paste.s crt0-tty.s crt0-xargs.s crt0-getopt.s crt0-cal.s crt0-pcat.s crt0-code.s crt0-wc.s crt0-logname.s crt0-banner.s crt0-unpack.s crt0-mesg.s crt0-split.s crt0-hyphen.s crt0-pwck.s crt0-crypt.s crt0-checkeq.s crt0-expand.s crt0-col.s crt0-join.s crt0-comm.s crt0-cb.s crt0-checkcw.s crt0-fgrep.s crt0-id.s crt0-tsort.s crt0-uniq.s crt0-ptx.s crt0-pack.s crt0-man.s crt0-sdiff.s crt0-prof.s crt0-expr.s crt0-csplit.s crt0-timex.s crt0-cw.s crt0-ct.s crt0-cu.s crt0-deroff.s crt0-users.s crt0-daytime.s crt0-getNAME.s crt0-talk.s crt0-apropos.s crt0-whoami.s crt0-head.s crt0-look.s crt0-script.s crt0-strings.s crt0-quot.s crt0-at.s crt0-whatis.s crt0-grpck.s crt0-whois.s crt0-dfilter.s crt0-objhdr.s crt0-objdu.s crt0-objsu.s crt0-sprof.s crt0-flow.s crt0-bcheck.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ `echo $@ | sed -e 's/\.o$$/.s/'`; fi

install: $(PROGS) $(FILES) $(SIMPLE)
	for file in ar getud putud bcmp bd tar sync gld ; do cp $$file $(PREFIX)/bin/$$file ; done
	for file in chkdiff uuclear whodo ; do cp $$file.sh $(PREFIX)/bin/$$file ; chmod 755 $(PREFIX)/bin/$$file ; done
	for file in ar tar sync gld ; do $(STRIP) $(PREFIX)/bin/$$file ; done
	for file in dump dumpdir restor ; do cp $$file $(PREFIX)/etc/$$file ; $(STRIP) $(PREFIX)/etc/$$file ; done
	cp rm $(PREFIX)/bin/rm ; $(STRIP) $(PREFIX)/bin/rm
	cp rmdir $(PREFIX)/bin/rmdir ; $(STRIP) $(PREFIX)/bin/rmdir
	cp write $(PREFIX)/bin/write ; $(STRIP) $(PREFIX)/bin/write
	cp size $(PREFIX)/bin/size ; $(STRIP) $(PREFIX)/bin/size
	cp strip $(PREFIX)/usr/bin/strip ; $(STRIP) $(PREFIX)/usr/bin/strip
	cp ranlib $(PREFIX)/usr/bin/ranlib ; $(STRIP) $(PREFIX)/usr/bin/ranlib
	cp sum $(PREFIX)/bin/sum ; $(STRIP) $(PREFIX)/bin/sum
	cp test $(PREFIX)/bin/test ; $(STRIP) $(PREFIX)/bin/test
	cp gpasswd $(PREFIX)/bin/gpasswd ; $(STRIP) $(PREFIX)/bin/gpasswd
	cp dog $(PREFIX)/bin/dog ; $(STRIP) $(PREFIX)/bin/dog
	cp whereis $(PREFIX)/bin/whereis ; $(STRIP) $(PREFIX)/bin/whereis
	cp printenv $(PREFIX)/bin/printenv ; $(STRIP) $(PREFIX)/bin/printenv
	cp echo2 $(PREFIX)/bin/echo2 ; $(STRIP) $(PREFIX)/bin/echo2
	cp mail $(PREFIX)/bin/mail ; $(STRIP) $(PREFIX)/bin/mail ; rm -f $(PREFIX)/bin/rmail ; ln $(PREFIX)/bin/mail $(PREFIX)/bin/rmail
	cp passwd $(PREFIX)/bin/passwd ; $(STRIP) $(PREFIX)/bin/passwd
	cp newgrp $(PREFIX)/bin/newgrp ; $(STRIP) $(PREFIX)/bin/newgrp
	cp diff $(PREFIX)/bin/diff ; $(STRIP) $(PREFIX)/bin/diff
	cp who $(PREFIX)/bin/who ; $(STRIP) $(PREFIX)/bin/who
	cp regcmp $(PREFIX)/bin/regcmp ; $(STRIP) $(PREFIX)/bin/regcmp
	cp dd $(PREFIX)/bin/dd ; $(STRIP) $(PREFIX)/bin/dd
	cp date $(PREFIX)/bin/date ; $(STRIP) $(PREFIX)/bin/date
	cp time $(PREFIX)/bin/time ; $(STRIP) $(PREFIX)/bin/time
	cp df $(PREFIX)/bin/df ; $(STRIP) $(PREFIX)/bin/df
	cp od $(PREFIX)/bin/od ; $(STRIP) $(PREFIX)/bin/od ; rm -f $(PREFIX)/bin/hd ; ln $(PREFIX)/bin/od $(PREFIX)/bin/hd
	cp nice $(PREFIX)/bin/nice ; $(STRIP) $(PREFIX)/bin/nice
	cp tr $(PREFIX)/bin/tr ; $(STRIP) $(PREFIX)/bin/tr
	cp pr $(PREFIX)/bin/pr ; $(STRIP) $(PREFIX)/bin/pr
	cp cpio $(PREFIX)/usr/bin/cpio ; $(STRIP) $(PREFIX)/usr/bin/cpio
	mkdir -p $(PREFIX)/lib
	cp clist $(PREFIX)/lib/clist ; $(STRIP) $(PREFIX)/lib/clist
	cp mv $(PREFIX)/bin/mv ; $(STRIP) $(PREFIX)/bin/mv
	cp cat $(PREFIX)/bin/cat ; $(STRIP) $(PREFIX)/bin/cat
	cp echo $(PREFIX)/bin/echo ; $(STRIP) $(PREFIX)/bin/echo
	cp cmp $(PREFIX)/bin/cmp ; $(STRIP) $(PREFIX)/bin/cmp
	cp chmod $(PREFIX)/bin/chmod ; $(STRIP) $(PREFIX)/bin/chmod
	cp chgrp $(PREFIX)/bin/chgrp ; $(STRIP) $(PREFIX)/bin/chgrp
	cp chown $(PREFIX)/bin/chown ; $(STRIP) $(PREFIX)/bin/chown
	cp pwd $(PREFIX)/bin/pwd ; $(STRIP) $(PREFIX)/bin/pwd
	cp kill $(PREFIX)/bin/kill ; $(STRIP) $(PREFIX)/bin/kill
	cp sleep $(PREFIX)/bin/sleep ; $(STRIP) $(PREFIX)/bin/sleep
	cp tail $(PREFIX)/bin/tail ; $(STRIP) $(PREFIX)/bin/tail
	cp uname $(PREFIX)/bin/uname ; $(STRIP) $(PREFIX)/bin/uname
	cp tee $(PREFIX)/bin/tee ; $(STRIP) $(PREFIX)/bin/tee
	cp du $(PREFIX)/bin/du ; $(STRIP) $(PREFIX)/bin/du
	cp env $(PREFIX)/bin/env ; $(STRIP) $(PREFIX)/bin/env
	cp nohup $(PREFIX)/bin/nohup ; $(STRIP) $(PREFIX)/bin/nohup
	cp gets $(PREFIX)/bin/gets ; $(STRIP) $(PREFIX)/bin/gets
	cp sort $(PREFIX)/bin/sort ; $(STRIP) $(PREFIX)/bin/sort
	cp touch $(PREFIX)/bin/touch ; $(STRIP) $(PREFIX)/bin/touch
	cp grep $(PREFIX)/bin/grep ; $(STRIP) $(PREFIX)/bin/grep
	cp egrep $(PREFIX)/bin/egrep ; $(STRIP) $(PREFIX)/bin/egrep
	cp nm $(PREFIX)/bin/nm ; $(STRIP) $(PREFIX)/bin/nm
	cp file $(PREFIX)/bin/file ; $(STRIP) $(PREFIX)/bin/file
	cp stty $(PREFIX)/bin/stty ; $(STRIP) $(PREFIX)/bin/stty
	cp ls $(PREFIX)/bin/ls ; $(STRIP) $(PREFIX)/bin/ls
	cp login $(PREFIX)/bin/login ; $(STRIP) $(PREFIX)/bin/login ; rm -f $(PREFIX)/etc/login ; ln $(PREFIX)/bin/login $(PREFIX)/etc/login
	cp nl $(PREFIX)/bin/nl ; $(STRIP) $(PREFIX)/bin/nl
	cp su $(PREFIX)/bin/su ; $(STRIP) $(PREFIX)/bin/su ; chmod 4751 $(PREFIX)/bin/su
	cp mkdir $(PREFIX)/bin/mkdir ; $(STRIP) $(PREFIX)/bin/mkdir ; chmod 4751 $(PREFIX)/bin/mkdir
	cp find $(PREFIX)/bin/find ; $(STRIP) $(PREFIX)/bin/find
	cp mkstr $(PREFIX)/usr/bin/mkstr ; $(STRIP) $(PREFIX)/usr/bin/mkstr
	rm -f $(PREFIX)/bin/cp $(PREFIX)/bin/ln
	ln $(PREFIX)/bin/mv $(PREFIX)/bin/cp
	ln $(PREFIX)/bin/mv $(PREFIX)/bin/ln
	# the programs of /etc
	cp unlink $(PREFIX)/etc/unlink ; $(STRIP) $(PREFIX)/etc/unlink ; chmod  700 $(PREFIX)/etc/unlink
	cp link $(PREFIX)/etc/link     ; $(STRIP) $(PREFIX)/etc/link   ; chmod  700 $(PREFIX)/etc/link
	cp chroot $(PREFIX)/etc/chroot ; $(STRIP) $(PREFIX)/etc/chroot ; chmod  700 $(PREFIX)/etc/chroot
	cp clri $(PREFIX)/etc/clri     ; $(STRIP) $(PREFIX)/etc/clri   ; chmod 4750 $(PREFIX)/etc/clri
	cp devnm $(PREFIX)/etc/devnm   ; $(STRIP) $(PREFIX)/etc/devnm  ; chmod  750 $(PREFIX)/etc/devnm
	cp dcheck $(PREFIX)/etc/dcheck ; $(STRIP) $(PREFIX)/etc/dcheck ; chmod 4750 $(PREFIX)/etc/dcheck
	cp setmnt $(PREFIX)/etc/setmnt ; $(STRIP) $(PREFIX)/etc/setmnt ; chmod  700 $(PREFIX)/etc/setmnt
	cp update $(PREFIX)/etc/update ; $(STRIP) $(PREFIX)/etc/update ; chmod  700 $(PREFIX)/etc/update
	cp cron $(PREFIX)/etc/cron ; $(STRIP) $(PREFIX)/etc/cron ; chmod  700 $(PREFIX)/etc/cron
	cp umount $(PREFIX)/etc/umount ; $(STRIP) $(PREFIX)/etc/umount ; chmod 4750 $(PREFIX)/etc/umount
	cp wall $(PREFIX)/etc/wall ; $(STRIP) $(PREFIX)/etc/wall ; chmod 4750 $(PREFIX)/etc/wall
	cp mknod $(PREFIX)/etc/mknod ; $(STRIP) $(PREFIX)/etc/mknod ; chmod 4751 $(PREFIX)/etc/mknod
	cp labelit $(PREFIX)/etc/labelit ; $(STRIP) $(PREFIX)/etc/labelit ; chmod 4750 $(PREFIX)/etc/labelit
	cp ncheck $(PREFIX)/etc/ncheck ; $(STRIP) $(PREFIX)/etc/ncheck ; chmod 4750 $(PREFIX)/etc/ncheck
	cp mount $(PREFIX)/etc/mount ; $(STRIP) $(PREFIX)/etc/mount ; chmod 4750 $(PREFIX)/etc/mount
	cp getty $(PREFIX)/etc/getty ; $(STRIP) $(PREFIX)/etc/getty ; chmod 700 $(PREFIX)/etc/getty
	cp mkfs $(PREFIX)/etc/mkfs ; $(STRIP) $(PREFIX)/etc/mkfs ; chmod 700 $(PREFIX)/etc/mkfs
	cp init $(PREFIX)/etc/init ; $(STRIP) $(PREFIX)/etc/init ; chmod 700 $(PREFIX)/etc/init
	cp fsdb $(PREFIX)/etc/fsdb ; $(STRIP) $(PREFIX)/etc/fsdb ; chmod 700 $(PREFIX)/etc/fsdb
	cp fsck $(PREFIX)/etc/fsck ; $(STRIP) $(PREFIX)/etc/fsck ; chmod 4750 $(PREFIX)/etc/fsck
	cp icheck $(PREFIX)/etc/icheck ; $(STRIP) $(PREFIX)/etc/icheck ; chmod 4750 $(PREFIX)/etc/icheck
	cp setlp $(PREFIX)/etc/setlp ; $(STRIP) $(PREFIX)/etc/setlp ; chmod 700 $(PREFIX)/etc/setlp
	cp kdb $(PREFIX)/etc/kdb ; $(STRIP) $(PREFIX)/etc/kdb ; chmod 700 $(PREFIX)/etc/kdb
	cp ttyconfig $(PREFIX)/etc/ttyconfig ; $(STRIP) $(PREFIX)/etc/ttyconfig ; chmod 700 $(PREFIX)/etc/ttyconfig
	cp chmog $(PREFIX)/etc/chmog ; $(STRIP) $(PREFIX)/etc/chmog ; chmod 4750 $(PREFIX)/etc/chmog
	rm -f $(PREFIX)/etc/chog ; ln $(PREFIX)/etc/chmog $(PREFIX)/etc/chog
	cp datem $(PREFIX)/etc/datem ; $(STRIP) $(PREFIX)/etc/datem ; chmod 700 $(PREFIX)/etc/datem
	cp shut $(PREFIX)/etc/shut ; $(STRIP) $(PREFIX)/etc/shut ; chmod 700 $(PREFIX)/etc/shut
	cp upkeep $(PREFIX)/etc/upkeep ; $(STRIP) $(PREFIX)/etc/upkeep ; chmod 4750 $(PREFIX)/etc/upkeep
	rm -f $(PREFIX)/etc/INIT ; ln $(PREFIX)/etc/init $(PREFIX)/etc/INIT
	rm -f $(PREFIX)/etc/GETTY ; ln $(PREFIX)/etc/getty $(PREFIX)/etc/GETTY
	cp UGETTY $(PREFIX)/etc/UGETTY ; $(STRIP) $(PREFIX)/etc/UGETTY ; chmod 700 $(PREFIX)/etc/UGETTY
	# the scripts of /etc (NAME.sh, as in System III), with the modes of the originals; mfs=umfs and makelost+found=mlf are links
	cp adduser.sh $(PREFIX)/etc/adduser ; chmod 700 $(PREFIX)/etc/adduser
	cp down.sh $(PREFIX)/etc/down ; chmod 700 $(PREFIX)/etc/down
	cp halt.sh $(PREFIX)/etc/halt ; chmod 700 $(PREFIX)/etc/halt
	cp install.sh $(PREFIX)/etc/install ; chmod 750 $(PREFIX)/etc/install
	cp killall.sh $(PREFIX)/etc/killall ; chmod 744 $(PREFIX)/etc/killall
	cp makelost+found.sh $(PREFIX)/etc/makelost+found ; chmod 700 $(PREFIX)/etc/makelost+found
	cp makewhatis.sh $(PREFIX)/etc/makewhatis ; chmod 700 $(PREFIX)/etc/makewhatis
	cp man.dbmgr.sh $(PREFIX)/etc/man.dbmgr ; chmod 700 $(PREFIX)/etc/man.dbmgr
	cp mfs.sh $(PREFIX)/etc/mfs ; chmod 750 $(PREFIX)/etc/mfs
	cp mvdir.sh $(PREFIX)/etc/mvdir ; chmod 700 $(PREFIX)/etc/mvdir
	cp new.install.sh $(PREFIX)/etc/new.install ; chmod 700 $(PREFIX)/etc/new.install
	cp rmuser.sh $(PREFIX)/etc/rmuser ; chmod 700 $(PREFIX)/etc/rmuser
	cp sysgen.sh $(PREFIX)/etc/sysgen ; chmod 751 $(PREFIX)/etc/sysgen
	cp UGETT1.sh $(PREFIX)/etc/UGETT1 ; chmod 700 $(PREFIX)/etc/UGETT1
	mkdir -p $(PREFIX)/usr/bin
	cp basename.sh $(PREFIX)/usr/bin/basename ; chmod 755 $(PREFIX)/usr/bin/basename
	cp calendar.sh $(PREFIX)/usr/bin/calendar ; chmod 755 $(PREFIX)/usr/bin/calendar
	cp cxref.sh $(PREFIX)/usr/bin/cxref ; chmod 755 $(PREFIX)/usr/bin/cxref
	cp diff3.sh $(PREFIX)/usr/bin/diff3 ; chmod 755 $(PREFIX)/usr/bin/diff3
	cp diffmk.sh $(PREFIX)/usr/bin/diffmk ; chmod 755 $(PREFIX)/usr/bin/diffmk
	cp dircmp.sh $(PREFIX)/usr/bin/dircmp ; chmod 755 $(PREFIX)/usr/bin/dircmp
	cp dirname.sh $(PREFIX)/usr/bin/dirname ; chmod 755 $(PREFIX)/usr/bin/dirname
	cp false.sh $(PREFIX)/usr/bin/false ; chmod 755 $(PREFIX)/usr/bin/false
	cp lint.sh $(PREFIX)/usr/bin/lint ; chmod 755 $(PREFIX)/usr/bin/lint
	cp lorder.sh $(PREFIX)/usr/bin/lorder ; chmod 755 $(PREFIX)/usr/bin/lorder
	cp mm.sh $(PREFIX)/usr/bin/mm ; chmod 755 $(PREFIX)/usr/bin/mm
	cp mmt.sh $(PREFIX)/usr/bin/mmt ; chmod 755 $(PREFIX)/usr/bin/mmt
	cp spell.sh $(PREFIX)/usr/bin/spell ; chmod 755 $(PREFIX)/usr/bin/spell
	cp strprint.sh $(PREFIX)/usr/bin/strprint ; chmod 755 $(PREFIX)/usr/bin/strprint
	cp true.sh $(PREFIX)/usr/bin/true ; chmod 755 $(PREFIX)/usr/bin/true
	rm -f $(PREFIX)/usr/bin/mvt
	ln $(PREFIX)/usr/bin/mmt $(PREFIX)/usr/bin/mvt
	mkdir -p $(PREFIX)/usr/lib
	cp crontab.sh $(PREFIX)/usr/lib/crontab ; chmod 644 $(PREFIX)/usr/lib/crontab
	cp calprog $(PREFIX)/usr/lib/calprog ; $(STRIP) $(PREFIX)/usr/lib/calprog ; chmod 751 $(PREFIX)/usr/lib/calprog
	cp makekey $(PREFIX)/usr/lib/makekey ; $(STRIP) $(PREFIX)/usr/lib/makekey ; chmod 751 $(PREFIX)/usr/lib/makekey
	cp atrun $(PREFIX)/usr/lib/atrun ; $(STRIP) $(PREFIX)/usr/lib/atrun ; chmod 4751 $(PREFIX)/usr/lib/atrun
	cp diff3prog $(PREFIX)/usr/lib/diff3prog ; $(STRIP) $(PREFIX)/usr/lib/diff3prog ; chmod 751 $(PREFIX)/usr/lib/diff3prog
	cp diffh $(PREFIX)/usr/lib/diffh ; $(STRIP) $(PREFIX)/usr/lib/diffh ; chmod 751 $(PREFIX)/usr/lib/diffh
	rm -f $(PREFIX)/etc/umfs $(PREFIX)/etc/mlf
	ln $(PREFIX)/etc/mfs $(PREFIX)/etc/umfs
	ln $(PREFIX)/etc/makelost+found $(PREFIX)/etc/mlf
	for d in $(SUBDIRS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) install PREFIX=$(PREFIX)) || exit 1 ; done

	# Stuff which goes into /usr/bin
	cp reset $(PREFIX)/usr/bin/reset ; $(STRIP) $(PREFIX)/usr/bin/reset ; chmod 751 $(PREFIX)/usr/bin/reset
	cp line $(PREFIX)/usr/bin/line ; $(STRIP) $(PREFIX)/usr/bin/line ; chmod 751 $(PREFIX)/usr/bin/line
	cp tabs $(PREFIX)/usr/bin/tabs ; $(STRIP) $(PREFIX)/usr/bin/tabs ; chmod 751 $(PREFIX)/usr/bin/tabs
	cp cut $(PREFIX)/usr/bin/cut ; $(STRIP) $(PREFIX)/usr/bin/cut ; chmod 751 $(PREFIX)/usr/bin/cut
	cp xstr $(PREFIX)/usr/bin/xstr ; $(STRIP) $(PREFIX)/usr/bin/xstr ; chmod 751 $(PREFIX)/usr/bin/xstr
	cp paste $(PREFIX)/usr/bin/paste ; $(STRIP) $(PREFIX)/usr/bin/paste ; chmod 751 $(PREFIX)/usr/bin/paste
	cp tty $(PREFIX)/usr/bin/tty ; $(STRIP) $(PREFIX)/usr/bin/tty ; chmod 751 $(PREFIX)/usr/bin/tty
	cp xargs $(PREFIX)/usr/bin/xargs ; $(STRIP) $(PREFIX)/usr/bin/xargs ; chmod 751 $(PREFIX)/usr/bin/xargs
	cp getopt $(PREFIX)/usr/bin/getopt ; $(STRIP) $(PREFIX)/usr/bin/getopt ; chmod 755 $(PREFIX)/usr/bin/getopt
	cp cal $(PREFIX)/usr/bin/cal ; $(STRIP) $(PREFIX)/usr/bin/cal ; chmod 751 $(PREFIX)/usr/bin/cal
	cp pcat $(PREFIX)/usr/bin/pcat ; $(STRIP) $(PREFIX)/usr/bin/pcat ; chmod 751 $(PREFIX)/usr/bin/pcat
	cp code $(PREFIX)/usr/bin/code ; $(STRIP) $(PREFIX)/usr/bin/code ; chmod 751 $(PREFIX)/usr/bin/code
	cp wc $(PREFIX)/usr/bin/wc ; $(STRIP) $(PREFIX)/usr/bin/wc ; chmod 751 $(PREFIX)/usr/bin/wc
	cp logname $(PREFIX)/usr/bin/logname ; $(STRIP) $(PREFIX)/usr/bin/logname ; chmod 751 $(PREFIX)/usr/bin/logname
	cp banner $(PREFIX)/usr/bin/banner ; $(STRIP) $(PREFIX)/usr/bin/banner ; chmod 751 $(PREFIX)/usr/bin/banner
	cp unpack $(PREFIX)/usr/bin/unpack ; $(STRIP) $(PREFIX)/usr/bin/unpack ; chmod 751 $(PREFIX)/usr/bin/unpack
	cp mesg $(PREFIX)/usr/bin/mesg ; $(STRIP) $(PREFIX)/usr/bin/mesg ; chmod 751 $(PREFIX)/usr/bin/mesg
	cp split $(PREFIX)/usr/bin/split ; $(STRIP) $(PREFIX)/usr/bin/split ; chmod 751 $(PREFIX)/usr/bin/split
	cp hyphen $(PREFIX)/usr/bin/hyphen ; $(STRIP) $(PREFIX)/usr/bin/hyphen ; chmod 751 $(PREFIX)/usr/bin/hyphen
	cp pwck $(PREFIX)/usr/bin/pwck ; $(STRIP) $(PREFIX)/usr/bin/pwck ; chmod 751 $(PREFIX)/usr/bin/pwck
	cp crypt $(PREFIX)/usr/bin/crypt ; $(STRIP) $(PREFIX)/usr/bin/crypt ; chmod 751 $(PREFIX)/usr/bin/crypt
	cp checkeq $(PREFIX)/usr/bin/checkeq ; $(STRIP) $(PREFIX)/usr/bin/checkeq ; chmod 751 $(PREFIX)/usr/bin/checkeq
	cp expand $(PREFIX)/usr/bin/expand ; $(STRIP) $(PREFIX)/usr/bin/expand ; chmod 751 $(PREFIX)/usr/bin/expand
	cp col $(PREFIX)/usr/bin/col ; $(STRIP) $(PREFIX)/usr/bin/col ; chmod 751 $(PREFIX)/usr/bin/col
	cp join $(PREFIX)/usr/bin/join ; $(STRIP) $(PREFIX)/usr/bin/join ; chmod 751 $(PREFIX)/usr/bin/join
	cp comm $(PREFIX)/usr/bin/comm ; $(STRIP) $(PREFIX)/usr/bin/comm ; chmod 751 $(PREFIX)/usr/bin/comm
	cp cb $(PREFIX)/usr/bin/cb ; $(STRIP) $(PREFIX)/usr/bin/cb ; chmod 751 $(PREFIX)/usr/bin/cb
	cp checkcw $(PREFIX)/usr/bin/checkcw ; $(STRIP) $(PREFIX)/usr/bin/checkcw ; chmod 751 $(PREFIX)/usr/bin/checkcw
	cp fgrep $(PREFIX)/usr/bin/fgrep ; $(STRIP) $(PREFIX)/usr/bin/fgrep ; chmod 751 $(PREFIX)/usr/bin/fgrep
	cp id $(PREFIX)/usr/bin/id ; $(STRIP) $(PREFIX)/usr/bin/id ; chmod 751 $(PREFIX)/usr/bin/id
	cp tsort $(PREFIX)/usr/bin/tsort ; $(STRIP) $(PREFIX)/usr/bin/tsort ; chmod 751 $(PREFIX)/usr/bin/tsort
	cp uniq $(PREFIX)/usr/bin/uniq ; $(STRIP) $(PREFIX)/usr/bin/uniq ; chmod 751 $(PREFIX)/usr/bin/uniq
	cp ptx $(PREFIX)/usr/bin/ptx ; $(STRIP) $(PREFIX)/usr/bin/ptx ; chmod 751 $(PREFIX)/usr/bin/ptx
	cp pack $(PREFIX)/usr/bin/pack ; $(STRIP) $(PREFIX)/usr/bin/pack ; chmod 751 $(PREFIX)/usr/bin/pack
	cp man $(PREFIX)/usr/bin/man ; $(STRIP) $(PREFIX)/usr/bin/man ; chmod 751 $(PREFIX)/usr/bin/man
	cp sdiff $(PREFIX)/usr/bin/sdiff ; $(STRIP) $(PREFIX)/usr/bin/sdiff ; chmod 751 $(PREFIX)/usr/bin/sdiff
	cp prof $(PREFIX)/usr/bin/prof ; $(STRIP) $(PREFIX)/usr/bin/prof ; chmod 751 $(PREFIX)/usr/bin/prof
	cp expr $(PREFIX)/usr/bin/expr ; $(STRIP) $(PREFIX)/usr/bin/expr ; chmod 751 $(PREFIX)/usr/bin/expr
	cp csplit $(PREFIX)/usr/bin/csplit ; $(STRIP) $(PREFIX)/usr/bin/csplit ; chmod 751 $(PREFIX)/usr/bin/csplit
	cp timex $(PREFIX)/usr/bin/timex ; $(STRIP) $(PREFIX)/usr/bin/timex ; chmod 751 $(PREFIX)/usr/bin/timex
	cp cw $(PREFIX)/usr/bin/cw ; $(STRIP) $(PREFIX)/usr/bin/cw ; chmod 751 $(PREFIX)/usr/bin/cw
	cp ct $(PREFIX)/usr/bin/ct ; $(STRIP) $(PREFIX)/usr/bin/ct ; chmod 4751 $(PREFIX)/usr/bin/ct
	cp cu $(PREFIX)/usr/bin/cu ; $(STRIP) $(PREFIX)/usr/bin/cu ; chmod 751 $(PREFIX)/usr/bin/cu
	cp deroff $(PREFIX)/usr/bin/deroff ; $(STRIP) $(PREFIX)/usr/bin/deroff ; chmod 751 $(PREFIX)/usr/bin/deroff
	cp users $(PREFIX)/usr/bin/users ; $(STRIP) $(PREFIX)/usr/bin/users ; chmod 751 $(PREFIX)/usr/bin/users
	cp daytime $(PREFIX)/usr/bin/daytime ; $(STRIP) $(PREFIX)/usr/bin/daytime ; chmod 751 $(PREFIX)/usr/bin/daytime
	cp getNAME $(PREFIX)/usr/bin/getNAME ; $(STRIP) $(PREFIX)/usr/bin/getNAME ; chmod 751 $(PREFIX)/usr/bin/getNAME
	cp talk $(PREFIX)/usr/bin/talk ; $(STRIP) $(PREFIX)/usr/bin/talk ; chmod 751 $(PREFIX)/usr/bin/talk
	cp apropos $(PREFIX)/usr/bin/apropos ; $(STRIP) $(PREFIX)/usr/bin/apropos ; chmod 751 $(PREFIX)/usr/bin/apropos
	cp whoami $(PREFIX)/usr/bin/whoami ; $(STRIP) $(PREFIX)/usr/bin/whoami ; chmod 751 $(PREFIX)/usr/bin/whoami
	cp head $(PREFIX)/usr/bin/head ; $(STRIP) $(PREFIX)/usr/bin/head ; chmod 751 $(PREFIX)/usr/bin/head
	cp look $(PREFIX)/usr/bin/look ; $(STRIP) $(PREFIX)/usr/bin/look ; chmod 751 $(PREFIX)/usr/bin/look
	cp script $(PREFIX)/usr/bin/script ; $(STRIP) $(PREFIX)/usr/bin/script ; chmod 751 $(PREFIX)/usr/bin/script
	cp strings $(PREFIX)/usr/bin/strings ; $(STRIP) $(PREFIX)/usr/bin/strings ; chmod 751 $(PREFIX)/usr/bin/strings
	cp quot $(PREFIX)/usr/bin/quot ; $(STRIP) $(PREFIX)/usr/bin/quot ; chmod 4751 $(PREFIX)/usr/bin/quot
	cp at $(PREFIX)/usr/bin/at ; $(STRIP) $(PREFIX)/usr/bin/at ; chmod 751 $(PREFIX)/usr/bin/at
	cp whatis $(PREFIX)/usr/bin/whatis ; $(STRIP) $(PREFIX)/usr/bin/whatis ; chmod 751 $(PREFIX)/usr/bin/whatis
	cp grpck $(PREFIX)/usr/bin/grpck ; $(STRIP) $(PREFIX)/usr/bin/grpck ; chmod 751 $(PREFIX)/usr/bin/grpck
	cp whois $(PREFIX)/usr/bin/whois ; $(STRIP) $(PREFIX)/usr/bin/whois ; chmod 4751 $(PREFIX)/usr/bin/whois
	cp dfilter $(PREFIX)/usr/bin/dfilter ; chmod 751 $(PREFIX)/usr/bin/dfilter
	cp objhdr $(PREFIX)/usr/bin/objhdr ; $(STRIP) $(PREFIX)/usr/bin/objhdr ; chmod 751 $(PREFIX)/usr/bin/objhdr
	cp objdu $(PREFIX)/usr/bin/objdu ; $(STRIP) $(PREFIX)/usr/bin/objdu ; chmod 751 $(PREFIX)/usr/bin/objdu
	cp objsu $(PREFIX)/usr/bin/objsu ; $(STRIP) $(PREFIX)/usr/bin/objsu ; chmod 751 $(PREFIX)/usr/bin/objsu
	cp sprof $(PREFIX)/usr/bin/sprof ; $(STRIP) $(PREFIX)/usr/bin/sprof ; chmod 751 $(PREFIX)/usr/bin/sprof
	cp flow $(PREFIX)/usr/bin/flow ; $(STRIP) $(PREFIX)/usr/bin/flow ; chmod 751 $(PREFIX)/usr/bin/flow
	cp bcheck $(PREFIX)/usr/bin/bcheck ; $(STRIP) $(PREFIX)/usr/bin/bcheck ; chmod 751 $(PREFIX)/usr/bin/bcheck

clean:
	rm -f $(PROGS) $(FILES) $(CLEANFILES) $(SIMPLE)
	rm -f gld.o egrep.o egrep.c expr.c nm.o file.o stty.o ls.o login.o ttytype.o
	rm -f mv.o rm.o rmdir.o write.o size.o strip.o ranlib.o sum.o pr.o cpio.o clist.o cat.o echo.o cmp.o chmod.o chgrp.o chown.o pwd.o kill.o sleep.o tail.o uname.o tee.o du.o env.o nohup.o gets.o sort.o touch.o grep.o nl.o su.o mkdir.o find.o mkstr.o unlink.o link.o chroot.o clri.o devnm.o dcheck.o setmnt.o update.o cron.o umount.o wall.o mknod.o labelit.o ncheck.o mount.o getty.o gttytype.o mkfs.o init.o fsdb.o fsck.o icheck.o setlp.o kdb.o ttyconfig.o chmog.o datem.o ugetty.o shut.o upkeep.o calprog.o makekey.o atrun.o diff3prog.o diffh.o reset.o line.o tabs.o cut.o xstr.o paste.o tty.o xargs.o getopt.o cal.o pcat.o code.o wc.o logname.o banner.o unpack.o mesg.o split.o hyphen.o pwck.o crypt.o checkeq.o expand.o col.o join.o comm.o cb.o checkcw.o fgrep.o id.o tsort.o uniq.o ptx.o pack.o man.o sdiff.o prof.o expr.o csplit.o timex.o cw.o ct.o cu.o deroff.o users.o daytime.o getNAME.o talk.o apropos.o whoami.o head.o look.o script.o strings.o quot.o at.o whatis.o grpck.o whois.o objhdr.o objdu.o objsu.o sprof.o flow.o
	rm -f crt0-sync.o crt0-ar.o crt0-mv.o crt0-rm.o crt0-rmdir.o crt0-write.o crt0-size.o crt0-strip.o crt0-ranlib.o crt0-sum.o crt0-pr.o crt0-cpio.o crt0-clist.o crt0-cat.o crt0-echo.o crt0-cmp.o crt0-chmod.o crt0-chgrp.o crt0-chown.o crt0-pwd.o crt0-kill.o crt0-sleep.o crt0-tail.o crt0-uname.o crt0-tee.o crt0-du.o crt0-env.o crt0-nohup.o crt0-gets.o crt0-sort.o crt0-touch.o crt0-grep.o crt0-nl.o crt0-su.o crt0-mkdir.o crt0-find.o crt0-mkstr.o crt0-unlink.o crt0-link.o crt0-chroot.o crt0-clri.o crt0-devnm.o crt0-dcheck.o crt0-setmnt.o crt0-update.o crt0-cron.o
	rm -f crt0-sync.s crt0-ar.s crt0-mv.s crt0-rm.s crt0-rmdir.s crt0-write.s crt0-size.s crt0-strip.s crt0-ranlib.s crt0-sum.s crt0-pr.s crt0-cpio.s crt0-clist.s crt0-cat.s crt0-echo.s crt0-cmp.s crt0-chmod.s crt0-chgrp.s crt0-chown.s crt0-pwd.s crt0-kill.s crt0-sleep.s crt0-tail.s crt0-uname.s crt0-tee.s crt0-du.s crt0-env.s crt0-nohup.s crt0-gets.s crt0-sort.s crt0-touch.s crt0-grep.s crt0-nl.s crt0-su.s crt0-mkdir.s crt0-find.s crt0-mkstr.s crt0-unlink.s crt0-link.s crt0-chroot.s crt0-clri.s crt0-devnm.s crt0-dcheck.s crt0-setmnt.s crt0-update.s crt0-cron.s
	rm -f crt0-umount.o crt0-wall.o crt0-mknod.o crt0-labelit.o crt0-ncheck.o crt0-mount.o crt0-getty.o crt0-mkfs.o crt0-init.o crt0-fsdb.o crt0-fsck.o crt0-icheck.o crt0-setlp.o crt0-kdb.o crt0-ttyconfig.o crt0-chmog.o crt0-datem.o crt0-shut.o crt0-upkeep.o crt0-calprog.o crt0-makekey.o crt0-atrun.o crt0-diff3prog.o crt0-diffh.o crt0-reset.o crt0-line.o crt0-tabs.o crt0-cut.o crt0-xstr.o crt0-paste.o crt0-tty.o crt0-xargs.o crt0-getopt.o crt0-cal.o crt0-pcat.o crt0-code.o crt0-wc.o crt0-logname.o crt0-banner.o crt0-unpack.o crt0-mesg.o crt0-split.o crt0-hyphen.o crt0-pwck.o crt0-crypt.o crt0-checkeq.o crt0-expand.o crt0-col.o crt0-join.o crt0-comm.o crt0-cb.o crt0-checkcw.o crt0-fgrep.o crt0-id.o crt0-tsort.o crt0-uniq.o crt0-ptx.o crt0-pack.o crt0-man.o crt0-sdiff.o crt0-prof.o crt0-expr.o crt0-csplit.o crt0-timex.o crt0-cw.o crt0-ct.o crt0-cu.o crt0-deroff.o crt0-users.o crt0-daytime.o crt0-getNAME.o crt0-talk.o crt0-apropos.o crt0-whoami.o crt0-head.o crt0-look.o crt0-script.o crt0-strings.o crt0-quot.o crt0-at.o crt0-whatis.o crt0-grpck.o crt0-whois.o
	rm -f crt0-umount.s crt0-wall.s crt0-mknod.s crt0-labelit.s crt0-ncheck.s crt0-mount.s crt0-getty.s crt0-mkfs.s crt0-init.s crt0-fsdb.s crt0-fsck.s crt0-icheck.s crt0-setlp.s crt0-kdb.s crt0-ttyconfig.s crt0-chmog.s crt0-datem.s crt0-shut.s crt0-upkeep.s crt0-calprog.s crt0-makekey.s crt0-atrun.s crt0-diff3prog.s crt0-diffh.s crt0-reset.s crt0-line.s crt0-tabs.s crt0-cut.s crt0-xstr.s crt0-paste.s crt0-tty.s crt0-xargs.s crt0-getopt.s crt0-cal.s crt0-pcat.s crt0-code.s crt0-wc.s crt0-logname.s crt0-banner.s crt0-unpack.s crt0-mesg.s crt0-split.s crt0-hyphen.s crt0-pwck.s crt0-crypt.s crt0-checkeq.s crt0-expand.s crt0-col.s crt0-join.s crt0-comm.s crt0-cb.s crt0-checkcw.s crt0-fgrep.s crt0-id.s crt0-tsort.s crt0-uniq.s crt0-ptx.s crt0-pack.s crt0-man.s crt0-sdiff.s crt0-prof.s crt0-expr.s crt0-csplit.s crt0-timex.s crt0-cw.s crt0-ct.s crt0-cu.s crt0-deroff.s crt0-users.s crt0-daytime.s crt0-getNAME.s crt0-talk.s crt0-apropos.s crt0-whoami.s crt0-head.s crt0-look.s crt0-script.s crt0-strings.s crt0-quot.s crt0-at.s crt0-whatis.s crt0-grpck.s crt0-whois.s crt0-dfilter.s crt0-objhdr.s crt0-objdu.s crt0-objsu.s crt0-sprof.s crt0-flow.s crt0-flow.s
	for d in $(SUBDIRS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) clean) ; done

.PHONY: all subdirs clean install

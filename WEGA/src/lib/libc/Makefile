# libc: /lib/libc.a and /lib/crt0.o (nonsegmented, build/nonseg) and /lib/slibc.a and /lib/scrt0.o (segmented, build/seg) from
# one tree, byte-identical with the WEGA files; the members by vl (ccvl, sccvl from OLDROOT, host/OLDCC.md), the assembler
# sources by the shipped as and cas. common/: the sources of both (C with #ifdef SEG where the segmented member differs),
# nonseg/: only libc.a, seg/: only slibc.a; the archive headers: V/arhdr.s, V/Library.SC, mkar.sh. As src/cmd/cc/codgen: each
# variant is made in its build directory by this Makefile (V=nonseg or seg), the objects in place; safe with -j.
# The rules of the members stand in Make.1 ... Make.3, which run first.
#
#   make        build/nonseg/libc.a, crt0.o; build/seg/slibc.a, scrt0.o (and the members, used by ../oldlibc)
#   make install PREFIX=dir   dir/lib/libc.a, crt0.o, slibc.a, scrt0.o
#   make shipped: ../Makefile (BUILDDIR=shipped-, CC=cc, SCC=scc, SHIP=-DSHIPPED (bugs of the original fixed), MKAR: ar,
#   OLDH empty): build/shipped-nonseg, build/shipped-seg
#   make clean

SHELL = /bin/sh

CC = ccvl
SCC = sccvl
CAS = cas
AS = as
BUILDDIR =
SHIP =
MKAR = sh ../../mkar.sh
# the stdio.h of the time for printf.c
OLDH = -I../../../../head/oldv7
PREFIX = /

ALL_TARGETS = build/nonseg/libc.a build/seg/slibc.a

all: $(ALL_TARGETS)

build/nonseg/libc.a: FORCE
	test -d build/$(BUILDDIR)nonseg || mkdir build/$(BUILDDIR)nonseg ; cd build/$(BUILDDIR)nonseg ; for m in 1 2 3 ; do $(MAKE) $(MAKEARGS) -f ../../Make.$$m V=nonseg CC="$(CC)" CFLAGS="-O $(SHIP)" CAS="$(CAS)" AS="$(AS)" OLDH="$(OLDH)" nonseg || exit 1 ; done ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile V=nonseg CC="$(CC)" CFLAGS="-O $(SHIP)" CAS="$(CAS)" AS="$(AS)" libc.a crt0.o
build/seg/slibc.a: FORCE
	test -d build/$(BUILDDIR)seg || mkdir build/$(BUILDDIR)seg ; cd build/$(BUILDDIR)seg ; for m in 1 2 3 ; do $(MAKE) $(MAKEARGS) -f ../../Make.$$m V=seg CC="$(SCC)" CFLAGS="-O -DSEG $(SHIP)" CAS="$(CAS)" AS="$(AS)" OLDH="$(OLDH)" seg || exit 1 ; done ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile V=seg CC="$(SCC)" CFLAGS="-O -DSEG $(SHIP)" CAS="$(CAS)" AS="$(AS)" slibc.a scrt0.o

install: $(ALL_TARGETS)
	cp build/$(BUILDDIR)nonseg/libc.a $(PREFIX)/lib/libc.a
	cp build/$(BUILDDIR)nonseg/crt0.o $(PREFIX)/lib/crt0.o
	cp build/$(BUILDDIR)seg/slibc.a $(PREFIX)/lib/slibc.a
	cp build/$(BUILDDIR)seg/scrt0.o $(PREFIX)/lib/scrt0.o

CLEAN_OBJECTS_1 = __callex.o a64l.o abort.o abs.o access.o acct.o alarm.o arhdr.o atof.o atoi.o atol.o brk.o bsearch.o cerror.o chdir.o chkseg.o chmod.o chown.o chroot.o close.o clrerr.o cnvt.o creat.o crt0.o crypt.o ctermid.o ctime.o ctype_.o cuexit.o cuserid.o data.o decimal.o doprnt.o doscan.o dup.o dup2.o ecvt.o endopen.o errlst.o execl.o execle.o execlp.o execv.o execve.o execvp.o exit.o fakcu.o fcntl.o fdopen.o ffltioc.o fgetc.o fgets.o filbuf.o findiop.o flsbuf.o fltioc.o fopen.o fork.o fputc.o fputs.o freopen.o fseek.o fstat.o ftell.o ftime.o getchar.o getegid.o getenv.o geteuid.o getgid.o getgrent.o getgrgid.o getgrnam.o getlogin.o getopt.o getpass.o getpgrp.o getpid.o getppid.o getpw.o getpwent.o getpwnam.o getpwuid.o gets.o getuid.o getw.o goodmagic.o index.o ioctl.o isatty.o kill.o l3.o l64a.o length.o link.o lkdata.o lock.o lsearch.o lseek.o
CLEAN_OBJECTS_2 = malloc.o mcount.o mdmctl.o mknod.o mkseg.o mktemp.o mon.o mount.o mpx.o nice.o nlist.o open.o pause.o perror.o pipe.o popen.o pow10.o printf.o profil.o ptrace.o putchar.o putpwent.o puts.o putw.o qsort.o rand.o rdwr.o read.o readsym.o rew.o rindex.o scanf.o scrt0.o segmon.o setbuf.o setgid.o setpgrp.o setret.o setuid.o sgbrk.o sgstat.o signal.o sleep.o sprofil.o sptrace.o ssgbrk.o ssignal.o stat.o stfl.o stime.o strcat.o strchr.o strcmp.o strcpy.o strcspn.o strlen.o strncat.o strncmp.o strncpy.o strout.o strpbrk.o strrchr.o strspn.o strtok.o stty.o swab.o swap.o symscan.o sync.o system.o tell.o time.o times.o tmpfile.o tmpnam.o tolower.o toupper.o ttyname.o ttyslot.o ulimit.o umask.o umount.o uname.o ungetc.o unlink.o unlk.o ustat.o utime.o wait.o write.o

clean:
	for d in build/nonseg build/seg build/shipped-nonseg build/shipped-seg ; do (if test -d $$d ; then cd $$d && rm -f $(CLEAN_OBJECTS_1) $(CLEAN_OBJECTS_2) libc.a slibc.a Library.SC ; fi) || exit 1 ; done
FORCE:

# the members in the order of the original archives
LIBC_MEMBERS =arhdr.o getgrgid.o getgrnam.o getgrent.o cuserid.o getpass.o getpwnam.o getpwuid.o putpwent.o getpwent.o \
	ctermid.o getopt.o fgetc.o fputc.o getchar.o putchar.o popen.o fltioc.o freopen.o fgets.o fputs.o getpw.o fseek.o \
	ftell.o rew.o symscan.o readsym.o rdwr.o system.o tmpfile.o tmpnam.o fopen.o fdopen.o scanf.o doscan.o printf.o \
	doprnt.o stfl.o ffltioc.o gets.o getw.o puts.o putw.o ungetc.o atof.o ecvt.o pow10.o filbuf.o setbuf.o strout.o \
	flsbuf.o endopen.o findiop.o clrerr.o data.o __callex.o mcount.o cuexit.o execlp.o execvp.o ctime.o getenv.o \
	getlogin.o perror.o sleep.o ttyslot.o ttyname.o abort.o abs.o atoi.o atol.o bsearch.o cnvt.o decimal.o length.o \
	crypt.o malloc.o errlst.o fakcu.o isatty.o l3.o lsearch.o mktemp.o mon.o mpx.o nlist.o qsort.o rand.o setret.o \
	ssignal.o stty.o swab.o tell.o ctype_.o index.o rindex.o toupper.o tolower.o strcat.o strncat.o strcmp.o strncmp.o \
	strcpy.o strncpy.o strlen.o strtok.o strchr.o strcspn.o strpbrk.o strrchr.o strspn.o goodmagic.o swap.o a64l.o l64a.o \
	access.o acct.o alarm.o brk.o chdir.o chroot.o chmod.o chown.o close.o creat.o dup.o dup2.o execl.o execle.o execv.o \
	execve.o exit.o fcntl.o fork.o fstat.o ftime.o getgid.o getegid.o getpgrp.o getpid.o getppid.o getuid.o geteuid.o \
	ioctl.o mdmctl.o kill.o lkdata.o link.o lock.o lseek.o mknod.o mount.o nice.o open.o pause.o pipe.o profil.o ptrace.o \
	read.o sptrace.o setgid.o setpgrp.o setuid.o signal.o stat.o stime.o sync.o time.o times.o umask.o umount.o uname.o \
	ulimit.o unlink.o unlk.o ustat.o utime.o wait.o write.o cerror.o
SLIBC_MEMBERS =arhdr.o getgrgid.o getopt.o segmon.o ctermid.o cuserid.o getgrnam.o getgrent.o getpass.o getpwnam.o \
	getpwuid.o putpwent.o getpwent.o fgetc.o fputc.o getchar.o putchar.o popen.o fltioc.o freopen.o fgets.o fputs.o \
	getpw.o fseek.o ftell.o rew.o symscan.o readsym.o rdwr.o system.o tmpfile.o tmpnam.o fopen.o fdopen.o scanf.o \
	doscan.o printf.o doprnt.o stfl.o ffltioc.o gets.o getw.o puts.o putw.o ungetc.o atof.o ecvt.o pow10.o filbuf.o \
	setbuf.o strout.o flsbuf.o endopen.o findiop.o clrerr.o data.o __callex.o mcount.o cuexit.o execlp.o execvp.o ctime.o \
	getenv.o getlogin.o perror.o sleep.o ttyslot.o ttyname.o abort.o abs.o atoi.o atol.o bsearch.o cnvt.o decimal.o \
	length.o crypt.o malloc.o errlst.o fakcu.o isatty.o l3.o lsearch.o mktemp.o mpx.o nlist.o qsort.o rand.o setret.o \
	ssignal.o stty.o strtok.o strchr.o strcspn.o strpbrk.o strrchr.o strspn.o swab.o tell.o ctype_.o index.o rindex.o \
	strcat.o strncat.o strcmp.o strncmp.o strcpy.o strncpy.o strlen.o goodmagic.o swap.o a64l.o l64a.o access.o tolower.o \
	toupper.o acct.o alarm.o chdir.o chroot.o chmod.o chown.o close.o creat.o dup.o dup2.o execl.o execle.o execv.o \
	execve.o exit.o fcntl.o fork.o fstat.o ftime.o getgid.o getegid.o getpgrp.o getpid.o getppid.o getuid.o geteuid.o \
	ioctl.o mdmctl.o kill.o link.o lkdata.o lock.o lseek.o mknod.o mount.o mkseg.o nice.o open.o pause.o pipe.o profil.o \
	ptrace.o read.o setgid.o setpgrp.o setuid.o sgbrk.o sptrace.o sgstat.o ssgbrk.o signal.o stat.o stime.o sync.o time.o \
	times.o umask.o umount.o ulimit.o uname.o unlink.o unlk.o ustat.o utime.o wait.o write.o chkseg.o sprofil.o cerror.o

##################
# the archives and the start-up files (made in build/V)
##################
libc.a: $(LIBC_MEMBERS) Library.SC ../../mkar.sh
	rm -f libc.a
	$(MKAR) libc.a $(LIBC_MEMBERS) Library.SC || exit 1

slibc.a: $(SLIBC_MEMBERS) Library.SC ../../mkar.sh
	rm -f slibc.a
	$(MKAR) slibc.a $(SLIBC_MEMBERS) Library.SC || exit 1

Library.SC: ../../$(V)/Library.SC
	cp ../../$(V)/Library.SC Library.SC

arhdr.o: ../../$(V)/arhdr.s
	$(CAS) -u -o arhdr.o ../../$(V)/arhdr.s

crt0.o: ../../nonseg/csu/crt0.s
	$(AS) -o crt0.o ../../nonseg/csu/crt0.s

scrt0.o: ../../seg/csu/scrt0.s
	$(AS) -o scrt0.o ../../seg/csu/scrt0.s

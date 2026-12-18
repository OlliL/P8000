# oldslibc: the libraries slibc-vN.a of the time of the old segmented programs, in .. (README.md)
#
# NAME/0_n.s cut from the original program, NAME/0_n.c a source; the other members are those of /lib/slibc.a (tmp/). The order
# of a library is the order of the members in the original program. Version numbers of the modules are invented.
#
#   slibc-v9.a   sld (07/83)
#   slibc-v11.a  cas
#   slibc-v12.a  gopt (03/83): the slibc sources by sccvc -O -DSEG with the old stdio.h (v12/NAME.o), the older ones as NAME/0_3.s
#   slibc-v13.a  yacc (07/83): slibc-v11 with malloc 0_4 (cut from /usr/bin/yacc) in place of 0_2 (cas needs 0_2; owner 2026-12-08)
#
#   make        (needs sccvc in OLDROOT for errlst)
#   make clean

CAS = cas
AR = ar

LIBS =  ../slibc-v9.a ../slibc-v11.a ../slibc-v12.a ../slibc-v13.a
# slibc-v11.a: cas; NAME/0_2.s are cut from /bin/cas (host/recon/libc.py cut -s), the other members are those of /lib/slibc.a.
# The members were made by the shipped assembler (bit 31 of an address constant clear, not as the modules of cas itself): the
# 0_2.s go through $(CAS), not through the assembler of sccvc. errlst is ../libc/common/gen/errlst.c by sccvc (the strings behind
# both tables, the data order of the old compiler), assembled by $(CAS) too.
SCCVC = sccvc

all: $(LIBS)


LIBv9 = tmp/putchar.o tmp/scanf.o tmp/doscan.o printf/0_1.o \
        	doprnt/0_1.o tmp/ffltioc.o tmp/ungetc.o tmp/filbuf.o tmp/flsbuf.o tmp/data.o \
        	tmp/__callex.o tmp/cuexit.o tmp/atoi.o tmp/cnvt.o tmp/decimal.o tmp/length.o \
        	tmp/malloc.o tmp/isatty.o tmp/mktemp.o tmp/ctype_.o tmp/stty.o tmp/strchr.o \
        	tmp/strrchr.o tmp/swab.o tmp/rindex.o tmp/strcat.o tmp/strncmp.o tmp/strcpy.o \
        	tmp/swap.o tmp/access.o tmp/tolower.o tmp/chmod.o tmp/close.o tmp/creat.o \
        	tmp/fstat.o tmp/getpid.o tmp/ioctl.o tmp/link.o tmp/lseek.o tmp/mkseg.o tmp/open.o \
        	tmp/read.o tmp/ssgbrk.o tmp/signal.o tmp/umask.o tmp/unlink.o tmp/write.o \
        	tmp/cerror.o

../slibc-v9.a: tmp/created $(LIBv9)
	sh -x mklib.sh $@ $(AR) $(LIBv9)

LIBv11 = tmp/freopen.o fseek/0_2.o rdwr/0_2.o tmp/fopen.o printf/0_2.o doprnt/0_2.o tmp/ungetc.o \
	 filbuf/0_2.o flsbuf/0_2.o endopen/0_2.o tmp/data.o findiop/0_2.o tmp/__callex.o tmp/cuexit.o \
	 perror/0_2.o cnvt/0_2.o tmp/decimal.o length/0_2.o malloc/0_2.o errlst/0_2.o tmp/isatty.o \
	 mktemp/0_2.o tmp/ctype_.o tmp/stty.o tmp/strcmp.o strcpy/0_2.o strncpy/0_2.o strlen/0_2.o \
	 tmp/access.o tmp/tolower.o tmp/chmod.o tmp/close.o tmp/creat.o tmp/getpid.o tmp/ioctl.o tmp/lseek.o \
	 tmp/mkseg.o tmp/open.o tmp/read.o tmp/ssgbrk.o tmp/signal.o tmp/umask.o tmp/unlink.o tmp/write.o \
	 tmp/cerror.o

../slibc-v11.a: tmp/created $(LIBv11)
	sh -x mklib.sh $@ $(AR) $(LIBv11)

# slibc-v13.a: yacc; the members of slibc-v11 with malloc 0_4
LIBv13 = tmp/freopen.o fseek/0_2.o rdwr/0_2.o tmp/fopen.o printf/0_2.o doprnt/0_2.o tmp/ungetc.o \
	 filbuf/0_2.o flsbuf/0_2.o endopen/0_2.o tmp/data.o findiop/0_2.o tmp/__callex.o tmp/cuexit.o \
	 perror/0_2.o cnvt/0_2.o tmp/decimal.o length/0_2.o malloc/0_4.o errlst/0_2.o tmp/isatty.o \
	 mktemp/0_2.o tmp/ctype_.o tmp/stty.o tmp/strcmp.o strcpy/0_2.o strncpy/0_2.o strlen/0_2.o \
	 tmp/access.o tmp/tolower.o tmp/chmod.o tmp/close.o tmp/creat.o tmp/getpid.o tmp/ioctl.o tmp/lseek.o \
	 tmp/mkseg.o tmp/open.o tmp/read.o tmp/ssgbrk.o tmp/signal.o tmp/umask.o tmp/unlink.o tmp/write.o \
	 tmp/cerror.o

../slibc-v13.a: tmp/created $(LIBv13)
	sh -x mklib.sh $@ $(AR) $(LIBv13)

tmp/created:
	cd tmp ; ar x /lib/slibc.a
	touch tmp/created

doprnt/0_1.o: doprnt/0_1.s
	cd doprnt ; $(CAS) -o 0_1.o -u 0_1.s

printf/0_1.o: printf/0_1.s
	cd printf ; $(CAS) -o 0_1.o -u 0_1.s

fseek/0_2.o: fseek/0_2.s
	cd fseek ; $(CAS) -o 0_2.o -u 0_2.s

rdwr/0_2.o: rdwr/0_2.s
	cd rdwr ; $(CAS) -o 0_2.o -u 0_2.s

printf/0_2.o: printf/0_2.s
	cd printf ; $(CAS) -o 0_2.o -u 0_2.s

doprnt/0_2.o: doprnt/0_2.s
	cd doprnt ; $(CAS) -o 0_2.o -u 0_2.s

filbuf/0_2.o: filbuf/0_2.s
	cd filbuf ; $(CAS) -o 0_2.o -u 0_2.s

flsbuf/0_2.o: flsbuf/0_2.s
	cd flsbuf ; $(CAS) -o 0_2.o -u 0_2.s

endopen/0_2.o: endopen/0_2.s
	cd endopen ; $(CAS) -o 0_2.o -u 0_2.s

findiop/0_2.o: findiop/0_2.s
	cd findiop ; $(CAS) -o 0_2.o -u 0_2.s

perror/0_2.o: perror/0_2.s
	cd perror ; $(CAS) -o 0_2.o -u 0_2.s

cnvt/0_2.o: cnvt/0_2.s
	cd cnvt ; $(CAS) -o 0_2.o -u 0_2.s

length/0_2.o: length/0_2.s
	cd length ; $(CAS) -o 0_2.o -u 0_2.s

malloc/0_2.o: malloc/0_2.s
	cd malloc ; $(CAS) -o 0_2.o -u 0_2.s

mktemp/0_2.o: mktemp/0_2.s
	cd mktemp ; $(CAS) -o 0_2.o -u 0_2.s

strcpy/0_2.o: strcpy/0_2.s
	cd strcpy ; $(CAS) -o 0_2.o -u 0_2.s

strncpy/0_2.o: strncpy/0_2.s
	cd strncpy ; $(CAS) -o 0_2.o -u 0_2.s

strlen/0_2.o: strlen/0_2.s
	cd strlen ; $(CAS) -o 0_2.o -u 0_2.s

errlst/0_2.o: errlst/0_2.c
	cd errlst ; $(SCCVC) -S -O 0_2.c
	cd errlst ; $(CAS) -o 0_2.o -u 0_2.s

# slibc-v12.a: gopt. v12/NAME.o: the shipped source by sccvc (-DSEG, the old stdio.h char *_ptr); NAME/0_3.s cut from /lib/gopt
# (host/recon/libc.py cut -s), assembled by sccvc (the assembler of vc: bit 31 in the address constants, as /lib/gopt);
# v12/data.o by sccvc (_iob, _lastbuf with bit 31); flsbuf/0_3.c: the old fclose; the others are the members of /lib/slibc.a.
LIBv12 = fseek/0_3.o ftell/0_3.o v12/rdwr.o v12/fopen.o v12/getw.o fltioc/0_3.o \
	v12/scanf.o doscan/0_3.o printf/0_3.o doprnt/0_3.o v12/ungetc.o tmp/atof.o \
	ecvt/0_3.o tmp/pow10.o v12/filbuf.o flsbuf/0_3.o endopen/0_3.o v12/data.o \
	v12/findiop.o tmp/__callex.o tmp/cuexit.o v12/cnvt.o tmp/decimal.o v12/length.o \
	malloc/0_3.o v12/isatty.o tmp/ctype_.o v12/stty.o v12/strcat.o v12/strcpy.o \
	v12/tolower.o chmod/0_3.o tmp/close.o creat/0_3.o tmp/ioctl.o tmp/lseek.o \
	tmp/mkseg.o open/0_3.o read/0_3.o tmp/sgbrk.o tmp/ssgbrk.o tmp/umask.o \
	write/0_3.o tmp/chkseg.o tmp/cerror.o

../slibc-v12.a: tmp/created $(LIBv12)
	sh -x mklib.sh $@ $(AR) $(LIBv12)

v12/data.o: ../libc/common/stdio/data.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/data.c

v12/cnvt.o: ../libc/common/gen/cnvt.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/cnvt.c

v12/filbuf.o: ../libc/common/stdio/filbuf.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/filbuf.c

v12/findiop.o: ../libc/common/stdio/findiop.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/findiop.c

v12/fopen.o: ../libc/common/stdio/fopen.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/fopen.c

v12/isatty.o: ../libc/common/gen/isatty.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/isatty.c

v12/length.o: ../libc/common/gen/length.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/length.c

v12/rdwr.o: ../libc/common/stdio/rdwr.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/rdwr.c

v12/scanf.o: ../libc/common/stdio/scanf.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/scanf.c

v12/strcat.o: ../libc/common/gen/strcat.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/strcat.c

v12/strcpy.o: ../libc/common/gen/strcpy.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/strcpy.c

v12/stty.o: ../libc/common/gen/stty.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/stty.c

v12/tolower.o: ../libc/common/gen/tolower.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/gen/tolower.c

v12/ungetc.o: ../libc/common/stdio/ungetc.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/ungetc.c

v12/getw.o: ../libc/common/stdio/getw.c
	cd v12 ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c ../../libc/common/stdio/getw.c

flsbuf/0_3.o: flsbuf/0_3.c
	cd flsbuf ; $(SCCVC) -O -DSEG -I../../../head/oldv7 -c 0_3.c

fseek/0_3.o: fseek/0_3.s
	cd fseek ; $(SCCVC) -c 0_3.s

ftell/0_3.o: ftell/0_3.s
	cd ftell ; $(SCCVC) -c 0_3.s

fltioc/0_3.o: fltioc/0_3.s
	cd fltioc ; $(SCCVC) -c 0_3.s

doscan/0_3.o: doscan/0_3.s
	cd doscan ; $(SCCVC) -c 0_3.s

printf/0_3.o: printf/0_3.s
	cd printf ; $(SCCVC) -c 0_3.s

doprnt/0_3.o: doprnt/0_3.s
	cd doprnt ; $(SCCVC) -c 0_3.s

ecvt/0_3.o: ecvt/0_3.s
	cd ecvt ; $(SCCVC) -c 0_3.s

endopen/0_3.o: endopen/0_3.s
	cd endopen ; $(SCCVC) -c 0_3.s

malloc/0_3.o: malloc/0_3.s
	cd malloc ; $(SCCVC) -c 0_3.s

# malloc 0_4 (cut from /usr/bin/yacc: malloc, free, realloc without calloc): slibc-v13
malloc/0_4.o: malloc/0_4.s
	cd malloc ; $(CAS) -o 0_4.o -u 0_4.s

chmod/0_3.o: chmod/0_3.s
	cd chmod ; $(SCCVC) -c 0_3.s

creat/0_3.o: creat/0_3.s
	cd creat ; $(SCCVC) -c 0_3.s

open/0_3.o: open/0_3.s
	cd open ; $(SCCVC) -c 0_3.s

read/0_3.o: read/0_3.s
	cd read ; $(SCCVC) -c 0_3.s

write/0_3.o: write/0_3.s
	cd write ; $(SCCVC) -c 0_3.s

CLEAN_OBJECTS_1 = chmod/0_3.o cnvt/0_2.o creat/0_3.o doprnt/0_1.o doprnt/0_2.o doprnt/0_3.o doscan/0_3.o ecvt/0_3.o endopen/0_2.o endopen/0_3.o errlst/0_2.o filbuf/0_2.o findiop/0_2.o flsbuf/0_2.o flsbuf/0_3.o fltioc/0_3.o fseek/0_2.o fseek/0_3.o ftell/0_3.o length/0_2.o malloc/0_2.o malloc/0_3.o malloc/0_4.o mktemp/0_2.o open/0_3.o perror/0_2.o printf/0_1.o printf/0_2.o printf/0_3.o rdwr/0_2.o read/0_3.o strcpy/0_2.o strlen/0_2.o strncpy/0_2.o tmp/__callex.o tmp/a64l.o tmp/abort.o tmp/abs.o tmp/access.o tmp/acct.o tmp/alarm.o tmp/atof.o tmp/atoi.o tmp/atol.o tmp/bsearch.o tmp/cerror.o tmp/chdir.o tmp/chkseg.o tmp/chmod.o tmp/chown.o tmp/chroot.o tmp/close.o tmp/clrerr.o tmp/cnvt.o tmp/creat.o tmp/crypt.o tmp/ctermid.o tmp/ctime.o tmp/ctype_.o tmp/cuexit.o tmp/cuserid.o tmp/data.o tmp/decimal.o tmp/doprnt.o tmp/doscan.o tmp/dup.o tmp/dup2.o tmp/ecvt.o
CLEAN_OBJECTS_2 = tmp/endopen.o tmp/errlst.o tmp/execl.o tmp/execle.o tmp/execlp.o tmp/execv.o tmp/execve.o tmp/execvp.o tmp/exit.o tmp/fakcu.o tmp/fcntl.o tmp/fdopen.o tmp/ffltioc.o tmp/fgetc.o tmp/fgets.o tmp/filbuf.o tmp/findiop.o tmp/flsbuf.o tmp/fltioc.o tmp/fopen.o tmp/fork.o tmp/fputc.o tmp/fputs.o tmp/freopen.o tmp/fseek.o tmp/fstat.o tmp/ftell.o tmp/ftime.o tmp/getchar.o tmp/getegid.o tmp/getenv.o tmp/geteuid.o tmp/getgid.o tmp/getgrent.o tmp/getgrgid.o tmp/getgrnam.o tmp/getlogin.o tmp/getopt.o tmp/getpass.o tmp/getpgrp.o tmp/getpid.o tmp/getppid.o tmp/getpw.o tmp/getpwent.o tmp/getpwnam.o tmp/getpwuid.o tmp/gets.o tmp/getuid.o tmp/getw.o tmp/goodmagic.o tmp/index.o tmp/ioctl.o tmp/isatty.o tmp/kill.o tmp/l3.o tmp/l64a.o tmp/length.o tmp/link.o tmp/lkdata.o tmp/lock.o tmp/lsearch.o tmp/lseek.o tmp/malloc.o tmp/mcount.o tmp/mdmctl.o tmp/mknod.o
CLEAN_OBJECTS_3 = tmp/mkseg.o tmp/mktemp.o tmp/mount.o tmp/mpx.o tmp/nice.o tmp/nlist.o tmp/open.o tmp/pause.o tmp/perror.o tmp/pipe.o tmp/popen.o tmp/pow10.o tmp/printf.o tmp/profil.o tmp/ptrace.o tmp/putchar.o tmp/putpwent.o tmp/puts.o tmp/putw.o tmp/qsort.o tmp/rand.o tmp/rdwr.o tmp/read.o tmp/readsym.o tmp/rew.o tmp/rindex.o tmp/scanf.o tmp/segmon.o tmp/setbuf.o tmp/setgid.o tmp/setpgrp.o tmp/setret.o tmp/setuid.o tmp/sgbrk.o tmp/sgstat.o tmp/signal.o tmp/sleep.o tmp/sprofil.o tmp/sptrace.o tmp/ssgbrk.o tmp/ssignal.o tmp/stat.o tmp/stfl.o tmp/stime.o tmp/strcat.o tmp/strchr.o tmp/strcmp.o tmp/strcpy.o tmp/strcspn.o tmp/strlen.o tmp/strncat.o tmp/strncmp.o tmp/strncpy.o tmp/strout.o tmp/strpbrk.o tmp/strrchr.o tmp/strspn.o tmp/strtok.o tmp/stty.o tmp/swab.o tmp/swap.o tmp/symscan.o tmp/sync.o tmp/system.o tmp/tell.o tmp/time.o tmp/times.o tmp/tmpfile.o
CLEAN_OBJECTS_4 = tmp/tmpnam.o tmp/tolower.o tmp/toupper.o tmp/ttyname.o tmp/ttyslot.o tmp/ulimit.o tmp/umask.o tmp/umount.o tmp/uname.o tmp/ungetc.o tmp/unlink.o tmp/unlk.o tmp/ustat.o tmp/utime.o tmp/wait.o tmp/write.o v12/cnvt.o v12/data.o v12/filbuf.o v12/findiop.o v12/fopen.o v12/getw.o v12/isatty.o v12/length.o v12/rdwr.o v12/scanf.o v12/strcat.o v12/strcpy.o v12/stty.o v12/tolower.o v12/ungetc.o write/0_3.o

clean:
	rm -f $(CLEAN_OBJECTS_1)
	rm -f $(CLEAN_OBJECTS_2)
	rm -f $(CLEAN_OBJECTS_3)
	rm -f $(CLEAN_OBJECTS_4)
	rm -f $(LIBS) errlst/0_2.s tmp/created tmp/Library.SC
.PHONY: all clean

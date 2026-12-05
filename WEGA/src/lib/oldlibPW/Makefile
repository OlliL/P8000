# oldlibPW: the libraries libPW-vN.a of the time of the old programs, in .. (as ../oldlibc for the libc).
#
# The members are those of ../libPW (its order, its objects) except the modules here, NAME/0_n, in the versions the
# originals hold. Version numbers of the modules are invented.
#
#   libPW-v1.a  the SCCS commands of 01/83 (../../cmd/sccs: admin, bdiff, comb, delta, help, prs, rmchg, unget, val;
#               get of 07/83 has the shipped libPW):
#               xalloc 0_1 (System III xalloc.c without its SCCSID: fatal("out of space (ut9)"), the coalesce test of
#               System III in xfree; ccv1); regcmp /usr/bin/regcmp (01/83): regcmp 0_1 (../libPW/regcmp.c by ccv1l, the
#               compiler of lex).
#
#   make        ../libPW-v1.a
#   make clean

CCV1 = ccv1
CCV1L = ccv1l
AR = ar
PW = ../libPW/build/nonseg

LIBPWv1 = $(PW)/anystr.o $(PW)/bal.o $(PW)/curdir.o $(PW)/fdfopen.o $(PW)/giveup.o $(PW)/imatch.o $(PW)/index.o \
	$(PW)/lockit.o $(PW)/logname.o $(PW)/move.o $(PW)/patoi.o $(PW)/patol.o regcmp/0_1.o $(PW)/regex.o $(PW)/rename.o \
	$(PW)/repeat.o $(PW)/repl.o $(PW)/satoi.o $(PW)/setsig.o $(PW)/sname.o $(PW)/strend.o $(PW)/substr.o $(PW)/trnslat.o \
	$(PW)/userdir.o $(PW)/username.o $(PW)/verify.o $(PW)/any.o $(PW)/xcreat.o $(PW)/xlink.o $(PW)/xopen.o $(PW)/xpipe.o \
	$(PW)/xunlink.o $(PW)/xwrite.o $(PW)/xmsg.o $(PW)/cat.o $(PW)/dname.o xalloc/0_1.o $(PW)/fatal.o $(PW)/clean.o \
	$(PW)/userexit.o $(PW)/zero.o $(PW)/zeropad.o

all: ../libPW-v1.a

../libPW-v1.a: xalloc/0_1.o regcmp/0_1.o
	sh mklib.sh $@ $(AR) $(LIBPWv1)

xalloc/0_1.o: xalloc/0_1.c
	cd xalloc ; $(CCV1) -O -c 0_1.c

regcmp/0_1.o: ../libPW/regcmp.c
	mkdir -p regcmp ; cd regcmp ; cp ../../libPW/regcmp.c 0_1.c ; $(CCV1L) -O -c 0_1.c ; rm -f 0_1.c

clean:
	rm -f ../libPW-v1.a xalloc/0_1.o regcmp/0_1.o

.PHONY: all clean

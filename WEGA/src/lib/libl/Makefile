# libl: /lib/libl.a and /lib/slibl.a (the lex library, nonsegmented and segmented) and /usr/lib/lex/ncform, from the
# System III sources (tmp/sys3/usr/src/lib/libl). Both libraries are made from the same sources (their Library.SC are equal,
# 02/11/83) by the compiler of that time, v1 (ccv1, sccv1 from OLDROOT); the archives are byte-identical (headers:
# arhdr_libl.s, arhdr_slibl.s, mkar.sh). allprint needs ../../head/oldcptr/stdio.h (putc with char *_ptr) and the
# popt of v1 with OLD_D52 (host/OLDCC.md).
#
#   make        libl.a slibl.a
#   make install PREFIX=dir   dir/lib/libl.a, dir/lib/slibl.a, dir/usr/lib/lex/ncform
#   make clean

CC = ccv1
SCC = sccv1
CAS = cas
PREFIX = /
CFLAGS = -O $(SHIP)
# make shipped (../Makefile): BUILDDIR=shipped-, SHIP=-DSHIPPED, MKAR: ../../../shipar.sh (ar), OLDH empty (/usr/include)
BUILDDIR =
SHIP =
MKAR = sh ../../mkar.sh
OLDH = -I../../../../head/oldcptr
ALLOBJS = main.o reject.o yyless.o yywrap.o
LOBJS = allprint.o $(ALLOBJS)
SOBJS = allprint.s.o $(ALLOBJS)

all: build/nonseg/libl.a build/seg/slibl.a

build/nonseg/libl.a: FORCE
	test -d build/$(BUILDDIR)nonseg || mkdir build/$(BUILDDIR)nonseg ; cd build/$(BUILDDIR)nonseg ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) CC=$(CC) -f ../../Makefile libl.a

build/seg/slibl.a: FORCE
	test -d build/$(BUILDDIR)seg || mkdir build/$(BUILDDIR)seg ; cd build/$(BUILDDIR)seg ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) CC=$(SCC) -f ../../Makefile slibl.a

install: all
	cp build/$(BUILDDIR)nonseg/libl.a $(PREFIX)/lib/libl.a
	cp build/$(BUILDDIR)seg/slibl.a $(PREFIX)/lib/slibl.a
	-mkdir $(PREFIX)/usr/lib $(PREFIX)/usr/lib/lex
	cp ncform $(PREFIX)/usr/lib/lex/ncform

clean:
	cd build/nonseg ; rm -f libl.a  arhdr.o $(LOBJS) Library.SC
	cd build/seg    ; rm -f slibl.a arhdr.o $(SOBJS) Library.SC

##################
# bin targets
##################

libl.a: $(LOBJS) ../../arhdr_libl.s ../../mkar.sh ../../Library.SC
	cp ../../Library.SC ./Library.SC
	$(CAS) -u -o arhdr.o ../../arhdr_libl.s
	$(MKAR) libl.a arhdr.o $(LOBJS) Library.SC

slibl.a: $(SOBJS) ../../arhdr_slibl.s ../../mkar.sh ../../Library.SC
	cp ../../Library.SC ./Library.SC
	$(CAS) -u -o arhdr.o ../../arhdr_slibl.s
	$(MKAR) slibl.a arhdr.o $(SOBJS) Library.SC

###################
# obj targets
###################

allprint.o: ../../allprint.c ../../../../head/oldcptr/stdio.h
	$(CC) $(CFLAGS) $(OLDH) -c ../../allprint.c
allprint.s.o: ../../allprint.c ../../../../head/oldcptr/stdio.h
	$(CC) $(CFLAGS) $(OLDH) -c ../../allprint.c
	mv allprint.o allprint.s.o
main.o: ../../main.c
	$(CC) $(CFLAGS) -c ../../main.c
reject.o: ../../reject.c
	$(CC) $(CFLAGS) -c ../../reject.c
yyless.o: ../../yyless.c
	$(CC) $(CFLAGS) -c ../../yyless.c
yywrap.o: ../../yywrap.c
	$(CC) $(CFLAGS) -c ../../yywrap.c

FORCE:

.PHONY: all install clean

# lib: libc/build/nonseg/libc.a, libc/build/seg/slibc.a, libl/libl.a, libl/slibl.a, liby/liby.a, liby/sliby.a, libm/libm.a, libm/slibm.a, libPW/libPW.a, libPW/slibPW.a, libmp/libmp.a, libmp/slibmp.a, libtermlib/libtermlib.a, libtermlib/slibtermlib.a, libcurses/libcurses.a, libcurses/slibcurses.a, libscreen/libscreen.a, libscreen/slibscreen.a, libcisam/libcisam.a, libcisam/slibcisam.a, libu8000/libu8000.a, libu8000/slibu8000.a, libp/libp.a (the shipped libraries, from their sources), build/nonseg and build/seg: the loose objects of /lib and libc-vN.a (the libraries of the old programs, oldlibc/), libtermlib-v1.a (oldtermlib/), libcurses-v1.a (oldcurses/), libscreen-v1.a (oldscreen/), libPW-v1.a (oldlibPW/).
#
#   make
#   make install PREFIX=dir   the shipped libraries and objects (cnvt.o, doprnt.o, mcrt0.o, scnvt.o, sdoprnt.o, smcrt0.o, libc.a, crt0.o, slibc.a, scrt0.o, libl.a, slibl.a, usr/lib/lex/ncform, liby.a, sliby.a, libm.a, slibm.a, usr/lib/libPW.a, usr/lib/slibPW.a, usr/lib/libmp.a, usr/lib/slibmp.a, usr/lib/libtermlib.a, usr/lib/slibtermlib.a, usr/lib/libcurses.a, usr/lib/slibcurses.a, usr/lib/libscreen.a, usr/lib/slibscreen.a, usr/lib/libcisam.a, usr/lib/slibcisam.a, usr/lib/libu8000.a, usr/lib/slibu8000.a, usr/lib/libp.a) below dir
#   make clean
#
# The loose objects of /lib (build/nonseg, build/seg, from the sources in this directory): cnvt.o, doprnt.o (and scnvt.o,
# sdoprnt.o: not the members of libc.a; _hexchar for %X) by v1 without -O (ccv1, sccv1; doprnt with the stdio.h of
# src/head/oldv7), mcrt0.o and smcrt0.o (the start-up code for profiling, cc -p) by as (PLZ/ASM).

SHELL = /bin/sh

CC = ccv1
SCC = sccv1
AS = as
PREFIX = /
CFLAGS =
BUILDDIR =
SHIP =
# the stdio.h of the time for doprnt.c (empty in make shipped)
OLDH = -I../../../head/oldv7
NOBJS = cnvt.o doprnt.o mcrt0.o
SOBJS = cnvt.o doprnt.o smcrt0.o

all: objs
	cd libc ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libl ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd liby ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libm ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libPW ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libmp ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libtermlib ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libcurses ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libscreen ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libcisam ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libu8000 ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	cd libp ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS)
	# no make args, not threadsafe
	cd oldlibc ; $(MAKE)
	cd oldtermlib ; $(MAKE)
	cd oldcurses ; $(MAKE)
	cd oldscreen ; $(MAKE)
	cd oldlibPW ; $(MAKE)
	cd oldslibc ; $(MAKE)

install: objs
	cp build/$(BUILDDIR)nonseg/cnvt.o $(PREFIX)/lib/cnvt.o
	cp build/$(BUILDDIR)nonseg/doprnt.o $(PREFIX)/lib/doprnt.o
	cp build/$(BUILDDIR)nonseg/mcrt0.o $(PREFIX)/lib/mcrt0.o
	cp build/$(BUILDDIR)seg/cnvt.o $(PREFIX)/lib/scnvt.o
	cp build/$(BUILDDIR)seg/doprnt.o $(PREFIX)/lib/sdoprnt.o
	cp build/$(BUILDDIR)seg/smcrt0.o $(PREFIX)/lib/smcrt0.o
	cd libc ; $(MAKE) install PREFIX=$(PREFIX)
	cd libl ; $(MAKE) install PREFIX=$(PREFIX)
	cd liby ; $(MAKE) install PREFIX=$(PREFIX)
	cd libm ; $(MAKE) install PREFIX=$(PREFIX)
	cd libPW ; $(MAKE) install PREFIX=$(PREFIX)
	cd libmp ; $(MAKE) install PREFIX=$(PREFIX)
	cd libtermlib ; $(MAKE) install PREFIX=$(PREFIX)
	cd libcurses ; $(MAKE) install PREFIX=$(PREFIX)
	cd libscreen ; $(MAKE) install PREFIX=$(PREFIX)
	cd libcisam ; $(MAKE) install PREFIX=$(PREFIX)
	cd libu8000 ; $(MAKE) install PREFIX=$(PREFIX)
	cd libp ; $(MAKE) install PREFIX=$(PREFIX)

clean:
	cd build/nonseg ; rm -f $(NOBJS)
	cd build/seg    ; rm -f $(SOBJS)
	cd libc ; $(MAKE) clean
	cd libl ; $(MAKE) clean
	cd liby ; $(MAKE) clean
	cd libm ; $(MAKE) clean
	cd libPW ; $(MAKE) clean
	cd libmp ; $(MAKE) clean
	cd libtermlib ; $(MAKE) clean
	cd libcurses ; $(MAKE) clean
	cd libscreen ; $(MAKE) clean
	cd libcisam ; $(MAKE) clean
	cd libu8000 ; $(MAKE) clean
	cd libp ; $(MAKE) clean
	cd oldlibPW ; $(MAKE) clean
	cd oldlibc ; $(MAKE) clean
	cd oldtermlib ; $(MAKE) clean
	cd oldcurses ; $(MAKE) clean
	cd oldscreen ; $(MAKE) clean
	cd oldslibc ; $(MAKE) clean

# the loose objects of /lib: NOBJS in build/nonseg, SOBJS in build/seg (installed as scnvt.o, sdoprnt.o, smcrt0.o)
objs: nonseg seg

nonseg: FORCE
	test -d build/$(BUILDDIR)nonseg || mkdir build/$(BUILDDIR)nonseg ; cd build/$(BUILDDIR)nonseg ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) CC=$(CC) CFLAGS="$(CFLAGS) $(SHIP)" -f ../../Makefile $(NOBJS)

seg: FORCE
	test -d build/$(BUILDDIR)seg || mkdir build/$(BUILDDIR)seg ; cd build/$(BUILDDIR)seg ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) CC=$(SCC) CFLAGS="-DSEG $(SHIP)" -f ../../Makefile $(SOBJS)

# shipped: every library and loose object of /lib by the shipped cc, scc, as, cas and ar, with -DSHIPPED (the bugs of the
# original fixed: libc doprnt), the headers of /usr/include (OLDH empty), archives by ar (shipar.sh, not mkar.sh: the
# members change size), in build/shipped-* of each library; `make shipinstall PREFIX=dir` installs them as make install
# does (checkall puts them over the guest's root for make shipped of ../cmd). The old libraries (oldlibc ...) are not made.
SHIPVARS = CC=cc SCC=scc BUILDDIR=shipped- SHIP=-DSHIPPED MKAR="sh ../../../shipar.sh" OLDH=
SHIPLIBS = libc libl liby libm libPW libmp libtermlib libcurses libscreen libcisam libu8000 libp

shipped: FORCE
	$(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) $(SHIPVARS) objs
	for d in $(SHIPLIBS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) $(SHIPVARS) all) || exit 1 ; done

shipinstall: shipped
	cp build/shipped-nonseg/cnvt.o $(PREFIX)/lib/cnvt.o
	cp build/shipped-nonseg/doprnt.o $(PREFIX)/lib/doprnt.o
	cp build/shipped-nonseg/mcrt0.o $(PREFIX)/lib/mcrt0.o
	cp build/shipped-seg/cnvt.o $(PREFIX)/lib/scnvt.o
	cp build/shipped-seg/doprnt.o $(PREFIX)/lib/sdoprnt.o
	cp build/shipped-seg/smcrt0.o $(PREFIX)/lib/smcrt0.o
	for d in $(SHIPLIBS) ; do (cd $$d ; $(MAKE) $(SHIPVARS) install PREFIX=$(PREFIX)) || exit 1 ; done

###################
# obj targets
###################

cnvt.o: ../../cnvt.c
	$(CC) $(CFLAGS) -c ../../cnvt.c

doprnt.o: ../../doprnt.c
	$(CC) $(CFLAGS) $(OLDH) -c ../../doprnt.c

mcrt0.o: ../../mcrt0.s
	$(AS) -o mcrt0.o ../../mcrt0.s

smcrt0.o: ../../smcrt0.s
	$(AS) -o smcrt0.o ../../smcrt0.s

FORCE:

.PHONY: all objs nonseg seg install clean

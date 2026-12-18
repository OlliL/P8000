# cc and scc, the drivers. cc.c is the source of both: scc is cc.c compiled with -DSCC.
#
#   make              build/nonseg/cc, build/seg/scc
#   make old          the drivers of the old compilers in build/nonsegVER, build/segv1 (sccv1), build/segv1c (sccv1c)
#   make install PREFIX=dir, make oldinstall PREFIX=dir (dir/bin/ccVER, sccv1)
#   make clean

SHELL = /bin/sh

CC = cc
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC = ../../../../lib/libc-v8.a
CRT0 = /lib/crt0.o

NONSEG_OBJS = cc.o
SEG_OBJS = cc.o
ALL_TARGETS = build/nonseg/cc build/seg/scc
OLD_TARGETS = build/nonsegv0/cc build/nonsegv0a/cc build/nonsegv0z/cc build/nonsegv0p/cc build/nonsegv1/cc build/nonsegv1r/cc build/nonsegv1p/cc build/nonsegv1m/cc build/nonsegv1l/cc build/nonsegv1j/cc build/nonsegv1c/cc build/segv1/scc build/segv1c/scc build/segvk/scc build/segvc/scc build/nonsegvl/cc build/segvl/scc build/nonsegvm/cc build/nonsegvz/cc build/nonsegvq/cc

all: $(ALL_TARGETS)

old: $(OLD_TARGETS)

build/nonseg/cc: FORCE
	cd build/nonseg    ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc
build/nonsegv0/cc: FORCE
	cd build/nonsegv0  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0"
build/nonsegv0a/cc: FORCE
	cd build/nonsegv0a ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0 -DOLD_V0A"
build/nonsegv0z/cc: FORCE
	cd build/nonsegv0z ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0 -DOLD_V0Z"
build/nonsegv0p/cc: FORCE
	cd build/nonsegv0p ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0P"
build/nonsegv1/cc: FORCE
	cd build/nonsegv1  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1"
build/nonsegv1r/cc: FORCE
	cd build/nonsegv1r ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1R"
build/nonsegv1p/cc: FORCE
	cd build/nonsegv1p ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1P"
build/nonsegv1m/cc: FORCE
	cd build/nonsegv1m ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1M"
build/nonsegv1l/cc: FORCE
	cd build/nonsegv1l ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1L"
build/nonsegv1j/cc: FORCE
	cd build/nonsegv1j ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1J"
build/nonsegv1c/cc: FORCE
	cd build/nonsegv1c ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1C"

build/seg/scc: FORCE
	cd build/seg   ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scc CFLAGS="$(CFLAGS) -DSCC"
build/segv1/scc: FORCE
	cd build/segv1 ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSCC -DOLD_V1"
build/segv1c/scc: FORCE
	cd build/segv1c ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSCC -DOLD_V1C"

build/segvc/scc: FORCE
	cd build/segvc ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSCC -DOLD_VC"

build/nonsegvl/cc: FORCE
	cd build/nonsegvl ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_VL"
build/segvl/scc: FORCE
	cd build/segvl ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSCC -DOLD_VL"
build/nonsegvm/cc: FORCE
	cd build/nonsegvm ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_VM"
build/nonsegvq/cc: FORCE
	cd build/nonsegvq ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_VQ"
build/nonsegvz/cc: FORCE
	cd build/nonsegvz ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_VZ"

build/segvk/scc: FORCE
	cd build/segvk ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scc CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSCC -DOLD_VK"

clean:
	for d in $(ALL_TARGETS) $(OLD_TARGETS) ; do\
		dir=`dirname $$d`;\
		FILES="$$dir/cc $$dir/scc";\
		for f in $(NONSEG_OBJS) $(SEG_OBJS); do FILES="$$FILES $$dir/$$f"; done;\
		rm -f $$FILES;\
	done

install: $(ALL_TARGETS)
	cp build/nonseg/cc $(PREFIX)/bin/cc
	$(STRIP) $(PREFIX)/bin/cc
	cp build/seg/scc   $(PREFIX)/bin/scc
	$(STRIP) $(PREFIX)/bin/scc

oldinstall: $(OLD_TARGETS)
	for v in v0 v0a v0z v0p v1 v1r v1p v1m v1l v1c v1j; do \
		cp build/nonseg$$v/cc $(PREFIX)/bin/cc$$v ; \
	done
	cp build/segv1/scc $(PREFIX)/bin/sccv1
	cp build/segv1c/scc $(PREFIX)/bin/sccv1c
	cp build/segvk/scc $(PREFIX)/bin/sccvk
	cp build/segvc/scc $(PREFIX)/bin/sccvc
	cp build/nonsegvl/cc $(PREFIX)/bin/ccvl
	cp build/segvl/scc $(PREFIX)/bin/sccvl
	cp build/nonsegvm/cc $(PREFIX)/bin/ccvm
	cp build/nonsegvz/cc $(PREFIX)/bin/ccvz
	cp build/nonsegvq/cc $(PREFIX)/bin/ccvq

##################
# bin targets
##################

cc: $(NONSEG_OBJS)
	$(LD) -e start -o $@ $(CRT0) $(NONSEG_OBJS) $(LIBC)

scc: $(SEG_OBJS)
	$(LD) -e start -o $@ $(CRT0) $(SEG_OBJS)    $(LIBC)

###################
# obj targets
###################

cc.o: ../../cc.c
	$(CC) $(CFLAGS) -c ../../cc.c

FORCE:

.PHONY: all install clean old oldinstall

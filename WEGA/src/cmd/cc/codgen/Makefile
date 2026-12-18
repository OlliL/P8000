# codgen, scodgen: the code generators (second pass of cc and scc), reconstructed from /lib/codgen and /lib/scodgen. The same sources
# make both: scodgen is codgen compiled with -DSEG (table3.c then includes table3.szcc.c)
# Both are non-segmented programs
#
#   make              codgen scodgen
#   make old          the passes of the old compilers in build/nonsegVER, build/segv1 (the switches: in the rules)
#   make install PREFIX=dir, make oldinstall PREFIX=dir (dir/lib/VER/)
#   make clean

SHELL = /bin/sh
CC = ccv0p
CAS = cas
LD = ld
CFLAGS = -O -I../../../../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../../../../lib/libc-v5.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

NONSEG_OBJS = reader3.o rdr3.o local3.o order3.o match3.o allo3.o regallo3.o comm3.o table3.o wrt3.o regs3.o lcl3.o tr3.o optim3.o
SEG_OBJS = reader3.o rdr3.o local3.o order3.o match3.o allo3.o regallo3.o comm3.o table3.o wrt3.o regs3.o lcl3.o tr3.o optim3.o
ALL_TARGETS = build/nonseg/codgen build/seg/scodgen
OLD_TARGETS = build/nonsegv0/codgen build/nonsegv0a/codgen build/nonsegv0z/codgen build/nonsegv0p/codgen build/nonsegv1/codgen build/nonsegv1r/codgen build/nonsegv1l/codgen build/nonsegv1j/codgen build/segv1/scodgen build/nonsegv1c/codgen build/segv1c/scodgen build/segvk/scodgen build/segvc/scodgen build/nonsegvl/codgen build/segvl/scodgen build/nonsegvq/codgen

all: $(ALL_TARGETS)

old: $(OLD_TARGETS)

build/nonseg/codgen: crt0.o FORCE
	cd build/nonseg    ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen
build/nonsegv0/codgen: crt0.o FORCE
	cd build/nonsegv0  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0"
build/nonsegv0a/codgen: crt0.o FORCE
	cd build/nonsegv0a ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0A"
build/nonsegv0z/codgen: crt0.o FORCE
	cd build/nonsegv0z ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0Z"
build/nonsegv0p/codgen: crt0.o FORCE
	cd build/nonsegv0p ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V0P"
build/nonsegv1/codgen: crt0.o FORCE
	cd build/nonsegv1  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D3 -DOLD_D61 -DOLD_D62 -DOLD_D53 -DOLD_D3B -DOLD_D3N -DOLD_D80 -DOLD_D87 -DOLD_D65 -DOLD_D2X"
build/nonsegv1c/codgen: crt0.o FORCE
	cd build/nonsegv1c ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D3 -DOLD_D62 -DOLD_D63 -DOLD_D3W -DOLD_D2PW -DOLD_D3H -DOLD_D2CT -DOLD_D65 -DOLD_D2X"
build/nonsegv1r/codgen: crt0.o FORCE
	cd build/nonsegv1r ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D14Q -DOLD_D1R -DOLD_D67 -DOLD_D65 -DOLD_D2X"
# v1j (01/04/83, the acct programs of that day); v1l (01/14/83: lex, regcmp; the users of the former v1q): the switch sets of both in oldcc.h
build/nonsegv1j/codgen: crt0.o FORCE
	cd build/nonsegv1j ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1J"
build/nonsegv1l/codgen: crt0.o FORCE
	cd build/nonsegv1l ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_V1L"

build/seg/scodgen: crt0.o FORCE
	cd build/seg   ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scodgen CFLAGS="$(CFLAGS) -DSEG"
build/segv1/scodgen: crt0.o FORCE
	cd build/segv1 ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scodgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_D3 -DOLD_D61 -DOLD_D62 -DOLD_D24 -DOLD_D2CW -DOLD_D80 -DOLD_D65"
build/segv1c/scodgen: crt0.o FORCE
	cd build/segv1c ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scodgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_D3 -DOLD_D62 -DOLD_D63 -DOLD_D3Q -DOLD_D3H -DOLD_D2CT -DOLD_D65"

build/segvc/scodgen: crt0.o FORCE
	cd build/segvc ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scodgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_VC"

build/nonsegvl/codgen: crt0.o FORCE
	cd build/nonsegvl ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_VL"
build/segvl/scodgen: crt0.o FORCE
	cd build/segvl ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scodgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_VL"

# vq: the shipped codgen (built as build/nonseg, by ccv0p) with OLD_D65, for the spooler programs dqueuer, nq, xq, lpr;
# VQCC: stage1 of src/Makefile, before ccv0p exists, builds it by cc (stage2 builds it again by ccv0p)
VQCC = $(CC)
build/nonsegvq/codgen: crt0.o FORCE
	cd build/nonsegvq ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile codgen CC="$(VQCC)" CFLAGS="$(CFLAGS) -DOLD_D65"

build/segvk/scodgen: crt0.o FORCE
	cd build/segvk ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scodgen CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_VK"

clean:
	for d in $(ALL_TARGETS) $(OLD_TARGETS) ; do\
		dir=`dirname $$d`;\
		FILES="$$dir/codgen $$dir/scodgen";\
		for f in $(NONSEG_OBJS) $(SEG_OBJS); do FILES="$$FILES $$dir/$$f"; done;\
		rm -f $$FILES;\
	done
	rm -f crt0.o crt0.s

install: $(ALL_TARGETS)
	cp build/nonseg/codgen $(PREFIX)/lib/codgen
	$(STRIP) $(PREFIX)/lib/codgen
	cp build/seg/scodgen   $(PREFIX)/lib/scodgen
	$(STRIP) $(PREFIX)/lib/scodgen

oldinstall: $(OLD_TARGETS)
	for v in v0 v0a v0z v0p v1 v1r v1l v1j; do \
		[ -d $(PREFIX)/lib/$$v ] || mkdir $(PREFIX)/lib/$$v ; \
		cp build/nonseg$$v/codgen $(PREFIX)/lib/$$v/codgen ; \
	done
	cp build/segv1/scodgen $(PREFIX)/lib/v1/scodgen
	[ -d $(PREFIX)/lib/v1c ] || mkdir $(PREFIX)/lib/v1c
	cp build/nonsegv1c/codgen $(PREFIX)/lib/v1c/codgen
	cp build/segv1c/scodgen $(PREFIX)/lib/v1c/scodgen
	[ -d $(PREFIX)/lib/vk ] || mkdir $(PREFIX)/lib/vk
	cp build/segvk/scodgen $(PREFIX)/lib/vk/scodgen
	[ -d $(PREFIX)/lib/vc ] || mkdir $(PREFIX)/lib/vc
	cp build/segvc/scodgen $(PREFIX)/lib/vc/scodgen
	[ -d $(PREFIX)/lib/vl ] || mkdir $(PREFIX)/lib/vl
	cp build/nonsegvl/codgen $(PREFIX)/lib/vl/codgen
	cp build/segvl/scodgen $(PREFIX)/lib/vl/scodgen
	[ -d $(PREFIX)/lib/vq ] || mkdir $(PREFIX)/lib/vq
	cp build/nonsegvq/codgen $(PREFIX)/lib/vq/codgen

#################
# CRT0 Target
##################
crt0.s: $(CRT)/mkcrt0.sh $(CRT)/crt0.s.in $(CRT)/crt0.list
	sh $(CRT)/mkcrt0.sh codgen > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ $<; fi

##################
# bin targets
##################

codgen: $(NONSEG_OBJS) ../../crt0.o
	$(LD) -X -e start -i -o $@ ../../crt0.o $(NONSEG_OBJS) $(LIBC)
	@if od -b $@ | sed -n 2p | tr -s ' ' | grep '^0000020 [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* 000 000 ' > /dev/null ; then echo "$@: text over 64K (sg_code of the segment table wrapped to 0; ld says nothing)" ; rm -f $@ ; exit 1 ; fi

scodgen: $(SEG_OBJS) ../../crt0.o
	$(LD) -X -e start -i -o $@ ../../crt0.o $(SEG_OBJS)    $(LIBC)
	@if od -b $@ | sed -n 2p | tr -s ' ' | grep '^0000020 [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* [0-7]* 000 000 ' > /dev/null ; then echo "$@: text over 64K (sg_code of the segment table wrapped to 0; ld says nothing)" ; rm -f $@ ; exit 1 ; fi

###################
# obj targets
###################

$(NONSEG_OBJS) $(SEG_OBJS): ../../mfile3 ../../../mip/manifest ../../../mip/rdr.h ../../../z8000/macdefs ../../../z8000/mac2defs

reader3.o: ../../reader3.c
	$(CC) $(CFLAGS) -c ../../reader3.c
rdr3.o: ../../rdr3.c ../../../mip/rdr.2.5
	$(CC) $(CFLAGS) -c ../../rdr3.c
local3.o: ../../local3.c
	$(CC) $(CFLAGS) -c ../../local3.c
order3.o: ../../order3.c
	$(CC) $(CFLAGS) -c ../../order3.c
match3.o: ../../match3.c
	$(CC) $(CFLAGS) -c ../../match3.c
allo3.o: ../../allo3.c
	$(CC) $(CFLAGS) -c ../../allo3.c
regallo3.o: ../../regallo3.c
	$(CC) $(CFLAGS) -c ../../regallo3.c
comm3.o: ../../comm3.c ../../../mip/common.2.5
	$(CC) $(CFLAGS) -c ../../comm3.c
wrt3.o: ../../wrt3.c
	$(CC) $(CFLAGS) -c ../../wrt3.c
regs3.o: ../../regs3.c
	$(CC) $(CFLAGS) -c ../../regs3.c
lcl3.o: ../../lcl3.c
	$(CC) $(CFLAGS) -c ../../lcl3.c
tr3.o: ../../tr3.c
	$(CC) $(CFLAGS) -c ../../tr3.c
optim3.o: ../../optim3.c ../../../mip/optim.2.5
	$(CC) $(CFLAGS) -c ../../optim3.c
table3.o: ../../table3.c ../../table3.nzcc.c ../../table3.szcc.c
	$(CC) $(CFLAGS) -c ../../table3.c

FORCE:

.PHONY: all install clean old oldinstall

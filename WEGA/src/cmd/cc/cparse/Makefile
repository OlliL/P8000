# cparse, scparse: pass 1 of cc and scc (PCC front end) of WEGA, reconstructed from /lib/cparse. scparse is the same source with -DSEG,
# the objects in seg. Byte-identical as installed (stripped).
#
#   make             build/nonseg/cparse, build/seg/scparse
#   make old         the passes of the old compilers in build/nonsegVER, build/segv1 (the switches: in the rules)
#   make install PREFIX=dir, make oldinstall PREFIX=dir (dir/lib/VER/)
#   make clean
#
# The parser cgram1.y is made into cgram1.c by yacc.

CC = ccv0p
CAS = cas
LD = ld
YACC = yacc
CFLAGS = -O -I../../../../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../../../../lib/libc-v7.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

NONSEG_OBJS = cgram1.o xdefs1.o scan1.o pftn1.o trees1.o optim1.o code1.o local1.o comm1.o vinit1.o sym1.o sym2.o
SEG_OBJS = $(NONSEG_OBJS)
ALL_TARGETS = build/nonseg/cparse build/seg/scparse
OLD_TARGETS = build/nonsegv0/cparse build/nonsegv0t/cparse build/nonsegv0p/cparse build/nonsegv1/cparse build/nonsegvm/cparse build/nonsegv1m/cparse build/nonsegvz/cparse build/segv1/scparse build/segvk/scparse build/segvc/scparse build/segvl/scparse

all: $(ALL_TARGETS)

old: $(OLD_TARGETS)

build/nonseg/cparse: crt0.o FORCE
	cd build/nonseg    ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse
build/nonsegv0/cparse: crt0.o FORCE
	cd build/nonsegv0  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D12 -DOLD_D4R -DOLD_D6T -DOLD_D6C -DOLD_D6D -DOLD_D19P -DOLD_D8L -DOLD_D19K"
build/nonsegv0p/cparse: crt0.o FORCE
	cd build/nonsegv0p ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D12 -DOLD_D4R -DOLD_D6T -DOLD_D6C -DOLD_D22 -DOLD_D6D -DOLD_D8L"
build/nonsegv1/cparse: crt0.o FORCE
	cd build/nonsegv1  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D12 -DOLD_D1 -DOLD_D8L"

# vm: the shipped cparse with OLD_D1S (built by cc as the other old passes; the malloc of libc-v7.a, which the shipped
# cparse has, and of /lib/libc.a give the same frame words: measured)
build/nonsegvm/cparse: crt0.o FORCE
	cd build/nonsegvm  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D1S"
# v0t: v0 with two labels more for each function (OLD_D85): troff (07/26/82) (host/OLDCC.md, v0t)
build/nonsegv0t/cparse: crt0.o FORCE
	cd build/nonsegv0t ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D12 -DOLD_D4R -DOLD_D6T -DOLD_D6C -DOLD_D6D -DOLD_D19P -DOLD_D8L -DOLD_D19K -DOLD_D85"
# v1m: vm as nroff (07/08/83) needs it: a cast of a constant folded only by optim (OLD_D82), a string ends at its first null byte (OLD_D83)
build/nonsegv1m/cparse: crt0.o FORCE
	cd build/nonsegv1m ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D1S -DOLD_D82 -DOLD_D83"

# vz: the shipped cparse with OLD_D12B (local of 02/84: its statics in the .bss)
build/nonsegvz/cparse: crt0.o FORCE
	cd build/nonsegvz  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile cparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DOLD_D12B"

build/seg/scparse: crt0.o FORCE
	cd build/seg ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scparse CFLAGS="$(CFLAGS) -DSEG"
build/segv1/scparse: crt0.o FORCE
	cd build/segv1 ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_D12 -DOLD_D1 -DOLD_D25"

build/segvc/scparse: crt0.o FORCE
	cd build/segvc ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_D12 -DOLD_D4R -DOLD_D6T -DOLD_D6C -DOLD_D22 -DOLD_D6D -DOLD_D13 -DOLD_D25 -DOLD_D12R -DOLD_D8L"

build/segvk/scparse: crt0.o FORCE
	cd build/segvk ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_D25"

build/segvl/scparse: crt0.o FORCE
	cd build/segvl ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../../Makefile scparse CC="cc" LIBC="$(LIBC)" CFLAGS="$(CFLAGS) -DSEG -DOLD_D25"

clean:
	for d in $(ALL_TARGETS) $(OLD_TARGETS) ; do\
		dir=`dirname $$d`;\
		FILES="$$dir/cparse $$dir/scparse $$dir/cgram1.c";\
		for f in $(NONSEG_OBJS) $(SEG_OBJS); do FILES="$$FILES $$dir/$$f"; done;\
		rm -f $$FILES;\
	done
	rm -f crt0.o crt0.s

install: $(ALL_TARGETS)
	cp build/nonseg/cparse $(PREFIX)/lib/cparse
	$(STRIP) $(PREFIX)/lib/cparse
	cp build/seg/scparse   $(PREFIX)/lib/scparse
	$(STRIP) $(PREFIX)/lib/scparse

oldinstall: $(OLD_TARGETS)
	for v in v0 v0t v0p v1 ; do \
		[ -d $(PREFIX)/lib/$$v ] || mkdir $(PREFIX)/lib/$$v ; \
		cp build/nonseg$$v/cparse $(PREFIX)/lib/$$v/cparse ; \
	done
	cp build/segv1/scparse $(PREFIX)/lib/v1/scparse
	[ -d $(PREFIX)/lib/vm ] || mkdir $(PREFIX)/lib/vm
	cp build/nonsegvm/cparse $(PREFIX)/lib/vm/cparse
	[ -d $(PREFIX)/lib/v1m ] || mkdir $(PREFIX)/lib/v1m
	cp build/nonsegv1m/cparse $(PREFIX)/lib/v1m/cparse
	[ -d $(PREFIX)/lib/vz ] || mkdir $(PREFIX)/lib/vz
	cp build/nonsegvz/cparse $(PREFIX)/lib/vz/cparse
	[ -d $(PREFIX)/lib/vk ] || mkdir $(PREFIX)/lib/vk
	cp build/segvk/scparse $(PREFIX)/lib/vk/scparse
	[ -d $(PREFIX)/lib/vc ] || mkdir $(PREFIX)/lib/vc
	cp build/segvc/scparse $(PREFIX)/lib/vc/scparse
	[ -d $(PREFIX)/lib/vl ] || mkdir $(PREFIX)/lib/vl
	cp build/segvl/scparse $(PREFIX)/lib/vl/scparse

#################
# CRT0 Target
##################
crt0.s: $(CRT)/mkcrt0.sh $(CRT)/crt0.s.in $(CRT)/crt0.list
	sh $(CRT)/mkcrt0.sh cparse > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ $<; fi

##################
# bin targets
##################

cparse: $(NONSEG_OBJS) ../../crt0.o
	$(LD) -e start -i -o $@ ../../crt0.o $(NONSEG_OBJS) $(LIBC)

scparse: $(SEG_OBJS) ../../crt0.o
	$(LD) -e start -i -o $@ ../../crt0.o $(SEG_OBJS)    $(LIBC)

###################
# obj targets
###################

$(NONSEG_OBJS): ../../mfile1 ../../../mip/manifest ../../../z8000/macdefs ../../../../../head/oldv7/stdio.h

cgram1.c: ../../cgram1.y
	$(YACC) ../../cgram1.y
	mv y.tab.c cgram1.c
cgram1.o: cgram1.c
	$(CC) $(CFLAGS) -I../../ -c cgram1.c
xdefs1.o: ../../xdefs1.c
	$(CC) $(CFLAGS) -c ../../xdefs1.c
scan1.o: ../../scan1.c
	$(CC) $(CFLAGS) -c ../../scan1.c
pftn1.o: ../../pftn1.c
	$(CC) $(CFLAGS) -c ../../pftn1.c
trees1.o: ../../trees1.c
	$(CC) $(CFLAGS) -c ../../trees1.c
optim1.o: ../../optim1.c ../../../mip/optim.2.5
	$(CC) $(CFLAGS) -c ../../optim1.c
code1.o: ../../code1.c
	$(CC) $(CFLAGS) -c ../../code1.c
local1.o: ../../local1.c
	$(CC) $(CFLAGS) -c ../../local1.c
comm1.o: ../../comm1.c ../../../mip/common.2.5
	$(CC) $(CFLAGS) -c ../../comm1.c
vinit1.o: ../../vinit1.c
	$(CC) $(CFLAGS) -c ../../vinit1.c
sym1.o: ../../sym1.c
	$(CC) $(CFLAGS) -c ../../sym1.c
sym2.o: ../../sym2.c
	$(CC) $(CFLAGS) -c ../../sym2.c

FORCE:

.PHONY: all install clean old oldinstall

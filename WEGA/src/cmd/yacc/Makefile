# yacc: the parser generator (usr/bin/yacc, segmented) and its skeleton yaccpar (/usr/lib/yaccpar, the file of the WEGA
# root). yacc: y1.c .. y4.c, dextern, files of System III with the WEGA sccsids; sccv1 -O with the old headers (oldv7),
# scrt0 of 07/21/83; the library slibc-v13.a (slibc-v11 with malloc 0_4, owner 2026-12-08). Linked by sldo (src/cmd/sld:
# make old, OLD_SLDP): the old sld pads the segment that the bss block of the commons does not fit behind (segment 1:
# 0xD100; the sld of WEGA 3.1 leaves 0xD0A6).
#
#   make                       build ./yacc
#   make install PREFIX=dir    install below dir/ (the modes of the WEGA root)

SHELL = /bin/sh

SCCV1 = sccv1
SCCFLAGS = -O -I../../head/oldv7
CAS = cas
SLD = sldo
SLDFLAGS = -i -z -e start
SLIBC = ../../lib/slibc-v13.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/scrt0.o), copied by the cp of the guest
CRT0MODE =
PREFIX = /
STRIP = strip
OBJS = y1.o y2.o y3.o y4.o

all: yacc

yacc: scrt0.o $(OBJS) $(SLIBC)
	$(SLD) $(SLDFLAGS) scrt0.o $(OBJS) $(SLIBC) -o $@

scrt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh yacc > $@

scrt0.o: scrt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/scrt0.o $@; else $(CAS) -u -o $@ scrt0.s; fi

.c.o:
	$(SCCV1) $(SCCFLAGS) -c $<

$(OBJS): dextern files

install: yacc
	sh ../../mkdirs.sh $(PREFIX)/usr/bin $(PREFIX)/usr/lib
	rm -f $(PREFIX)/usr/bin/yacc ; cp yacc $(PREFIX)/usr/bin/yacc ; $(STRIP) $(PREFIX)/usr/bin/yacc ; chmod 751 $(PREFIX)/usr/bin/yacc
	rm -f $(PREFIX)/usr/lib/yaccpar ; cp yaccpar $(PREFIX)/usr/lib/yaccpar ; chmod 644 $(PREFIX)/usr/lib/yaccpar

# make shipped: SLIBC=/lib/slibc.a, the library of the guest
/lib/slibc.a:

clean:
	rm -f scrt0.o y1.o y2.o y3.o y4.o scrt0.s yacc

.PHONY: all install clean

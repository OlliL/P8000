# bc: /bin/bc from bc.y (System III, the WEGA sccsid), as :mkcmd of System III: yacc bc.y, y.tab.c -> bc.c, ccv0;
# libc-v1.a (07/82). The library of bc (/usr/lib/lib.b): copied by the build of Plexus (build/everything.sh: cp lib.b.sh
# lib.b; install -n /usr/lib lib.b); the file is the one of the WEGA root.
#
#   make              build ./bc
#   make install PREFIX=dir    install below dir/ (the modes of the WEGA root)
#   make clean

SHELL = /bin/sh

CC = ccv0
CAS = cas
LD = ld
YACC = yacc
CFLAGS = -O -I../../head/oldv7
# the symbols in the order of the PLZ assembler (the old cas -H, host/OLDCC.md D17); make shipped: empty
PLZ = -:a-H
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: bc

bc: crt0.o bc.o $(LIBC)
	$(LD) -e start -o $@ crt0.o bc.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh bc > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

bc.c: bc.y
	$(YACC) bc.y ; mv y.tab.c bc.c

bc.o: bc.c
	$(CC) $(PLZ) $(CFLAGS) -c bc.c

install: bc
	sh ../../mkdirs.sh $(PREFIX)/bin $(PREFIX)/usr/lib
	rm -f $(PREFIX)/bin/bc ; cp bc $(PREFIX)/bin/bc ; $(STRIP) $(PREFIX)/bin/bc ; chmod 751 $(PREFIX)/bin/bc
	rm -f $(PREFIX)/usr/lib/lib.b ; cp lib.b $(PREFIX)/usr/lib/lib.b ; chmod 644 $(PREFIX)/usr/lib/lib.b

clean:
	rm -f bc bc.c bc.o crt0.s crt0.o y.tab.c

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a /lib/slibc.a:

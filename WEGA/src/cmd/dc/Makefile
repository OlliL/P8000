# dc: byte-identical with /bin/dc (ccv0). dc.h as in System III; the commons in the order of the PLZ assembler (-:a-H,
# the old cas with EXT and FOR in its table: host/OLDCC.md D17, increment 172).
#
#   make              build ./dc
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = ccv0
# the symbol order of the PLZ assembler (the old cas); empty in make shipped
PLZ = -:a-H
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: dc

dc: crt0.o dc1.o dc2.o $(LIBC)
	$(LD) -e start -o $@ crt0.o dc1.o dc2.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh dc > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

dc1.o: dc1.c
	$(CC) $(PLZ) $(CFLAGS) -c dc1.c

dc2.o: dc2.c
	$(CC) $(PLZ) $(CFLAGS) -c dc2.c

dc1.o dc2.o: dc.h

install: dc
	cp dc $(PREFIX)/bin/dc
	$(STRIP) $(PREFIX)/bin/dc

clean:
	rm -f crt0.o dc1.o dc2.o crt0.s dc

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a /lib/slibc.a:

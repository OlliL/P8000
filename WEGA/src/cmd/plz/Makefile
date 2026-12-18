# plz: the driver of PLZ/SYS (/usr/bin/plz), a program of Zilog (patched in its strings for WEGA). No source known:
# written from the binary in nplz.c (its SCCS line: /z/joseph/u/nplz.c 1.2 12/10/81). ccv0z without -O and the stdio.h
# of oldv7, the start-up file of the Zilog programs (crt0.list: kind zilog), libc-v19.a; compare/plz/findings.json.
# The parts of the PLZ family are in the directories below (README.md); src/cmd/Makefile makes each of them.
#
#   make                       build plz
#   make install PREFIX=dir    install below dir/usr/bin (mode 751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccv0z
CAS = cas
LD = ld
CFLAGS = -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v19.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =

all: plz

plz: crt0-plz.o nplz.o $(LIBC)
	$(LD) -X -e start -o $@ crt0-plz.o nplz.o $(LIBC)

nplz.o: nplz.c
	$(CC) $(CFLAGS) -c nplz.c

crt0-plz.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh plz > $@

crt0-plz.o: crt0-plz.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-plz.s; fi

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

install: plz
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/plz ; cp plz $(PREFIX)/usr/bin/plz ; $(STRIP) $(PREFIX)/usr/bin/plz ; chmod 751 $(PREFIX)/usr/bin/plz

clean:
	rm -f plz nplz.o crt0-plz.s crt0-plz.o

.PHONY: all install clean

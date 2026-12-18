# uimage: zobj (t.out of plzcg) to an a.out object (/usr/bin/uimage), a program of Zilog (ZEUS 3.21, patched in its
# strings for WEGA). No source known: written from the binary in ztoc.1.c (the name of its SCCS line, 1.5 11/09/81).
# ccv0z without -O, the start-up file of the Zilog programs (crt0.list: kind zilog, no __callex), libc-v19.a;
# compare/uimage/findings.json.
#
#   make                       build uimage
#   make install PREFIX=dir    install below dir/usr/bin (mode 751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccv0z
CAS = cas
LD = ld
CFLAGS =
PREFIX = /
STRIP = strip
LIBC = ../../../lib/libc-v19.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =

all: uimage

uimage: crt0-uimage.o ztoc.1.o $(LIBC)
	$(LD) -X -e start -o $@ crt0-uimage.o ztoc.1.o $(LIBC)

ztoc.1.o: ztoc.1.c
	$(CC) $(CFLAGS) -c ztoc.1.c

crt0-uimage.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh uimage > $@

crt0-uimage.o: crt0-uimage.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-uimage.s; fi

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

install: uimage
	sh ../../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/uimage ; cp uimage $(PREFIX)/usr/bin/uimage ; $(STRIP) $(PREFIX)/usr/bin/uimage ; chmod 751 $(PREFIX)/usr/bin/uimage

clean:
	rm -f uimage ztoc.1.o crt0-uimage.s crt0-uimage.o

.PHONY: all install clean

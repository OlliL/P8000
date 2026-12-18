# screen: the full screen programs vnews and vls (vnews.c, vls.c 1.2 07/26/82) and their help texts (/usr/lib/screen/vlshelp,
# vnewshelp: the files of the WEGA root; no source in System III, Plexus or 4.4BSD).
# vnews, vls: no source known: written from the binaries (vnews: the parts of news.c of System III as there); ccv0 with the
# stdio.h of oldv7, the libraries of the time: ../../lib/libscreen-v1.a (oldscreen), ../../lib/libcurses-v1.a (oldcurses),
# libtermlib-v1.a, libc-v1.a; the global names in the order of the PLZ assembler (-:a-H); stripped.
#
#   make                       build vnews and vls
#   make install PREFIX=dir    install dir/usr/bin/vnews, vls (751) and below dir/usr/lib/screen
#   make clean

SHELL = /bin/sh

CC = ccv0
# the symbol order of the PLZ assembler (the old cas)
PLZ = -:a-H
CAS = cas
SHIP =
LD = ld
CFLAGS = -O -I../../head/oldv7 -I../../lib/oldcurses
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v1.a
LIBSCREEN = ../../lib/libscreen-v1.a
LIBCURSES = ../../lib/libcurses-v1.a
TERMLIB = ../../lib/libtermlib-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: vnews vls

vnews: crt0-vnews.o vnews.o $(LIBSCREEN) $(LIBCURSES) $(TERMLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-vnews.o vnews.o $(LIBSCREEN) $(LIBCURSES) $(TERMLIB) $(LIBC)
	$(STRIP) $@

crt0-vnews.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh vnews > $@

crt0-vnews.o: crt0-vnews.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-vnews.s; fi

vnews.o: vnews.c
	$(CC) $(PLZ) $(CFLAGS) -c vnews.c

vls: crt0-vls.o vls.o $(LIBSCREEN) $(LIBCURSES) $(TERMLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-vls.o vls.o $(LIBSCREEN) $(LIBCURSES) $(TERMLIB) $(LIBC)
	$(STRIP) $@

crt0-vls.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh vls > $@

crt0-vls.o: crt0-vls.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-vls.s; fi

vls.o: vls.c
	$(CC) $(PLZ) $(CFLAGS) -c vls.c

# make shipped links with the libraries of the guest: nothing to make on the host
/lib/libc.a /usr/lib/libscreen.a /usr/lib/libcurses.a /usr/lib/libtermlib.a:

install: all
	sh ../../mkdirs.sh $(PREFIX)/usr/bin $(PREFIX)/usr/lib/screen
	rm -f $(PREFIX)/usr/bin/vnews ; cp vnews $(PREFIX)/usr/bin/vnews ; chmod 751 $(PREFIX)/usr/bin/vnews
	rm -f $(PREFIX)/usr/bin/vls ; cp vls $(PREFIX)/usr/bin/vls ; chmod 751 $(PREFIX)/usr/bin/vls
	cp vlshelp $(PREFIX)/usr/lib/screen/vlshelp ; chmod 644 $(PREFIX)/usr/lib/screen/vlshelp
	cp vnewshelp $(PREFIX)/usr/lib/screen/vnewshelp ; chmod 644 $(PREFIX)/usr/lib/screen/vnewshelp

clean:
	rm -f vnews vnews.o crt0-vnews.s crt0-vnews.o vls vls.o crt0-vls.s crt0-vls.o

.PHONY: all install clean

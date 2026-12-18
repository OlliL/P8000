# zmenu: the menu system of WEGA (mkmenu(1): "UEBERBLICK UEBER DAS MENUESYSTEM"): mkmenu (a csh script that makes a menu
# file), zmenu (the menu driver) and zmprint (the documentation of a menu); the formats in dotmenu(5) and menupath(5).
# zmenu: no source known (no SCCS lines): written from the binary; ccv0 with the stdio.h of oldv7, split I/D, the curses
# of the time (../../lib/libcurses-v1.a, oldcurses), libtermlib-v1.a, libc-v1.a (getlogin, ttyslot, strncat added for
# it); a start-up file without jump and text (crt0.list: pad "-", kind old), as crt0.o; linked as cc links (-X), the
# symbol table kept as in the original with its names cut to 8 characters (symcut, not in make shipped); the global
# names of zmenu.o in the order of the PLZ assembler (-:a-H).
#
#   make                       build the programs
#   make install PREFIX=dir    install below dir/usr/bin (the modes of the WEGA root)
#   make clean

SHELL = /bin/sh

CC = ccv0
# the symbol order of the PLZ assembler (the old cas): the global symbols of zmenu.o
PLZ = -:a-H
CAS = cas
# symcut, a tool of the build: by the shipped cc, run under the emulator ($(RUN): wrun; empty on WEGA)
CCS = cc
SHIP =
LD = ld
CFLAGS = -O -I../../head/oldv7 -I../../lib/oldcurses
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v1.a
LIBCURSES = ../../lib/libcurses-v1.a
TERMLIB = ../../lib/libtermlib-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: zmenu zmprint

# linked as cc links (-X) with the start-up file as crt0.o (its name is in the symbol table)
zmenu: crt0-zmenu.o zmenu.o symcut $(LIBCURSES) $(TERMLIB) $(LIBC)
	if [ -d zmenu.t ] ; then : ; else mkdir zmenu.t ; fi ; cp crt0-zmenu.o zmenu.t/crt0.o
	$(LD) -X -i -e start -o $@ zmenu.t/crt0.o zmenu.o $(LIBCURSES) $(TERMLIB) $(LIBC)
	rm -rf zmenu.t
	@if [ -z "$(SHIP)" ]; then $(RUN) ./symcut $@ ; fi

# zmprint: as zmenu, without curses
zmprint: crt0-zmprint.o zmprint.o symcut $(LIBC)
	if [ -d zmprint.t ] ; then : ; else mkdir zmprint.t ; fi ; cp crt0-zmprint.o zmprint.t/crt0.o
	$(LD) -X -i -e start -o $@ zmprint.t/crt0.o zmprint.o $(LIBC)
	rm -rf zmprint.t
	@if [ -z "$(SHIP)" ]; then $(RUN) ./symcut $@ ; fi

crt0-zmprint.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh zmprint > $@

crt0-zmprint.o: crt0-zmprint.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-zmprint.s; fi

zmprint.o: zmprint.c
	$(CC) $(PLZ) $(CFLAGS) -c zmprint.c

crt0-zmenu.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh zmenu > $@

crt0-zmenu.o: crt0-zmenu.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-zmenu.s; fi

symcut: symcut.c
	$(CCS) -O -o $@ symcut.c

zmenu.o: zmenu.c
	$(CC) $(PLZ) $(CFLAGS) -c zmenu.c

# make shipped links with the libraries of the guest: nothing to make on the host
/lib/libc.a /usr/lib/libcurses.a /usr/lib/libtermlib.a:

install: zmenu zmprint
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/zmenu ; cp zmenu $(PREFIX)/usr/bin/zmenu ; chmod 751 $(PREFIX)/usr/bin/zmenu
	rm -f $(PREFIX)/usr/bin/zmprint ; cp zmprint $(PREFIX)/usr/bin/zmprint ; chmod 751 $(PREFIX)/usr/bin/zmprint
	rm -f $(PREFIX)/usr/bin/mkmenu ; cp mkmenu.sh $(PREFIX)/usr/bin/mkmenu ; chmod 755 $(PREFIX)/usr/bin/mkmenu

clean:
	rm -f zmenu zmenu.o crt0-zmenu.s crt0-zmenu.o zmprint zmprint.o crt0-zmprint.s crt0-zmprint.o symcut symcut.o

.PHONY: all install clean

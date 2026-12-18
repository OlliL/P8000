# units: the program /usr/bin/units (units.c of System III with the WEGA changes, ccv1l with OLD_D77, libc-v3; byte-identical)
# and its table
# /usr/lib/units. System III and Plexus have the table as unittab.sh (Plexus' unittab.rc: cp unittab.sh unittab;
# install -f /usr/lib unittab; units.c reads /usr/lib/unittab); WEGA reads /usr/lib/units, with other lines than the ones
# of System III and Plexus (the file here is that of the WEGA root).
#
#   make                       build ./units
#   make install PREFIX=dir    install dir/usr/bin/units (751, stripped) and dir/usr/lib/units (mode 664)
#   make clean

SHELL = /bin/sh

CC = ccv1l
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v3.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: units

units: crt0.o units.o $(LIBC)
	$(LD) -e start -o $@ crt0.o units.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh units > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

units.o: units.c
	$(CC) $(CFLAGS) -c units.c

install: units
	sh ../../mkdirs.sh $(PREFIX)/usr/bin $(PREFIX)/usr/lib
	cp units $(PREFIX)/usr/bin/units ; $(STRIP) $(PREFIX)/usr/bin/units ; chmod 751 $(PREFIX)/usr/bin/units
	cp unittab.sh $(PREFIX)/usr/lib/units ; chmod 664 $(PREFIX)/usr/lib/units

clean:
	rm -f crt0.o units.o crt0.s units

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

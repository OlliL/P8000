# cref: the cross reference of System III (usr/src/cmd/cref). So far the three tables of /usr/lib/cref that the WEGA root has, made the way
# System III makes them: ctab by mtab from ctable, cign by mign from csym, eign is a copy of esym (System III makes atab, etab and aign
# as well, and links /usr/lib/eign: the WEGA root has neither). mtab and mign are programs of the WEGA system that make runs itself
# (RUN: "wrun" under the emulator, empty on WEGA). Programs: upost (07/26/82: System III's upost.c with the WEGA sccsid and two source forms, ccv0, libc-v1, the old crt0).
# The programs cref and crpost are not here yet.
#
#   make install PREFIX=dir    install the tables below dir/usr/lib/cref

CC = cc
CCV0 = ccv0
CAS = cas
LD = ld
STRIP = strip
PLZ = -:a-H
CFLAGS = -O
LIBC_V1 = ../../lib/libc-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =
PREFIX = /

all: ctab cign eign upost

upost: crt0-upost.o upost.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-upost.o upost.o $(LIBC_V1)

upost.o: upost.c
	$(CCV0) $(PLZ) $(CFLAGS) -c upost.c

crt0-upost.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh upost > $@

crt0-upost.o: crt0-upost.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-upost.s; fi

# make shipped: LIBC_V1=/lib/libc.a, the library of the guest
/lib/libc.a:

mtab: mtab.c econs.h
	$(CC) $(SHIP) mtab.c -o mtab
mign: mign.c mcons.h
	$(CC) $(SHIP) mign.c -o mign

ctab: mtab ctable
	$(RUN) ./mtab ctable ctab
cign: mign csym
	$(RUN) ./mign csym cign
eign: esym
	cp esym eign

install: all
	mkdir -p $(PREFIX)/usr/lib/cref
	cp cign $(PREFIX)/usr/lib/cref/cign ; chmod 664 $(PREFIX)/usr/lib/cref/cign
	cp ctab $(PREFIX)/usr/lib/cref/ctab ; chmod 664 $(PREFIX)/usr/lib/cref/ctab
	cp eign $(PREFIX)/usr/lib/cref/eign ; chmod 644 $(PREFIX)/usr/lib/cref/eign
	rm -f $(PREFIX)/usr/lib/cref/upost ; cp upost $(PREFIX)/usr/lib/cref/upost ; $(STRIP) $(PREFIX)/usr/lib/cref/upost ; chmod 751 $(PREFIX)/usr/lib/cref/upost

clean:
	rm -f mtab mign ctab cign eign upost *.o crt0-*.s

.PHONY: all install clean

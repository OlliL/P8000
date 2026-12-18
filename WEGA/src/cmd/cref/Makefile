# cref: the cross reference of System III (usr/src/cmd/cref). So far the three tables of /usr/lib/cref that the WEGA root has, made the way
# System III makes them: ctab by mtab from ctable, cign by mign from csym, eign is a copy of esym (System III makes atab, etab and aign
# as well, and links /usr/lib/eign: the WEGA root has neither). mtab and mign are programs of the WEGA system that make runs itself
# (RUN: "wrun" under the emulator, empty on WEGA). Programs: upost, crpost (07/26/82: System III's upost.c, crpost.c with the WEGA sccsid and two source forms, ccv0,
# libc-v1, the old crt0); cref (11/18/83: dr.c, put.c, acts.c, the shipped cc and libc.a).
#
#   make install PREFIX=dir    install the tables below dir/usr/lib/cref

SHELL = /bin/sh

CC = cc
CCV0 = ccv0
CAS = cas
LD = ld
STRIP = strip
PLZ = -:a-H
CFLAGS = -O
LIBC_V1 = ../../lib/libc-v1.a
LIBC = /lib/libc.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =
PREFIX = /

all: ctab cign eign upost crpost cref

upost: crt0-upost.o upost.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-upost.o upost.o $(LIBC_V1)

upost.o: upost.c
	$(CCV0) $(PLZ) $(CFLAGS) -c upost.c

crt0-upost.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh upost > $@

crt0-upost.o: crt0-upost.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-upost.s; fi

crpost: crt0-crpost.o crpost.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-crpost.o crpost.o $(LIBC_V1)

crpost.o: crpost.c
	$(CCV0) $(PLZ) $(CFLAGS) -c crpost.c

crt0-crpost.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh crpost > $@

crt0-crpost.o: crt0-crpost.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-crpost.s; fi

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
	sh ../../mkdirs.sh $(PREFIX)/usr/lib/cref
	cp cign $(PREFIX)/usr/lib/cref/cign ; chmod 664 $(PREFIX)/usr/lib/cref/cign
	cp ctab $(PREFIX)/usr/lib/cref/ctab ; chmod 664 $(PREFIX)/usr/lib/cref/ctab
	cp eign $(PREFIX)/usr/lib/cref/eign ; chmod 644 $(PREFIX)/usr/lib/cref/eign
	rm -f $(PREFIX)/usr/lib/cref/upost ; cp upost $(PREFIX)/usr/lib/cref/upost ; $(STRIP) $(PREFIX)/usr/lib/cref/upost ; chmod 751 $(PREFIX)/usr/lib/cref/upost
	rm -f $(PREFIX)/usr/lib/cref/crpost ; cp crpost $(PREFIX)/usr/lib/cref/crpost ; $(STRIP) $(PREFIX)/usr/lib/cref/crpost ; chmod 751 $(PREFIX)/usr/lib/cref/crpost

	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	cp cref $(PREFIX)/usr/bin/cref ; $(STRIP) $(PREFIX)/usr/bin/cref ; chmod 751 $(PREFIX)/usr/bin/cref

# cref (11/18/83): dr.c, put.c, acts.c of System III with the WEGA changes, the shipped cc and libc.a
cref: crt0-cref.o dr.o put.o acts.o
	$(LD) -e start -o $@ crt0-cref.o dr.o put.o acts.o $(LIBC)

dr.o: dr.c ccmn.h mcons.h
	$(CC) $(CFLAGS) -c dr.c

put.o: put.c ccmn.h
	$(CC) $(CFLAGS) -c put.c

acts.o: acts.c ccmn.h mcons.h
	$(CC) $(CFLAGS) -c acts.c

crt0-cref.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh cref > $@

crt0-cref.o: crt0-cref.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-cref.s; fi

clean:
	rm -f mtab mign ctab cign eign upost crpost cref acts.o crpost.o crt0-cref.o crt0-crpost.o crt0-upost.o dr.o put.o upost.o crt0-cref.s crt0-crpost.s crt0-upost.s

.PHONY: all install clean

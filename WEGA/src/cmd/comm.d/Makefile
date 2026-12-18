# comm.d: the WEGA-Kommunikationspaket (WEGA-Dienstprogramme A, ch. 4 "COMM"): transfer between WEGA and an in-circuit
# emulator over V.24 in the standard T format. LOAD (an s.out file into the emulator) and SEND (the memory of the U8000
# emulator as an s.out file, send.1); U8SEND of the book (the U881/882 emulator) is not in WEGA 3.1. Both are binaries
# of Zilog (ZEUS 3.21 has them with "Zilog Inc" in the SCCS lines; WEGA patched those lines).
# LOAD: no source anywhere: written from the binary. LOAD.c 1.3 11/18/83 (ZEUS; the line blanked in WEGA), ccvm,
# the shipped libc.a; crt0 of kind blank (crt0.list). The sccsid of malloc.c in the libc part is blanked too: patched
# into the linked program (dd, as putud in ../Makefile), not in make shipped.
# SEND: no source in WEGA 3.1, System III, Plexus or the unix-history-archive: written from the binary. SEND.c 1.2
# 07/23/82 and a second module without an SCCS line (getch.c, the name a guess: getch and the two buffers lie behind the
# strings of SEND.c); ccv0; libc-v1.a (07/82).
#
#   make              build ./SEND and ./LOAD
#   make install PREFIX=dir    install below dir/ (the modes of the WEGA root)
#   make clean

SHELL = /bin/sh

CC = ccv0
# LOAD: ccvm and the shipped libc.a; SHIP: -DSHIPPED in make shipped
CCVM = ccvm
SHIP =
LIBCS = /lib/libc.a
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: SEND LOAD

SEND: crt0-SEND.o SEND.o getch.o $(LIBC)
	$(LD) -e start -o $@ crt0-SEND.o SEND.o getch.o $(LIBC)

LOAD: crt0-LOAD.o LOAD.o $(LIBCS)
	$(LD) -e start -o $@ crt0-LOAD.o LOAD.o $(LIBCS)
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching LOAD: the sccsid of malloc.c blanked as in the original" ; \
		dd if=LOAD of=LOAD1 bs=1 count=8055 >/dev/null 2>&1 ; \
		/bin/echo -n '                                  ' >>LOAD1 ; \
		dd if=LOAD of=LOAD2 bs=1 skip=8089 >/dev/null 2>&1 ; \
		cat LOAD2 >> LOAD1 ; \
		mv LOAD1 LOAD ; \
		rm LOAD2 ; \
	fi

crt0-SEND.s crt0-LOAD.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh `echo $@ | sed -e 's/^crt0-//' -e 's/\.s$$//'` > $@

crt0-SEND.o crt0-LOAD.o: crt0-SEND.s crt0-LOAD.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ `echo $@ | sed -e 's/\.o$$/.s/'`; fi

SEND.o: SEND.c
	$(CC) $(CFLAGS) -c SEND.c

getch.o: getch.c
	$(CC) $(CFLAGS) -c getch.c

LOAD.o: LOAD.c
	$(CCVM) -O $(SHIP) -c LOAD.c

install: SEND
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/SEND ; cp SEND $(PREFIX)/usr/bin/SEND ; $(STRIP) $(PREFIX)/usr/bin/SEND ; chmod 751 $(PREFIX)/usr/bin/SEND
	rm -f $(PREFIX)/usr/bin/LOAD ; cp LOAD $(PREFIX)/usr/bin/LOAD ; $(STRIP) $(PREFIX)/usr/bin/LOAD ; chmod 751 $(PREFIX)/usr/bin/LOAD

clean:
	rm -f SEND SEND.o getch.o LOAD LOAD.o LOAD1 LOAD2 crt0-SEND.s crt0-SEND.o crt0-LOAD.s crt0-LOAD.o

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

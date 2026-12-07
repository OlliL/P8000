# comm.d: the WEGA-Kommunikationspaket (WEGA-Dienstprogramme A, ch. 4 "COMM"): transfer between WEGA and an in-circuit
# emulator over V.24 in the standard T format. LOAD (an s.out file into the emulator) and SEND (the memory of the U8000
# emulator as an s.out file, send.1); U8SEND of the book (the U881/882 emulator) is not in WEGA 3.1.
# SEND: no source in WEGA 3.1, System III, Plexus or the unix-history-archive: written from the binary. SEND.c 1.2
# 07/23/82 and a second module without an SCCS line (getch.c, the name a guess: getch and the two buffers lie behind the
# strings of SEND.c); ccv0; libc-v1.a (07/82).
#
#   make              build ./SEND
#   make install PREFIX=dir    install below dir/ (the modes of the WEGA root)
#   make clean

CC = ccv0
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

all: SEND

SEND: crt0.o SEND.o getch.o $(LIBC)
	$(LD) -e start -o $@ crt0.o SEND.o getch.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh SEND > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

SEND.o: SEND.c
	$(CC) $(CFLAGS) -c SEND.c

getch.o: getch.c
	$(CC) $(CFLAGS) -c getch.c

install: SEND
	mkdir -p $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/SEND ; cp SEND $(PREFIX)/usr/bin/SEND ; $(STRIP) $(PREFIX)/usr/bin/SEND ; chmod 751 $(PREFIX)/usr/bin/SEND

clean:
	rm -f SEND SEND.o getch.o crt0.s crt0.o

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

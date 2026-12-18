# ed: /bin/ed from ed.c of System III (the WEGA sccsid, ed.c 1.2 01/30/83), ccv1 -DRESEARCH (no ustat, no oldmask) without PWB
# (no fspec: in eopen the read of the format line is kept, its test gone), libc-v4 (execlp is its member in front of execvp);
# DEFS stays in a shipped build. putline: the loop of WEGA in goto form (the return in front of the --nl part).
# ed.mk and edfun are the System III build files (not used).
#
#   make              build ./ed
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = ccv1
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
DEFS = -DRESEARCH
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v4.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: ed

ed: crt0.o ed.o $(LIBC)
	$(LD) -e start -o $@ crt0.o ed.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh ed > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

ed.o: ed.c
	$(CC) $(CFLAGS) $(DEFS) -c ed.c

install: ed
	cp ed $(PREFIX)/bin/ed
	$(STRIP) $(PREFIX)/bin/ed

clean:
	rm -f crt0.o ed.o crt0.s ed

.PHONY: all install clean

# the library of /lib is not made here (the shipped build)
/lib/libc.a:

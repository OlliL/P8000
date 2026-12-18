# ld: the nonsegmented loader of WEGA (/bin/ld, E711, SCCS ld.c 1.18), reconstructed from /bin/ld.
#
#   make link        ld, linked with libc-v9.a
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = ccv1
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
LDBIN = ld
CAS = cas
LIBC = ../../lib/libc-v9.a
CFLAGS = -O
PREFIX = /
STRIP = strip

COBJS = ld.o copyname.o printname.o symbols.o
LINKOBJS = crt0.o $(COBJS)

all: ld

link: ld

ld: $(COBJS) $(LINKOBJS)
	$(LDBIN) -i -e start $(LINKOBJS) $(LIBC) -o $@

copyname.o: copyname.c ld.h
	$(CC) $(CFLAGS) -c copyname.c

ld.o: ld.c ld.h
	$(CC) $(CFLAGS) -c ld.c

printname.o: printname.c ld.h
	$(CC) $(CFLAGS) -c printname.c

symbols.o: symbols.c ld.h
	$(CC) $(CFLAGS) -c symbols.c

crt0.s: $(CRT)/mkcrt0.sh $(CRT)/crt0.s.in $(CRT)/crt0.list
	sh $(CRT)/mkcrt0.sh ld > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

install: ld
	cp ld $(PREFIX)/bin/ld
	$(STRIP) $(PREFIX)/bin/ld

clean:
	rm -f copyname.o crt0.o ld.o printname.o symbols.o crt0.s ld

# the library of /lib is not made here (make shipped)
/lib/libc.a /lib/slibc.a:

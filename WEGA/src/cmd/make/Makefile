# make: /bin/make from System III's make (usr/src/cmd/make) with WEGA's changes (wegarules.c), built by ccvm (the
# cparse of 11/18/83, OLD_D1S) with /lib/libc.a, separate I and D (-i) as make.mk; byte-identical. defs includes the
# headers of files.c: their symbol entries give the frame words of the register locals (host/OLDCC_REGSLOTS.md).
#
#   make              build ./make
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = ccvm
CAS = cas
LD = ld
YACC = yacc
CFLAGS = -O
IFLAG = -i
PREFIX = /
STRIP = strip
LIBC = /lib/libc.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
RULES = wegarules

OBJECTS = main.o doname.o misc.o files.o $(RULES).o dosys.o gram.o dyndep.o prtmem.o

all: make

make: crt0.o $(OBJECTS)
	$(LD) $(IFLAG) -e start -o $@ crt0.o $(OBJECTS) $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh make > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

gram.c: gram.y
	$(YACC) gram.y ; mv y.tab.c gram.c

$(OBJECTS): defs

.c.o:
	$(CC) $(CFLAGS) -c $<

install: make
	cp make $(PREFIX)/bin/make
	$(STRIP) $(PREFIX)/bin/make

clean:
	rm -f crt0.o doname.o dosys.o dyndep.o files.o gram.o main.o misc.o prtmem.o wegarules.o crt0.s gram.c make

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

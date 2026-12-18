# neqn: the program /usr/bin/neqn, the eqn for nroff: System III text/neqn.d (e.y and 20 files, 1.1 of 07/23/82) with the
# WEGA sccsids; yacc -d e.y (y.tab.h is e.def), ccv0, libc-v1.a (07/82); text and data separate (ld -i).
# The order of the commons: the PLZ order of the old cas -H (increment 172).
# See compare/neqn/findings.json.
#
#   make                       build ./neqn
#   make install PREFIX=dir    install dir/usr/bin/neqn (751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccv0
# the symbols in the order of the PLZ assembler (the old cas -H, host/OLDCC.md D17); make shipped: empty
PLZ = -:a-H
CAS = cas
LD = ld
YACC = yacc
CFLAGS = -O -I../../../head/oldv7
# neqn, not eqn (integral.c); not in CFLAGS: make shipped sets those
DEFS = -DNEQN
PREFIX = /
STRIP = strip
LIBC = ../../../lib/libc-v1.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
OBJS = e.o diacrit.o eqnbox.o font.o fromto.o funny.o glob.o integral.o io.o lex.o lookup.o mark.o matrix.o move.o \
	over.o paren.o pile.o shift.o size.o sqrt.o text.o

all: neqn

neqn: crt0.o $(OBJS)
	$(LD) -i -e start -o $@ crt0.o $(OBJS) $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh neqn > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

# one rule makes both files (a rule with two targets runs twice under make -j)
e.c: e.y
	$(YACC) -d e.y ; mv y.tab.c e.c ; mv y.tab.h e.def

e.def: e.c

$(OBJS): e.h e.def

.c.o:
	$(CC) $(PLZ) $(CFLAGS) $(DEFS) -c $<

install: neqn
	sh ../../../mkdirs.sh $(PREFIX)/usr/bin
	cp neqn $(PREFIX)/usr/bin/neqn ; $(STRIP) $(PREFIX)/usr/bin/neqn ; chmod 751 $(PREFIX)/usr/bin/neqn

clean:
	rm -f neqn crt0.o diacrit.o e.o eqnbox.o font.o fromto.o funny.o glob.o integral.o io.o lex.o lookup.o mark.o matrix.o move.o over.o paren.o pile.o shift.o size.o sqrt.o text.o crt0.s e.c e.def y.tab.c y.tab.h

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

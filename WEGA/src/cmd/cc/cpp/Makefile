# cpp: the C preprocessor of WEGA (/lib/cpp, SCCS cpp.c 1.5, cpy.y 1.2, yylex.c 1.1), reconstructed after the cpp of
# System III (cmd/cc/vax/cpp). /lib/cpp is a combined program (code and data together, no -i). Byte-identical as installed (stripped).
#
#   make             cpp
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = ccv0p
CAS = cas
LD = ld
YACC = yacc
CFLAGS = -O -I../../../head/oldv7
# the symbols in the order of the PLZ assembler (the old cas -H, host/OLDCC.md D17): the commons of cpp.c stand as in
# System III; make shipped: empty
PLZ = -:a-H
PREFIX = /
STRIP = strip
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
LIBC = ../../../lib/libc-v2.a
COBJS = cpp.o cpy.o

all: cpp

cpp: crt0.o $(COBJS) $(LIBC)
	$(LD) -e start crt0.o $(COBJS) $(LIBC) -o $@

cpp.o: cpp.c
	$(CC) $(PLZ) $(CFLAGS) -c cpp.c

cpy.o: cpy.c yylex.c
	$(CC) $(CFLAGS) -c cpy.c

cpy.c: cpy.y
	$(YACC) cpy.y
	sed -e 's/^YYSTYPE yylval, yyval;/extern YYSTYPE yylval; YYSTYPE yyval;/' -e 's/^\(YYSTYPE yyv\[.*\)$$/\1\
YYSTYPE yylval;/' y.tab.c > cpy.c
	rm -f y.tab.c

crt0.s: $(CRT)/mkcrt0.sh $(CRT)/crt0.s.in $(CRT)/crt0.list
	sh $(CRT)/mkcrt0.sh cpp > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

install: cpp
	cp cpp $(PREFIX)/lib/cpp
	$(STRIP) $(PREFIX)/lib/cpp

clean:
	rm -f crt0.s cpy.c cpp cpp.o cpy.o crt0.o

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a /lib/slibc.a:

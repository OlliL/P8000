# awk: /usr/bin/awk, the awk of V7 (usr/src/cmd/awk; System III has a later one) with the WEGA sccsids 1.1 03/11/83
# (token.c 1.2); ccv1, libm, libc-v6; compare/awk/findings.json. awk.h is the y.tab.h of awk.g.y and token.c was made
# from it by tokenscript (V7 makefile): both kept as sources, not made again here. proctab.c is written by proc (proc.c
# and a copy of token.c by cc (not token.o: that is ccv1's), run by $(RUN): "wrun" under the emulator, empty on WEGA itself; its status is ignored as in the
# makefile of System III: main ends without exit).
#
#   make                       build ./awk
#   make install PREFIX=dir    install dir/usr/bin/awk (751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccv1
CCS = cc
CAS = cas
LD = ld
LEX = lex
YACC = yacc
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v6.a
LIBM = ../../lib/libm/build/nonseg/libm.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o)
CRT0MODE =
OBJS = awk.lx.o b.o main.o token.o tran.o lib.o run.o parse.o proctab.o awk.g.o

all: awk

awk: crt0.o $(OBJS) $(LIBC)
	$(LD) -i -e start -o $@ crt0.o $(OBJS) $(LIBM) $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh awk > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

awk.g.c: awk.g.y
	$(YACC) -d awk.g.y
	rm -f y.tab.h
	mv y.tab.c awk.g.c

awk.lx.c: awk.lx.l
	$(LEX) awk.lx.l
	mv lex.yy.c awk.lx.c

proctab.c: proc.c token.c awk.h
	cp token.c proctok.c
	$(CCS) $(SHIP) -o proc proc.c proctok.c
	-$(RUN) ./proc > proctab.c
	rm -f proc proc.o proctok.c proctok.o

$(OBJS): awk.h awk.def

.c.o:
	$(CC) $(CFLAGS) -c $<

# make shipped (../Makefile) links with LIBC=/lib/libc.a, the library of the guest: nothing to make on the host
/lib/libc.a /lib/libm.a:

install: awk
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	cp awk $(PREFIX)/usr/bin/awk ; $(STRIP) $(PREFIX)/usr/bin/awk ; chmod 751 $(PREFIX)/usr/bin/awk

clean:
	rm -f awk $(OBJS) crt0.o crt0.s awk.g.c awk.lx.c proctab.c proc proctok.c

.PHONY: all install clean

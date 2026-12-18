# ctags: the program /usr/bin/ctags of Zilog (ZEUS 3.21 has the same binary): ctags.c 1.2 (3BSD ctags.c with the Fortran
# part of ftags.lex), ftags.lex 1.1 (a lex scanner; no source known, written from the tables), yywrap.c 1.1, all of
# 03/06/83; ccv1, libc-v9; compare/ctags/findings.json.
#
#   make                       build ./ctags
#   make install PREFIX=dir    install dir/usr/bin/ctags (751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccv1
CAS = cas
LD = ld
LEX = lex
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v9.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: ctags

ctags: crt0.o ctags.o ftags.o yywrap.o $(LIBC)
	$(LD) -e start -o $@ crt0.o ctags.o ftags.o yywrap.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh ctags > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

ctags.o: ctags.c
	$(CC) $(CFLAGS) -c ctags.c
ftags.c: ftags.lex
	$(LEX) ftags.lex
	mv lex.yy.c ftags.c
ftags.o: ftags.c
	$(CC) $(CFLAGS) -c ftags.c
yywrap.o: yywrap.c
	$(CC) $(CFLAGS) -c yywrap.c

# make shipped (../Makefile) links with LIBC=/lib/libc.a, the library of the guest: nothing to make on the host
/lib/libc.a:

install: ctags
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	cp ctags $(PREFIX)/usr/bin/ctags ; $(STRIP) $(PREFIX)/usr/bin/ctags ; chmod 751 $(PREFIX)/usr/bin/ctags

clean:
	rm -f ctags ftags.c crt0.o ctags.o ftags.o yywrap.o crt0.s

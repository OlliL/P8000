# mmchek: /usr/bin/mmchek, the mm and eqn checker of the text subsystem (System III usr/src/cmd/text/mmchek: chekl.l,
# chekmain.c; mmchek.src 1.1, chekmain.c 1.1 08/19/83); lex, the shipped cc, libl, libc-v8; compare/mmchek/findings.json.
#
#   make                       build ./mmchek
#   make install PREFIX=dir    install dir/usr/bin/mmchek (751, stripped)
#   make clean

SHELL = /bin/sh

CC = cc
CAS = cas
LD = ld
LEX = lex
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC = ../../../lib/libc-v8.a
LIBL = ../../../lib/libl/build/nonseg/libl.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o)
CRT0MODE =
OBJS = chekl.o chekmain.o

all: mmchek

mmchek: crt0.o $(OBJS) $(LIBL) $(LIBC)
	$(LD) -i -e start -o $@ crt0.o $(OBJS) $(LIBL) $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh mmchek > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

chekl.c: chekl.l
	$(LEX) chekl.l
	mv lex.yy.c chekl.c

.c.o:
	$(CC) $(CFLAGS) -c $<

# make shipped links with LIBC=/lib/libc.a and LIBL=/lib/libl.a of the guest (the layer of the shipped libraries: libl of
# ../../../lib/libl, made as the shipped one): nothing to make on the host
/lib/libc.a /lib/libl.a:

install: mmchek
	sh ../../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/mmchek
	cp mmchek $(PREFIX)/usr/bin/mmchek
	$(STRIP) $(PREFIX)/usr/bin/mmchek
	chmod 751 $(PREFIX)/usr/bin/mmchek

clean:
	rm -f mmchek crt0.s crt0.o chekl.c $(OBJS)

.PHONY: all install clean

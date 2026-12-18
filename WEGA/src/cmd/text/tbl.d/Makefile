# tbl: the program /usr/bin/tbl: System III text/tbl.d (t..c and 22 files) with the WEGA sccsids of 11/18/83; ccvm,
# /lib/libc.a; text and data separate (ld -i, as tbl.mk). See compare/tbl/findings.json.
#
#   make                       build ./tbl
#   make install PREFIX=dir    install dir/usr/bin/tbl (751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccvm
CAS = cas
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC = /lib/libc.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
OBJS = t0.o t1.o t2.o t3.o t4.o t5.o t6.o t7.o t8.o t9.o tb.o tc.o te.o tf.o tg.o ti.o tm.o tr.o ts.o tt.o tu.o tv.o

all: tbl

tbl: crt0.o $(OBJS)
	$(LD) -i -e start -o $@ crt0.o $(OBJS) $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh tbl > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

$(OBJS): t..c

.c.o:
	$(CC) $(CFLAGS) -c $<

install: tbl
	sh ../../../mkdirs.sh $(PREFIX)/usr/bin
	cp tbl $(PREFIX)/usr/bin/tbl ; $(STRIP) $(PREFIX)/usr/bin/tbl ; chmod 751 $(PREFIX)/usr/bin/tbl

clean:
	rm -f tbl crt0.o t0.o t1.o t2.o t3.o t4.o t5.o t6.o t7.o t8.o t9.o tb.o tc.o te.o tf.o tg.o ti.o tm.o tr.o ts.o tt.o tu.o tv.o crt0.s

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

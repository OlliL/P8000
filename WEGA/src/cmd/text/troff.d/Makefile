# troff.d: /usr/bin/troff, the troff of V7 (usr/src/cmd/troff) with the WEGA sccsids 1.1 of 07/26/82; ccv0, libc-v1.a (07/82);
# text and data separate (ld -i). The later build of the same sources is troffv7 (../roffv7.d). See compare/troff/findings.json.
#
#   make                       build ./troff
#   make install PREFIX=dir    install dir/usr/bin/troff (751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccv0
CAS = cas
LD = ld
CFLAGS = -O -I../../../head/oldv7
# the symbols in the order of the PLZ assembler (the old cas -H, host/OLDCC.md D17); make shipped: empty
PLZ = -:a-H
DEFS =
PREFIX = /
STRIP = strip
LIBC = ../../../lib/libc-v1.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
OBJS = n1.o n2.o n3.o n4.o n5.o t6.o n7.o n8.o n9.o t10.o ni.o nii.o tab3.o hytab.o suftab.o
HDRS = tdef.h d.h v.h tw.h s.h

all: troff

troff: crt0.o $(OBJS)
	$(LD) -i -e start -o $@ crt0.o $(OBJS) $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh troff > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

$(OBJS): $(HDRS)

.c.o:
	$(CC) $(PLZ) $(CFLAGS) $(DEFS) -c $<

install: troff
	sh ../../../mkdirs.sh $(PREFIX)/usr/bin
	cp troff $(PREFIX)/usr/bin/troff ; $(STRIP) $(PREFIX)/usr/bin/troff ; chmod 751 $(PREFIX)/usr/bin/troff

clean:
	rm -f troff crt0.o hytab.o n1.o n2.o n3.o n4.o n5.o n7.o n8.o n9.o ni.o nii.o suftab.o t10.o t6.o tab3.o crt0.s

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

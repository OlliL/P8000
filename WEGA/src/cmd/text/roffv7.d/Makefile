# roffv7.d: nroffv7 and troffv7, the nroff and troff of V7 (usr/src/cmd/troff) with the WEGA sccsids.
# See compare/nroffv7/findings.json.
#
#   make                       build ./nroffv7 and ./troffv7
#   make install PREFIX=dir    install dir/usr/bin/nroffv7 and troffv7 (751, stripped)
#   make clean

SHELL = /bin/sh

CC = ccvm
CAS = cas
LD = ld
CFLAGS = -O
# nroff, the allocation list of 511 blocks with long offsets (tdef.h); not in CFLAGS: make shipped sets those
DEFS = -DNROFF -DBIG=511
PREFIX = /
STRIP = strip
LIBC = /lib/libc.a
# troffv7 (09/09/83) has the library of that time: libc-v9.a (ttyname, mktemp, strcat, strcpy differ)
LIBC_V9 = ../../../lib/libc-v9.a
CRT = ../../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
NOBJS = n1.o n2.o n3.o n4.o n5.o n6.o n7.o n8.o n9.o n10.o ni.o nii.o ntab.o hytab.o suftab.o
# troff: the shared sources are compiled a second time under the names tn1.c ... (without NROFF and without BIG:
# the allocation list of TEMP blocks with unsigned offsets)
TDEFS =
TSHARED = n1 n2 n3 n4 n5 n7 n8 n9 ni nii hytab suftab
TOBJS = tn1.o tn2.o tn3.o tn4.o tn5.o t6.o tn7.o tn8.o tn9.o t10.o tni.o tnii.o tab3.o thytab.o tsuftab.o
HDRS = tdef.h d.h v.h tw.h s.h

all: nroffv7 troffv7

nroffv7: crt0-nroffv7.o $(NOBJS)
	$(LD) -i -e start -o $@ crt0-nroffv7.o $(NOBJS) $(LIBC)

crt0-nroffv7.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh nroffv7 > $@

crt0-nroffv7.o: crt0-nroffv7.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-nroffv7.s; fi

troffv7: crt0-troffv7.o tobjs
	$(LD) -i -e start -o $@ crt0-troffv7.o $(TOBJS) $(LIBC_V9)

crt0-troffv7.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh troffv7 > $@

crt0-troffv7.o: crt0-troffv7.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-troffv7.s; fi

tobjs: n1.c n2.c n3.c n4.c n5.c n7.c n8.c n9.c ni.c nii.c hytab.c suftab.c t6.c t10.c tab3.c $(HDRS)
	for f in $(TSHARED) ; do cp $$f.c t$$f.c ; $(CC) $(CFLAGS) $(TDEFS) -c t$$f.c || exit 1 ; rm -f t$$f.c ; done
	$(CC) $(CFLAGS) $(TDEFS) -c t6.c
	$(CC) $(CFLAGS) $(TDEFS) -c t10.c
	$(CC) $(CFLAGS) $(TDEFS) -c tab3.c
	touch tobjs

$(NOBJS): $(HDRS)

.c.o:
	$(CC) $(CFLAGS) $(DEFS) -c $<

install: nroffv7 troffv7
	sh ../../../mkdirs.sh $(PREFIX)/usr/bin
	cp nroffv7 $(PREFIX)/usr/bin/nroffv7 ; $(STRIP) $(PREFIX)/usr/bin/nroffv7 ; chmod 751 $(PREFIX)/usr/bin/nroffv7
	cp troffv7 $(PREFIX)/usr/bin/troffv7 ; $(STRIP) $(PREFIX)/usr/bin/troffv7 ; chmod 751 $(PREFIX)/usr/bin/troffv7

clean:
	rm -f nroffv7 troffv7 tobjs crt0-nroffv7.o crt0-troffv7.o hytab.o n1.o n10.o n2.o n3.o n4.o n5.o n6.o n7.o n8.o n9.o ni.o nii.o ntab.o suftab.o t10.o t6.o tab3.o thytab.o tn1.o tn2.o tn3.o tn4.o tn5.o tn7.o tn8.o tn9.o tni.o tnii.o tsuftab.o crt0-nroffv7.s crt0-troffv7.s tn1.c tn2.c tn3.c tn4.c tn5.c tn7.c tn8.c tn9.c tni.c tnii.c thytab.c tsuftab.c

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

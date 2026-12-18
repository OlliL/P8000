# backend: the backends of the spooler (backend(M)): /usr/lib/lp, lp_ban, lp_nf, text and text_nf, all from backend.c
# (each version compiled from a copy NAME.c, so that a parallel make does not mix the objects; no source known: written from the binaries; the banner, bsopt, pr1 and pr2 of V7addenda lpr/lpd.c, chrtab.c that
# of V7addenda lpr with the WEGA sccsid). One source for five versions of the original backend.c, chosen by -D:
#   lp       2.5 11/22/82, ccv0,  libc-v17, chrtab.c          (byte-identical)
#   lp_ban   2.5 11/22/82 -DBANNER, ccv0,  libc-v17, chrtab.c (byte-identical)
#   lp_nf    2.6 01/24/83 -DNF, ccv1, libc-v4, chrtab.c -DNF (byte-identical)
#   text     2.7 03/23/83 -DTEXT, ccv1, libc-v9 (byte-identical)
#   text_nf  2.7 05/31/83 -DTEXT -DNF, ccv1, libc-v9 (byte-identical)
#
#   make                       build the five programs here
#   make install PREFIX=dir    install them to dir/usr/lib (stripped, mode 751)

SHELL = /bin/sh

CCV0 = ccv0
CCV1 = ccv1
CAS = cas
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
OLDV7 = -I../../head/oldv7
LIBC_V4 = ../../lib/libc-v4.a
LIBC_V9 = ../../lib/libc-v9.a
LIBC_V17 = ../../lib/libc-v17.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =

PROGS = lp lp_ban lp_nf text text_nf

all: $(PROGS)

lp: crt0-lp.o lp.o chrtab.o $(LIBC_V17)
	$(LD) -i -e start -o $@ crt0-lp.o lp.o chrtab.o $(LIBC_V17)

lp_ban: crt0-lp_ban.o lp_ban.o chrtab.o $(LIBC_V17)
	$(LD) -i -e start -o $@ crt0-lp_ban.o lp_ban.o chrtab.o $(LIBC_V17)

lp_nf: crt0-lp_nf.o lp_nf.o chrtab_nf.o $(LIBC_V4)
	$(LD) -i -e start -o $@ crt0-lp_nf.o lp_nf.o chrtab_nf.o $(LIBC_V4)

text: crt0-text.o text.o $(LIBC_V9)
	$(LD) -i -e start -o $@ crt0-text.o text.o $(LIBC_V9)

text_nf: crt0-text_nf.o text_nf.o $(LIBC_V9)
	$(LD) -i -e start -o $@ crt0-text_nf.o text_nf.o $(LIBC_V9)

lp.o: backend.c
	cp backend.c lp.c ; $(CCV0) $(CFLAGS) $(OLDV7) -c lp.c ; rm -f lp.c

lp_ban.o: backend.c
	cp backend.c lp_ban.c ; $(CCV0) $(CFLAGS) $(OLDV7) -DBANNER -c lp_ban.c ; rm -f lp_ban.c

lp_nf.o: backend.c
	cp backend.c lp_nf.c ; $(CCV1) $(CFLAGS) $(OLDV7) -DNF -c lp_nf.c ; rm -f lp_nf.c

text.o: backend.c
	cp backend.c text.c ; $(CCV1) $(CFLAGS) $(OLDV7) -DTEXT -c text.c ; rm -f text.c

text_nf.o: backend.c
	cp backend.c text_nf.c ; $(CCV1) $(CFLAGS) $(OLDV7) -DTEXT -DNF -c text_nf.c ; rm -f text_nf.c

chrtab.o: chrtab.c
	$(CCV0) $(CFLAGS) -c chrtab.c

chrtab_nf.o: chrtab.c
	cp chrtab.c chrtab_nf.c ; $(CCV1) $(CFLAGS) -DNF -c chrtab_nf.c ; rm -f chrtab_nf.c

crt0-lp.s crt0-lp_ban.s crt0-lp_nf.s crt0-text.s crt0-text_nf.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh `basename $@ .s | sed 's/^crt0-//'` > $@

crt0-lp.o crt0-lp_ban.o crt0-lp_nf.o crt0-text.o crt0-text_nf.o: crt0-lp.s crt0-lp_ban.s crt0-lp_nf.s crt0-text.s crt0-text_nf.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ `basename $@ .o`.s; fi

install: $(PROGS)
	sh ../../mkdirs.sh $(PREFIX)/usr/lib
	for p in $(PROGS) ; do cp $$p $(PREFIX)/usr/lib/$$p ; $(STRIP) $(PREFIX)/usr/lib/$$p ; chmod 751 $(PREFIX)/usr/lib/$$p ; done

# make shipped: the libraries of the guest
/lib/libc.a:

clean:
	rm -f chrtab_nf.o chrtab.o lp_ban.o lp_nf.o lp.o text_nf.o text.o
	rm -f crt0-lp_ban.o crt0-lp_ban.s crt0-lp_nf.o crt0-lp_nf.s crt0-lp.o crt0-lp.s crt0-text_nf.o crt0-text_nf.s crt0-text.o crt0-text.s
	rm -f $(PROGS)

.PHONY: all install clean

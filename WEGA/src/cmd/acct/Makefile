# acct: the shell scripts of the accounting (/usr/lib/acct, as in System III's acct.mk: cp NAME.sh NAME; install -f /usr/lib/acct NAME; mode 750) and the table of holidays of the accounting (/usr/lib/acct/holidays): acct.mk of Plexus copies it (cp holidays.sh holidays; install); the file is the one of the WEGA root. Programs: acctdisk (01/04/83: System III's acctdisk.c with the WEGA sccsid, ccv1r, libc-v10, the old crt0); accton
# (01/04/83: System III's accton.c with the WEGA sccsid and three perror calls of the original, ccv1r, libc-v10);
# acctwtmp.c is here but not built (compare/acctwtmp, increment 168).
#
#   make install PREFIX=dir    install below dir/ (the modes of the WEGA root)

CCV1R = ccv1r
CAS = cas
LD = ld
STRIP = strip
CFLAGS = -O
LIBC = ../../lib/libc-v10.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =
PREFIX = /

all: acctdisk accton

acctdisk: crt0-acctdisk.o acctdisk.o $(LIBC)
	$(LD) -e start -o $@ crt0-acctdisk.o acctdisk.o $(LIBC)

acctdisk.o: acctdisk.c acctdef.h tacct.h
	$(CCV1R) $(CFLAGS) -c acctdisk.c

crt0-acctdisk.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctdisk > $@

crt0-acctdisk.o: crt0-acctdisk.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acctdisk.s; fi

accton: crt0-accton.o accton.o $(LIBC)
	$(LD) -e start -o $@ crt0-accton.o accton.o $(LIBC)

accton.o: accton.c
	$(CCV1R) $(CFLAGS) -c accton.c

crt0-accton.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh accton > $@

crt0-accton.o: crt0-accton.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-accton.s; fi

# make shipped: LIBC=/lib/libc.a, the library of the guest
/lib/libc.a:

install: all
	mkdir -p $(PREFIX)/usr/lib/acct
	rm -f $(PREFIX)/usr/lib/acct/acctdisk ; cp acctdisk $(PREFIX)/usr/lib/acct/acctdisk ; $(STRIP) $(PREFIX)/usr/lib/acct/acctdisk ; chmod 750 $(PREFIX)/usr/lib/acct/acctdisk
	rm -f $(PREFIX)/usr/lib/acct/accton ; cp accton $(PREFIX)/usr/lib/acct/accton ; $(STRIP) $(PREFIX)/usr/lib/acct/accton ; chmod 4750 $(PREFIX)/usr/lib/acct/accton
	for f in chargefee ckpacct dodisk lastlogin monacct nulladm prctmp prdaily prtacct remove runacct sdisk shutacct startup turnacct ; do rm -f $(PREFIX)/usr/lib/acct/$$f ; cp $$f.sh $(PREFIX)/usr/lib/acct/$$f ; chmod 750 $(PREFIX)/usr/lib/acct/$$f ; done
	mkdir -p $(PREFIX)/usr/lib/acct
	rm -f $(PREFIX)/usr/lib/acct/holidays ; cp holidays $(PREFIX)/usr/lib/acct/holidays ; chmod 750 $(PREFIX)/usr/lib/acct/holidays

clean:
	rm -f acctdisk accton *.o crt0-*.s

.PHONY: all install clean

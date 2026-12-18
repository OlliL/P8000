# acct: the shell scripts of the accounting (/usr/lib/acct, as in System III's acct.mk: cp NAME.sh NAME; install -f /usr/lib/acct NAME; mode 750) and the table of holidays of the accounting (/usr/lib/acct/holidays): acct.mk of Plexus copies it (cp holidays.sh holidays; install); the file is the one of the WEGA root. Programs:
# the ten of crt0 01/04/83 (acctdisk, acctwtmp, acctcon2, wtmpfix, fwtmp, acctdusg, acctcms, acctprc2, acctmerg, acctprc1):
# System III sources (WEGA sccsids), ccv1j, libc-v10, the old crt0; the last five with lib/a.a of System III's acct/lib
# (ccv1j; copyn, tmless, tmsecs ccv0; pnpsplit with thisyear = 1983).
# accton (01/07/83: System III's accton.c with the WEGA sccsid and three perror calls of the original, ccv1j, libc-v10);
# acctcon1 (03/83: System III's with the WEGA sccsid 1.4 and WEGA's valid() and output format, ccv1, lib/a1.a, libc-v9).
#
#   make install PREFIX=dir    install below dir/ (the modes of the WEGA root)

SHELL = /bin/sh

CCV0 = ccv0
CCV1 = ccv1
CCV1L = ccv1l
CCV1J = ccv1j
CAS = cas
LD = ld
STRIP = strip
CFLAGS = -O
LIBC = ../../lib/libc-v10.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =
PREFIX = /
ACCTLIB = lib/a.a
ACCTLIB1 = lib/a1.a
LIBC_V9 = ../../lib/libc-v9.a
LIBC_V4 = ../../lib/libc-v4.a

all: acctdisk accton acctwtmp acctcon2 wtmpfix fwtmp acctdusg acctcms acctprc2 acctmerg acctprc1 acctcon1 acctcom

acctdisk: crt0-acdisk.o acctdisk.o $(LIBC)
	$(LD) -e start -o $@ crt0-acdisk.o acctdisk.o $(LIBC)

acctdisk.o: acctdisk.c acctdef.h tacct.h
	$(CCV1J) $(CFLAGS) -c acctdisk.c

crt0-acdisk.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctdisk > $@

crt0-acdisk.o: crt0-acdisk.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acdisk.s; fi

accton: crt0-accton.o accton.o $(LIBC)
	$(LD) -e start -o $@ crt0-accton.o accton.o $(LIBC)

accton.o: accton.c
	$(CCV1J) $(CFLAGS) -c accton.c

crt0-accton.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh accton > $@

crt0-accton.o: crt0-accton.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-accton.s; fi

acctwtmp: crt0-acwtmp.o acctwtmp.o $(LIBC)
	$(LD) -e start -o $@ crt0-acwtmp.o acctwtmp.o $(LIBC)

acctwtmp.o: acctwtmp.c
	$(CCV1J) $(CFLAGS) -c acctwtmp.c

crt0-acwtmp.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctwtmp > $@

crt0-acwtmp.o: crt0-acwtmp.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acwtmp.s; fi

acctcon2: crt0-accon2.o acctcon2.o $(LIBC)
	$(LD) -e start -o $@ crt0-accon2.o acctcon2.o $(LIBC)

acctcon2.o: acctcon2.c acctdef.h ctmp.h tacct.h
	$(CCV1J) $(CFLAGS) -c acctcon2.c

crt0-accon2.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctcon2 > $@

crt0-accon2.o: crt0-accon2.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-accon2.s; fi

wtmpfix: crt0-wtmpfix.o wtmpfix.o $(LIBC)
	$(LD) -e start -o $@ crt0-wtmpfix.o wtmpfix.o $(LIBC)

wtmpfix.o: wtmpfix.c
	$(CCV1J) $(CFLAGS) -c wtmpfix.c

crt0-wtmpfix.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh wtmpfix > $@

crt0-wtmpfix.o: crt0-wtmpfix.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-wtmpfix.s; fi

fwtmp: crt0-fwtmp.o fwtmp.o $(LIBC)
	$(LD) -e start -o $@ crt0-fwtmp.o fwtmp.o $(LIBC)

fwtmp.o: fwtmp.c
	$(CCV1J) $(CFLAGS) -c fwtmp.c

crt0-fwtmp.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh fwtmp > $@

crt0-fwtmp.o: crt0-fwtmp.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-fwtmp.s; fi

acctdusg: crt0-acdusg.o acctdusg.o $(ACCTLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-acdusg.o acctdusg.o $(ACCTLIB) $(LIBC)

acctdusg.o: acctdusg.c
	$(CCV1J) $(CFLAGS) -c acctdusg.c

crt0-acdusg.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctdusg > $@

crt0-acdusg.o: crt0-acdusg.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acdusg.s; fi

acctcms: crt0-acctcms.o acctcms.o $(ACCTLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-acctcms.o acctcms.o $(ACCTLIB) $(LIBC)

acctcms.o: acctcms.c acctdef.h
	$(CCV1J) $(CFLAGS) -c acctcms.c

crt0-acctcms.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctcms > $@

crt0-acctcms.o: crt0-acctcms.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acctcms.s; fi

acctprc2: crt0-acprc2.o acctprc2.o $(ACCTLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-acprc2.o acctprc2.o $(ACCTLIB) $(LIBC)

acctprc2.o: acctprc2.c acctdef.h ptmp.h tacct.h
	$(CCV1J) $(CFLAGS) -c acctprc2.c

crt0-acprc2.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctprc2 > $@

crt0-acprc2.o: crt0-acprc2.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acprc2.s; fi

acctmerg: crt0-acmerg.o acctmerg.o $(ACCTLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-acmerg.o acctmerg.o $(ACCTLIB) $(LIBC)

acctmerg.o: acctmerg.c acctdef.h tacct.h
	$(CCV1J) $(CFLAGS) -c acctmerg.c

crt0-acmerg.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctmerg > $@

crt0-acmerg.o: crt0-acmerg.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acmerg.s; fi

acctprc1: crt0-acprc1.o acctprc1.o $(ACCTLIB) $(LIBC)
	$(LD) -e start -o $@ crt0-acprc1.o acctprc1.o $(ACCTLIB) $(LIBC)

acctprc1.o: acctprc1.c acctdef.h ctmp.h ptmp.h
	$(CCV1J) $(CFLAGS) -c acctprc1.c

crt0-acprc1.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctprc1 > $@

crt0-acprc1.o: crt0-acprc1.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acprc1.s; fi

acctcon1: crt0-accon1.o acctcon1.o $(ACCTLIB1) $(LIBC_V9)
	$(LD) -e start -o $@ crt0-accon1.o acctcon1.o $(ACCTLIB1) $(LIBC_V9)

acctcon1.o: acctcon1.c acctdef.h ctmp.h
	$(CCV1) $(CFLAGS) -c acctcon1.c

crt0-accon1.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctcon1 > $@

crt0-accon1.o: crt0-accon1.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-accon1.s; fi

acctcom: crt0-acctcom.o acctcom.o $(ACCTLIB1) $(LIBC_V4)
	$(LD) -e start -o $@ crt0-acctcom.o acctcom.o $(ACCTLIB1) $(LIBC_V4)

acctcom.o: acctcom.c acctdef.h
	$(CCV1) $(CFLAGS) -c acctcom.c

crt0-acctcom.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh acctcom > $@

crt0-acctcom.o: crt0-acctcom.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-acctcom.s; fi

$(ACCTLIB): lib/pnpsplit.c lib/copyn.c lib/devtolin.c lib/expand.c lib/lintodev.c lib/namtouid.c lib/tmless.c lib/tmsecs.c lib/uidtonam.c lib/substr.c lib/cat.c lib/regex.c lib/regcmp.c acctdef.h
	cd lib ; $(MAKE) a.a CCV0='$(CCV0)' CCV1J='$(CCV1J)'

$(ACCTLIB1): lib/pnpsplit2.c lib/copyn.c lib/devtolin.c lib/expand.c lib/lintodev.c lib/namtouid.c lib/tmless.c lib/tmsecs.c lib/uidtonam.c lib/substr.c lib/cat.c lib/regex.c lib/regcmp.c acctdef.h
	cd lib ; $(MAKE) a1.a CCV1L='$(CCV1L)'

# make shipped: LIBC=/lib/libc.a, the library of the guest
/lib/libc.a:

install: all
	sh ../../mkdirs.sh $(PREFIX)/usr/lib/acct $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/lib/acct/acctdisk ; cp acctdisk $(PREFIX)/usr/lib/acct/acctdisk ; $(STRIP) $(PREFIX)/usr/lib/acct/acctdisk ; chmod 750 $(PREFIX)/usr/lib/acct/acctdisk
	rm -f $(PREFIX)/usr/lib/acct/accton ; cp accton $(PREFIX)/usr/lib/acct/accton ; $(STRIP) $(PREFIX)/usr/lib/acct/accton ; chmod 4750 $(PREFIX)/usr/lib/acct/accton
	rm -f $(PREFIX)/usr/lib/acct/acctwtmp ; cp acctwtmp $(PREFIX)/usr/lib/acct/acctwtmp ; $(STRIP) $(PREFIX)/usr/lib/acct/acctwtmp ; chmod 750 $(PREFIX)/usr/lib/acct/acctwtmp
	rm -f $(PREFIX)/usr/lib/acct/acctcon2 ; cp acctcon2 $(PREFIX)/usr/lib/acct/acctcon2 ; $(STRIP) $(PREFIX)/usr/lib/acct/acctcon2 ; chmod 750 $(PREFIX)/usr/lib/acct/acctcon2
	rm -f $(PREFIX)/usr/lib/acct/wtmpfix ; cp wtmpfix $(PREFIX)/usr/lib/acct/wtmpfix ; $(STRIP) $(PREFIX)/usr/lib/acct/wtmpfix ; chmod 750 $(PREFIX)/usr/lib/acct/wtmpfix
	rm -f $(PREFIX)/usr/lib/acct/fwtmp ; cp fwtmp $(PREFIX)/usr/lib/acct/fwtmp ; $(STRIP) $(PREFIX)/usr/lib/acct/fwtmp ; chmod 750 $(PREFIX)/usr/lib/acct/fwtmp
	rm -f $(PREFIX)/usr/lib/acct/acctdusg ; cp acctdusg $(PREFIX)/usr/lib/acct/acctdusg ; $(STRIP) $(PREFIX)/usr/lib/acct/acctdusg ; chmod 750 $(PREFIX)/usr/lib/acct/acctdusg
	rm -f $(PREFIX)/usr/lib/acct/acctcms ; cp acctcms $(PREFIX)/usr/lib/acct/acctcms ; $(STRIP) $(PREFIX)/usr/lib/acct/acctcms ; chmod 750 $(PREFIX)/usr/lib/acct/acctcms
	rm -f $(PREFIX)/usr/lib/acct/acctprc2 ; cp acctprc2 $(PREFIX)/usr/lib/acct/acctprc2 ; $(STRIP) $(PREFIX)/usr/lib/acct/acctprc2 ; chmod 750 $(PREFIX)/usr/lib/acct/acctprc2
	rm -f $(PREFIX)/usr/lib/acct/acctmerg ; cp acctmerg $(PREFIX)/usr/lib/acct/acctmerg ; $(STRIP) $(PREFIX)/usr/lib/acct/acctmerg ; chmod 750 $(PREFIX)/usr/lib/acct/acctmerg
	rm -f $(PREFIX)/usr/lib/acct/acctprc1 ; cp acctprc1 $(PREFIX)/usr/lib/acct/acctprc1 ; $(STRIP) $(PREFIX)/usr/lib/acct/acctprc1 ; chmod 750 $(PREFIX)/usr/lib/acct/acctprc1
	rm -f $(PREFIX)/usr/bin/acctcom ; cp acctcom $(PREFIX)/usr/bin/acctcom ; $(STRIP) $(PREFIX)/usr/bin/acctcom ; chmod 750 $(PREFIX)/usr/bin/acctcom
	rm -f $(PREFIX)/usr/lib/acct/acctcon1 ; cp acctcon1 $(PREFIX)/usr/lib/acct/acctcon1 ; $(STRIP) $(PREFIX)/usr/lib/acct/acctcon1 ; chmod 750 $(PREFIX)/usr/lib/acct/acctcon1
	for f in chargefee ckpacct dodisk lastlogin monacct nulladm prctmp prdaily prtacct remove runacct sdisk shutacct startup turnacct ; do rm -f $(PREFIX)/usr/lib/acct/$$f ; cp $$f.sh $(PREFIX)/usr/lib/acct/$$f ; chmod 750 $(PREFIX)/usr/lib/acct/$$f ; done
	sh ../../mkdirs.sh $(PREFIX)/usr/lib/acct
	rm -f $(PREFIX)/usr/lib/acct/holidays ; cp holidays $(PREFIX)/usr/lib/acct/holidays ; chmod 750 $(PREFIX)/usr/lib/acct/holidays

clean:
	rm -f acctdisk accton acctwtmp acctcon2 wtmpfix fwtmp acctdusg acctcms acctprc2 acctmerg acctprc1 acctcon1 acctcom
	rm -f acctcms.o acctcom.o acctcon1.o acctcon2.o acctdisk.o acctdusg.o acctmerg.o accton.o acctprc1.o acctprc2.o acctwtmp.o fwtmp.o wtmpfix.o
	rm -f crt0-accon1.o crt0-accon2.o crt0-acctcms.o crt0-acctcom.o crt0-accton.o crt0-acdisk.o crt0-acdusg.o crt0-acmerg.o crt0-acprc1.o crt0-acprc2.o crt0-acwtmp.o crt0-fwtmp.o crt0-wtmpfix.o
	rm -f crt0-accon1.s crt0-accon2.s crt0-acctcms.s crt0-acctcom.s crt0-accton.s crt0-acdisk.s crt0-acdusg.s crt0-acmerg.s crt0-acprc1.s crt0-acprc2.s crt0-acwtmp.s crt0-fwtmp.s crt0-wtmpfix.s
	cd lib ; $(MAKE) clean

.PHONY: all install clean

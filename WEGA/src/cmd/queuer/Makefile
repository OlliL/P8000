# queuer: the files of the spooler queue in /usr/spool/queuer (the files of the WEGA root; no source in System III, Plexus or 4.4BSD):
# config (the configuration of dqueuer) and logfile (empty), and the program dqueuer (etc/dqueuer: no source known,
# written from the binary, 2.x 09/12/83; ccvq: the shipped passes with the codgen of OLD_D65, libc-v12; byte-identical) and xq
# (usr/bin/xq: xq.c 2.1 11/18/83, no source known, written from the binary; ccvq, split I/D, the shipped libc (-lc of the
# guest); the modules acfdigest, summary, icom, misc as dqueuer's, with the stamps of their get of 11/18/83 (-DNQXQ, objects
# in xqmod/)) and nq (usr/bin/nq, its hard link usr/bin/lpr: nq.c 2.6 11/18/83, no source known, written from the binary;
# as xq, without summary).
#
#   make                       build ./dqueuer, ./xq and ./nq
#   make install PREFIX=dir    install dir/etc/dqueuer, dir/usr/bin/xq, dir/usr/bin/nq (4751; lpr a link of nq) and below dir/usr/spool/queuer (config mode 664, logfile mode 640)

SHELL = /bin/sh

CCVQ = ccvq
CAS = cas
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC_V12 = ../../lib/libc-v12.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

# the modules shared with nq and xq: acfdigest icom misc
DQOBJ = dqueuer.o qparse.o backmgr.o summary.o acfdigest.o icom.o misc.o

# the modules of xq: the get of 11/18/83
XQOBJ = xq.o xqmod/acfdigest.o xqmod/summary.o xqmod/icom.o xqmod/misc.o

# the modules of nq: the get of 11/18/83
NQOBJ = nq.o xqmod/acfdigest.o xqmod/icom.o xqmod/misc.o

all: dqueuer xq nq

dqueuer: crt0.o $(DQOBJ) $(LIBC_V12)
	$(LD) -i -e start -o $@ crt0.o $(DQOBJ) $(LIBC_V12)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh dqueuer > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

.c.o:
	$(CCVQ) $(CFLAGS) -c $<

$(DQOBJ) $(XQOBJ) $(NQOBJ): queuer.h

xq: crt0-xq.o $(XQOBJ)
	$(LD) -i -e start -o $@ crt0-xq.o $(XQOBJ) -lc

crt0-xq.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh xq > $@

crt0-xq.o: crt0-xq.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-xq.s; fi

nq: crt0-nq.o $(NQOBJ)
	$(LD) -i -e start -o $@ crt0-nq.o $(NQOBJ) -lc

crt0-nq.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh nq > $@

crt0-nq.o: crt0-nq.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-nq.s; fi

# the modules of nq and xq (-DNQXQ) in xqmod/
xqmod/acfdigest.o: acfdigest.c
	cd xqmod ; $(CCVQ) $(CFLAGS) -DNQXQ -c ../acfdigest.c
xqmod/summary.o: summary.c
	cd xqmod ; $(CCVQ) $(CFLAGS) -DNQXQ -c ../summary.c
xqmod/icom.o: icom.c
	cd xqmod ; $(CCVQ) $(CFLAGS) -DNQXQ -c ../icom.c
xqmod/misc.o: misc.c
	cd xqmod ; $(CCVQ) $(CFLAGS) -DNQXQ -c ../misc.c

install: dqueuer xq nq
	sh ../../mkdirs.sh $(PREFIX)/etc
	cp dqueuer $(PREFIX)/etc/dqueuer ; $(STRIP) $(PREFIX)/etc/dqueuer ; chmod 700 $(PREFIX)/etc/dqueuer
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/xq ; cp xq $(PREFIX)/usr/bin/xq ; $(STRIP) $(PREFIX)/usr/bin/xq ; chmod 4751 $(PREFIX)/usr/bin/xq
	rm -f $(PREFIX)/usr/bin/nq $(PREFIX)/usr/bin/lpr ; cp nq $(PREFIX)/usr/bin/nq ; $(STRIP) $(PREFIX)/usr/bin/nq ; chmod 4751 $(PREFIX)/usr/bin/nq
	ln $(PREFIX)/usr/bin/nq $(PREFIX)/usr/bin/lpr
	sh ../../mkdirs.sh $(PREFIX)/usr/spool/queuer
	cp config $(PREFIX)/usr/spool/queuer/config ; chmod 664 $(PREFIX)/usr/spool/queuer/config
	cp logfile $(PREFIX)/usr/spool/queuer/logfile ; chmod 640 $(PREFIX)/usr/spool/queuer/logfile

# make shipped: LIBC_V12=/lib/libc.a, the library of the guest
/lib/libc.a:

clean:
	rm -f acfdigest.o backmgr.o crt0-nq.o crt0-xq.o crt0.o dqueuer.o icom.o misc.o nq.o qparse.o summary.o xq.o crt0.s crt0-xq.s crt0-nq.s dqueuer xq nq ; rm -f xqmod/acfdigest.o xqmod/icom.o xqmod/misc.o xqmod/summary.o

.PHONY: all install clean

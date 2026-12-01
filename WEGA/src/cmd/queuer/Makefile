# queuer: the files of the spooler queue in /usr/spool/queuer (the files of the WEGA root; no source in System III, Plexus or 4.4BSD):
# config (the configuration of dqueuer) and logfile (empty), and the program dqueuer (etc/dqueuer: no source known,
# written from the binary, 2.x 09/12/83; ccvq: the shipped passes with the codgen of OLD_D68, libc-v12; not byte-identical yet). nq and xq are not here yet.
#
#   make                       build ./dqueuer
#   make install PREFIX=dir    install dir/etc/dqueuer and below dir/usr/spool/queuer (config mode 664, logfile mode 640)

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

all: dqueuer

dqueuer: crt0.o $(DQOBJ) $(LIBC_V12)
	$(LD) -i -e start -o $@ crt0.o $(DQOBJ) $(LIBC_V12)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh dqueuer > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

.c.o:
	$(CCVQ) $(CFLAGS) -c $<

$(DQOBJ): queuer.h

install: dqueuer
	mkdir -p $(PREFIX)/etc
	cp dqueuer $(PREFIX)/etc/dqueuer ; $(STRIP) $(PREFIX)/etc/dqueuer ; chmod 700 $(PREFIX)/etc/dqueuer
	mkdir -p $(PREFIX)/usr/spool/queuer
	cp config $(PREFIX)/usr/spool/queuer/config ; chmod 664 $(PREFIX)/usr/spool/queuer/config
	cp logfile $(PREFIX)/usr/spool/queuer/logfile ; chmod 640 $(PREFIX)/usr/spool/queuer/logfile

# make shipped: LIBC_V12=/lib/libc.a, the library of the guest
/lib/libc.a:

clean:
	rm -f *.o crt0.s dqueuer

.PHONY: all install clean

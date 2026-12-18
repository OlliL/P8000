# zsc: the commands of ZSC, the Zilog Source Control (WEGA renamed it qcv, "Quellcodeverwaltung", by editing the binaries;
# qcv(5)): chkwhat (byte-identical with /bin/chkwhat: ccv1, libc-v4.a), chkout (byte-identical with /bin/chkout: ccv0,
# libc-v1.a), chkin (byte-identical with /bin/chkin: cc, libc-v12.a); common.c is in both (chkout: -DCHKOUT).
# No common base with SCCS (src/cmd/sccs).
#
#   make              build
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = cc
CCV0 = ccv0
CCV1 = ccv1
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC_V1 = ../../lib/libc-v1.a
LIBC_V4 = ../../lib/libc-v4.a
LIBC_V12 = ../../lib/libc-v12.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: chkwhat chkout chkin

chkwhat: crt0-chkwhat.o chkwhat.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-chkwhat.o chkwhat.o $(LIBC_V4)

crt0-chkwhat.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh chkwhat > $@

crt0-chkwhat.o: crt0-chkwhat.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-chkwhat.s; fi

chkwhat.o: chkwhat.c
	$(CCV1) $(CFLAGS) -c chkwhat.c

chkout: crt0-chkout.o chkout.o chkout-com.o $(LIBC_V1)
	$(LD) -e start -o $@ crt0-chkout.o chkout.o chkout-com.o $(LIBC_V1)

crt0-chkout.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh chkout > $@

crt0-chkout.o: crt0-chkout.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-chkout.s; fi

chkout.o: chkout.c chkout.h
	$(CCV0) $(CFLAGS) -c chkout.c

chkout-com.o: common.c chkout.h
	cp common.c chkout-com.c ; $(CCV0) $(CFLAGS) -DCHKOUT -c chkout-com.c ; rm -f chkout-com.c

chkin: crt0-chkin.o chkin.o chkin-com.o $(LIBC_V12)
	$(LD) -e start -o $@ crt0-chkin.o chkin.o chkin-com.o $(LIBC_V12)

crt0-chkin.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh chkin > $@

crt0-chkin.o: crt0-chkin.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-chkin.s; fi

chkin.o: chkin.c chkout.h
	$(CC) -O $(SHIP) -c chkin.c

chkin-com.o: common.c chkout.h
	cp common.c chkin-com.c ; $(CC) -O $(SHIP) -c chkin-com.c ; rm -f chkin-com.c

install: chkwhat chkout chkin
	sh ../../mkdirs.sh $(PREFIX)/bin
	rm -f $(PREFIX)/bin/chkwhat ; cp chkwhat $(PREFIX)/bin/chkwhat ; $(STRIP) $(PREFIX)/bin/chkwhat ; chmod 755 $(PREFIX)/bin/chkwhat
	rm -f $(PREFIX)/bin/chkout ; cp chkout $(PREFIX)/bin/chkout ; $(STRIP) $(PREFIX)/bin/chkout ; chmod 751 $(PREFIX)/bin/chkout
	rm -f $(PREFIX)/bin/chkin ; cp chkin $(PREFIX)/bin/chkin ; $(STRIP) $(PREFIX)/bin/chkin ; chmod 751 $(PREFIX)/bin/chkin

clean:
	rm -f chkwhat chkwhat.o crt0-chkwhat.s crt0-chkwhat.o chkout chkout.o chkout-com.o crt0-chkout.s crt0-chkout.o chkin chkin.o chkin-com.o crt0-chkin.s crt0-chkin.o

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a /lib/slibc.a:

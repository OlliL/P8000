# problems: the trouble reports of WEGA (str(M), strfile(5)): the files of /usr/lib/problems (scrb_date, seqno, strfile: the
# files of the WEGA root; no source in System III, Plexus or 4.4BSD) and str, the input of a report.
# str: no source known (str.c 1.3 09/12/83, getfield.c 1.1 09/12/83, binaries of Zilog): written from the binary; the
# shipped cc, libc-v12; stripped.
#
#   make                       build the program
#   make install PREFIX=dir    install below dir/usr/bin and dir/usr/lib/problems (the modes of the WEGA root)
#   make clean

SHELL = /bin/sh

CC = cc
CAS = cas
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC = ../../lib/libc-v12.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
OBJS = str.o getfield.o

all: str

str: crt0-str.o $(OBJS) $(LIBC)
	$(LD) -e start -o $@ crt0-str.o $(OBJS) $(LIBC)

crt0-str.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh str > $@

crt0-str.o: crt0-str.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-str.s; fi

str.o: str.c
	$(CC) $(CFLAGS) -c str.c

getfield.o: getfield.c
	$(CC) $(CFLAGS) -c getfield.c

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

install: str
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/str ; cp str $(PREFIX)/usr/bin/str ; $(STRIP) $(PREFIX)/usr/bin/str ; chmod 751 $(PREFIX)/usr/bin/str
	sh ../../mkdirs.sh $(PREFIX)/usr/lib/problems
	cp scrb_date $(PREFIX)/usr/lib/problems/scrb_date ; chmod 644 $(PREFIX)/usr/lib/problems/scrb_date
	cp seqno $(PREFIX)/usr/lib/problems/seqno ; chmod 666 $(PREFIX)/usr/lib/problems/seqno
	cp strfile $(PREFIX)/usr/lib/problems/strfile ; chmod 666 $(PREFIX)/usr/lib/problems/strfile

clean:
	rm -f str $(OBJS) crt0-str.s crt0-str.o

.PHONY: all install clean

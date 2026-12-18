# remote: the S8000 / Development System Communication Package of Zilog (remote, local, putfile, getfile). The sources
# are those of ZEUS 3.21 (/usr/src: remote.c 2.10, local.c 1.3, putfile.c 1.8, getfile.c 1.7, Zilog 11/19/84), set back
# to the versions of WEGA (remote.c 2.8, putfile.c 1.5, getfile.c 1.6 of 11/18/83: ccvm; local.c 1.5 of 02/28/84: ccvz and
# libc-v14, a WEGA version with the X request). See compare/NAME/findings.json.
#
#   make              build ./remote ./local ./putfile ./getfile
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CC = cc
CCVM = ccvm
CCVZ = ccvz
CAS = cas
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC = /lib/libc.a
LIBC_V14 = ../../lib/libc-v14.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

PROGS = remote putfile getfile local

all: $(PROGS)

# remote, putfile, getfile: ccvm (the cparse of 11/18/83), the stdio.h of /usr/include, their own crt0 (crt0.list), libc
remote: crt0-remote.o remote.o $(LIBC)
	$(LD) -e start -o $@ crt0-remote.o remote.o $(LIBC)
putfile: crt0-putfile.o putfile.o $(LIBC)
	$(LD) -e start -o $@ crt0-putfile.o putfile.o $(LIBC)
getfile: crt0-getfile.o getfile.o $(LIBC)
	$(LD) -e start -o $@ crt0-getfile.o getfile.o $(LIBC)

remote.o: remote.c
	$(CCVM) $(CFLAGS) -c remote.c
putfile.o: putfile.c
	$(CCVM) $(CFLAGS) -c putfile.c
getfile.o: getfile.c
	$(CCVM) $(CFLAGS) -c getfile.c

crt0-remote.s crt0-putfile.s crt0-getfile.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh `basename $@ .s | sed 's/^crt0-//'` > $@

crt0-remote.o crt0-putfile.o crt0-getfile.o: crt0-remote.s crt0-putfile.s crt0-getfile.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ `basename $@ .o`.s; fi

# local: built in one step by cc (/lib/crt0.o) and not stripped by the original: its symbol table names the object by the
# scratch file of cc, cc.3998.o (the PID), patched in as for putud (../Makefile). ccvz (the statics of argcat in the .bss) and
# libc-v14 (the libc of 1984: _NFILE 40, data, filbuf, doscan, printf, doprnt, malloc); ld then warns about the members of
# /lib/libc.a that cc adds behind it (symbol redefined): libc-v14 has already given all of them
local: local.c
	$(CCVZ) -O $(SHIP) -o $@ local.c $(LIBC_V14)
	@if [ -z "$(SHIP)" ]; then \
		echo "Patching local with scratchfilename used in original cc (contains PID)" ; \
		dd if=local of=local1 bs=1 count=9007 >/dev/null 2>&1 ; \
		/bin/echo -n '3998.' >>local1 ; \
		dd if=local of=local2 bs=1 skip=9012 >/dev/null 2>&1 ; \
		cat local2 >> local1 ; \
		mv local1 local ; \
		rm local2 ; \
	fi

# local is installed as it is: the original is not stripped
install: $(PROGS)
	for f in remote putfile getfile ; do cp $$f $(PREFIX)/bin/$$f ; $(STRIP) $(PREFIX)/bin/$$f ; done
	cp local $(PREFIX)/bin/local

clean:
	rm -f crt0-getfile.o crt0-putfile.o crt0-remote.o getfile.o putfile.o remote.o crt0-getfile.s crt0-putfile.s crt0-remote.s $(PROGS)

# the library of /lib is not made here (the shipped build)
/lib/libc.a:

.PHONY: all install clean

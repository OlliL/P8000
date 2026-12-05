# sccs: the SCCS of System III (usr/src/cmd/sccs), in its layout: src (the commands), lib (comobj), hdr, help.d (the
# help files of the command help); this Makefile in place of sccs.mk. what (System III src/what.c with the WEGA sccsid;
# byte-identical with /usr/bin/what: ccv1, libPW, libc-v4.a); sccsdiff (the script, with the WEGA sccsid).
# WEGA has no vc. WEGA's own source control is not SCCS: src/cmd/zsc.
#
#   make              build
#   make install PREFIX=dir
#   make clean

CCV1 = ccv1
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC_V4 = ../../lib/libc-v4.a
LIBPW = ../../lib/libPW/build/nonseg/libPW.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
SUBDIRS = help.d

all: what
	for d in $(SUBDIRS) ; do cd $$d ; $(MAKE) all ; cd .. ; done

what: crt0-what.o what.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-what.o what.o $(LIBPW) $(LIBC_V4)

crt0-what.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh what > $@

crt0-what.o: crt0-what.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-what.s; fi

# macros.h (src/head) declares Statbuf: the bss of the original has it
what.o: src/what.c
	$(CCV1) $(CFLAGS) -I../../head -c src/what.c

install: what
	for d in $(SUBDIRS) ; do cd $$d ; $(MAKE) install PREFIX=$(PREFIX) ; cd .. ; done
	mkdir -p $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/what ; cp what $(PREFIX)/usr/bin/what ; $(STRIP) $(PREFIX)/usr/bin/what ; chmod 751 $(PREFIX)/usr/bin/what
	rm -f $(PREFIX)/usr/bin/sccsdiff ; cp src/sccsdiff $(PREFIX)/usr/bin/sccsdiff ; chmod 755 $(PREFIX)/usr/bin/sccsdiff

clean:
	for d in $(SUBDIRS) ; do cd $$d ; $(MAKE) clean ; cd .. ; done
	rm -f what what.o crt0-what.s crt0-what.o

.PHONY: all install clean

# the library of /lib is not made here (make shipped)
/lib/libc.a:

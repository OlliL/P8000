# sccs: the SCCS of System III (usr/src/cmd/sccs), in its layout: src (the commands), lib (comobj, its Makefile names
# WEGA's changes), hdr, help.d (the help files of the command help); this Makefile in place of sccs.mk. WEGA has no vc.
# WEGA's own source control is not SCCS: src/cmd/zsc.
#   what (System III src/what.c with the WEGA sccsid; ccv1, libPW, libc-v4.a); sccsdiff (the script, with the WEGA sccsid);
#   admin, bdiff, comb, delta, help, prs, rmchg (with the links cdc and rmdel), unget (with the link sact), val: the
#   commands of 01/83 (ccv1, comobj, libPW-v1.a of ../../lib/oldlibPW, libc-v4.a); get (07/83: ccv1, comobj, the shipped
#   libPW, libc-v9.a). The WEGA sccsid in place of SCCSID(), setret(Fjmp) for setjmp(Fjmp) (WEGA's fatal.h); the other
#   changes in compare/<command>/SYSIII.md. All byte-identical but prs (printflags: the layout of popt, open).
#
#   make              build
#   make install PREFIX=dir
#   make clean

SHELL = /bin/sh

CCV1 = ccv1
# prs (01/26/83): the passes of v1 with the popt of v1r
CCV1P = ccv1p
CCV1L = ccv1l
CAS = cas
LD = ld
CFLAGS = -O -I../../head/oldv7
PREFIX = /
STRIP = strip
LIBC_V4 = ../../lib/libc-v4.a
LIBC_V9 = ../../lib/libc-v9.a
LIBPW = ../../lib/libPW/build/nonseg/libPW.a
LIBPW_V1 = ../../lib/libPW-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
SUBDIRS = help.d

all: what admin bdiff comb delta get help prs rmchg unget val
	for d in $(SUBDIRS) ; do cd $$d ; $(MAKE) all ; cd .. ; done

what: crt0-what.o what.o $(LIBC_V4)
	$(LD) -e start -o $@ crt0-what.o what.o $(LIBPW) $(LIBC_V4)

crt0-what.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh what > $@

crt0-what.o: crt0-what.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-what.s; fi

admin: crt0-admin.o admin.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-admin.o admin.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-admin.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh admin > $@

crt0-admin.o: crt0-admin.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-admin.s; fi

admin.o: src/admin.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/admin.c

bdiff: crt0-bdiff.o bdiff.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-bdiff.o bdiff.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-bdiff.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh bdiff > $@

crt0-bdiff.o: crt0-bdiff.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-bdiff.s; fi

bdiff.o: src/bdiff.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/bdiff.c

comb: crt0-comb.o comb.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-comb.o comb.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-comb.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh comb > $@

crt0-comb.o: crt0-comb.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-comb.s; fi

comb.o: src/comb.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/comb.c

delta: crt0-delta.o delta.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-delta.o delta.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-delta.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh delta > $@

crt0-delta.o: crt0-delta.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-delta.s; fi

delta.o: src/delta.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/delta.c

get: crt0-get.o get.o lib/comobj.a $(LIBC_V9)
	$(LD) -e start -o $@ crt0-get.o get.o lib/comobj.a $(LIBPW) $(LIBC_V9)

crt0-get.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh get > $@

crt0-get.o: crt0-get.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-get.s; fi

get.o: src/get.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/get.c

help: crt0-help.o help.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-help.o help.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-help.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh help > $@

crt0-help.o: crt0-help.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-help.s; fi

help.o: src/help.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/help.c

prs: crt0-prs.o prs.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-prs.o prs.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-prs.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh prs > $@

crt0-prs.o: crt0-prs.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-prs.s; fi

prs.o: src/prs.c hdr/defines.h hdr/had.h
	$(CCV1P) $(CFLAGS) -I../../head -c src/prs.c

rmchg: crt0-rmchg.o rmchg.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-rmchg.o rmchg.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-rmchg.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh rmchg > $@

crt0-rmchg.o: crt0-rmchg.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-rmchg.s; fi

rmchg.o: src/rmchg.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/rmchg.c

unget: crt0-unget.o unget.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-unget.o unget.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-unget.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh unget > $@

crt0-unget.o: crt0-unget.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-unget.s; fi

unget.o: src/unget.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/unget.c

val: crt0-val.o val.o lib/comobj.a $(LIBC_V4)
	$(LD) -e start -o $@ crt0-val.o val.o lib/comobj.a $(LIBPW_V1) $(LIBC_V4)

crt0-val.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh val > $@

crt0-val.o: crt0-val.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-val.s; fi

val.o: src/val.c hdr/defines.h hdr/had.h
	$(CCV1) $(CFLAGS) -I../../head -c src/val.c

lib/comobj.a: FORCE
	cd lib ; $(MAKE) CCV1=$(CCV1) CCV1L=$(CCV1L) comobj.a

FORCE:

# macros.h (src/head) declares Statbuf: the bss of the original has it
what.o: src/what.c
	$(CCV1) $(CFLAGS) -I../../head -c src/what.c

install: what admin bdiff comb delta get help prs rmchg unget val
	for d in $(SUBDIRS) ; do cd $$d ; $(MAKE) install PREFIX=$(PREFIX) ; cd .. ; done
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/what ; cp what $(PREFIX)/usr/bin/what ; $(STRIP) $(PREFIX)/usr/bin/what ; chmod 751 $(PREFIX)/usr/bin/what
	rm -f $(PREFIX)/usr/bin/sccsdiff ; cp src/sccsdiff $(PREFIX)/usr/bin/sccsdiff ; chmod 755 $(PREFIX)/usr/bin/sccsdiff
	rm -f $(PREFIX)/usr/bin/admin ; cp admin $(PREFIX)/usr/bin/admin ; $(STRIP) $(PREFIX)/usr/bin/admin ; chmod 751 $(PREFIX)/usr/bin/admin
	rm -f $(PREFIX)/usr/bin/bdiff ; cp bdiff $(PREFIX)/usr/bin/bdiff ; $(STRIP) $(PREFIX)/usr/bin/bdiff ; chmod 751 $(PREFIX)/usr/bin/bdiff
	rm -f $(PREFIX)/usr/bin/comb ; cp comb $(PREFIX)/usr/bin/comb ; $(STRIP) $(PREFIX)/usr/bin/comb ; chmod 751 $(PREFIX)/usr/bin/comb
	rm -f $(PREFIX)/usr/bin/delta ; cp delta $(PREFIX)/usr/bin/delta ; $(STRIP) $(PREFIX)/usr/bin/delta ; chmod 751 $(PREFIX)/usr/bin/delta
	rm -f $(PREFIX)/usr/bin/get ; cp get $(PREFIX)/usr/bin/get ; $(STRIP) $(PREFIX)/usr/bin/get ; chmod 751 $(PREFIX)/usr/bin/get
	rm -f $(PREFIX)/usr/bin/help ; cp help $(PREFIX)/usr/bin/help ; $(STRIP) $(PREFIX)/usr/bin/help ; chmod 751 $(PREFIX)/usr/bin/help
	rm -f $(PREFIX)/usr/bin/prs ; cp prs $(PREFIX)/usr/bin/prs ; $(STRIP) $(PREFIX)/usr/bin/prs ; chmod 751 $(PREFIX)/usr/bin/prs
	rm -f $(PREFIX)/usr/bin/rmchg ; cp rmchg $(PREFIX)/usr/bin/rmchg ; $(STRIP) $(PREFIX)/usr/bin/rmchg ; chmod 751 $(PREFIX)/usr/bin/rmchg
	rm -f $(PREFIX)/usr/bin/cdc ; ln $(PREFIX)/usr/bin/rmchg $(PREFIX)/usr/bin/cdc
	rm -f $(PREFIX)/usr/bin/rmdel ; ln $(PREFIX)/usr/bin/rmchg $(PREFIX)/usr/bin/rmdel
	rm -f $(PREFIX)/usr/bin/unget ; cp unget $(PREFIX)/usr/bin/unget ; $(STRIP) $(PREFIX)/usr/bin/unget ; chmod 751 $(PREFIX)/usr/bin/unget
	rm -f $(PREFIX)/usr/bin/sact ; ln $(PREFIX)/usr/bin/unget $(PREFIX)/usr/bin/sact
	rm -f $(PREFIX)/usr/bin/val ; cp val $(PREFIX)/usr/bin/val ; $(STRIP) $(PREFIX)/usr/bin/val ; chmod 751 $(PREFIX)/usr/bin/val

clean:
	for d in $(SUBDIRS) ; do cd $$d ; $(MAKE) clean ; cd .. ; done
	cd lib ; $(MAKE) clean
	rm -f what what.o crt0-what.s crt0-what.o
	for p in admin bdiff comb delta get help prs rmchg unget val ; do rm -f $$p $$p.o crt0-$$p.s crt0-$$p.o ; done

.PHONY: all install clean FORCE

# the library of /lib is not made here (make shipped)
/lib/libc.a:

# ex: ex/vi 2.13 (Berkeley, from the Plexus tree cmd/plx/ex) with the edits of WEGA (compare/ex/findings.json); ex_subr.c has
# "File not found" for the error number 2, as the WEGA root has it.
#
# The build follows vi.mk of Plexus, with WEGA's step between the compiler and cas (shrink.sh: the jp stub tables and the @fp
# operands). For each source, in the order of the objects: mkstr takes the strings of the error messages out (into
# ex2.13strings, made first over all sources, so the offsets are those of one run in this order), the preprocessed source
# goes through xstr (the shared strings, collected in the file strings, in this order), the compiler writes x.s, shrink.sh
# changes it, the old cas makes the object (ccv0a -c x.s: the driver runs /lib/old/cas, D17 of host/OLDCC.md; the call and
# jump forms of /bin/ex need it). The compiler is v0a (ccv0a: v0 with OLD_D3AW, host/OLDCC.md); the libraries
# linked in (libc-v11.a, libtermlib-v1.a) are of v0 (ccv0). Then xstr writes xs.c with the strings (strings.o). mkstr (../mkstr.c) and xstr
# (../xstr.c) are programs of the WEGA system that make runs itself: RUN is "wrun" under the emulator, empty on WEGA.
# printf.c is WEGA's printf (printf and doprnt of the libc of the time printing by putchar), not pprintf.c of Plexus.
#
# ex2.13preserve: expreserve.c of Plexus with the WEGA sccsid; ccv0p without -O (the original has the frames and jumps of
# codgen alone), the old cas, libc-v11.
#
#   make                       ex, ex2.13strings and ex2.13preserve
#   make install PREFIX=dir    install dir/bin/ex (links edit, vi, view), dir/lib/ex2.13strings, dir/usr/lib/ex2.13preserve

SHELL = /bin/sh

CC = cc
CCV0 = ccv0
CCV0A = ccv0a
CCV0P = ccv0p
PLZ = -:a-H
LD = ld
PREFIX = /
STRIP = strip
VERSION = 2.13
OPTIONS = -DZCMD -DZZCMD -DRDONLY -DWRAPMGN -DOPENCODE -DLISPCODE -DTAGSCODE -DCRNL -DSOFTTABS -DCHDIR -DBEEHIVE -DUCVISUAL
CFLAGS = -O
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o, /lib/scrt0.o), copied by
# the cp of the guest ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =
TERMLIB = ../../lib/libtermlib-v1.a
LIBC_V11 = ../../lib/libc-v11.a
LIBC_V18 = ../../lib/libc-v18.a
OLDV7 = -I../../head/oldv7
SRCS = ex ex_addr ex_cmds ex_cmds2 ex_cmdsub ex_data ex_get ex_io ex_put ex_re ex_set ex_subr ex_temp ex_tty ex_unix ex_v ex_vadj ex_vget \
	ex_vmain ex_voper ex_vops ex_vops2 ex_vops3 ex_vput ex_vwind printf
CFILES = ex.c ex_addr.c ex_cmds.c ex_cmds2.c ex_cmdsub.c ex_data.c ex_get.c ex_io.c ex_put.c ex_re.c ex_set.c ex_subr.c \
	ex_temp.c ex_tty.c ex_unix.c ex_v.c ex_vadj.c ex_vget.c ex_vmain.c ex_voper.c ex_vops.c ex_vops2.c ex_vops3.c ex_vput.c ex_vwind.c printf.c
HFILES = ex.h ex_argv.h ex_re.h ex_temp.h ex_tty.h ex_tune.h ex_vars.h ex_vis.h

all: ex ex$(VERSION)strings ex$(VERSION)preserve ex$(VERSION)recover

mkstr: ../mkstr.c
	$(CC) -O $(SHIP) -o mkstr ../mkstr.c

# xstr: the tool of this build (its output counts, not its bytes); /usr/bin/xstr is built in ../Makefile (ccv0p)
xstr: ../xstr.c
	$(CCV0A) -O $(SHIP) -o xstr ../xstr.c

ex$(VERSION)strings: mkstr $(CFILES)
	rm -f ex$(VERSION)strings
	for f in $(SRCS) ; do $(RUN) ./mkstr - ex$(VERSION)strings x $$f.c || exit 1 ; done
	rm -f xex.c xex_addr.c xex_cmds.c xex_cmds2.c xex_cmdsub.c xex_data.c xex_get.c xex_io.c xex_put.c xex_re.c xex_set.c xex_subr.c xex_temp.c xex_tty.c xex_unix.c xex_v.c xex_vadj.c xex_vget.c xex_vmain.c xex_voper.c xex_vops.c xex_vops2.c xex_vops3.c xex_vput.c xex_vwind.c xprintf.c

# all objects in one run: xstr numbers the strings in the order it sees them
objs: mkstr xstr ex$(VERSION)strings shrink.sh $(CFILES) $(HFILES)
	rm -f strings
	for f in $(SRCS) ; do \
		$(RUN) ./mkstr - ex$(VERSION)strings x $$f.c || exit 1 ; \
		$(CCV0) -E $(CFLAGS) $(OPTIONS) x$$f.c | $(RUN) ./xstr -c - || exit 1 ; \
		$(CCV0A) -S $(CFLAGS) $(OPTIONS) x.c || exit 1 ; \
		sh shrink.sh x.s ; \
		$(CCV0A) -c x.s && mv x.o $$f.o || exit 1 ; \
		rm -f x$$f.c x.c x.s ; \
	done
	$(RUN) ./xstr
	$(CCV0A) $(SHIP) -S xs.c
	$(CCV0A) -c xs.s && mv xs.o strings.o
	rm -f xs.c xs.s
	touch objs

crt0-ex.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh ex > $@

crt0-ex.o: crt0-ex.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CCV0A) -c crt0-ex.s; fi

exbss.o: exbss.c
	$(CCV0A) $(SHIP) -c exbss.c

ex: objs crt0-ex.o exbss.o $(TERMLIB) $(LIBC_V11)
	$(LD) -i -e start -o $@ crt0-ex.o exbss.o ex.o ex_addr.o ex_cmds.o ex_cmds2.o ex_cmdsub.o ex_data.o ex_get.o ex_io.o ex_put.o ex_re.o \
		ex_set.o ex_subr.o ex_temp.o ex_tty.o ex_unix.o ex_v.o ex_vadj.o ex_vget.o ex_vmain.o ex_voper.o ex_vops.o ex_vops2.o \
		ex_vops3.o ex_vput.o ex_vwind.o printf.o strings.o $(TERMLIB) $(LIBC_V11)

# the libraries of the tree are not made here (make shipped: /lib/libc.a, /usr/lib/libtermlib.a)
/lib/libc.a /usr/lib/libtermlib.a:

ex$(VERSION)preserve: crt0-expre.o expreserve.o $(LIBC_V11)
	$(LD) -e start -o $@ crt0-expre.o expreserve.o $(LIBC_V11)

expreserve.o: expreserve.c
	$(CCV0P) $(SHIP) $(OLDV7) -S expreserve.c
	$(CCV0P) -c expreserve.s ; rm -f expreserve.s

crt0-expre.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh ex$(VERSION)preserve > $@

crt0-expre.o: crt0-expre.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CCV0) -c crt0-expre.s; fi

# ex2.13recover: exrecover.c of Plexus with the WEGA sccsid, ccv0p -O (nearest, host/increments/168-usr-lib.md), libc-v18
ex$(VERSION)recover: crt0-exrec.o exrecbss.o exrecover.o $(LIBC_V18)
	$(LD) -e start -o $@ crt0-exrec.o exrecbss.o exrecover.o $(LIBC_V18)

exrecbss.o: exrecbss.c
	$(CCV0A) $(SHIP) -c exrecbss.c

exrecover.o: exrecover.c
	$(CCV0P) -O $(SHIP) $(OLDV7) -S exrecover.c
	$(CCV0P) $(PLZ) -c exrecover.s ; rm -f exrecover.s

crt0-exrec.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh ex$(VERSION)recover > $@

crt0-exrec.o: crt0-exrec.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CCV0P) -c crt0-exrec.s; fi

install: ex ex$(VERSION)strings ex$(VERSION)preserve ex$(VERSION)recover
	sh ../../mkdirs.sh $(PREFIX)/bin $(PREFIX)/lib
	cp ex $(PREFIX)/bin/ex ; $(STRIP) $(PREFIX)/bin/ex
	rm -f $(PREFIX)/bin/edit $(PREFIX)/bin/vi $(PREFIX)/bin/view
	ln $(PREFIX)/bin/ex $(PREFIX)/bin/edit ; ln $(PREFIX)/bin/ex $(PREFIX)/bin/vi ; ln $(PREFIX)/bin/ex $(PREFIX)/bin/view
	cp ex$(VERSION)strings $(PREFIX)/lib/ex$(VERSION)strings ; chmod 644 $(PREFIX)/lib/ex$(VERSION)strings
	sh ../../mkdirs.sh $(PREFIX)/usr/lib
	cp ex$(VERSION)preserve $(PREFIX)/usr/lib/ex$(VERSION)preserve ; $(STRIP) $(PREFIX)/usr/lib/ex$(VERSION)preserve ; chmod 751 $(PREFIX)/usr/lib/ex$(VERSION)preserve
	cp ex$(VERSION)recover $(PREFIX)/usr/lib/ex$(VERSION)recover ; $(STRIP) $(PREFIX)/usr/lib/ex$(VERSION)recover ; chmod 751 $(PREFIX)/usr/lib/ex$(VERSION)recover

clean:
	rm -f mkstr xstr ex ex$(VERSION)strings x.c xex.c xex_addr.c xex_cmds.c xex_cmds2.c xex_cmdsub.c xex_data.c xex_get.c xex_io.c xex_put.c xex_re.c xex_set.c xex_subr.c xex_temp.c xex_tty.c xex_unix.c xex_v.c xex_vadj.c xex_vget.c xex_vmain.c xex_voper.c xex_vops.c xex_vops2.c xex_vops3.c xex_vput.c xex_vwind.c xprintf.c x.s xs.c xs.s strings objs crt0-ex.o crt0-expre.o crt0-exrec.o ex.o ex_addr.o ex_cmds.o ex_cmds2.o ex_cmdsub.o ex_data.o ex_get.o ex_io.o ex_put.o ex_re.o ex_set.o ex_subr.o ex_temp.o ex_tty.o ex_unix.o ex_v.o ex_vadj.o ex_vget.o ex_vmain.o ex_voper.o ex_vops.o ex_vops2.o ex_vops3.o ex_vput.o ex_vwind.o exbss.o expreserve.o exrecbss.o exrecover.o printf.o strings.o crt0-ex.s ex$(VERSION)preserve crt0-expre.s expreserve.s ex$(VERSION)recover crt0-exrec.s exrecover.s

.PHONY: all install clean

# lint: the libraries of lint (usr/lib/llib-*). llib-lc, llib-lm and llib-port are the files of the WEGA root. llib-lc.ln and llib-port.ln
# are made the way System III's lint.mk makes them: cpp -C llib-lc | lint1 -vx >llib-lc.ln, cpp -C llib-port | lint1 -vxp >llib-port.ln
# (cpp and lint1 are those of the WEGA root, run by make: RUN is "wrun" under the emulator, empty on WEGA; they are not built here yet).
#
# The .ln files hold the line numbers of the declarations in the headers they include, and a number for every struct, and the headers of the
# WEGA root were reformatted after the libraries were made (a blank line after the comment on the first line, blank lines and a line of its
# own for the { of a struct). Found by trying the layouts until the files came out byte-identical (the layouts are made from ../../head here,
# in include/):
#   blank second line taken out:                grp.h nlist.h pwd.h sgtty.h s.out.h stdio.h sys/lockblk.h sys/stat.h time.h
#   all blank lines out and { joined to its line: sys/timeb.h sys/utsname.h
#   first line (the comment) out:               sys/times.h
# llib-lc of the root has the comment and /*LINTLIBRARY*/ in one line, the library was made with two lines (the line numbers).
#
# lint1 (05/83): System III's mip (trees.c, pftn.c, scan.c, comm1.c with common, messages.c, optim.c, xdefs.c, cgram.y by
# yacc), lerror.c, msgbuf.c, lint.c (System III's own sccs string of lint.c out), with the WEGA sccsids, ccv1p (the popt without OLD_D20:
# chkstr with the three return( 1 ) of System III) with the flags of
# lint.mk, libc-v9; exact with OLD_D3N of codgen v1 (opact).
# lint2 (05/83): System III's lpass2.c, lerror2.c, msgbuf2.c, mip/messages.c (headers lpass2.h, lerror.h, lmanifest,
# mip/manifest, mip/messages.h unchanged) with the WEGA sccsids, ccv1p with the flags of lint.mk, libc-v9; byte-identical
# (chkcompat as in System III: OLD_D80 of v1, compare/lint2/findings.json).
#
#   make                       lint1, lint2 and the .ln files
#   make install PREFIX=dir    install below dir/usr/lib

SHELL = /bin/sh

PREFIX = /
HEAD = ../../head
CCV1P = ccv1p
CAS = cas
LD = ld
STRIP = strip
CFLAGS = -O
OLDV7 = -I../../head/oldv7
LINTFLAGS = -DLINT -Imip -I. -DBUG4
LIBC_V9 = ../../lib/libc-v9.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =
OFILES1 = trees.o pftn.o scan.o comm1.o messages.o optim.o xdefs.o cgram.o lerror.o msgbuf.o lint.o
OFILES2 = lpass2.o lerror2.o messages.o msgbuf2.o
YACC = yacc
MFILES = macdefs mip/manifest mip/mfile1
# the headers of the .ln files: the layouts of include/ (made from ../../head); make shipped: empty, the headers of /usr/include
LINTINC = -I../include
LIBS = llib-lc llib-lc.ln llib-lm llib-port llib-port.ln
B2 = grp.h nlist.h pwd.h sgtty.h s.out.h stdio.h sys/lockblk.h sys/stat.h time.h
NBJ = sys/timeb.h sys/utsname.h
all: lint1 lint2 llib-lc.ln llib-port.ln

lint1: crt0-lint1.o $(OFILES1) $(LIBC_V9)
	$(LD) -i -e start -o $@ crt0-lint1.o $(OFILES1) $(LIBC_V9)

trees.o: mip/trees.c mip/messages.h $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/trees.c
pftn.o: mip/pftn.c mip/messages.h $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/pftn.c
scan.o: mip/scan.c mip/messages.h $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/scan.c
comm1.o: mip/comm1.c mip/common $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/comm1.c
optim.o: mip/optim.c $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/optim.c
xdefs.o: mip/xdefs.c $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/xdefs.c
cgram.c: mip/cgram.y
	$(YACC) mip/cgram.y ; mv y.tab.c cgram.c
cgram.o: cgram.c mip/messages.h $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c cgram.c
lerror.o: lerror.c lerror.h mip/messages.h
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c lerror.c
msgbuf.o: msgbuf.c lerror.h mip/messages.h
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c msgbuf.c
lint.o: lint.c lerror.h lmanifest mip/messages.h $(MFILES)
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c lint.c

crt0-lint1.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh lint1 > $@

crt0-lint1.o: crt0-lint1.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-lint1.s; fi

lint2: crt0-lint2.o $(OFILES2) $(LIBC_V9)
	$(LD) -i -e start -o $@ crt0-lint2.o $(OFILES2) $(LIBC_V9)

lpass2.o: lpass2.c lerror.h lmanifest lpass2.h mip/manifest
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c lpass2.c
lerror2.o: lerror2.c lerror.h lmanifest lpass2.h mip/manifest mip/messages.h
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c lerror2.c
messages.o: mip/messages.c mip/messages.h
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c mip/messages.c
msgbuf2.o: msgbuf2.c lerror.h
	$(CCV1P) $(CFLAGS) $(LINTFLAGS) $(OLDV7) -c msgbuf2.c

crt0-lint2.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh lint2 > $@

crt0-lint2.o: crt0-lint2.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0-lint2.s; fi

# make shipped: the library of the guest
/lib/libc.a:

# one rule with one target (a rule with several targets would run its commands once for each of them under make -j)
headers: $(HEAD)/stdio.h
	sh ../../mkdirs.sh include/sys
	for f in $(B2) ; do sed '2{/^$$/d;}' $(HEAD)/$$f > include/$$f ; done
	for f in $(NBJ) ; do awk '/^$$/ {next} $$0 == "{" && have { printf "%s{\n", prev; have = 0; next } have { print prev } { prev = $$0; have = 1 } END { if (have) print prev }' $(HEAD)/$$f > include/$$f ; done
	sed '1d' $(HEAD)/sys/times.h > include/sys/times.h
	touch headers

llib-lc.ln: llib-lc headers
	sh ../../mkdirs.sh ln
	( echo '/* 2.2. */' ; echo '	/*LINTLIBRARY*/' ; sed '1d' llib-lc ) > ln/llib-lc
	cd ln ; $(RUN) /lib/cpp -C $(LINTINC) llib-lc | $(RUN) /usr/lib/lint1 -vx -H../hlint > ../llib-lc.ln
	rm -f hlint

# after llib-lc.ln: both rules use and remove the file hlint of lint1 (in parallel one removes it while the other reads it)
llib-port.ln: llib-port headers llib-lc.ln
	sh ../../mkdirs.sh ln
	cp llib-port ln/llib-port
	cd ln ; $(RUN) /lib/cpp -C $(LINTINC) llib-port | $(RUN) /usr/lib/lint1 -vxp -H../hlint > ../llib-port.ln
	rm -f hlint

install: all
	sh ../../mkdirs.sh $(PREFIX)/usr/lib
	for f in $(LIBS) ; do cp $$f $(PREFIX)/usr/lib/$$f ; chmod 644 $(PREFIX)/usr/lib/$$f ; done
	cp lint1 $(PREFIX)/usr/lib/lint1 ; $(STRIP) $(PREFIX)/usr/lib/lint1 ; chmod 755 $(PREFIX)/usr/lib/lint1
	cp lint2 $(PREFIX)/usr/lib/lint2 ; $(STRIP) $(PREFIX)/usr/lib/lint2 ; chmod 755 $(PREFIX)/usr/lib/lint2

clean:
	rm -rf include ln hlint headers llib-lc.ln llib-port.ln lint1 lint2 cgram.o comm1.o crt0-lint1.o crt0-lint2.o lerror.o lerror2.o lint.o lpass2.o messages.o msgbuf.o msgbuf2.o optim.o pftn.o scan.o trees.o xdefs.o crt0-lint1.s crt0-lint2.s cgram.c y.tab.c

.PHONY: all install clean

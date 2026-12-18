# plz/sys: /usr/bin/plzsys, the PLZ/SYS compiler of Zilog (plzsys 4.2, 820422): source to Z code (increment 170, step 4.1).
# The modules are those of its SCCS lines, in the order of the link: the start-up of the Zilog programs (crt0.list: kind
# zilog), Main.asm.s, the code generation (GEN), the tables, the files, the scanner (UTIL), the declarations (PARD), the
# statements and expressions (PARP), libc-v19.a. Zilog joined each group with ld -r first, which rounded its code up to a
# multiple of 256 bytes; the ld of WEGA does not round there, so pad.s gives the zero bytes behind each group (README.md).
#
#   make                       build build/plzsys
#   make install PREFIX=dir    install below dir/usr/bin (mode 751, stripped)
#   make clean

SHELL = /bin/sh

PLZDRV = plz
# SHIP: -DSHIPPED in make shipped of src/cmd (the bugs of the original fixed; plz runs cpp)
SHIP =
AS = as
CAS = cas
LD = ld
STRIP = strip
PREFIX = /
LIBC = ../../../../lib/libc-v19.a
CRT = ../../../../lib/libc/nonseg/crt

GEN = P.GEND1.o P.GEND2.o P.GENP0.o P.GENP1.o P.GENP2.o P.GENP3.o P.GENP4.o P.GENP5.o P.GENP6.o
UTIL = P.ERRU.o P.firstmod.o P.FLAGS.8K.o P.HASHLOOK.o P.inoutu.o P.INOUTZ.o P.LASTMOD.o P.mainu.o P.OBJTAB.o \
	P.OBJTABZ.o P.OTDUMP.o P.PTR.WORD.o P.scan.o P.SCANZ.o P.TRACEU.o P.VERSIONU.o PLZ.IO.N.o Driver.o io.asm.o
PARD = P.PARD1.o P.PARD2.o P.PARD3.o P.PARD4.o P.PARD5.o P.PARD6.o P.PARD7.o
PARP = P.PARP1.o P.PARP2.o P.PARP3.o P.PARP4.o P.PARP5.o

all: build/plzsys

build/plzsys: FORCE
	test -d build || mkdir build ; cd build ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) SHIP="$(SHIP)" -f ../Makefile plzsys

install: all
	-mkdir $(PREFIX)/usr
	-mkdir $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/plzsys ; cp build/plzsys $(PREFIX)/usr/bin/plzsys ; $(STRIP) $(PREFIX)/usr/bin/plzsys ; chmod 751 $(PREFIX)/usr/bin/plzsys

clean:
	rm -rf build

##################
# targets in build/
##################

plzsys: crt0-plzsys.o Main.asm.o $(GEN) pad204.o $(UTIL) pad46.o $(PARD) pad20.o $(PARP) pad54.o $(LIBC)
	$(LD) -X -i -e start -o $@ crt0-plzsys.o Main.asm.o $(GEN) pad204.o $(UTIL) pad46.o $(PARD) pad20.o $(PARP) pad54.o $(LIBC)

crt0-plzsys.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh plzsys > $@

crt0-plzsys.o: crt0-plzsys.s
	$(CAS) -u -o $@ crt0-plzsys.s

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

# PLZ/SYS: plz names the object after the path of the source (plz -c ../x.p writes ../x.o), so it runs on a copy here
P.GEND1.o: ../P.GEND1.p
	cp ../P.GEND1.p . ; $(PLZDRV) $(SHIP) -c P.GEND1.p
P.GEND2.o: ../P.GEND2.p
	cp ../P.GEND2.p . ; $(PLZDRV) $(SHIP) -c P.GEND2.p
P.GENP0.o: ../P.GENP0.p
	cp ../P.GENP0.p . ; $(PLZDRV) $(SHIP) -c P.GENP0.p
P.GENP1.o: ../P.GENP1.p
	cp ../P.GENP1.p . ; $(PLZDRV) $(SHIP) -c P.GENP1.p
P.GENP2.o: ../P.GENP2.p
	cp ../P.GENP2.p . ; $(PLZDRV) $(SHIP) -c P.GENP2.p
P.GENP3.o: ../P.GENP3.p
	cp ../P.GENP3.p . ; $(PLZDRV) $(SHIP) -c P.GENP3.p
P.GENP4.o: ../P.GENP4.p
	cp ../P.GENP4.p . ; $(PLZDRV) $(SHIP) -c P.GENP4.p
P.GENP5.o: ../P.GENP5.p
	cp ../P.GENP5.p . ; $(PLZDRV) $(SHIP) -c P.GENP5.p
P.GENP6.o: ../P.GENP6.p
	cp ../P.GENP6.p . ; $(PLZDRV) $(SHIP) -c P.GENP6.p
P.ERRU.o: ../P.ERRU.p
	cp ../P.ERRU.p . ; $(PLZDRV) $(SHIP) -c P.ERRU.p
P.firstmod.o: ../P.firstmod.p
	cp ../P.firstmod.p . ; $(PLZDRV) $(SHIP) -c P.firstmod.p
P.FLAGS.8K.o: ../P.FLAGS.8K.p
	cp ../P.FLAGS.8K.p . ; $(PLZDRV) $(SHIP) -c P.FLAGS.8K.p
P.HASHLOOK.o: ../P.HASHLOOK.p
	cp ../P.HASHLOOK.p . ; $(PLZDRV) $(SHIP) -c P.HASHLOOK.p
P.inoutu.o: ../P.inoutu.p
	cp ../P.inoutu.p . ; $(PLZDRV) $(SHIP) -c P.inoutu.p
P.INOUTZ.o: ../P.INOUTZ.p
	cp ../P.INOUTZ.p . ; $(PLZDRV) $(SHIP) -c P.INOUTZ.p
P.LASTMOD.o: ../P.LASTMOD.p
	cp ../P.LASTMOD.p . ; $(PLZDRV) $(SHIP) -c P.LASTMOD.p
P.mainu.o: ../P.mainu.p
	cp ../P.mainu.p . ; $(PLZDRV) $(SHIP) -c P.mainu.p
P.OBJTAB.o: ../P.OBJTAB.p
	cp ../P.OBJTAB.p . ; $(PLZDRV) $(SHIP) -c P.OBJTAB.p
P.OBJTABZ.o: ../P.OBJTABZ.p
	cp ../P.OBJTABZ.p . ; $(PLZDRV) $(SHIP) -c P.OBJTABZ.p
P.OTDUMP.o: ../P.OTDUMP.p
	cp ../P.OTDUMP.p . ; $(PLZDRV) $(SHIP) -c P.OTDUMP.p
P.PTR.WORD.o: ../P.PTR.WORD.p
	cp ../P.PTR.WORD.p . ; $(PLZDRV) $(SHIP) -c P.PTR.WORD.p
P.scan.o: ../P.scan.p
	cp ../P.scan.p . ; $(PLZDRV) $(SHIP) -c P.scan.p
P.SCANZ.o: ../P.SCANZ.p
	cp ../P.SCANZ.p . ; $(PLZDRV) $(SHIP) -c P.SCANZ.p
P.TRACEU.o: ../P.TRACEU.p
	cp ../P.TRACEU.p . ; $(PLZDRV) $(SHIP) -c P.TRACEU.p
P.VERSIONU.o: ../P.VERSIONU.p
	cp ../P.VERSIONU.p . ; $(PLZDRV) $(SHIP) -c P.VERSIONU.p
PLZ.IO.N.o: ../PLZ.IO.N.p
	cp ../PLZ.IO.N.p . ; $(PLZDRV) $(SHIP) -c PLZ.IO.N.p
Driver.o: ../Driver.p
	cp ../Driver.p . ; $(PLZDRV) $(SHIP) -c Driver.p
P.PARD1.o: ../P.PARD1.p
	cp ../P.PARD1.p . ; $(PLZDRV) $(SHIP) -c P.PARD1.p
P.PARD2.o: ../P.PARD2.p
	cp ../P.PARD2.p . ; $(PLZDRV) $(SHIP) -c P.PARD2.p
P.PARD3.o: ../P.PARD3.p
	cp ../P.PARD3.p . ; $(PLZDRV) $(SHIP) -c P.PARD3.p
P.PARD4.o: ../P.PARD4.p
	cp ../P.PARD4.p . ; $(PLZDRV) $(SHIP) -c P.PARD4.p
P.PARD5.o: ../P.PARD5.p
	cp ../P.PARD5.p . ; $(PLZDRV) $(SHIP) -c P.PARD5.p
P.PARD6.o: ../P.PARD6.p
	cp ../P.PARD6.p . ; $(PLZDRV) $(SHIP) -c P.PARD6.p
P.PARD7.o: ../P.PARD7.p
	cp ../P.PARD7.p . ; $(PLZDRV) $(SHIP) -c P.PARD7.p
P.PARP1.o: ../P.PARP1.p
	cp ../P.PARP1.p . ; $(PLZDRV) $(SHIP) -c P.PARP1.p
P.PARP2.o: ../P.PARP2.p
	cp ../P.PARP2.p . ; $(PLZDRV) $(SHIP) -c P.PARP2.p
P.PARP3.o: ../P.PARP3.p
	cp ../P.PARP3.p . ; $(PLZDRV) $(SHIP) -c P.PARP3.p
P.PARP4.o: ../P.PARP4.p
	cp ../P.PARP4.p . ; $(PLZDRV) $(SHIP) -c P.PARP4.p
P.PARP5.o: ../P.PARP5.p
	cp ../P.PARP5.p . ; $(PLZDRV) $(SHIP) -c P.PARP5.p

# PLZ/ASM
Main.asm.o: ../Main.asm.s
	$(RUN) /lib/cpp -P $(SHIP) ../Main.asm.s Main.asm.s && $(AS) -u -o Main.asm.o Main.asm.s
io.asm.o: ../io.asm.s
	$(RUN) /lib/cpp -P $(SHIP) ../io.asm.s io.asm.s && $(AS) -u -o io.asm.o io.asm.s

# the zero bytes behind the groups
pad204.o: ../pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=204 ../pad.s pad204.s && $(AS) -u -o pad204.o pad204.s
pad46.o: ../pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=46 ../pad.s pad46.s && $(AS) -u -o pad46.o pad46.s
pad20.o: ../pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=20 ../pad.s pad20.s && $(AS) -u -o pad20.o pad20.s
pad54.o: ../pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=54 ../pad.s pad54.s && $(AS) -u -o pad54.o pad54.s

FORCE:

.PHONY: all install clean FORCE

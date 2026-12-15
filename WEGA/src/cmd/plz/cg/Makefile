# plz/cg: /usr/bin/plzcg, the code generator of PLZ/SYS (Z code to s.out), and its error messages /usr/lib/plzcg.errs
# (the file of the WEGA root); increment 170, step 4.2. The modules are those of its SCCS lines, in the order of the
# link: the start-up of the Zilog programs (crt0.list: kind zilog), the resident part (ovrlay1.s ... io.asm.s) with the
# overlay loader scgov.c (ccv0z without -O), libc-v20.a, then END.RES.p and the overlay of pass 1 (Dummy.p ...
# END.OVL.p). ld -i (separate I and D) with the bss at 0xa600 (-bb 0xa600: behind the data of the overlays).
#
#   make                       build build/plzcg
#   make install PREFIX=dir    install below dir/usr/bin (mode 751, stripped) and dir/usr/lib (plzcg.errs: 644)
#   make clean

PLZDRV = plz
# BSS: the start of the bss, behind the data of the overlays (END.OVL.p)
BSS = 0xa600
# SHIP: -DSHIPPED in make shipped of src/cmd (the bugs of the original fixed; plz runs cpp)
SHIP =
AS = as
CC = ccv0z
CFLAGS =
CAS = cas
LD = ld
STRIP = strip
PREFIX = /
LIBC = ../../../../lib/libc-v20.a
CRT = ../../../../lib/libc/nonseg/crt

RES1 = ovrlay1.o scgov.o AddrMath.o CloseFiles.o DateCode.o Driver.u.o Flags.o IO.Level1.o IO.Level2.o IO.Level3.o \
	ssmain.o Main.s8k.o MemManager.o
RES2 = PLZ.IO.N.o sysinter.o io.asm.o
OVL1 = Dummy.o OpenFiles.o ProcDatSec.o ProcHeader.o ProcessPET.o DataPad.o END.OVL.o

all: build/plzcg

build/plzcg: FORCE
	test -d build || mkdir build ; cd build ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) SHIP="$(SHIP)" BSS=$(BSS) -f ../Makefile plzcg

install: all
	-mkdir $(PREFIX)/usr
	-mkdir $(PREFIX)/usr/bin
	-mkdir $(PREFIX)/usr/lib
	rm -f $(PREFIX)/usr/bin/plzcg ; cp build/plzcg $(PREFIX)/usr/bin/plzcg ; $(STRIP) $(PREFIX)/usr/bin/plzcg ; chmod 751 $(PREFIX)/usr/bin/plzcg
	rm -f $(PREFIX)/usr/lib/plzcg.errs ; cp plzcg.errs $(PREFIX)/usr/lib/plzcg.errs ; chmod 644 $(PREFIX)/usr/lib/plzcg.errs

clean:
	rm -rf build

##################
# targets in build/
##################

plzcg: crt0-plzcg.o $(RES1) moan.unix.o $(RES2) pad2.o $(LIBC) END.RES.o $(OVL1)
	$(LD) -X -i -e start -bb $(BSS) -o $@ crt0-plzcg.o $(RES1) moan.unix.o $(RES2) pad2.o $(LIBC) END.RES.o $(OVL1)

crt0-plzcg.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh plzcg > $@

crt0-plzcg.o: crt0-plzcg.s
	$(CAS) -u -o $@ crt0-plzcg.s

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

scgov.o: ../scgov.c
	cp ../scgov.c . ; $(CC) $(CFLAGS) -c scgov.c

# PLZ/SYS: plz names the object after the path of the source (plz -c ../x.p writes ../x.o), so it runs on a copy here
AddrMath.o: ../AddrMath.p
	cp ../AddrMath.p . ; $(PLZDRV) $(SHIP) -c AddrMath.p
CloseFiles.o: ../CloseFiles.p
	cp ../CloseFiles.p . ; $(PLZDRV) $(SHIP) -c CloseFiles.p
DateCode.o: ../DateCode.p
	cp ../DateCode.p . ; $(PLZDRV) $(SHIP) -c DateCode.p
Driver.u.o: ../Driver.u.p
	cp ../Driver.u.p . ; $(PLZDRV) $(SHIP) -c Driver.u.p
Flags.o: ../Flags.p
	cp ../Flags.p . ; $(PLZDRV) $(SHIP) -c Flags.p
IO.Level1.o: ../IO.Level1.p
	cp ../IO.Level1.p . ; $(PLZDRV) $(SHIP) -c IO.Level1.p
IO.Level2.o: ../IO.Level2.p
	cp ../IO.Level2.p . ; $(PLZDRV) $(SHIP) -c IO.Level2.p
IO.Level3.o: ../IO.Level3.p
	cp ../IO.Level3.p . ; $(PLZDRV) $(SHIP) -c IO.Level3.p
Main.s8k.o: ../Main.s8k.p
	cp ../Main.s8k.p . ; $(PLZDRV) $(SHIP) -c Main.s8k.p
MemManager.o: ../MemManager.p
	cp ../MemManager.p . ; $(PLZDRV) $(SHIP) -c MemManager.p
moan.unix.o: ../moan.unix.p
	cp ../moan.unix.p . ; $(PLZDRV) $(SHIP) -c moan.unix.p
PLZ.IO.N.o: ../PLZ.IO.N.p
	cp ../PLZ.IO.N.p . ; $(PLZDRV) $(SHIP) -c PLZ.IO.N.p
sysinter.o: ../sysinter.p
	cp ../sysinter.p . ; $(PLZDRV) $(SHIP) -c sysinter.p
END.RES.o: ../END.RES.p
	cp ../END.RES.p . ; $(PLZDRV) $(SHIP) -c END.RES.p
Dummy.o: ../Dummy.p
	cp ../Dummy.p . ; $(PLZDRV) $(SHIP) -c Dummy.p
OpenFiles.o: ../OpenFiles.p
	cp ../OpenFiles.p . ; $(PLZDRV) $(SHIP) -c OpenFiles.p
ProcDatSec.o: ../ProcDatSec.p
	cp ../ProcDatSec.p . ; $(PLZDRV) $(SHIP) -c ProcDatSec.p
ProcHeader.o: ../ProcHeader.p
	cp ../ProcHeader.p . ; $(PLZDRV) $(SHIP) -c ProcHeader.p
ProcessPET.o: ../ProcessPET.p
	cp ../ProcessPET.p . ; $(PLZDRV) $(SHIP) -c ProcessPET.p
DataPad.o: ../DataPad.p
	cp ../DataPad.p . ; $(PLZDRV) $(SHIP) -c DataPad.p
END.OVL.o: ../END.OVL.p
	cp ../END.OVL.p . ; $(PLZDRV) $(SHIP) -c END.OVL.p

# PLZ/ASM
ovrlay1.o: ../ovrlay1.s
	$(RUN) /lib/cpp -P $(SHIP) ../ovrlay1.s ovrlay1.s && $(AS) -u -o ovrlay1.o ovrlay1.s
ssmain.o: ../ssmain.s
	$(RUN) /lib/cpp -P $(SHIP) ../ssmain.s ssmain.s && $(AS) -u -o ssmain.o ssmain.s
io.asm.o: ../io.asm.s
	$(RUN) /lib/cpp -P $(SHIP) ../io.asm.s io.asm.s && $(AS) -u -o io.asm.o io.asm.s

# the zero bytes behind the resident modules
pad2.o: ../pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=2 ../pad.s pad2.s && $(AS) -u -o pad2.o pad2.s

FORCE:

.PHONY: all install clean FORCE

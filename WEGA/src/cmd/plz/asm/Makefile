# plz/asm: /bin/as, the PLZ/ASM assembler of Zilog (plzasm 1.6; increment 170, step 3.1). The modules in the order of
# the link: the start-up of the Zilog programs (crt0.list: kind zilog), start.s, the overlay loader asov.c (ccv0z without
# -O), libc-v20.a, the resident part (driver.p ... endres.s), the overlay of pass 1 (pass1.p ... ov1end.p); README.md.
# ld -i (separate I and D) with the bss at 0x6d00 (-bb 0x6d00: behind the data of the overlays of pass 2).
# The build differs from the original only by the two moves of a register to itself that the compiler of Zilog puts
# into overlay() of asov.c (step 5): the code behind asov.o is 4 bytes lower; pass 2 (/lib/as2, /lib/asz2) is a program
# of its own (execve), so this does not touch it.
#
#   make                       build build/as
#   make install PREFIX=dir    install below dir/bin (mode 751, stripped)
#   make clean

PLZDRV = plz
AS = as
CC = ccv0z
CFLAGS =
CAS = cas
LD = ld
STRIP = strip
PREFIX = /
LIBC = ../../../../lib/libc-v20.a
CRT = ../../../../lib/libc/nonseg/crt

RES = start.o asov.o
MODS = driver.o asplzio.o io.o version.o putnum.o symtab.o cmdline.o stack.o files.o optab.o longops.o asmain.o \
	ovmain.o endres.o pass1.o jumps.o scan.o symbols.o body.o instr.o output.o expr.o offs.o prim.o decl.o types.o \
	inits.o arrinit.o ctrl.o ov1end.o

all: build/as

build/as: FORCE
	test -d build || mkdir build ; cd build ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../Makefile as

install: all
	-mkdir $(PREFIX)/bin
	rm -f $(PREFIX)/bin/as ; cp build/as $(PREFIX)/bin/as ; $(STRIP) $(PREFIX)/bin/as ; chmod 751 $(PREFIX)/bin/as

clean:
	rm -rf build

##################
# targets in build/
##################

as: crt0-as.o $(RES) $(LIBC) $(MODS)
	$(LD) -X -i -e start -bb 0x6d00 -o $@ crt0-as.o $(RES) $(LIBC) $(MODS)

crt0-as.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh as > $@

crt0-as.o: crt0-as.s
	$(CAS) -u -o $@ crt0-as.s

asov.o: ../asov.c
	cp ../asov.c . ; $(CC) $(CFLAGS) -c asov.c

# PLZ/SYS: plz names the object after the path of the source (plz -c ../x.p writes ../x.o; its -o goes to ld only),
# so it runs on a copy here
driver.o: ../driver.p
	cp ../driver.p . ; $(PLZDRV) -c driver.p
asplzio.o: ../asplzio.p
	cp ../asplzio.p . ; $(PLZDRV) -c asplzio.p
putnum.o: ../putnum.p
	cp ../putnum.p . ; $(PLZDRV) -c putnum.p
cmdline.o: ../cmdline.p
	cp ../cmdline.p . ; $(PLZDRV) -c cmdline.p
files.o: ../files.p
	cp ../files.p . ; $(PLZDRV) -c files.p
longops.o: ../longops.p
	cp ../longops.p . ; $(PLZDRV) -c longops.p
asmain.o: ../asmain.p
	cp ../asmain.p . ; $(PLZDRV) -c asmain.p
ovmain.o: ../ovmain.p
	cp ../ovmain.p . ; $(PLZDRV) -c ovmain.p
pass1.o: ../pass1.p
	cp ../pass1.p . ; $(PLZDRV) -c pass1.p
jumps.o: ../jumps.p
	cp ../jumps.p . ; $(PLZDRV) -c jumps.p
scan.o: ../scan.p
	cp ../scan.p . ; $(PLZDRV) -c scan.p
symbols.o: ../symbols.p
	cp ../symbols.p . ; $(PLZDRV) -c symbols.p
body.o: ../body.p
	cp ../body.p . ; $(PLZDRV) -c body.p
instr.o: ../instr.p
	cp ../instr.p . ; $(PLZDRV) -c instr.p
output.o: ../output.p
	cp ../output.p . ; $(PLZDRV) -c output.p
expr.o: ../expr.p
	cp ../expr.p . ; $(PLZDRV) -c expr.p
offs.o: ../offs.p
	cp ../offs.p . ; $(PLZDRV) -c offs.p
prim.o: ../prim.p
	cp ../prim.p . ; $(PLZDRV) -c prim.p
decl.o: ../decl.p
	cp ../decl.p . ; $(PLZDRV) -c decl.p
types.o: ../types.p
	cp ../types.p . ; $(PLZDRV) -c types.p
inits.o: ../inits.p
	cp ../inits.p . ; $(PLZDRV) -c inits.p
arrinit.o: ../arrinit.p
	cp ../arrinit.p . ; $(PLZDRV) -c arrinit.p
ctrl.o: ../ctrl.p
	cp ../ctrl.p . ; $(PLZDRV) -c ctrl.p
ov1end.o: ../ov1end.p
	cp ../ov1end.p . ; $(PLZDRV) -c ov1end.p

# PLZ/ASM
start.o: ../start.s
	$(AS) -u -o start.o ../start.s
io.o: ../io.s
	$(AS) -u -o io.o ../io.s
version.o: ../version.s
	$(AS) -u -o version.o ../version.s
symtab.o: ../symtab.s
	$(AS) -u -o symtab.o ../symtab.s
stack.o: ../stack.s
	$(AS) -u -o stack.o ../stack.s
optab.o: ../optab.s
	$(AS) -u -o optab.o ../optab.s
endres.o: ../endres.s
	$(AS) -u -o endres.o ../endres.s

FORCE:

.PHONY: all install clean FORCE

# plz/asm: /bin/as, the PLZ/ASM assembler of Zilog (plzasm 1.6), and its pass 2 /lib/as2, /lib/as2d (a.out) and
# /lib/asz2, /lib/asz2d (zobj, -z); increment 170, steps 3.1 and 3.2. The modules in the order of the link: the start-up
# of the Zilog programs (crt0.list: kind zilog), start.s, the overlay loader asov.c (ccv0z without -O), libc-v20.a, the
# resident part (driver.p ... endres.s), then the overlay: of pass 1 (pass1.p ... ov1end.p) for /bin/as, of pass 2
# (p2main.p ... end.two.p; the modules of u8as) for the files of pass 2; README.md. ld -i (separate I and D) with the bss at 0x6d00 (-bb
# 0x6d00: behind the data of the overlays). Pass 2 is linked as an overlay (ld -O -i, entry _main) and split by
# ovsplit (a tool of this build, not of WEGA) into the code file and the data file the loader reads; its resident data
# take version2.s (the copyright line as in the data files).
#
#   make                       build build/as and the four files of pass 2
#   make install PREFIX=dir    install below dir/bin (as: mode 751, stripped) and dir/lib (as2, asz2: 751; the d
#                              files: 644)
#   make clean

PLZDRV = plz
AS = as
CC = ccv0z
OVCC = cc
CFLAGS =
CAS = cas
LD = ld
STRIP = strip
PREFIX = /
LIBC = ../../../../lib/libc-v20.a
CRT = ../../../../lib/libc/nonseg/crt

RES = start.o asov.o
MODS = driver.o asplzio.o io.o version.o putnum.o symtab.o cmdline.o stack.o cmdio.o optab.o longops.o asmain.o \
	ovmain.o endres.o pass1.o jumps.o scan.o symbols.o body.o instr.o output.o expr.o offs.o prim.o decl.o types.o \
	inits.o arrinit.o ctrl.o ov1end.o
RES2 = driver.o asplzio.o io.o version2.o putnum.o symtab.o cmdline.o stack.o cmdio.o optab.o longops.o asmain.o \
	ovmain.o endres.o p2main.o p2vars.o format.o pass2.o p2jpr.o getops.o ofile.o
AOUT2 = sout.o listio.o files.o cpuasm.o end.two.o
ZOBJ2 = zobj.o listio.o files.o cpuasm.o end.two.o

all: build/as

build/as: FORCE
	test -d build || mkdir build ; cd build ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) -f ../Makefile as as2 as2d asz2 asz2d

install: all
	-mkdir $(PREFIX)/bin
	-mkdir $(PREFIX)/lib
	rm -f $(PREFIX)/bin/as ; cp build/as $(PREFIX)/bin/as ; $(STRIP) $(PREFIX)/bin/as ; chmod 751 $(PREFIX)/bin/as
	for f in as2 asz2 ; do rm -f $(PREFIX)/lib/$$f ; cp build/$$f $(PREFIX)/lib/$$f ; chmod 751 $(PREFIX)/lib/$$f ; done
	for f in as2d asz2d ; do rm -f $(PREFIX)/lib/$$f ; cp build/$$f $(PREFIX)/lib/$$f ; chmod 644 $(PREFIX)/lib/$$f ; done

clean:
	rm -rf build

##################
# targets in build/
##################

as: crt0-as.o $(RES) $(LIBC) $(MODS)
	$(LD) -X -i -e start -bb 0x6d00 -o $@ crt0-as.o $(RES) $(LIBC) $(MODS)

as2.ov: crt0-as.o $(RES) $(LIBC) $(RES2) $(AOUT2)
	$(LD) -X -O -i -e _main -bb 0x6d00 -o $@ crt0-as.o $(RES) $(LIBC) $(RES2) $(AOUT2)

asz2.ov: crt0-as.o $(RES) $(LIBC) $(RES2) $(ZOBJ2)
	$(LD) -X -O -i -e _main -bb 0x6d00 -o $@ crt0-as.o $(RES) $(LIBC) $(RES2) $(ZOBJ2)

as2 as2d: as2.ov ovsplit
	$(RUN) ./ovsplit as2.ov as2 as2d

asz2 asz2d: asz2.ov ovsplit
	$(RUN) ./ovsplit asz2.ov asz2 asz2d

ovsplit: ../ovsplit.c
	cp ../ovsplit.c . ; $(OVCC) -o $@ ovsplit.c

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
cmdio.o: ../cmdio.p
	cp ../cmdio.p . ; $(PLZDRV) -c cmdio.p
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
p2main.o: ../p2main.p
	cp ../p2main.p . ; $(PLZDRV) -c p2main.p
p2vars.o: ../p2vars.p
	cp ../p2vars.p . ; $(PLZDRV) -c p2vars.p
format.o: ../format.p
	cp ../format.p . ; $(PLZDRV) -c format.p
pass2.o: ../pass2.p
	cp ../pass2.p . ; $(PLZDRV) -c pass2.p
p2jpr.o: ../p2jpr.p
	cp ../p2jpr.p . ; $(PLZDRV) -c p2jpr.p
getops.o: ../getops.p
	cp ../getops.p . ; $(PLZDRV) -c getops.p
ofile.o: ../ofile.p
	cp ../ofile.p . ; $(PLZDRV) -c ofile.p
sout.o: ../sout.p
	cp ../sout.p . ; $(PLZDRV) -c sout.p
listio.o: ../listio.p
	cp ../listio.p . ; $(PLZDRV) -c listio.p
files.o: ../files.p
	cp ../files.p . ; $(PLZDRV) -c files.p
cpuasm.o: ../cpuasm.p
	cp ../cpuasm.p . ; $(PLZDRV) -c cpuasm.p
end.two.o: ../end.two.p
	cp ../end.two.p . ; $(PLZDRV) -c end.two.p
zobj.o: ../zobj.p
	cp ../zobj.p . ; $(PLZDRV) -c zobj.p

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
version2.o: ../version2.s
	$(AS) -u -o version2.o ../version2.s

FORCE:

.PHONY: all install clean FORCE

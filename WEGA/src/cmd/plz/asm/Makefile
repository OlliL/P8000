# plz/asm: /bin/as, the PLZ/ASM assembler of Zilog (plzasm 1.6), and its pass 2 /lib/as2, /lib/as2d (a.out) and
# /lib/asz2, /lib/asz2d (zobj, -z); increment 170, steps 3.1 and 3.2. The modules in the order of the link: the start-up
# of the Zilog programs (crt0.list: kind zilog), extlib.s, smain.s, the overlay loader dsasov.c (ccv0z without -O),
# libc-v20.a, the resident part (zdriver.p ... endres.s), then the overlay: of pass 1 (p1main.p ... end.one.p) for
# /bin/as, of pass 2 (p2main.p ... end.two.p) for the files of pass 2; the modules and their names are those of u8as
# (README.md). ld -i (separate I and D) with the bss at 0x6d00 (-bb 0x6d00: behind the data of the overlays). Pass 2 is linked as an overlay (ld -O -i, entry _main) and split by
# ovsplit (a tool of this build, not of WEGA) into the code file and the data file the loader reads; its resident data
# take version2.s (the copyright line as in the data files).
#
#   make                       build build/as and the four files of pass 2
#   make install PREFIX=dir    install below dir/bin (as: mode 751, stripped) and dir/lib (as2, asz2: 751; the d
#                              files: 644)
#   make clean

SHELL = /bin/sh

PLZDRV = plz
# BSS: the start of the bss, behind the largest data of the overlays (make shipped: its cc and libc make the data larger,
# src/cmd/Makefile gives another value)
BSS = 0x6d00
# SHIP: -DSHIPPED in make shipped of src/cmd (the bugs of the original fixed, host/increments/170-plz.md 3.5)
# (PLZ/SYS: plz runs cpp; PLZ/ASM: /lib/cpp -P into build/, it leaves the sources unchanged without -DSHIPPED)
SHIP =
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

RES = extlib.o smain.o dsasov.o
MODS = zdriver.o plzio.o unixio.o sstpage.o soverlay.o version.o fio.o pst.o cmdline.o symstore.o cmdio.o tables.o longmath.o cpu.o \
	main.o endres.o p1main.o pass1.o init.o noncom.o jpr.o scanner.o symtab.o parser.o instruct.o ifile.o expr.o \
	recur.o declare.o types.o initial.o xopcode.o direct.o ifdo.o end.one.o
RES2 = zdriver.o plzio.o unixio.o sstpage.o soverlay.o version2.o fio.o pst.o cmdline.o symstore.o cmdio.o tables.o longmath.o cpu.o \
	main.o endres.o p2main.o p2vars.o format.o pass2.o p2jpr.o getops.o ofile.o
AOUT2 = sout.o listio.o files.o cpuasm.o end.two.o
ZOBJ2 = zobj.o listio.o files.o cpuasm.o end.two.o

all: build/as

build/as: FORCE
	test -d build || mkdir build ; cd build ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) SHIP="$(SHIP)" BSS=$(BSS) -f ../Makefile as as2 as2d asz2 asz2d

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
	$(LD) -X -i -e start -bb $(BSS) -o $@ crt0-as.o $(RES) $(LIBC) $(MODS)

as2.ov: crt0-as.o $(RES) $(LIBC) $(RES2) $(AOUT2)
	$(LD) -X -O -i -e _main -bb $(BSS) -o $@ crt0-as.o $(RES) $(LIBC) $(RES2) $(AOUT2)

asz2.ov: crt0-as.o $(RES) $(LIBC) $(RES2) $(ZOBJ2)
	$(LD) -X -O -i -e _main -bb $(BSS) -o $@ crt0-as.o $(RES) $(LIBC) $(RES2) $(ZOBJ2)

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

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

dsasov.o: ../dsasov.c
	cp ../dsasov.c . ; $(CC) $(CFLAGS) -c dsasov.c

# PLZ/SYS: plz names the object after the path of the source (plz -c ../x.p writes ../x.o; its -o goes to ld only),
# so it runs on a copy here
zdriver.o: ../zdriver.p
	cp ../zdriver.p . ; $(PLZDRV) $(SHIP) -c zdriver.p
plzio.o: ../plzio.p
	cp ../plzio.p . ; $(PLZDRV) $(SHIP) -c plzio.p
fio.o: ../fio.p
	cp ../fio.p . ; $(PLZDRV) $(SHIP) -c fio.p
cmdline.o: ../cmdline.p
	cp ../cmdline.p . ; $(PLZDRV) $(SHIP) -c cmdline.p
cmdio.o: ../cmdio.p
	cp ../cmdio.p . ; $(PLZDRV) $(SHIP) -c cmdio.p
longmath.o: ../longmath.p
	cp ../longmath.p . ; $(PLZDRV) $(SHIP) -c longmath.p
cpu.o: ../cpu.p
	cp ../cpu.p . ; $(PLZDRV) $(SHIP) -c cpu.p
main.o: ../main.p
	cp ../main.p . ; $(PLZDRV) $(SHIP) -c main.p
p1main.o: ../p1main.p
	cp ../p1main.p . ; $(PLZDRV) $(SHIP) -c p1main.p
pass1.o: ../pass1.p
	cp ../pass1.p . ; $(PLZDRV) $(SHIP) -c pass1.p
init.o: ../init.p
	cp ../init.p . ; $(PLZDRV) $(SHIP) -c init.p
noncom.o: ../noncom.p
	cp ../noncom.p . ; $(PLZDRV) $(SHIP) -c noncom.p
jpr.o: ../jpr.p
	cp ../jpr.p . ; $(PLZDRV) $(SHIP) -c jpr.p
scanner.o: ../scanner.p
	cp ../scanner.p . ; $(PLZDRV) $(SHIP) -c scanner.p
symtab.o: ../symtab.p
	cp ../symtab.p . ; $(PLZDRV) $(SHIP) -c symtab.p
parser.o: ../parser.p
	cp ../parser.p . ; $(PLZDRV) $(SHIP) -c parser.p
instruct.o: ../instruct.p
	cp ../instruct.p . ; $(PLZDRV) $(SHIP) -c instruct.p
ifile.o: ../ifile.p
	cp ../ifile.p . ; $(PLZDRV) $(SHIP) -c ifile.p
expr.o: ../expr.p
	cp ../expr.p . ; $(PLZDRV) $(SHIP) -c expr.p
recur.o: ../recur.p
	cp ../recur.p . ; $(PLZDRV) $(SHIP) -c recur.p
declare.o: ../declare.p
	cp ../declare.p . ; $(PLZDRV) $(SHIP) -c declare.p
types.o: ../types.p
	cp ../types.p . ; $(PLZDRV) $(SHIP) -c types.p
initial.o: ../initial.p
	cp ../initial.p . ; $(PLZDRV) $(SHIP) -c initial.p
xopcode.o: ../xopcode.p
	cp ../xopcode.p . ; $(PLZDRV) $(SHIP) -c xopcode.p
direct.o: ../direct.p
	cp ../direct.p . ; $(PLZDRV) $(SHIP) -c direct.p
ifdo.o: ../ifdo.p
	cp ../ifdo.p . ; $(PLZDRV) $(SHIP) -c ifdo.p
end.one.o: ../end.one.p
	cp ../end.one.p . ; $(PLZDRV) $(SHIP) -c end.one.p
p2main.o: ../p2main.p
	cp ../p2main.p . ; $(PLZDRV) $(SHIP) -c p2main.p
p2vars.o: ../p2vars.p
	cp ../p2vars.p . ; $(PLZDRV) $(SHIP) -c p2vars.p
format.o: ../format.p
	cp ../format.p . ; $(PLZDRV) $(SHIP) -c format.p
pass2.o: ../pass2.p
	cp ../pass2.p . ; $(PLZDRV) $(SHIP) -c pass2.p
p2jpr.o: ../p2jpr.p
	cp ../p2jpr.p . ; $(PLZDRV) $(SHIP) -c p2jpr.p
getops.o: ../getops.p
	cp ../getops.p . ; $(PLZDRV) $(SHIP) -c getops.p
ofile.o: ../ofile.p
	cp ../ofile.p . ; $(PLZDRV) $(SHIP) -c ofile.p
sout.o: ../sout.p
	cp ../sout.p . ; $(PLZDRV) $(SHIP) -c sout.p
listio.o: ../listio.p
	cp ../listio.p . ; $(PLZDRV) $(SHIP) -c listio.p
files.o: ../files.p
	cp ../files.p . ; $(PLZDRV) $(SHIP) -c files.p
cpuasm.o: ../cpuasm.p
	cp ../cpuasm.p . ; $(PLZDRV) $(SHIP) -c cpuasm.p
end.two.o: ../end.two.p
	cp ../end.two.p . ; $(PLZDRV) $(SHIP) -c end.two.p
zobj.o: ../zobj.p
	cp ../zobj.p . ; $(PLZDRV) $(SHIP) -c zobj.p

# PLZ/ASM
extlib.o: ../extlib.s
	$(RUN) /lib/cpp -P $(SHIP) ../extlib.s extlib.s && $(AS) -u -o extlib.o extlib.s
smain.o: ../smain.s
	$(RUN) /lib/cpp -P $(SHIP) ../smain.s smain.s && $(AS) -u -o smain.o smain.s
unixio.o: ../unixio.s
	$(RUN) /lib/cpp -P $(SHIP) ../unixio.s unixio.s && $(AS) -u -o unixio.o unixio.s
sstpage.o: ../sstpage.s
	$(RUN) /lib/cpp -P $(SHIP) ../sstpage.s sstpage.s && $(AS) -u -o sstpage.o sstpage.s
soverlay.o: ../soverlay.s
	$(RUN) /lib/cpp -P $(SHIP) ../soverlay.s soverlay.s && $(AS) -u -o soverlay.o soverlay.s
version.o: ../version.s
	$(RUN) /lib/cpp -P $(SHIP) ../version.s version.s && $(AS) -u -o version.o version.s
pst.o: ../pst.s
	$(RUN) /lib/cpp -P $(SHIP) ../pst.s pst.s && $(AS) -u -o pst.o pst.s
symstore.o: ../symstore.s
	$(RUN) /lib/cpp -P $(SHIP) ../symstore.s symstore.s && $(AS) -u -o symstore.o symstore.s
tables.o: ../tables.s
	$(RUN) /lib/cpp -P $(SHIP) ../tables.s tables.s && $(AS) -u -o tables.o tables.s
endres.o: ../endres.s
	$(RUN) /lib/cpp -P $(SHIP) ../endres.s endres.s && $(AS) -u -o endres.o endres.s
version2.o: ../version2.s
	$(RUN) /lib/cpp -P $(SHIP) ../version2.s version2.s && $(AS) -u -o version2.o version2.s

FORCE:

.PHONY: all install clean FORCE

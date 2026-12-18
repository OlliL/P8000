# plz/cg: the code generator of PLZ/SYS (Z code to s.out), /usr/bin/plzcg with its passes 2 and 3 (/usr/lib/plzcg2,
# plzcg2d, plzcg3, plzcg3d: overlays, the code and the data of each in a file of its own), and its error messages
# /usr/lib/plzcg.errs (the file of the WEGA root); increment 170, steps 4.2 to 4.4. The modules are those of the SCCS
# lines, in the order of the link (README.md): the start-up of the Zilog programs (crt0.list: kind zilog), the resident
# part cg0 with the overlay loader scgov.c (ccv0z without -O), libc-v20.a, END.RES.p, then the overlay: cg1 (pass 1) for
# plzcg, cg2 and cg3 for the files of the passes. ld -i (separate I and D) with the bss at 0xa600 (-bb 0xa600: behind the
# data of the overlays). The passes are linked as overlays (ld -O -i, entry _main) and split by plz/asm/ovsplit.c (a
# tool of this build, not of WEGA); in them the resident part has moan.wega.p (pass 2) and moan.unix.p (pass 3).
#
#   make                       build build/plzcg and the four files of the passes
#   make install PREFIX=dir    install below dir/usr/bin (plzcg: mode 751, stripped) and dir/usr/lib (plzcg2, plzcg3:
#                              751; plzcg2d, plzcg3d, plzcg.errs: 644)
#   make clean

SHELL = /bin/sh

PLZDRV = plz
# BSS: the start of the bss, behind the data of the overlays (END.OVL.p)
BSS = 0xa600
# SHIP: -DSHIPPED in make shipped of src/cmd (the bugs of the original fixed; plz runs cpp)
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

RES1 = cg0/ovrlay1.o cg0/scgov.o cg0/AddrMath.o cg0/CloseFiles.o cg0/DateCode.o cg0/Driver.u.o cg0/Flags.o \
	cg0/IO.Level1.o cg0/IO.Level2.o cg0/IO.Level3.o cg0/ssmain.o cg0/Main.s8k.o cg0/MemManager.o
RES2 = cg0/PLZ.IO.N.o cg0/sysinter.o cg0/io.asm.o
OVL1 = cg1/Dummy.o cg1/OpenFiles.o cg1/ProcDatSec.o cg1/ProcHeader.o cg1/ProcessPET.o cg1/DataPad.o cg1/END.OVL.o
OVL2 = cg2/Dummy.o cg2/Apply.o cg2/Augment.o cg2/Binop.o cg2/Cases.o cg2/ClearReg.o cg2/Coerce.o cg2/SafeReg.o \
	cg2/Desc.Const.o cg2/Desc.o cg2/Displace.o cg2/DumpTree.o cg2/Eval.o cg2/FormTab.o cg2/Jumps.o cg2/LoadStore.o \
	cg2/MemoryOps.o cg2/Mimic.o cg2/Multiple.o cg2/Multiply.o cg2/Conversion.o cg2/Identify.o cg2/Parse.o \
	cg2/InParm.o cg2/OutParm.o cg2/Retype.o cg2/Expand.o cg2/OperandSor.o cg2/Optim.o cg2/Order.o cg2/ProcessCod.o \
	cg2/Procs.o cg2/RegMap.o cg2/RegNote.o cg2/Shift.o cg2/Size.o cg2/Spec.Const.o cg2/Spec.o cg2/StackDepth.o \
	cg2/StmtMatch.o cg2/ZcodeFilte.o cg2/ZcodeStora.o cg2/END.OVL.o
OVL3 = cg3/Dummy.o cg3/CaseTables.o cg3/CreateInst.o cg3/Fixups.o cg3/Format.o cg3/Inst.o cg3/List.o cg3/MachCode1.o \
	cg3/MachCode2.o cg3/MachCode3.o cg3/ObjectCode.o cg3/OpndCount.o cg3/PeepOptim.o cg3/PhaseTwo.o cg3/Pred.o \
	cg3/ReadSymCod.o cg3/StmtFixups.o cg3/Update.o cg3/END.OVL.o

all: build/plzcg

build/plzcg: FORCE
	for d in build build/cg0 build/cg1 build/cg2 build/cg3 ; do test -d $$d || mkdir $$d ; done
	cd build ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) SHIP="$(SHIP)" BSS=$(BSS) -f ../Makefile plzcg plzcg2 plzcg2d plzcg3 plzcg3d

install: all
	-mkdir $(PREFIX)/usr
	-mkdir $(PREFIX)/usr/bin
	-mkdir $(PREFIX)/usr/lib
	rm -f $(PREFIX)/usr/bin/plzcg ; cp build/plzcg $(PREFIX)/usr/bin/plzcg ; $(STRIP) $(PREFIX)/usr/bin/plzcg ; chmod 751 $(PREFIX)/usr/bin/plzcg
	for f in plzcg2 plzcg3 ; do rm -f $(PREFIX)/usr/lib/$$f ; cp build/$$f $(PREFIX)/usr/lib/$$f ; chmod 751 $(PREFIX)/usr/lib/$$f ; done
	for f in plzcg2d plzcg3d ; do rm -f $(PREFIX)/usr/lib/$$f ; cp build/$$f $(PREFIX)/usr/lib/$$f ; chmod 644 $(PREFIX)/usr/lib/$$f ; done
	rm -f $(PREFIX)/usr/lib/plzcg.errs ; cp plzcg.errs $(PREFIX)/usr/lib/plzcg.errs ; chmod 644 $(PREFIX)/usr/lib/plzcg.errs

clean:
	rm -rf build

##################
# targets in build/
##################

plzcg: crt0-plzcg.o $(RES1) cg0/moan.unix.o $(RES2) pad2.o $(LIBC) cg0/END.RES.o $(OVL1)
	$(LD) -X -i -e start -bb $(BSS) -o $@ crt0-plzcg.o $(RES1) cg0/moan.unix.o $(RES2) pad2.o $(LIBC) cg0/END.RES.o $(OVL1)

plzcg2.ov: crt0-plzcg.o $(RES1) cg0/moan.wega.o $(RES2) pad2.o $(LIBC) cg0/END.RES.o $(OVL2) pad250.o
	$(LD) -X -O -i -e _main -bb $(BSS) -o $@ crt0-plzcg.o $(RES1) cg0/moan.wega.o $(RES2) pad2.o $(LIBC) cg0/END.RES.o $(OVL2) pad250.o

plzcg2d: plzcg2

plzcg2: plzcg2.ov ovsplit
	$(RUN) ./ovsplit plzcg2.ov plzcg2 plzcg2d 256

plzcg3.ov: crt0-plzcg.o $(RES1) cg0/moan.unix.o $(RES2) pad2.o $(LIBC) cg0/END.RES.o pad74.o $(OVL3) cg3/ptime.o pad20.o
	$(LD) -X -O -i -e _main -bb $(BSS) -o $@ crt0-plzcg.o $(RES1) cg0/moan.unix.o $(RES2) pad2.o $(LIBC) cg0/END.RES.o pad74.o $(OVL3) cg3/ptime.o pad20.o $(LIBC)

plzcg3d: plzcg3

plzcg3: plzcg3.ov ovsplit
	$(RUN) ./ovsplit plzcg3.ov plzcg3 plzcg3d 256

ovsplit: ../../asm/ovsplit.c
	cp ../../asm/ovsplit.c . ; $(OVCC) -o $@ ovsplit.c

crt0-plzcg.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh plzcg > $@

crt0-plzcg.o: crt0-plzcg.s
	$(CAS) -u -o $@ crt0-plzcg.s

# make shipped links with the library of the guest: nothing to make on the host
/lib/libc.a:

cg0/scgov.o: ../cg0/scgov.c
	cp ../cg0/scgov.c cg0 ; cd cg0 ; $(CC) $(CFLAGS) -c scgov.c

# PLZ/SYS: plz names the object after the path of the source (plz -c ../x.p writes ../x.o), so it runs on a copy here
cg0/AddrMath.o: ../cg0/AddrMath.p
	cp ../cg0/AddrMath.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c AddrMath.p
cg0/CloseFiles.o: ../cg0/CloseFiles.p
	cp ../cg0/CloseFiles.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c CloseFiles.p
cg0/DateCode.o: ../cg0/DateCode.p
	cp ../cg0/DateCode.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c DateCode.p
cg0/Driver.u.o: ../cg0/Driver.u.p
	cp ../cg0/Driver.u.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c Driver.u.p
cg0/Flags.o: ../cg0/Flags.p
	cp ../cg0/Flags.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c Flags.p
cg0/IO.Level1.o: ../cg0/IO.Level1.p
	cp ../cg0/IO.Level1.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c IO.Level1.p
cg0/IO.Level2.o: ../cg0/IO.Level2.p
	cp ../cg0/IO.Level2.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c IO.Level2.p
cg0/IO.Level3.o: ../cg0/IO.Level3.p
	cp ../cg0/IO.Level3.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c IO.Level3.p
cg0/Main.s8k.o: ../cg0/Main.s8k.p
	cp ../cg0/Main.s8k.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c Main.s8k.p
cg0/MemManager.o: ../cg0/MemManager.p
	cp ../cg0/MemManager.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c MemManager.p
cg0/moan.unix.o: ../cg0/moan.unix.p
	cp ../cg0/moan.unix.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c moan.unix.p
cg0/moan.wega.o: ../cg0/moan.wega.p
	cp ../cg0/moan.wega.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c moan.wega.p
cg0/PLZ.IO.N.o: ../cg0/PLZ.IO.N.p
	cp ../cg0/PLZ.IO.N.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c PLZ.IO.N.p
cg0/sysinter.o: ../cg0/sysinter.p
	cp ../cg0/sysinter.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c sysinter.p
cg0/END.RES.o: ../cg0/END.RES.p
	cp ../cg0/END.RES.p cg0 ; cd cg0 ; $(PLZDRV) $(SHIP) -c END.RES.p
cg1/Dummy.o: ../cg1/Dummy.p
	cp ../cg1/Dummy.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c Dummy.p
cg1/OpenFiles.o: ../cg1/OpenFiles.p
	cp ../cg1/OpenFiles.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c OpenFiles.p
cg1/ProcDatSec.o: ../cg1/ProcDatSec.p
	cp ../cg1/ProcDatSec.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c ProcDatSec.p
cg1/ProcHeader.o: ../cg1/ProcHeader.p
	cp ../cg1/ProcHeader.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c ProcHeader.p
cg1/ProcessPET.o: ../cg1/ProcessPET.p
	cp ../cg1/ProcessPET.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c ProcessPET.p
cg1/DataPad.o: ../cg1/DataPad.p
	cp ../cg1/DataPad.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c DataPad.p
cg1/END.OVL.o: ../cg1/END.OVL.p
	cp ../cg1/END.OVL.p cg1 ; cd cg1 ; $(PLZDRV) $(SHIP) -c END.OVL.p
cg2/Dummy.o: ../cg2/Dummy.p
	cp ../cg2/Dummy.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Dummy.p
cg2/Apply.o: ../cg2/Apply.p
	cp ../cg2/Apply.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Apply.p
cg2/Augment.o: ../cg2/Augment.p
	cp ../cg2/Augment.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Augment.p
cg2/Binop.o: ../cg2/Binop.p
	cp ../cg2/Binop.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Binop.p
cg2/Cases.o: ../cg2/Cases.p
	cp ../cg2/Cases.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Cases.p
cg2/ClearReg.o: ../cg2/ClearReg.p
	cp ../cg2/ClearReg.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c ClearReg.p
cg2/Coerce.o: ../cg2/Coerce.p
	cp ../cg2/Coerce.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Coerce.p
cg2/SafeReg.o: ../cg2/SafeReg.p
	cp ../cg2/SafeReg.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c SafeReg.p
cg2/Desc.Const.o: ../cg2/Desc.Const.p
	cp ../cg2/Desc.Const.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Desc.Const.p
cg2/Desc.o: ../cg2/Desc.p
	cp ../cg2/Desc.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Desc.p
cg2/Displace.o: ../cg2/Displace.p
	cp ../cg2/Displace.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Displace.p
cg2/DumpTree.o: ../cg2/DumpTree.p
	cp ../cg2/DumpTree.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c DumpTree.p
cg2/Eval.o: ../cg2/Eval.p
	cp ../cg2/Eval.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Eval.p
cg2/FormTab.o: ../cg2/FormTab.p
	cp ../cg2/FormTab.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c FormTab.p
cg2/Jumps.o: ../cg2/Jumps.p
	cp ../cg2/Jumps.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Jumps.p
cg2/LoadStore.o: ../cg2/LoadStore.p
	cp ../cg2/LoadStore.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c LoadStore.p
cg2/MemoryOps.o: ../cg2/MemoryOps.p
	cp ../cg2/MemoryOps.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c MemoryOps.p
cg2/Mimic.o: ../cg2/Mimic.p
	cp ../cg2/Mimic.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Mimic.p
cg2/Multiple.o: ../cg2/Multiple.p
	cp ../cg2/Multiple.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Multiple.p
cg2/Multiply.o: ../cg2/Multiply.p
	cp ../cg2/Multiply.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Multiply.p
cg2/Conversion.o: ../cg2/Conversion.p
	cp ../cg2/Conversion.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Conversion.p
cg2/Identify.o: ../cg2/Identify.p
	cp ../cg2/Identify.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Identify.p
cg2/Parse.o: ../cg2/Parse.p
	cp ../cg2/Parse.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Parse.p
cg2/InParm.o: ../cg2/InParm.p
	cp ../cg2/InParm.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c InParm.p
cg2/OutParm.o: ../cg2/OutParm.p
	cp ../cg2/OutParm.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c OutParm.p
cg2/Retype.o: ../cg2/Retype.p
	cp ../cg2/Retype.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Retype.p
cg2/Expand.o: ../cg2/Expand.p
	cp ../cg2/Expand.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Expand.p
cg2/OperandSor.o: ../cg2/OperandSor.p
	cp ../cg2/OperandSor.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c OperandSor.p
cg2/Optim.o: ../cg2/Optim.p
	cp ../cg2/Optim.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Optim.p
cg2/Order.o: ../cg2/Order.p
	cp ../cg2/Order.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Order.p
cg2/ProcessCod.o: ../cg2/ProcessCod.p
	cp ../cg2/ProcessCod.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c ProcessCod.p
cg2/Procs.o: ../cg2/Procs.p
	cp ../cg2/Procs.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Procs.p
cg2/RegMap.o: ../cg2/RegMap.p
	cp ../cg2/RegMap.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c RegMap.p
cg2/RegNote.o: ../cg2/RegNote.p
	cp ../cg2/RegNote.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c RegNote.p
cg2/Shift.o: ../cg2/Shift.p
	cp ../cg2/Shift.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Shift.p
cg2/Size.o: ../cg2/Size.p
	cp ../cg2/Size.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Size.p
cg2/Spec.Const.o: ../cg2/Spec.Const.p
	cp ../cg2/Spec.Const.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Spec.Const.p
cg2/Spec.o: ../cg2/Spec.p
	cp ../cg2/Spec.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c Spec.p
cg2/StackDepth.o: ../cg2/StackDepth.p
	cp ../cg2/StackDepth.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c StackDepth.p
cg2/StmtMatch.o: ../cg2/StmtMatch.p
	cp ../cg2/StmtMatch.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c StmtMatch.p
cg2/ZcodeFilte.o: ../cg2/ZcodeFilte.p
	cp ../cg2/ZcodeFilte.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c ZcodeFilte.p
cg2/ZcodeStora.o: ../cg2/ZcodeStora.p
	cp ../cg2/ZcodeStora.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c ZcodeStora.p
cg2/END.OVL.o: ../cg2/END.OVL.p
	cp ../cg2/END.OVL.p cg2 ; cd cg2 ; $(PLZDRV) $(SHIP) -c END.OVL.p
cg3/Dummy.o: ../cg3/Dummy.p
	cp ../cg3/Dummy.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c Dummy.p
cg3/CaseTables.o: ../cg3/CaseTables.p
	cp ../cg3/CaseTables.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c CaseTables.p
cg3/CreateInst.o: ../cg3/CreateInst.p
	cp ../cg3/CreateInst.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c CreateInst.p
cg3/Fixups.o: ../cg3/Fixups.p
	cp ../cg3/Fixups.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c Fixups.p
cg3/Format.o: ../cg3/Format.p
	cp ../cg3/Format.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c Format.p
cg3/Inst.o: ../cg3/Inst.p
	cp ../cg3/Inst.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c Inst.p
cg3/List.o: ../cg3/List.p
	cp ../cg3/List.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c List.p
cg3/MachCode1.o: ../cg3/MachCode1.p
	cp ../cg3/MachCode1.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c MachCode1.p
cg3/MachCode2.o: ../cg3/MachCode2.p
	cp ../cg3/MachCode2.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c MachCode2.p
cg3/MachCode3.o: ../cg3/MachCode3.p
	cp ../cg3/MachCode3.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c MachCode3.p
cg3/ObjectCode.o: ../cg3/ObjectCode.p
	cp ../cg3/ObjectCode.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c ObjectCode.p
cg3/OpndCount.o: ../cg3/OpndCount.p
	cp ../cg3/OpndCount.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c OpndCount.p
cg3/PeepOptim.o: ../cg3/PeepOptim.p
	cp ../cg3/PeepOptim.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c PeepOptim.p
cg3/PhaseTwo.o: ../cg3/PhaseTwo.p
	cp ../cg3/PhaseTwo.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c PhaseTwo.p
cg3/Pred.o: ../cg3/Pred.p
	cp ../cg3/Pred.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c Pred.p
cg3/ReadSymCod.o: ../cg3/ReadSymCod.p
	cp ../cg3/ReadSymCod.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c ReadSymCod.p
cg3/StmtFixups.o: ../cg3/StmtFixups.p
	cp ../cg3/StmtFixups.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c StmtFixups.p
cg3/Update.o: ../cg3/Update.p
	cp ../cg3/Update.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c Update.p
cg3/END.OVL.o: ../cg3/END.OVL.p
	cp ../cg3/END.OVL.p cg3 ; cd cg3 ; $(PLZDRV) $(SHIP) -c END.OVL.p

# PLZ/ASM
cg0/ovrlay1.o: ../cg0/ovrlay1.s
	$(RUN) /lib/cpp -P $(SHIP) ../cg0/ovrlay1.s cg0/ovrlay1.s && $(AS) -u -o cg0/ovrlay1.o cg0/ovrlay1.s
cg0/ssmain.o: ../cg0/ssmain.s
	$(RUN) /lib/cpp -P $(SHIP) ../cg0/ssmain.s cg0/ssmain.s && $(AS) -u -o cg0/ssmain.o cg0/ssmain.s
cg0/io.asm.o: ../cg0/io.asm.s
	$(RUN) /lib/cpp -P $(SHIP) ../cg0/io.asm.s cg0/io.asm.s && $(AS) -u -o cg0/io.asm.o cg0/io.asm.s

cg3/ptime.o: ../cg3/ptime.s
	$(RUN) /lib/cpp -P $(SHIP) ../cg3/ptime.s cg3/ptime.s && $(AS) -u -o cg3/ptime.o cg3/ptime.s

# the zero bytes behind the groups of modules (README.md)
pad2.o: ../cg0/pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=2 ../cg0/pad.s pad2.s && $(AS) -u -o pad2.o pad2.s
pad250.o: ../cg0/pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=250 ../cg0/pad.s pad250.s && $(AS) -u -o pad250.o pad250.s
pad74.o: ../cg0/pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=74 ../cg0/pad.s pad74.s && $(AS) -u -o pad74.o pad74.s
pad20.o: ../cg0/pad.s
	$(RUN) /lib/cpp -P -DPADSIZE=20 ../cg0/pad.s pad20.s && $(AS) -u -o pad20.o pad20.s

FORCE:

.PHONY: all install clean FORCE

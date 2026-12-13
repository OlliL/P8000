# src/cmd/plz/asm: PLZ/ASM, the assembler /bin/as (plzasm 1.6) and its pass 2 (increment 170, step 3)

Built by the Makefile, byte-identical (ccv0z for dsasov.c, libc-v20.a). The sources were written module by module from
the binary and compared with
`host/recon/plzcmp.py ../../../wega31_root/bin/as@LO-HI MODULE.o` (the original range against the object, addresses
masked; the data of each module against its range of the data, where only the words relocated by ld may differ).
PLZ/SYS modules (`.p`) by `plz -c`, PLZ/ASM modules (`.s`) by `as -u`, C by `ccv0z` without -O.

## The resident part of /bin/as (0x0000..0x2c6e, the same in /lib/as2 and /lib/asz2)

The link order: the start-up, extlib.s, smain.s, dsasov.c, libc (libc-v20.a), then the PLZ modules (so libc lies in the middle of
the code and of the data).

| Code | Data | Source | State |
|---|---|---|---|
| 0x0000..0x002a | 0x0000 | start-up, crt0 kind zilog (src/lib/libc/nonseg/crt) | as for uimage, plz |
| 0x002a..0x0036 | - | extlib.s (extlib.o) | equal |
| 0x0036..0x0052 | - | smain.s (smain.o: _main) | equal |
| 0x0052..0x01de | 0x0002..0x00aa | dsasov.c (dsasov.o: the overlay loader, sasov and saszov) | equal (ccv0z: `ld r7,r7; ld r6,r6`) |
| 0x01de..0x0f6a | 0x00aa..0x01ae | libc-v20.a: printf .. cerror (with execve) | libc.py walk: no gap |
| 0x0f6a..0x1028 | 0x01ae..0x0214 | zdriver.p (s.zdrive, end guessed: pmain) | equal |
| 0x1028..0x1624 | 0x0214..0x02a4 | plzio.p (s.plzio.: plzio 810325) | equal |
| 0x1624..0x1668 | 0x02a4..0x02c4 | unixio.s (s.unixio: GETSEQ, PUTSEQ, Exit, LuTable) | equal |
| 0x1668..0x16da | 0x02c4..0x02ce | sstpage.s (s.sstpag, end guessed: getmem, stpage) | equal |
| 0x16da..0x16f4 | 0x02ce..0x02d0 | soverlay.s (s.sovrla, end guessed: overlay) | equal |
| - | 0x02d0..0x03d8 | version.s (e.versio: data only: copyright, SCCS S8K.VERSION.S, the listing head) | equal |
| 0x16f4..0x1960 | 0x03d8..0x0404 | fio.p (e.fio.o: the output of numbers) | equal |
| - | 0x0404..0x1b14 | pst.s (e.pst1.o .. e.pst4.o, one file here: the split is not known; data only: the permanent symbol table) | equal |
| 0x1960..0x1eec | 0x1b14..0x1ce0 | cmdline.p (e.cmdlin) | equal |
| - | 0x1ce0..0x3600 | symstore.s (e.symsto, end guessed: data only) | equal |
| 0x1eec..0x2096 | 0x3600..0x394e | cmdio.p (e.cmdio.: puts, getc, fopen) | equal |
| - | 0x394e..0x46dc | tables.s (e.tables: data only: a table of 4-byte entries, not read yet) | equal |
| 0x2096..0x250a | 0x46dc..0x46e8 | longmath.p (e.longma, end guessed: the longs) | equal |
| 0x250a..0x2bf2 | 0x46e8..0x59f4 | cpu.p (e.cpu.o: the global data of as, shared with pass 2) | equal |
| 0x2bf2..0x2c36 | - | main.p (s.main.o, there PLZ/ASM: asmain, flushobj) | equal |
| 0x2c36..0x2c6a | - | endres.s (s.endres: 52 zero bytes in the code) | equal |

The overlay of pass 1 starts at 0x2c6a (code) and 0x59f4 (data: the overlay loader reads the data of pass 2 there).
Its modules are those of u8as, the U881 assembler of the cross package built from the same sources: its file symbols
give the module names and where each starts (code = value + 0xf70); from 0x6468 on its code is ours shifted by -0x4a,
before that the starts were paired by the procedures. nm keeps 8 characters of a name: the ends marked "guessed" are
ours; the names of the PLZ/SYS sources are at most 12 characters (plz), so a stem has at most 8. The data of a
module are its variables, then its CASE tables (data ranges of several modules together where
the split inside is not measured).

| Code | Data | Source (u8as module) | State |
|---|---|---|---|
| 0x2c6a..0x2cdc | 0x59f4..0x5bae (with pass1 .. jpr) | p1main.p (s.p1main, there PLZ/ASM; pass1) | equal |
| - | | pass1.p (e.pass1.: data only, the global data of pass 1) | equal |
| 0x2cdc..0x30e8 | | init.p (e.init.o: the hash and the sections at the start) | equal |
| 0x30e8..0x31a4 | | noncom.p (e.noncom: alignment, the signature) | equal |
| 0x31a4..0x47b0 | | jpr.p (e.jpr.o: the jump optimizer) | equal |
| 0x47b0..0x51a8 | 0x5c8a..0x5e28 | scanner.p (e.scanne, end guessed: the scanner) | equal |
| 0x51a8..0x5834 | 0x5e28..0x5e34 | symtab.p (e.symtab: the symbol table) | equal |
| 0x5834..0x5af2 | 0x5e34..0x5ea2 | parser.p (e.parser: the frame of a module, statements) | equal |
| 0x5af2..0x6468 | 0x5ea2..0x5f28 | instruct.p (e.instru, end guessed: a line, an instruction and its operands) | equal |
| 0x6468..0x6914 | 0x5f28..0x60f6 (with expr) | ifile.p (e.ifile.: the intermediate file, the errors) | equal |
| 0x6914..0x7c3a | | expr.p (e.expr.o: the stacks, the expressions, offsets) | equal |
| 0x7c3a..0x83c6 | 0x60f6..0x6168 | recur.p (e.recur.: local blocks, the primaries) | equal |
| 0x83c6..0x98b4 | 0x6168..0x62b4 | declare.p (e.declar, end guessed: names, constants, declarations) | equal |
| 0x98b4..0x9b56 | 0x62b4..0x6352 (with initial, xopcode) | types.p (e.types.: types; error and eolerror with a WORD parameter) | equal |
| 0x9b56..0xa38c | | initial.p (e.initia, end guessed: sections, initial values) | equal |
| 0xa38c..0xa44a | | xopcode.p (e.xopcod, end guessed: datastmt) | equal |
| 0xa44a..0xae0e | 0x6352..0x6472 (with ifdo) | direct.p (e.direct: directives) | equal |
| 0xae0e..0xb552 | | ifdo.p (e.ifdo.o: structured statements) | equal |
| 0xb552..0xb56a | 0x6472..0x6d00 | end.one.p (e.end.on, end guessed: p2main and finishobj empty, the rest of the data) | equal |

u8as declares templong1 and templong2 as longs (LW) where ours had two words and a long; expr.p follows it.

The link (2026-12-13): `ld -X -i -e start -bb 0x6d00` of the start-up (crt0 kind zilog), start.o, asov.o, libc-v20.a and
the modules in the order of the table, then `strip`, gives /bin/as byte for byte (the Makefile). dsasov.c needs ccv0z: the
compiler of Zilog moves a parameter already in its argument register to itself (`ld r7,r7; ld r6,r6` at the top of the
loop L10002; OLD_D2Z, host/OLDCC.md). Without them the build crashes: the shared data hold the CASE tables of the
resident code, whose addresses must stay. `-bb 0x6d00` puts the bss behind the
largest data of the overlays (the segment table records it: boff 0x6d, OBSS). The names of the procedures are those
of their modules (the calls between the modules were checked by this link; plzcmp masks the addresses of calls).

## Pass 2 (/lib/as2, /lib/asz2; increment 170, step 3.2)

The same resident part, then the overlay of pass 2 from 0x2c6a (code) and 0x59f4 (data, read from as2d or asz2d).
Written so far (equal in as2 and asz2, compared with plzcmp; the data equal but the CASE targets the link sets):

| Code | Data | Source | State |
|---|---|---|---|
| 0x2c6a..0x2d5e | 0x59f4..0x5a16 | p2main.p (p2main, finishobj; the messages) | equal |
| - | 0x5a16..0x5b8c | p2vars.p (data only: the global data of pass 2) | equal |
| - | 0x5b8c..0x5eb8 | format.p (data only: the formats of the encoding) | equal |
| 0x2d5e..0x362c | 0x5eb8..0x5f76 | pass2.p (the location counter, the errors of a line, the main loop over the intermediate file, pass2, the error lines) | equal |
| 0x362c..0x3722 | - | p2jpr.p (the jump opcodes) | equal |
| 0x3722..0x47f0 | 0x5f76..0x6176 | getops.p (the operands, the open expressions) | equal |
| 0x47f0..0x5efa | 0x6176..0x63de | ofile.p (the encoding of an instruction: bit fields, operands, the forms of optab) | equal |
| 0x5efa..0x7718 (as2) | 0x63de..0x65ea | sout.p (a.out output: object and relocation buffers, relocation records, symbol and segment tables, header; the files of pass 2 opened) | equal |
| 0x5efa..0x6a82 (asz2) | 0x63de..0x67ba | zobj.p (zobj output: runs of bytes and words, relocation items, symbols, the head; the files opened) | equal |
| 0x7718..0x7dc2 (as2) | 0x65ea..0x660e | listio.p (the listing) | equal |
| 0x7dc2..0x8044 (as2) | 0x660e..0x669a | files.p (the I/O of pass 2: errors, get, put, seek, the intermediate file, the listing buffer) | equal |
| 0x8044..0x8108 (as2) | - | cpuasm.p (small procedures the other modules call, some empty) | equal |
| 0x8108..0x8116 (as2) | 0x669a..0x6700 | end.two.p (pass1 empty, the rest of the data) | equal |
| 0x6a82..0x7480 (asz2) | 0x67ba..0x6900 | listio.p, files.p, cpuasm.p, end.two.p as in as2 | equal |

The modules are those of u8as2 and u8asz2 (the U881 assembler of the cross package, built from the same sources; its
file symbols give the module names and where each starts, the code at value + 0xf70): e.p2main, e.p2vars, e.format,
e.pass2., e.p2jpr., e.getops, e.ofile., e.sout.o or e.zobj.o, e.listio, e.files., e.cpuasm, e.end.tw (nm keeps 8
characters: end.two is a guess). The data of a module from its variables, the data-only modules p2vars and format
where u8as2 has them (2026-12-13: the split checked by the link, all four files byte-identical).

The link of as2 (2026-12-13: the resident objects of /bin/as, then p2main.o .. end.two.o) gives the text of /lib/as2 and the data of /lib/as2d but the 22 bytes of the
version line (as2d has `COPYRIGHT by 87wega3.2 . 19`, /bin/as dots there; step 3.3). The text ends at 0x8116 and is
filled with zeros to 0x8200 by ld. asz2 links the same way with zobj.o for sout.o: its text
equals /lib/asz2 to its end at 0x7480 (the original is filled with zeros to 0x7600, our ld to 0x7500), the data
equal /lib/asz2d but the version line. The procedures of zobj.p the other modules call carry the names of sout.p.

Names of procedures and variables not known yet are their addresses (pADDR, xADDR).

oseek (sout.p) computes the offset of the code behind the segment table as `ldb rl7,nextsect; xorb rh7,rh7;
ldb rl6,#%10; xorb rh6,rh6; mult rr6,r6; addb rl7,#%18`: the source is `WORD (16 * nextsect + %18)`, the constant
first (`nextsect * 16` gives sllb; `WORD nextsect * WORD (BYTE 16)` gives `ld r6,#%0010`; `BYTE 16 * nextsect` loads
the constant first).

## Names

The names are ours (the binaries are stripped). PLZ/SYS puts `_` before a GLOBAL or EXTERNAL name; the PLZ/ASM modules
write the `_` themselves where they meet a PLZ/SYS module. `_main` is the entry of smain.s (called by the start-up), so
the PLZ main of zdriver.p is pmain. Step 3.1b gives the variables names and the procedures header comments, module by
module, each step checked by the Makefile build (cmp); DATA.md describes the data (the shared variables, the records,
the intermediate file, the tokens). Names still of the form xADDR or pADDR are not known yet (their address).
Many names come from u8as, the U881 assembler of the WEGA cross package built from the same sources (not stripped):
its procedures paired with ours by their code, its variables through the aligned instructions (increment 170).

## The files of pass 2 (Makefile)

Pass 2 is linked as an overlay (`ld -X -O -i -e _main -bb 0x6d00`: E705, a.out(5) "nichtsegmentiert, Overlay"; ld(1)
does not document -O, sld(1) does) and split by ovsplit.c, a tool of this build, into the code file (the text padded
with zeros to a multiple of 512, the bss kept) and the data file (the data only); both keep the entry 0x36 (_main of
smain.s) and have no symbols. No tool of WEGA or of its cross package does that split; u8as2 and u8as2d of the cross
package (the U881 assembler, built the same way) carry one symbol table, so they come from one link too. The resident
data of the data files take version2.s: WEGA patched the copyright line there to `COPYRIGHT by 87wega3.2 .` (dots in
/bin/as). /lib/as2, /lib/as2d, /lib/asz2 and /lib/asz2d are byte-identical.

## Not yet

Pass 2 (as2, asz2 and their d files).

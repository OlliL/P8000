# the resident part of /usr/bin/plzcg, /usr/lib/plzcg2 and plzcg3: included by plzcg.sym, plzcg2.sym, plzcg3.sym
asm 0000 021a
asm 104a 1076
asm 1be4 29b6
mod AddrMath   021a 0340 0170 01b4
mod CloseFiles 0340 038c 01b4 0262
mod DateCode   038c 038c 0262 02ea
mod Driver_u   038c 044a 02ea 0382
mod Flags      044a 053c 0382 04ea
mod IO_Level1  053c 08d0 04ea 052e
mod IO_Level2  08d0 0d94 052e 0d7c
mod IO_Level3  0d94 104a 0d7c 0db0
mod Main_s8k   1076 1176 0de2 0e84
mod MemManager 1176 126a 0e84 0ec8
mod moan       126a 156c 0ec8 0fb0
mod PLZ_IO     156c 1b32 0fb0 10e2
mod sysinter   1b32 1be4 10e2 5f36
mod END_RES    29b6 29b6 608c 60c0
type PB ^BYTE
type PW ^WORD
type BA ARRAY [256 BYTE]
type WA ARRAY [128 WORD]
type PBA ^BA
type PWA ^WA
proc 1be4 BGETSEQ (lu BYTE, p PB, n WORD) (n WORD, rc BYTE)
proc 1bea BPUTSEQ (lu BYTE, p PB, n WORD) (n WORD, rc BYTE)
proc 1c24 Exit (rc WORD) ()
proc 002a overlay () ()
proc 290a getpid () (n WORD)
proc 28e0 close (fd WORD) (rc WORD)
proc 28ee creat (p PB, n WORD) (rc WORD)
proc 2922 lseek (fd WORD, o LONG, n WORD) (r LONG)
proc 2934 open (p PB, n WORD) (rc WORD)
proc 2988 unlink (p PB) (rc WORD)
proc 2942 read (fd WORD, p PB, n WORD) (rc WORD)
proc 2996 write (fd WORD, p PB, n WORD) (rc WORD)
proc 2952 brk (p WORD) (rc WORD)
hand PLZ_IO
type PLNK ^LNK
type LNK RECORD [pos WORD next PLNK]
type PAIR RECORD [val WORD adr WORD]
type PTAB ARRAY [64 PAIR]
type PLTAB ^LTAB
type LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
var 03da x03DA PLNK
var 03d8 x03D8 PLTAB
var 0eba x0EBA ^PTAB
proc 09ae p09AE () (w WORD)
proc 0c22 p0C22 () (w WORD)
loc 0818 FFF3 a4 SHORT_INTEGER
var 01FC x01FC ARRAY [9 PB]
var 020E x020E WORD
var 0210 x0210 WORD
var 01E9 y01E9 ARRAY [19 BYTE]
var 60BE y60BE WORD
glob 60BE
glob 0E16
n 038C pmain
v 60BE ovbase
v 0E16 passno
glob 038C
proc 16fc GETSEQ (lu BYTE, buf PB, n WORD) (count WORD, rc BYTE)
proc 1774 PUTSEQ (lu BYTE, buf PB, n WORD) (count WORD, rc BYTE)
proc 184e OPEN (lu BYTE, name PB, mode BYTE) (rc BYTE)
proc 19ce SEEK (lu BYTE, hi WORD, lo WORD, mode BYTE) (rc BYTE)
proc 1a56 DELETE (lu BYTE, name PB) (rc BYTE)
proc 1aa4 CLOSE (lu BYTE) (rc BYTE)
proc 1b18 TRUNC (lu BYTE) (rc BYTE)
glob 0A68
glob 0AB0
glob 03B4
glob 03BE
glob 03C0
glob 03BC
glob 03BA
glob 102A
glob 03B8
glob 124A
glob 03DC
glob 04DC
var 03dc x03DC ARRAY [256 BYTE]
var 04dc x04DC BYTE
glob 03B6
glob 03B5
glob 0ED6
glob 0E52
glob 08D0
glob 09E2
glob 0A34
glob 0818
glob 0704

# enumerations
enum LU LUTTY=2 LUZ=4 LUOBJ=5 LUTMP=6 LUERR=7 LULST=8 LUDBG=%0A
enum RC RCOK=%80 RCNEW=%82 RCSPEC=%C6 RCNFILE=%C7 RCEOF=%C9
enum SIZE SNONE=0 SBYTE=1 SWORD=3 SLONG=7 SQUAD=%0F SMULT=%10 SCONST=%30 SFLEX=%31 SCONV=%32 SLCALL=%33 SVOID=%FF
enum MODE MIMM=1 MREG=2 MIR=3 MDA=4 MX=5 MBA=6 MBX=7 MSTK=8 MLAB=9 MRA=%0A MIMMS=%0B MCC=%0C MSX=%0D
enum TAG TNONE=0 TABS=1 TDATA=2 TEXT=3 TFRAME=4 TLAB=5 TPROG=6
enum IOP IADD=0 IAND=1 IBIT=2 ICALL=3 ICLR=4 ICOM=5 ICP=6 ICPI=7 IDEC=8 IDIV=9 IEXTS=%0A IINC=%0B IJP=%0C IJR=%0D ILD=%0E ILDA=%0F
enum IOP ILDRI=%10 ILDI=%11 ILDK=%12 ILDM=%13 IMULT=%14 INEG=%15 INOP=%16 IOR=%17 IPOP=%18 IPUSH=%19 IPUSHI=%1A IRET=%1B ISLA=%1C ISLL=%1D ISRA=%1E ISRL=%1F
enum IOP IST=%20 ISTI=%21 ISTM=%22 ISUB=%23 ITEST=%24 IXOR=%25 ICPIR=%26 ISJP=%27 ICASE=%28 ILABEL=%29 IDJNZ=%2A ILDIR=%2B ICPSIR=%2C ISTMT=%2D ISTMS=%33 ILDMS=%34
enum OREC RENTER=3 RSECT=4 RGLOB=5 RMISC=7 RLINE=%0A RCASE=%0B RMOD=%0C RSW=%0F RBYTE=%20 RWORD=%21 RLONG=%22 REXT=%23 RREL=%25 RNREP=%41 RADDR=%42 ROFFS=%45 RSHORT=%48 RSEGOF=%4A
sem LU 053c:lu 0576:lu 05b6:lu 05de:lu 0612:lu 064e:lu 0684:lu 069e:lu 0704:lu 076a:lu 07e6:lu 0818:lu 0856:lu 0882:lu 08ae:lu 08d0:lu
sem LU 0d36:lu 0d68:lu 0d94:lu 0de4:lu 0e52:lu 0ed6:lu 0f78:lu 0fb2:lu 102a:lu
sem RC 051e 0576:rc 05b6:rc 05de:rc 0612:rc 064e:rc
sem CHAR 0d36:c 1294:c 12ee:c
sem DEC 13f6:code 126a:code
sem OREC 0b46:b
sem NUM 0a68:b 03b2 03cc 03cd 03ce 03cf 03d0 03d1 03d2
sem SIZE 03b3 03b4
# names: data
v 01FC files ; the file names by the logical unit (ends with a blank or 0; pass 1: element 10 of 9, KNOWLEDGE.md)
v 01E9 errfile
v 020E datasize ; the sizes of the data and of the code from their RSECT records
v 0210 codesize
v 0212 namebuf ; the file names made by openall
v 0295 version
v 02B9 errname
v 031D cmdline
v 03B2 segment ; 1: code for the Z8001 (segmented), 0: Z8002
v 03B3 adrsize ; the size of an address: SWORD or SLONG
v 03B4 idxsize ; the size of an index
v 03B5 memmask ; the alignment of the records of pass 3
v 03B6 adrlen ; the bytes of an address in an instruction: 2 or 4
v 03B7 wordlen
v 03B8 parmbase ; the offset of the first parameter on the stack behind the saved frame pointer
v 03BA regfp ; the frame pointer RR12 or R14, as the register codes of RegMap.p
v 03BC regfpo ; its offset half: R13 or R14
v 03BE regsp ; the stack pointer RR14 or R15
v 03C0 regspo ; its offset half R15
v 03C2 numfp
v 03C3 numfpo
v 03C4 numsp
v 03C5 numspo
v 03C6 hasprocs ; 0: a module without procedures
v 03C8 modbyte
v 03CA modhead ; the rest of the head of the module
v 03CC optlist ; -l: the listing
v 03CD opttree ; -t: the trees into the listing
v 03CE optshare ; -s: shared
v 03CF optverb ; -v: messages
v 03D0 optdebug ; -d: the debug file
v 03D1 closing ; 1: errors of the files are ignored
v 03D2 newz ; 1: Z code of plzsys 4
v 03D4 datapos ; the places of the two RSECT records in the object file
v 03D6 codepos
v 03D8 linetabs ; the tables of the statement numbers (record RCASE, types %52 and %62)
v 03DA globprocs ; the places of the RGLOB records of procedures: their addresses come in pass 3
v 03DC regsused ; by procedure: 1: it changes a register of the groups 2 and 3, so these are saved
v 04DC procno
v 051E iorc
v 0520 iocount
v 0562 objpos ; the bytes put into the object file
v 0564 zbuf
v 0764 zpos
v 0766 zlen
v 0768 objbuf
v 0968 objfill
v 096A tmpbuf ; the temporary file: pass 2 writes the instructions, pass 3 reads them
v 0B6A tmppos
v 0B6C tmplen
v 0B6E lstbuf
v 0D6E lstfill
v 0E18 tdata
v 0E2E tprog
v 0E47 tcode
v 0E5D tdatab
v 0EBA procs ; the procedures: number in the Z code (val) and address (adr, pass 3)
v 0EBC nprocs
v 0EC2 memptr
v 0EC4 memmark
v 0EC6 memend
v 0EFC tabort
v 0F09 tprog1
v 0F11 tblank
v 0F13 tprog2
v 0F1B topen
v 0F27 teof
v 0F3B tioerr
v 0F4D ton
v 0F53 ttemp
v 1115 heap
# names: procedures
mnote AddrMath unsigned arithmetic with pointers
n 021a addptr p n > r
n 0248 subptr p n > r
n 0276 wraps p n > yes ; 1: p + n lies behind the end of the address space.
n 02b4 maxptr p > r
n 02ce align p mask > r ; mask SWORD, SLONG: an even address.
mnote CloseFiles the names of the files, their end
n 0340 closeall
mnote Driver_u the command line as one text with blanks and %0D at its end
n 038c pmain argv argc | k p n start
mnote Flags the options and what depends on the processor
n 044a setproc seg ; seg: 1 for the Z8001.
mnote IO_Level1 the calls of PLZ.IO with their errors
n 053c isblock lu > yes ; The files read and written in blocks.
n 0576 ioerr lu rc
n 05b6 tryopen lu name > rc
n 05de openin lu name | rc
n 0612 openupd lu name | rc ; Reading and writing; RCNEW: made.
n 064e openout lu name | rc
n 0684 closelu lu | rc
n 069e putbuf lu p n
n 0704 getbuf lu p n
n 076a getsome lu p n > count ; The end of the file is no error when something was read.
n 07e6 rewind lu
n 0818 seek lu hi lo mode
n 0856 truncate lu
n 0882 getblock lu p n > count
n 08ae putblock lu p n
mnote IO_Level2 the buffers of the Z code, the object, the temporary and the listing file
n 08d0 flush lu
n 095c getzb > b ; A byte of the Z code.
n 09ae getzw > w | lo hi
n 09e2 gettb > b ; A byte of the temporary file.
n 0a34 gettw > w | lo hi
n 0a68 puttb b
n 0ab0 puttw w
n 0ad6 puttn p n
n 0b0e gettn p n ; Not used (and n += 1 where n -= 1 is meant).
n 0b46 putob b ; A byte of the object file.
n 0b92 putow w
n 0bb8 putlb b
n 0c00 copyb > b ; From the Z code to the object file.
n 0c22 copyw > w
n 0c44 copyn n
n 0c6a getzn p n
n 0ca2 puton p n
n 0cda where > pos
n 0d00 initio
n 0d36 putch lu c
n 0d68 blanks lu n
mnote IO_Level3 numbers and texts
n 0d94 putdec lu n
n 0de4 puthex lu n
n 0e52 putdecw lu n width
n 0ed6 puthexw lu n width
n 0f78 putstr lu p
n 0fb2 hexbytes lu n k
n 102a puthex4 lu n
mnote Main_s8k the three passes: each overlay does its own and calls the next one
n 1076 cgmain line | code data
mnote MemManager the memory of the records: taken in order, given back as a whole (memmark)
n 1176 initmem | n
n 11be endmem
n 11ce alloc n mask > p
n 122a markmem
n 124a resetmem ; Everything taken since markmem is free.
mnote moan the messages; the texts of the numbers come from the file plzcg.errs: numbers, then the text in quotes
n 126a abortmsg code
n 1294 copymsg | n c
n 12ee nextnum > num | c quoted n ; The next number outside of quotes, %FFFF at the end.
n 13c6 findmsg code | num ; 255 in the file fits every code.
n 13f6 fatal code ; The message of the error, the object file cut to nothing, the end.
n 148a ioabort rc name
mnote sysinter the memory, the end; what another system would need is empty
n 1b32 quit
n 1b44 stop
n 1b54 checkesc
n 1b60 sysnul1 > rc
n 1b78 sysnul2 > rc
n 1b90 sysnul3 > rc
n 1ba8 getmem > p n
n 1bd8 freemem
mnote END_RES the start of the data of the overlays: scgov.c checks %8E38 behind the load

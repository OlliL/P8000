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
var 020E x020E PB
var 0210 x0210 PB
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

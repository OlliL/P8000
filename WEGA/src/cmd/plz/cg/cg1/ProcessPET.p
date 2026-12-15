! ProcessPET.p: /usr/bin/plzcg 0x3490..0x3534 (PLZ/SYS), its data 0x625a..0x6290: the table of the procedures !

processpet MODULE

CONSTANT
  SLONG := 7

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PPTAB ^PTAB

EXTERNAL
  getzb PROCEDURE RETURNS (BYTE)
  getzw PROCEDURE RETURNS (WORD)
  alloc PROCEDURE (WORD BYTE) RETURNS (PPTAB)
  hasprocs WORD
  procs PPTAB
  nprocs BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcessPET.p%T1.1 11/05/81 11:58:20 - 87wega3.2c.%00'

GLOBAL

  procpet PROCEDURE
  LOCAL
    b BYTE
    k BYTE
  ENTRY
    IF hasprocs = 0 THEN
      procs := NIL
      nprocs := 0
    ELSE
      b := getzb
      nprocs := getzb
      b := getzb
      procs := alloc(WORD nprocs * 4, SLONG)
      k := 0
      DO
        IF k >= nprocs THEN EXIT FI
        procs^[k].val := getzw
        procs^[k].adr := %FFFF
        k += 1
      OD
    FI
  END procpet

END processpet

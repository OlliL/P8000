! ProcHeader.p: /usr/bin/plzcg 0x323c..0x3490 (PLZ/SYS), its data 0x6206..0x625a: the head of the Z code and of the
  object file !

procheader MODULE

CONSTANT
  SNONE := 0
  RSECT := 4
  RCASE := %0B
  RMOD := %0C
  RSW := %0F

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PPTAB ^PTAB

EXTERNAL
  setproc PROCEDURE (BYTE)
  getzb PROCEDURE RETURNS (BYTE)
  getzw PROCEDURE RETURNS (WORD)
  putob PROCEDURE (BYTE)
  putow PROCEDURE (WORD)
  copyb PROCEDURE RETURNS (BYTE)
  copyw PROCEDURE RETURNS (WORD)
  getzn PROCEDURE (PB BYTE)
  puton PROCEDURE (PB BYTE)
  where PROCEDURE RETURNS (WORD)
  alloc PROCEDURE (WORD BYTE) RETURNS (PPTAB)
  fatal PROCEDURE (BYTE)
  datasize WORD
  codesize WORD
  segment BYTE
  hasprocs WORD
  modbyte BYTE
  modhead PB
  optshare BYTE
  newz BYTE
  datapos WORD
  codepos WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcHeader.p%T1.1 11/05/81 11:57:57 - 87wega3.2c.%00'
  tstack ARRAY [* BYTE] := 'LOCAL_STACK'

INTERNAL

  getsect PROCEDURE RETURNS (size WORD)
  LOCAL
    b BYTE
    n BYTE
  ENTRY
    IF copyb <> RSECT THEN fatal(134) FI
    n := copyb - 3
    b := copyb
    size := copyw
    DO
      IF n = 0 THEN EXIT FI
      b := copyb
      n -= 1
    OD
  END getsect

  ! The section LOCAL_STACK, segmented and not shared. !
  putstack PROCEDURE
  ENTRY
    IF segment <> 0 ANDIF optshare <> 1 THEN
      putob(RSECT)
      putob(%0E)
      putob(0)
      putow(0)
      puton(#tstack[0], RCASE)
    FI
  END putstack

GLOBAL

  prochdr PROCEDURE
  LOCAL
    kind BYTE
    n BYTE
    b BYTE
    w WORD
    vers BYTE
  ENTRY
    kind := copyb
    n := copyb
    IF kind
    CASE 1 THEN
      segment := 1
      w := getzw
      w := getzw
      putow(0)
      putow(0)
      n -= 4
    CASE 2 THEN
      IF optshare = 1 THEN fatal(135) FI
      segment := 0
      w := getzw
      putow(0)
      n -= 2
    ELSE
      fatal(130)
    FI
    setproc(segment)
    modhead := PB alloc(WORD n, SNONE)
    getzn(modhead, n)
    puton(modhead, n)
    IF copyb <> RMOD THEN fatal(131) FI
    n := getzb
    b := getzb
    vers := getzb
    IF vers
    CASE 0 THEN
      newz := 0
      n += 1
    CASE 1 THEN
      newz := 1
    ELSE
      fatal(132)
    FI
    putob(n)
    putob(0)
    putob(1)
    hasprocs := copyw
    modbyte := copyb
    b := copyb
    IF newz = 1 THEN
      b := copyb
      IF b <> 1 THEN fatal(132) FI
    ELSE
      putob(0)
    FI
    datapos := where
    datasize := getsect
    codepos := where
    codesize := getsect
    putstack
    w := copyw
    IF copyb <> RSW ORIF copyb <> 0 THEN fatal(133) FI
  END prochdr

END procheader

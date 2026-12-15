! OpndCount.p: /usr/lib/plzcg3 0x6a52..0x6dd2 (PLZ/SYS), its data 0x7128..0x7224: the length of the instructions !

opndcount MODULE

CONSTANT
  SNONE := 0
  MIMM := 1
  SBYTE := 1
  MREG := 2
  MIR := 3
  SWORD := 3
  MDA := 4
  MX := 5
  MBA := 6
  MBX := 7
  SLONG := 7
  MLAB := 9
  MIMMS := %0B
  MCC := %0C
  MSX := %0D
  ISTMS := %33

TYPE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  fatal PROCEDURE (BYTE)
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instsize PROCEDURE (PINST) RETURNS (BYTE)
  nextinst PROCEDURE (PINST) RETURNS (PINST)
  operand PROCEDURE (PINST BYTE) RETURNS (POPND)
  setlen PROCEDURE (PINST BYTE)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  adrsize BYTE
  idxsize BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]OpndCount.p%T1.1 11/05/81 12:43:50 - 87wega3.2c.%00'

GLOBAL
  opcount ARRAY [46 BYTE] := [2 2 2 1 1 1 2 2 2 2 1 2 2 2 2 2 2 2 2 3 2 1 0 2 2 2 2 1 2 2 2 2 2 2 3 2 1 2 4 4 2 1 2 3
      4 1]  ! the number of operands by the instruction !

INTERNAL
  lencode ARRAY [54 BYTE] := [3 3 2 1 1 1 3 5 2 3 1 2 7 8 3 3 4 3 2 6 3 1 %0A 3 %14 3 3 9 5 5 5 5 %14 %0B 6 3 1 3 %0F
      0 0 0 8 %0E %0F 0 0 0 0 0 0 0 6 0]  ! how to count the length, by the instruction !

INTERNAL

  ! The bytes an operand takes behind the instruction. !
  extralen PROCEDURE (size BYTE, kind BYTE) RETURNS (n BYTE)
  ENTRY
    IF kind
    CASE MIMM MIMMS MCC THEN
    CASE MREG MIR THEN
      size := SNONE
    CASE MDA MX MLAB THEN
      size := adrsize
    CASE MBA MSX THEN
      size := idxsize
    CASE MBX THEN
      size := SWORD
    ELSE
      fatal(140)
    FI
    IF size
    CASE SNONE THEN
      n := 0
    CASE SBYTE THEN
      n := 2
    CASE SWORD THEN
      n := 2
    CASE SLONG THEN
      n := 4
    FI
  END extralen

GLOBAL

  setlens PROCEDURE (i PINST)
  LOCAL
    op BYTE
    n BYTE
    o1 POPND
    o2 POPND
  ENTRY
    DO
      IF i = NIL THEN EXIT FI
      IF instop(i) = ISTMS THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        n := extralen(instsize(i), opkind(PADRO o1)) + 4 + extralen(instsize(i), opkind(PADRO o2))
        setlen(i, n)
        i := nextinst(i)
        EXIT
      FI
      op := instop(i)
      IF lencode[instop(i)]
      CASE 0 THEN
        n := 0
      CASE 1 2 %14 THEN
        o1 := operand(i, 1)
        n := extralen(instsize(i), opkind(PADRO o1)) + 2
      CASE 3 7 THEN
        o2 := operand(i, 2)
        n := extralen(instsize(i), opkind(PADRO o2)) + 2
      CASE 4 8 9 %0A THEN
        n := 2
      CASE 5 THEN
        o1 := operand(i, 1)
        n := extralen(instsize(i), opkind(PADRO o1)) + 4
      CASE 6 THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        n := extralen(instsize(i), opkind(PADRO o1)) + 4 + extralen(instsize(i), opkind(PADRO o2))
      CASE %0B THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        n := extralen(instsize(i), opkind(PADRO o1)) + 2 + extralen(instsize(i), opkind(PADRO o2))
      CASE %0E %0F THEN
        n := 4
      ELSE
        fatal(144)
      FI
      setlen(i, n)
      i := nextinst(i)
    OD
  END setlens

END opndcount

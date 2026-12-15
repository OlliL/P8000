! PeepOptim.p: /usr/lib/plzcg3 0x6dd2..0x731e (PLZ/SYS), its data 0x7224..0x727e: small improvements !

peepoptim MODULE

CONSTANT
  IADD := 0
  MIMM := 1
  SBYTE := 1
  TABS := 1
  MREG := 2
  SWORD := 3
  SLONG := 7
  IDEC := 8
  IINC := %0B
  ILD := %0E
  ILDA := %0F
  ILDK := %12
  ISUB := %23
  IXOR := %25

TYPE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  newinst PROCEDURE (BYTE BYTE) RETURNS (PINST)
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instsize PROCEDURE (PINST) RETURNS (BYTE)
  nextinst PROCEDURE (PINST) RETURNS (PINST)
  operand PROCEDURE (PINST BYTE) RETURNS (POPND)
  setlen PROCEDURE (PINST BYTE)
  setopnd PROCEDURE (PINST BYTE POPND)
  regopnd PROCEDURE (BYTE) RETURNS (PREGO)
  newopnd PROCEDURE (BYTE) RETURNS (PREGO)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  opreg PROCEDURE (PREGO) RETURNS (BYTE)
  opabsval PROCEDURE (PADRO) RETURNS (WORD)
  setopabs PROCEDURE (PADRO BYTE WORD)
  replace PROCEDURE (PINST PINST)
  remove PROCEDURE (PINST) RETURNS (PINST)
  linkinst PROCEDURE (PINST PINST)
  samereg PROCEDURE (POPND POPND) RETURNS (BYTE)
  iszero PROCEDURE (POPND) RETURNS (BYTE)
  isnibble PROCEDURE (POPND) RETURNS (BYTE)
  is1to16 PROCEDURE (POPND) RETURNS (BYTE)
  isneg16 PROCEDURE (POPND BYTE) RETURNS (BYTE)
  valis16 PROCEDURE (POPND) RETURNS (BYTE)
  segment BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]PeepOptim.p%T1.1 11/05/81 12:44:02 - 87wega3.2c.%00'

INTERNAL

  ! LD r,#0: XOR r,r !
  mkclear PROCEDURE (o POPND, size BYTE) RETURNS (r PINST)
  LOCAL
    i PINST
    o2 PREGO
  ENTRY
    IF size
    CASE SBYTE SWORD THEN
      r := newinst(IXOR, size)
    CASE SLONG THEN
      r := newinst(IXOR, SWORD)
    FI
    setlen(r, 2)
    setopnd(r, 1, o)
    setopnd(r, 2, o)
    IF size = SLONG THEN
      i := newinst(IXOR, SWORD)
      setlen(i, 2)
      o2 := regopnd(opreg(PREGO o) + 1)
      setopnd(i, 1, POPND o2)
      setopnd(i, 2, POPND o2)
      linkinst(r, i)
    FI
  END mkclear

  mkldk PROCEDURE (o1 POPND, o2 POPND) RETURNS (r PINST)
  ENTRY
    r := newinst(ILDK, SWORD)
    setlen(r, 2)
    setopnd(r, 1, o1)
    setopnd(r, 2, o2)
  END mkldk

  mkinc PROCEDURE (o1 POPND, o2 POPND, size BYTE) RETURNS (r PINST)
  ENTRY
    r := newinst(IINC, size)
    setlen(r, 2)
    setopnd(r, 1, o1)
    setopnd(r, 2, o2)
  END mkinc

  mkdec PROCEDURE (o1 POPND, o2 POPND, size BYTE) RETURNS (r PINST)
  ENTRY
    r := newinst(IDEC, size)
    setlen(r, 2)
    setopnd(r, 1, o1)
    setopnd(r, 2, o2)
  END mkdec

  negate PROCEDURE (o PADRO, size BYTE)
  LOCAL
    n WORD
  ENTRY
    n := opabsval(o)
    IF size
    CASE SBYTE THEN
      n := -(n OR %FF00)
    CASE SWORD THEN
      n := -n
    FI
    setopabs(o, TABS, n)
  END negate

GLOBAL

  ! LD #0: XOR; LD #0..15: LDK; ADD and SUB of 0: gone, of 1..16: INC, DEC; LDA r,n(r): INC. !
  peephole PROCEDURE (i PINST)
  LOCAL
    r PINST
    o1 POPND
    o2 POPND
    o3 PREGO
    o4 PREGO
    size BYTE
  ENTRY
    DO
      IF i = NIL THEN EXIT FI
      r := NIL
      IF instop(i)
      CASE ILD THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        IF opkind(PADRO o1) = MREG THEN
          IF iszero(o2) = 1 THEN
            r := mkclear(o1, instsize(i))
          ELSE
            IF isnibble(o2) = 1 ANDIF instsize(i) = SWORD THEN r := mkldk(o1, o2) FI
          FI
        FI
      CASE IADD THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        IF iszero(o2) = 1 THEN
          i := remove(i)
        ELSE
          size := instsize(i)
          IF size = SBYTE ORIF size = SWORD THEN
            IF is1to16(o2) = 1 THEN
              r := mkinc(o1, o2, size)
            ELSE
              IF isneg16(o2, size) = 1 THEN
                negate(PADRO o2, size)
                r := mkdec(o1, o2, size)
              FI
            FI
          FI
        FI
      CASE ISUB THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        IF iszero(o2) = 1 THEN
          i := remove(i)
        ELSE
          size := instsize(i)
          IF size = SBYTE ORIF size = SWORD THEN
            IF is1to16(o2) = 1 THEN
              r := mkdec(o1, o2, size)
            ELSE
              IF isneg16(o2, size) = 1 THEN
                negate(PADRO o2, size)
                r := mkinc(o1, o2, size)
              FI
            FI
          FI
        FI
      CASE ILDA THEN
        o1 := operand(i, 1)
        o2 := operand(i, 2)
        IF samereg(o1, o2) = 1 ANDIF valis16(o2) = 1 THEN
          o4 := newopnd(MIMM)
          setopabs(PADRO o4, TABS, opabsval(PADRO o2))
          IF segment = 1 THEN
            o3 := regopnd(opreg(PREGO o1) + 1)
          ELSE
            o3 := PREGO o1
          FI
          r := mkinc(POPND o3, POPND o4, SWORD)
        FI
      FI
      IF r <> NIL THEN replace(i, r) FI
      i := nextinst(i)
    OD
  END peephole

END peepoptim

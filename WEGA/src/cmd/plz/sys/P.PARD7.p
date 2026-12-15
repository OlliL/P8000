! P.PARD7.p: /usr/bin/plzsys 0xa52e..0xa630 (PLZ/SYS), its data 0x83dc..0x8422: the type converters of the initial
  values !

pard7 MODULE

CONSTANT
  CARET := %0F
  KTYPE := %51

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  error PROCEDURE (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  next PROCEDURE
  simpletype PROCEDURE RETURNS (POBJ)
  pointertype PROCEDURE (BYTE) RETURNS (POBJ)
  initprim PROCEDURE RETURNS (BYTE POBJ WORD WORD BYTE BYTE)
  tok BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD7.p%T1.1 11/05/81 11:27:48 - 87wega3.2c.%00'

GLOBAL

  ! TYPE value. !
  initconv PROCEDURE RETURNS (op BYTE, t POBJ, v WORD, off WORD, kind BYTE, bad BYTE)
  LOCAL
    t2 POBJ
  ENTRY
    t := simpletype
    IF t = NIL ANDIF tok <> CARET THEN t := pointertype(9) FI
    IF t = NIL THEN
      error(80)
      bad := 1
      next
    ELSE
      op, t2, v, off, kind, bad := initprim
      IF bad <> 1 THEN
        IF op
        CASE %92 %93 THEN
          op := %93
        ELSE
          op := KTYPE
        FI
        IF op <> %93 THEN
          IF typesize(t)
          CASE 1 THEN
            v := WORD (BYTE v)
          CASE 2 THEN
            v := v
          FI
        FI
      FI
    FI
  END initconv

END pard7

! P.GENP0.p: /usr/bin/plzsys 0x1452..0x1604 (PLZ/SYS), its data 0x019e..0x0228. !

genp0 MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p0C34 PROCEDURE (WORD WORD)
  p131A PROCEDURE (BYTE)
  p1680 PROCEDURE (PB)
  p17BA PROCEDURE
  p29C8 PROCEDURE (WORD WORD)
  p4CD2 PROCEDURE
  p5946 PROCEDURE (WORD WORD)
  p7404 PROCEDURE (BYTE)
  p7422 PROCEDURE (PB WORD WORD WORD PB WORD)
  x010E WORD
  x0262 PB
  x0264 WORD
  x6558 BYTE
  x71BA PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP0.p%T1.1 11/05/81 10:14:34 - 87wega3.2c.%00'

GLOBAL
  x01D0 BYTE
  x01D1 BYTE
  x01D2 BYTE
  x01D4 WORD
  x01D6 WORD
  x01D8 WORD
  x01DA WORD
  x01DC WORD
  x01DE WORD
  x01E0 PB
  x01E2 PB
  x01E4 PB
  x01E6 WORD
  x01E8 WORD
  x01EA WORD
  x01EC WORD
  x01EE BYTE := 1
  x01F0 WORD
  x01F2 WORD
  x01F4 WORD
  x01F6 WORD
  x01F8 WORD
  x01FA WORD
  x01FC BYTE
  x01FD BYTE
  x01FE BYTE

INTERNAL
  x01FF ARRAY [* BYTE] := 'STORE_OPC: OPC, RAND:/'
  x0215 ARRAY [* BYTE] := 'Entering STORE_OPC/'

GLOBAL

  p1452 PROCEDURE (a1 BYTE, a2 WORD)
  ENTRY
    p7404(%F8)
    p4CD2
    p7422(#x01FF[0], WORD a1, a2, 0, NIL, 0)
    p1680(#x0215[0])
    IF x01FD = 1 ANDIF a1 <> %37 THEN
      IF x01E6 <> %FFFF THEN
        p5946(x01E6, x01E8)
        x010E := x01E6
        x01E6 := %FFFF
      FI
    ELSE
      IF x01FC = 3 THEN
        p29C8(x01D8, x01DE)
        x01FC := 0
      ELSE
        IF x01FC > 0 THEN x01FC += 1 FI
      FI
      IF x01F4 <> %FFFF THEN p0C34(x01F4, x01DE) FI
      x01E4 := x01E2
      x01E2 := x01E0
      x01DE := x01DC
      x01DC := x01DA
      IF x01EE = 1 THEN
        x01E0 := x71BA
        x01DA := x01EA
      ELSE
        x01E0 := x0262
        x01DA := x01EC
        x0264 += 1
      FI
      x01D2 := x01D1
      x01D1 := x01D0
      x01D0 := a1
      x01D8 := x01D6
      x01D6 := x01D4
      x01D4 := a2
      IF x6558 = 1 THEN
        x01F4 := x01F2
        x01F2 := x01F0
        x01FA := x01F8
        x01F8 := x01F6
        IF x01EE = 0 ORIF x01D0 = %37 THEN
          x01F0 := %FFFF
        ELSE
          x01F0 := x01E6
          x01E6 := %FFFF
          x01F6 := x01E8
        FI
      FI
      p131A(a1)
      IF a1 = %37 ANDIF a2 <> 0 THEN
        p17BA
        x01FC := 1
      FI
    FI
  END p1452

END genp0

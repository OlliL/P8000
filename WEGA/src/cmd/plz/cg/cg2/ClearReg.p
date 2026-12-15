! ClearReg.p: /usr/lib/plzcg2 0x3e3e..0x4120 (PLZ/SYS), its data 0x639e..0x63ea. !

clearreg MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p5ECE PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pE560 PROCEDURE (WORD) RETURNS (BYTE)
  pE592 PROCEDURE (WORD) RETURNS (BYTE)
  pEF8C PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFB8 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFE4 PROCEDURE (PSPEC) RETURNS (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ClearReg.p%T1.1 11/05/81 12:06:21 - 87wega3.2c.%00'

GLOBAL

  p3E3E PROCEDURE (a1 WORD)
  LOCAL
    v1 PDESC
    u1 WORD
  ENTRY
    IF a1 = 0 THEN p13F6(%2E) FI
    IF pE560(a1)
    CASE 1 THEN
      v1 := p6130(2, 1)
      p5ECE(v1, a1)
      p2D52(%25, 1, v1, v1)
    CASE 3 THEN
      v1 := p6130(2, 3)
      p5ECE(v1, a1)
      p2D52(%25, 3, v1, v1)
    CASE 7 THEN
      v1 := p6130(2, 7)
      p5ECE(v1, pE50C(a1, %30))
      p2D52(%25, 3, v1, v1)
      p5ECE(v1, pE50C(a1, %40))
      p2D52(%25, 3, v1, v1)
    FI
    p61CA(v1)
  END p3E3E

  p3F4A PROCEDURE (a1 WORD)
  LOCAL
    v1 PDESC
    u1 WORD
  ENTRY
    IF a1 = 0 THEN p13F6(%2F) FI
    IF pE560(a1)
    CASE 3 THEN
      v1 := p6130(2, 3)
      p5ECE(v1, a1)
      p2D52(%0A, 1, v1, NIL)
    CASE 7 THEN
      v1 := p6130(2, 7)
      p5ECE(v1, a1)
      p2D52(%0A, 3, v1, NIL)
    CASE %0F THEN
      v1 := p6130(2, %0F)
      p5ECE(v1, pE50C(a1, %30))
      p2D52(%0A, 7, v1, NIL)
    ELSE
      p13F6(%30)
    FI
    p61CA(v1)
  END p3F4A

INTERNAL

  p402E PROCEDURE (a1 WORD) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
  ENTRY
    r := 0
    IF a1 <> 0 THEN
      v1 := BYTE (a1 / %0100)
      IF v1 < 2 THEN r := 1 FI
    FI
  END p402E

GLOBAL

  p4068 PROCEDURE (a1 WORD, a2 PSPEC) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    r := 0
    IF a1 <> 0 ANDIF (pEFB8(a2) <> 1 ORIF p402E(a1) <> 0) ANDIF (pEFE4(a2) <> 1 ORIF pE592(a1) <> 0) THEN
      v1 := pE560(a1)
      v1b := pEF8C(a2)
      DO
        IF v1 >= v1b THEN EXIT FI
        a1 := pE50C(a1, 0)
        a1 := pE50C(a1, %20)
        v1 := pE560(a1)
        IF a1 = 0 THEN RETURN FI
      OD
      r := 1
    FI
  END p4068

END clearreg

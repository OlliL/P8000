! Conversion.p: /usr/lib/plzcg2 0xa476..0xa922 (PLZ/SYS), its data 0x8728..0x8804. !

conversion MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  RNG RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5E32 PROCEDURE (PDESC BYTE)
  p5ECE PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pE560 PROCEDURE (WORD) RETURNS (BYTE)
  pED52 PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pEF8C PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFB8 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFE4 PROCEDURE (PSPEC) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  x8837 ARRAY [40 RNG]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Conversion.p%T1.1 11/05/81 12:08:20 - 87wega3.2c.%00'

INTERNAL

  pA476 PROCEDURE (a1 BYTE, a2 PSPEC) RETURNS (r PSPEC)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    IF a1
    CASE %3D %41 %3C %44 THEN
      v1 := 1
    CASE %3E %3F %45 %43 THEN
      v1 := 3
    CASE %42 %40 %46 %47 THEN
      v1 := 7
    ELSE
      p13F6(%41)
    FI
    IF a1
    CASE %3D %3C THEN
      v1b := 3
      v2 := pEFB8(a2)
    CASE %41 %3F %44 %43 THEN
      v1b := 7
      v2 := pEFB8(a2)
    CASE %40 %47 THEN
      v1b := 0
      v2 := pEFB8(a2)
    CASE %3E %42 %45 %46 THEN
      v1b := 0
      v2 := 1
    FI
    r := pEE1A(0, v1, pED52(pEF8C(a2), v1b), v2, pEFE4(a2))
  END pA476

  pA57A PROCEDURE (a1 BYTE, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p5C5E(a2)
    IF a1
    CASE %3D %3F %3C %43 THEN
      v1 := pE50C(v1, %20)
    CASE %41 %44 THEN
      v1 := pE50C(v1, %20)
      v1 := pE50C(v1, %20)
    CASE %3E %40 %45 %47 THEN
      v1 := pE50C(v1, %40)
    CASE %42 %46 THEN
      v1 := pE50C(v1, %40)
      v1 := pE50C(v1, %40)
    ELSE
      p13F6(%41)
    FI
    p5ECE(a2, v1)
    p5E32(a2, pE560(v1))
    r := a2
  END pA57A

  pA656 PROCEDURE (a1 BYTE, a2 PDESC)
  LOCAL
    v1 PDESC
    v2 WORD
    v3 WORD
    v4 BYTE
  ENTRY
    v1 := p6130(2, 0)
    v2 := p5C5E(a2)
    IF a1
    CASE %41 THEN
      v3 := pE50C(v2, %40)
      v3 := pE50C(v3, %30)
      p5ECE(v1, v3)
      p5E32(v1, 1)
      p2D52(%25, 1, v1, v1)
    FI
    IF a1
    CASE %3D %41 %3F THEN
      v3 := pE50C(v2, %30)
      p5ECE(v1, v3)
      p5E32(v1, pE560(v3))
      p2D52(%25, pE560(v3), v1, v1)
    FI
    IF a1
    CASE %44 THEN
      v3 := pE50C(v2, %40)
      v4 := 1
      p5ECE(v1, v3)
      p5E32(v1, 3)
      p2D52(%0A, v4, v1, NIL)
    FI
    IF a1
    CASE %3C %44 %43 THEN
      p5ECE(v1, v2)
      p5E32(v1, pE560(v2))
      v4 := pE560(pE50C(v2, %30))
      p2D52(%0A, v4, v1, NIL)
    FI
    p61CA(v1)
  END pA656

GLOBAL

  pA80C PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 BYTE
  ENTRY
    v2 := pF69C(a1)
    IF v2
    CASE %48 %49 THEN
      r := p6F2E(pF7D0(a1, 0), a2)
    ELSE
      v1 := pA476(v2, a2)
      pDFAC
      r := p6F2E(pF7D0(a1, 0), v1)
      pE044
      r := p569E(r, v1)
      r := pA57A(v2, r)
      pA656(v2, r)
      pEEF2(v1)
    FI
  END pA80C

  pA8C0 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1 = %3E THEN
      r := %17
    ELSE
      r := 0
    FI
    DO
      IF x8837[r].b1 >= a2 THEN EXIT FI
      r += 1
    OD
    IF x8837[r].b0 > a2 THEN r := %27 FI
  END pA8C0

END conversion

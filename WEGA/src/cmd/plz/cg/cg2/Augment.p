! Augment.p: /usr/lib/plzcg2 0x2f46..0x3472 (PLZ/SYS), its data 0x61ea..0x62e6. !

augment MODULE

TYPE
  PB ^BYTE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]

EXTERNAL
  p0A68 PROCEDURE (BYTE)
  p0F78 PROCEDURE (BYTE PB)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5C06 PROCEDURE (PDESC) RETURNS (WORD)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5CB6 PROCEDURE (PDESC) RETURNS (WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE066 PROCEDURE
  pE0CE PROCEDURE RETURNS (BYTE)
  pE352 PROCEDURE (WORD) RETURNS (BYTE)
  pE3A6 PROCEDURE (WORD BYTE)
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pEF60 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEF8C PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFB8 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFE4 PROCEDURE (PSPEC) RETURNS (BYTE)
  pF1A8 PROCEDURE (INTEGER)
  x03B2 BYTE
  x03D0 BYTE
  d6682 DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Augment.p%T1.1 11/05/81 12:05:07 - 87wega3.2c.%00'
  x621C ARRAY [* BYTE] := 'SavePair calls DescC%R%00'
  x6232 ARRAY [* BYTE] := 'SavePair calls DescC%R%00'
  x6248 ARRAY [* BYTE] := 'SavePair calls DescC%R%00'
  x625E ARRAY [* BYTE] := 'RestorePair calls DescC%R%00'
  x6277 ARRAY [* BYTE] := 'RestorePair calls DescC%R%00'
  x6290 ARRAY [* BYTE] := 'RestorePair calls DescC%R%00%00'

GLOBAL

  p2F46 PROCEDURE
  ENTRY
    p0A68(%FD)
  END p2F46

  p2F5A PROCEDURE
  ENTRY
    p0A68(x03B2)
  END p2F5A

  p2F6E PROCEDURE (a1 PDESC)
  ENTRY
    IF a1 <> NIL THEN
      IF p5AEE(a1)
      CASE 2 THEN
        pE3A6(p5C5E(a1), 0)
      FI
      IF p5AEE(a1)
      CASE 5 7 THEN
        pE3A6(p5CB6(a1), 0)
      FI
      IF p5AEE(a1)
      CASE 3 6 7 THEN
        pE3A6(p5C06(a1), 0)
      FI
    FI
  END p2F6E

INTERNAL

  p300E PROCEDURE (a1 WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 PDESC
  ENTRY
    v1 := pE50C(a1, %30)
    v2 := pE50C(a1, %40)
    IF pE352(v1) + pE352(v2) * 2
    CASE 0 THEN
      IF x03D0 = 1 THEN p0F78(2, #x621C[0]) FI
      v3 := p6130(2, 7)
      p5ECE(v3, a1)
      p2D52(%19, 7, #d6682, v3)
      pF1A8(4)
    CASE 1 THEN
      IF x03D0 = 1 THEN p0F78(2, #x6232[0]) FI
      v3 := p6130(2, 3)
      p5ECE(v3, v2)
      p2D52(%19, 3, #d6682, v3)
      pF1A8(2)
    CASE 2 THEN
      IF x03D0 = 1 THEN p0F78(2, #x6248[0]) FI
      v3 := p6130(2, 3)
      p5ECE(v3, v1)
      p2D52(%19, 3, #d6682, v3)
      pF1A8(2)
    CASE 3 THEN
      v3 := NIL
    FI
    p61CA(v3)
  END p300E

  p3164 PROCEDURE (a1 WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 PDESC
  ENTRY
    v1 := pE50C(a1, %30)
    v2 := pE50C(a1, %40)
    IF pE352(v1) + pE352(v2) * 2
    CASE 0 THEN
      IF x03D0 = 1 THEN p0F78(2, #x625E[0]) FI
      v3 := p6130(2, 7)
      p5ECE(v3, a1)
      p2D52(%18, 7, v3, #d6682)
      pF1A8(-4)
    CASE 1 THEN
      IF x03D0 = 1 THEN p0F78(2, #x6277[0]) FI
      v3 := p6130(2, 3)
      p5ECE(v3, v2)
      p2D52(%18, 3, v3, #d6682)
      pF1A8(-2)
    CASE 2 THEN
      IF x03D0 = 1 THEN p0F78(2, #x6290[0]) FI
      v3 := p6130(2, 3)
      p5ECE(v3, v1)
      p2D52(%18, 3, v3, #d6682)
      pF1A8(-2)
    CASE 3 THEN
      v3 := NIL
    FI
    p61CA(v3)
  END p3164

GLOBAL

  p32C0 PROCEDURE
  LOCAL
    v1 WORD
  ENTRY
    v1 := 8
    DO
      IF pE352(v1) = 0 THEN
        p300E(pE50C(v1, %30))
        p300E(pE50C(v1, %40))
      FI
      IF v1 = %0208 THEN EXIT FI
      v1 += %0100
    OD
    IF x03B2 = 0 THEN p300E(pE50C(%0308, %30)) FI
    pE066
  END p32C0

  p3344 PROCEDURE (a1 PSPEC, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    v2 PSPEC
  ENTRY
    pE044
    IF pE0CE = 1 THEN
      r := a2
    ELSE
      v2 := pEE1A(0, pEF60(a1), pEF8C(a1), pEFB8(a1), pEFE4(a1))
      IF p5AEE(a2) <> 2 THEN
        pDFAC
        r := p569E(a2, v2)
        pE044
      ELSE
        r := a2
      FI
      IF x03B2 = 0 THEN p3164(pE50C(%0308, %30)) FI
      v1 := %0208
      DO
        IF pE352(v1) = 0 THEN
          p3164(pE50C(v1, %40))
          p3164(pE50C(v1, %30))
        FI
        IF v1 = 8 THEN EXIT FI
        v1 -= %0100
      OD
      pEEF2(v2)
    FI
  END p3344

END augment

! Multiple.p: /usr/lib/plzcg2 0x8e68..0x9922 (PLZ/SYS), its data 0x86aa..0x86e8. !

multiple MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p2DC6 PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  p2F6E PROCEDURE (PDESC)
  p4330 PROCEDURE (PSPEC) RETURNS (PDESC)
  p448C PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p5F8E PROCEDURE (PDESC WORD)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pBCE0 PROCEDURE (PDESC) RETURNS (PDESC WORD WORD)
  pBDA2 PROCEDURE RETURNS (WORD)
  pCDA6 PROCEDURE (PNODE PDESC PDESC) RETURNS (PDESC PDESC)
  pCDFE PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pF1A8 PROCEDURE (INTEGER)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7A4 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF858 PROCEDURE (PNODE) RETURNS (WORD)
  x03B2 BYTE
  x03B3 BYTE
  x03B4 BYTE
  d6672 DESC
  d6692 DESC
  d66A2 DESC
  d66B2 DESC
  d6762 DESC
  d67A2 DESC
  d67B2 DESC
  s9F42 SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Multiple.p%T1.1 11/05/81 12:14:18 - 87wega3.2c.%00'

INTERNAL

  p8E68 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %24 THEN
      r := %0E
    CASE %29 THEN
      r := 6
    ELSE
      p13F6(%73)
    FI
  END p8E68

GLOBAL

  p8EAC PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    u1 ARRAY [4 BYTE]
    v3 PSPEC
    v4 PDESC
    v5 PDESC
    v6 PDESC
    v7 PDESC
    v8 PDESC
    off INTEGER
  ENTRY
    a2 := pEE1A(6, %10, 0, 0, 0)
    pDFAC
    v4 := p6F2E(pF7D0(a1, 0), a2)
    pE044
    pDFAC
    v5 := p6F2E(pF7D0(a1, 1), a2)
    pE044
    v8 := p4330(#s9F42)
    p5F8E(#d66B2, pF7A4(a1))
    p2D52(%0E, 3, v8, #d66B2)
    v3 := pEE1A(0, x03B3, 0, 0, 1)
    v6 := p4330(v3)
    v7 := p4330(v3)
    IF pF7A4(a1) AND 1 = 1 THEN
      off := INTEGER (pF7A4(a1) + 1)
    ELSE
      off := INTEGER pF7A4(a1)
    FI
    p5F8E(#d66B2, WORD off)
    p2D52(%0E, x03B3, v6, #d6692)
    p2D52(0, x03B4, #d6672, #d66B2)
    p2D52(%0E, x03B3, v7, #d6692)
    p2D52(0, x03B4, #d6672, #d66B2)
    v6 := p448C(v6, NIL)
    v7 := p448C(v7, NIL)
    p2DC6(%2C, 1, v6, v7, v8, #d6762)
    p5F8E(#d67A2, WORD p8E68(pF69C(a1)))
    p5F8E(#d67B2, pF778(a1))
    p2D52(%0C, 0, #d67A2, #d67B2)
    pF1A8((-off) * 2)
    pEEF2(v3)
    p61CA(v4)
    p61CA(v5)
    p61CA(v6)
    p61CA(v7)
    p61CA(v8)
    r := NIL
  END p8EAC

  p90D6 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
    v4 PDESC
    v5 PDESC
  ENTRY
    v1 := pEE1A(0, x03B3, 0, 0, 1)
    v2 := pEE1A(5, x03B3, 0, 0, 1)
    pDFAC
    v3 := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(v3)
    v4 := p6F2E(pF7D0(a1, 1), v1)
    pE044
    pDFAC
    p2F6E(v4)
    v3 := p569E(v3, v1)
    v3 := p569E(v3, v2)
    pE044
    pDFAC
    p2F6E(v3)
    v4 := p569E(v4, v1)
    v4 := p569E(v4, v2)
    pE044
    pDFAC
    p2F6E(v3)
    p2F6E(v4)
    v5 := p4330(#s9F42)
    p5F8E(#d66B2, pF7A4(a1))
    p2D52(%0E, 3, v5, #d66B2)
    pE044
    p2DC6(%2C, 1, v3, v4, v5, #d6762)
    p5F8E(#d67A2, WORD p8E68(pF69C(a1)))
    p5F8E(#d67B2, pF778(a1))
    p2D52(%0C, 0, #d67A2, #d67B2)
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v3)
    p61CA(v4)
    p61CA(v5)
    r := NIL
  END p90D6

  p929C PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    u1 WORD
    v4 PDESC
    v5 PDESC
    v6 PDESC
    v7 PDESC
    v8 PDESC
  ENTRY
    v1 := pEE1A(0, x03B3, 0, 0, 1)
    v2 := pEE1A(5, x03B3, 0, 0, 1)
    pDFAC
    v4 := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(v4)
    v5 := p6F2E(pF7D0(a1, 1), v1)
    pE044
    pDFAC
    p2F6E(v5)
    v4 := p569E(v4, v1)
    v4 := p569E(v4, v2)
    pE044
    pDFAC
    p2F6E(v4)
    v5 := p569E(v5, v1)
    v5 := p569E(v5, v2)
    pE044
    v6, v7 := pCDA6(a1, v4, v5)
    pDFAC
    p2F6E(v7)
    p2F6E(v6)
    v8 := p4330(#s9F42)
    p5F8E(#d66B2, pF778(a1))
    p2D52(%0E, 3, v8, #d66B2)
    pE044
    p2DC6(%2B, 1, v6, v7, v8, NIL)
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v6)
    p61CA(v7)
    p61CA(v8)
    r := NIL
  END p929C

  p9436 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
    v4 PDESC
    v5 PDESC
    v6 WORD
    v7 BYTE
  ENTRY
    v7 := 0
    IF pF858(a1) <> %FFFF THEN v7 := 1 FI
    v1 := pEE1A(0, x03B3, 0, 0, 1)
    v2 := pEE1A(5, x03B3, 0, 0, 1)
    pDFAC
    v3 := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    v3 := p569E(v3, v1)
    v3 := p569E(v3, v2)
    pE044
    pDFAC
    p2F6E(v3)
    v5 := p4330(#s9F42)
    p5F8E(#d66B2, pF778(a1))
    p2D52(%0E, 3, v5, #d66B2)
    IF pF778(a1) AND 1 = 1 THEN
      v6 := pF778(a1) + 1
    ELSE
      v6 := pF778(a1)
    FI
    IF v7 = 0 THEN
      p5F8E(#d66B2, v6)
      p2D52(%23, 3, #d6672, #d66B2)
    FI
    v4 := p4330(v1)
    p2D52(%0E, x03B3, v4, #d6692)
    IF v7 = 1 THEN
      p5F8E(#d66B2, pF858(a1))
      IF x03B2 = 1 THEN p5ECE(v4, p5C5E(v4) + 2) FI
      p2D52(0, 3, v4, #d66B2)
      IF x03B2 = 1 THEN p5ECE(v4, p5C5E(v4) - 2) FI
    FI
    v4 := p448C(v4, NIL)
    pE044
    p2DC6(%2B, 1, v4, v3, v5, NIL)
    IF v7 = 0 THEN pF1A8(INTEGER v6) FI
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v3)
    p61CA(v4)
    p61CA(v5)
    IF v7 = 1 THEN
      r := NIL
    ELSE
      r := #d66A2
    FI
  END p9436

  p968E PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PSPEC
    v4 PSPEC
    v5 PSPEC
    v6 PDESC
    v7 PDESC
    v8 PDESC
    v9 PDESC
    v10 PDESC
    v11 WORD
    v12 WORD
    v13 WORD
    v14 BYTE
    v15 WORD
    v16 WORD
  ENTRY
    v14 := 0
    v3 := pEE1A(0, x03B3, 0, 0, 1)
    v4 := pEE1A(5, x03B3, 0, 0, 1)
    v5 := pEE1A(6, %10, 0, 0, 0)
    v1, v2 := pCDFE(a1, v3, v5)
    pDFAC
    v6 := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(v6)
    v7 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    v9, v8 := pCDA6(a1, v6, v7)
    IF v8 = NIL THEN
      v8, v12, v13 := pBCE0(v8)
      v14 := 1
    FI
    pDFAC
    v9 := p569E(v9, v3)
    v9 := p569E(v9, v4)
    pE044
    pDFAC
    p2F6E(v9)
    v10 := p4330(#s9F42)
    p5F8E(#d66B2, pF778(a1))
    p2D52(%0E, 3, v10, #d66B2)
    v8 := p4330(v3)
    p2D52(%0E, x03B3, v8, #d6692)
    v8 := p448C(v8, NIL)
    pE044
    IF pF778(a1) AND 1 = 1 THEN
      v11 := pF778(a1) + 1
    ELSE
      v11 := pF778(a1)
    FI
    v16 := pBDA2
    IF v14 = 1 ANDIF v12 AND 1 = 1 ANDIF v16 = 1 THEN
      v15 := v11 - 2
      p5F8E(#d66B2, v15)
    ELSE
      v15 := v11
      p5F8E(#d66B2, v11)
    FI
    p2D52(0, 3, #d6672, #d66B2)
    p2DC6(%2B, 1, v9, v8, v10, NIL)
    pF1A8(INTEGER (-v15))
    pEEF2(v3)
    pEEF2(v4)
    pEEF2(v5)
    p61CA(v8)
    p61CA(v9)
    p61CA(v10)
    r := NIL
  END p968E

END multiple

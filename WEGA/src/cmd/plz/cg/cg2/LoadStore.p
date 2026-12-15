! LoadStore.p: /usr/lib/plzcg2 0x7b9c..0x87f6 (PLZ/SYS), its data 0x84a4..0x853e. !

loadstore MODULE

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
  p2F6E PROCEDURE (PDESC)
  p3E3E PROCEDURE (WORD)
  p4330 PROCEDURE (PSPEC) RETURNS (PDESC)
  p4674 PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p481E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p49A0 PROCEDURE (PDESC PDESC) RETURNS (BYTE)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B22 PROCEDURE (PDESC) RETURNS (BYTE)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5D9A PROCEDURE (PDESC BYTE)
  p5E32 PROCEDURE (PDESC BYTE)
  p5E62 PROCEDURE (PDESC BYTE)
  p5E90 PROCEDURE (PDESC BYTE WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p5EFE PROCEDURE (PDESC WORD)
  p5F2E PROCEDURE (PDESC WORD)
  p5F5E PROCEDURE (PDESC BYTE)
  p5F8E PROCEDURE (PDESC WORD)
  p603A PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  p79A8 PROCEDURE (WORD) RETURNS (WORD WORD)
  p7B70 PROCEDURE (BYTE) RETURNS (BYTE)
  pB1A8 PROCEDURE (WORD)
  pB2C4 PROCEDURE (PNODE) RETURNS (BYTE)
  pBCE0 PROCEDURE (PDESC) RETURNS (PDESC WORD WORD)
  pBDA2 PROCEDURE RETURNS (WORD)
  pCCCA PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  pCD4E PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pCDA6 PROCEDURE (PNODE PDESC PDESC) RETURNS (PDESC PDESC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pEF36 PROCEDURE (PSPEC) RETURNS (BYTE)
  pF1A8 PROCEDURE (INTEGER)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF6F4 PROCEDURE (PNODE) RETURNS (BYTE)
  pF74C PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pFB8C PROCEDURE (PNODE BYTE)
  x03B2 BYTE
  x03B3 BYTE
  x03BA WORD
  x03BC WORD
  x03CE BYTE
  d67A2 DESC
  d67B2 DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/LoadStore.p%T1.2 02/07/82 11:11:33 - 87wega3.2c.%00'
  x84E4 ARRAY [8 BYTE] := [5 0 5 ...]

GLOBAL

  p7B9C PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
    v4 PDESC
    v5 BYTE
    v5b BYTE
    v6 PNODE
    v7 PNODE
  ENTRY
    v6 := pF7D0(a1, 0)
    v7 := pF7D0(a1, 1)
    v5 := pF6C8(a1)
    v1 := pEE1A(2, v5, 0, 0, 0)
    pDFAC
    r := p6F2E(v6, v1)
    IF p5AEE(r) = 2 ANDIF pF6C8(pF7D0(v6, 0)) = %FF ANDIF pF6C8(pF7D0(v7, 0)) = %FF THEN
      p2F6E(r)
      v2 := pEE1A(0, v5, 0, 1, 1)
      v4 := p4330(v2)
      p2D52(%0E, v5, v4, r)
      p61CA(r)
      r := v4
      pEEF2(v2)
    FI
    pE044
    pDFAC
    p2F6E(r)
    v3 := p6F2E(v7, v1)
    pE044
    r, v1, v3, v1 := pCCCA(a1, r, v1, v3, v1)
    IF p5AEE(v3) = 1 ANDIF p5AEE(r) <> 1 ANDIF v5 <> 7 THEN
      r := p569E(r, v1)
      IF p5AEE(r) = 2 THEN
        v5b := 6
      ELSE
        v5b := 7
      FI
      p2D52(v5b, v5, r, v3)
    ELSE
      v2 := pEE1A(0, v5, 0, 0, 0)
      pDFAC
      p2F6E(v3)
      r := p569E(r, v2)
      pE044
      pDFAC
      p2F6E(r)
      v3 := p569E(v3, v1)
      pE044
      p2D52(6, v5, r, v3)
      pEEF2(v2)
    FI
    p5F8E(#d67A2, WORD p7B70(pF69C(a1)))
    p5F8E(#d67B2, pF778(a1))
    p2D52(%0C, 0, #d67A2, #d67B2)
    pEEF2(v1)
    p61CA(v3)
    p61CA(r)
    r := NIL
  END p7B9C

  p7E28 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    p5F8E(#d67A2, 8)
    p5F8E(#d67B2, pF778(a1))
    p2D52(%0C, 0, #d67A2, #d67B2)
    r := NIL
  END p7E28

  p7E72 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    p5F8E(#d67B2, pF778(a1))
    p2D52(%29, 0, #d67B2, NIL)
  END p7E72

INTERNAL

  p7EAA PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    r := x84E4[a1]
  END p7EAA

GLOBAL

  p7ECC PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := pF778(a1)
    IF pF6C8(a1) = 1 THEN v1 := WORD (BYTE v1) FI
    r := p6130(1, pF6C8(a1))
    p5F8E(r, v1)
  END p7ECC

  p7F28 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    IF pF6F4(a1)
    CASE 2 3 THEN
      r := p6130(4, pF6C8(a1))
      p5E90(r, pF6F4(a1), pF778(a1))
      p5E62(r, 1)
    CASE 4 THEN
      v1, v2 := p79A8(pF778(a1))
      IF x03CE AND x03B2 = 1 THEN
        r := p6130(6, pF6C8(a1))
        p5E90(r, 4, v2)
        p5EFE(r, x03BA)
        p5F5E(r, 0)
      ELSE
        r := p6130(5, pF6C8(a1))
        p5E90(r, 4, v2)
        p5ECE(r, x03BC)
        p5F5E(r, 0)
      FI
      p5E62(r, 1)
    ELSE
      p13F6(%68)
    FI
  END p7F28

  p8058 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
  ENTRY
    v1 := pEE1A(p7EAA(pEF36(a2)), x03B3, 0, 0, 1)
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    r := p569E(r, v1)
    p5E62(r, 1)
    p5E32(r, pF6C8(a1))
    pEEF2(v1)
  END p8058

  p80E8 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    IF pF6F4(a1)
    CASE 2 3 THEN
      r := p6130(4, pF6C8(a1))
      p5E90(r, pF6F4(a1), pF778(a1))
    CASE 4 THEN
      v1, v2 := p79A8(pF778(a1))
      IF x03CE AND x03B2 = 1 THEN
        r := p6130(6, pF6C8(a1))
        p5E90(r, 4, v2)
        p5EFE(r, x03BA)
        p5F5E(r, 0)
      ELSE
        r := p6130(5, pF6C8(a1))
        p5E90(r, 4, v2)
        p5F2E(r, x03BC)
        p5F5E(r, 0)
      FI
    ELSE
      p13F6(%64)
    FI
  END p80E8

INTERNAL

  p8200 PROCEDURE (a1 PDESC, a2 WORD) RETURNS (r PDESC)
  ENTRY
    IF p5AEE(a1)
    CASE 4 5 6 THEN
      p603A(a1, a2)
      r := a1
    CASE 3 THEN
      p5D9A(a1, 6)
      p5E90(a1, 0, 0)
      p5F8E(a1, a2)
      r := a1
    CASE 7 THEN
      p603A(a1, a2)
      r := a1
    ELSE
      p13F6(%67)
    FI
  END p8200

  p82A0 PROCEDURE (a1 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PDESC
    v3 WORD
  ENTRY
    v1 := pEE1A(0, 7, 0, 0, 0)
    r := p4330(v1)
    v3 := p5C5E(r)
    p3E3E(pE50C(v3, %30))
    v2 := p6130(2, 3)
    p5ECE(v2, pE50C(v3, %40))
    p2D52(%0E, 3, v2, a1)
    pEEF2(v1)
    p61CA(v2)
  END p82A0

GLOBAL

  p833E PROCEDURE (a1 PNODE)
  LOCAL
    v1 BYTE
    v2 PNODE
    v3 PNODE
  ENTRY
    v1 := pF74C(a1)
    v2 := pF7D0(a1, 0)
    v3 := pF7D0(a1, 1)
    IF v1 = 0 THEN
      pFB8C(v3, %10)
      IF pB2C4(v3) > 1 THEN pFB8C(v2, %10) FI
    ELSE
      IF v1 = 1 THEN
        pFB8C(v2, %10)
        IF pB2C4(v2) > 1 THEN pFB8C(v3, %10) FI
      FI
    FI
  END p833E

  p83D6 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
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
    u1 WORD
    v12 WORD
    v13 WORD
    v14 BYTE
    v15 WORD
  ENTRY
    p833E(a1)
    v14 := 0
    v3 := pEE1A(5, x03B3, 0, 0, 1)
    v4 := pEE1A(7, pF6C8(a1), 0, 0, 0)
    v1, v2 := pCD4E(a1, v3, v4)
    pDFAC
    v6 := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(v6)
    v7 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    v8, v9 := pCDA6(a1, v6, v7)
    IF v9 = NIL THEN
      v9, v12, v13 := pBCE0(v9)
      v14 := 1
    FI
    pDFAC
    p2F6E(v9)
    v8 := p569E(v8, v3)
    pE044
    pDFAC
    p2F6E(v8)
    IF p5AEE(v8)
    CASE 6 7 THEN
      IF p5AEE(v9)
      CASE 1 8 THEN
        pEEF2(v4)
        v4 := pEE1A(0, pF6C8(a1), 0, 0, 0)
      ELSE
      FI
    FI
    IF (v14 <> 1 ORIF p5AEE(v9) <> 8 ORIF v12 <> 1) ANDIF (p5AEE(v9) <> 2 ORIF p5B22(v9) <> 1) THEN
      v9 := p569E(v9, v4)
    FI
    pE044
    IF p5AEE(v9) = 8 THEN
      IF pF6C8(a1) = 7 ANDIF p49A0(v9, v8) = 1 THEN
        v5 := pEE1A(0, 7, 0, 0, 0)
        v9 := p481E(v9, v5)
        pEEF2(v5)
      FI
      IF pF6C8(a1) = 1 THEN
        v15 := pBDA2
        IF v14 = 1 ANDIF v12 = 1 ANDIF v13 AND 1 = 0 THEN
          v5 := pEE1A(0, 1, 0, 1, 0)
          v9 := p4674(v9, v5)
          pEEF2(v5)
        ELSE
          v5 := pEE1A(0, 1, 0, 0, 0)
          v9 := p481E(v9, v5)
          pEEF2(v5)
        FI
      FI
    FI
    IF p5AEE(v9)
    CASE 1 THEN
      IF p5B22(v9) = 7 THEN
        pDFAC
        p2F6E(v8)
        v10 := p82A0(v9)
        pE044
        p2D52(%20, 7, v8, v10)
        p61CA(v10)
      ELSE
        p2D52(%21, p5B22(v9), v8, v9)
      FI
    CASE 8 THEN
      IF v14 = 1 ANDIF pF6C8(a1) = 1 THEN
        p2D52(%20, 1, v8, v9)
        IF v13 AND 1 = 0 ANDIF v15 = 0 THEN pB1A8(%FFFE) FI
      ELSE
        p2D52(%18, pF6C8(a1), v8, v9)
        IF v14 = 0 THEN
          IF pF6C8(a1)
          CASE 3 THEN
            pF1A8(-2)
          CASE 7 THEN
            pF1A8(-4)
          FI
        FI
      FI
    ELSE
      p2D52(%20, pF6C8(a1), v8, v9)
    FI
    pEEF2(v3)
    pEEF2(v4)
    p61CA(v8)
    p61CA(v9)
    r := NIL
  END p83D6

END loadstore

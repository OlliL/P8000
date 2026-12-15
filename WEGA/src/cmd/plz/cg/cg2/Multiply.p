! Multiply.p: /usr/lib/plzcg2 0x9922..0xa476 (PLZ/SYS), its data 0x86e8..0x8728. !

multiply MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p2F6E PROCEDURE (PDESC)
  p3E3E PROCEDURE (WORD)
  p3F4A PROCEDURE (WORD)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B22 PROCEDURE (PDESC) RETURNS (BYTE)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5E32 PROCEDURE (PDESC BYTE)
  p5ECE PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pCCCA PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  pCD4E PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE3A6 PROCEDURE (WORD BYTE)
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pE560 PROCEDURE (WORD) RETURNS (BYTE)
  pED52 PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  pED82 PROCEDURE (BYTE) RETURNS (BYTE)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pEF8C PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFB8 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFE4 PROCEDURE (PSPEC) RETURNS (BYTE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF720 PROCEDURE (PNODE) RETURNS (BYTE)
  pF74C PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  d66D2 DESC
  d66E2 DESC
  d6702 DESC
  d6712 DESC
  d6772 DESC
  d6782 DESC
  d6792 DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Multiply.p%T1.1 11/05/81 12:14:47 - 87wega3.2c.%00'

INTERNAL

  p9922 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r1 PSPEC, r2 PSPEC)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    v1 := pF6C8(a1)
    IF v1 = 1 THEN
      v2 := 1
      v1b := 7
    ELSE
      v2 := pEFB8(a2)
      v1b := pED82(v1)
    FI
    r1 := pEE1A(0, v1, pED52(v1b, pEF8C(a2)), v2, pEFE4(a2))
    IF v1 = 1 THEN
      r2 := pEE1A(0, v1, 3, 1, 0)
    ELSE
      r2 := pEE1A(2, v1, 0, 0, 0)
    FI
    r1, r2 := pCD4E(a1, r1, r2)
  END p9922

  p9A18 PROCEDURE (a1 PDESC, a2 PSPEC, a3 PNODE) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    r := p569E(a1, a2)
    IF p5B22(r) = 1 THEN
      v1 := p5C5E(r)
      v1 := pE50C(v1, %20)
      IF pF720(a3) = 1 THEN
        p3F4A(v1)
      ELSE
        p3E3E(pE50C(v1, %30))
      FI
      p5ECE(r, v1)
      p5E32(r, 3)
    FI
  END p9A18

  p9AAC PROCEDURE (a1 PDESC, a2 PNODE)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p5C5E(a1)
    v1 := pE50C(v1, %40)
    IF pF6C8(a2) = 1 THEN v1 := pE50C(v1, %40) FI
    p5ECE(a1, v1)
    p5E32(a1, pE560(v1))
  END p9AAC

  p9B14 PROCEDURE (a1 PDESC)
  LOCAL
    v1 WORD
  ENTRY
    IF p5AEE(a1) = 2 THEN
      v1 := p5C5E(a1)
      IF pE560(v1) = 1 THEN v1 := pE50C(v1, %20) FI
      IF pE50C(v1, %10) <> 0 THEN RETURN FI
    FI
    p2F6E(a1)
  END p9B14

  p9B74 PROCEDURE (a1 PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p5C5E(a1)
    v1 := pE50C(v1, %20)
    p5ECE(a1, v1)
    p5E32(a1, pE560(v1))
  END p9B74

GLOBAL

  p9BBC PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
  ENTRY
    v1, v2 := p9922(a1, a2)
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(r)
    v3 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    r, v1, v3, v2 := pCCCA(a1, r, v1, v3, v2)
    pDFAC
    p9B14(v3)
    r := p9A18(r, v1, a1)
    pE044
    p2F6E(r)
    v3 := p9A18(v3, v2, a1)
    p9B74(r)
    p2D52(%14, p5B22(v3), r, v3)
    p9AAC(r, a1)
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v3)
  END p9BBC

INTERNAL

  p9CE0 PROCEDURE (a1 PDESC, a2 PSPEC, a3 PNODE) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    IF pF74C(a3) = 1 ANDIF p5AEE(a1) = 2 THEN
      r := p569E(a1, a2)
      v1 := p5C5E(r)
      v1 := pE50C(v1, %20)
      IF pF6C8(a3) = 1 THEN v1 := pE50C(v1, %20) FI
      pE3A6(v1, 0)
    ELSE
      r := a1
      p2F6E(r)
    FI
  END p9CE0

  p9D86 PROCEDURE (a1 PDESC, a2 PSPEC, a3 PNODE) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    r := p569E(a1, a2)
    v1 := p5C5E(r)
    v1 := pE50C(v1, %20)
    IF pF720(a3) = 1 THEN
      p3F4A(v1)
    ELSE
      p3E3E(pE50C(v1, %30))
    FI
    IF pF6C8(a3) = 1 THEN
      v1 := pE50C(v1, %20)
      IF pF720(a3) = 1 THEN
        p3F4A(v1)
      ELSE
        p3E3E(pE50C(v1, %30))
      FI
    FI
    p5ECE(r, v1)
    p5E32(r, pE560(v1))
  END p9D86

  p9E5A PROCEDURE (a1 PDESC, a2 BYTE)
  LOCAL
    v1 WORD
  ENTRY
    IF p5B22(a1) = 1 THEN
      v1 := p5C5E(a1)
      v1 := pE50C(v1, %20)
      IF a2 = 1 THEN
        p3F4A(v1)
      ELSE
        p3E3E(pE50C(v1, %30))
      FI
      p5ECE(a1, v1)
      p5E32(a1, pE560(v1))
    FI
  END p9E5A

  p9ED6 PROCEDURE (a1 PDESC, a2 PNODE)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p5C5E(a1)
    IF pF69C(a2) = %34 THEN
      v1 := pE50C(v1, %30)
    ELSE
      v1 := pE50C(v1, %40)
    FI
    IF pF6C8(a2) = 1 THEN v1 := pE50C(v1, %40) FI
    p5ECE(a1, v1)
    p5E32(a1, pE560(v1))
  END p9ED6

  p9F5E PROCEDURE (a1 PDESC, a2 PDESC, a3 PNODE)
  LOCAL
    v1 PDESC
    v2 PDESC
    v3 BYTE
  ENTRY
    v3 := p5B22(a2)
    v1 := p6130(2, v3)
    p5ECE(v1, pE50C(p5C5E(a1), %40))
    v2 := p6130(2, v3)
    p5ECE(v2, pE50C(p5C5E(a1), %30))
    p2D52(%24, v3, a2, NIL)
    p2D52(%0D, 0, #d6792, #d66E2)
    p2D52(9, v3, a1, a2)
    IF pF69C(a3) = %33 THEN
      IF v3 = 7 THEN
        p2D52(%0D, 0, #d6772, #d6712)
      ELSE
        p2D52(%0D, 0, #d6772, #d6702)
      FI
      p2D52(6, v3, v1, a2)
      IF v3 = 7 THEN
        p2D52(%0D, 0, #d6782, #d66E2)
      ELSE
        p2D52(%0D, 0, #d6782, #d66D2)
      FI
      p2D52(0, v3, v2, #d66D2)
      p2D52(%0E, v3, v1, v2)
    ELSE
      p2D52(%0D, 0, #d6772, #d6702)
      p2D52(6, v3, v1, a2)
      p2D52(%0D, 0, #d6782, #d66D2)
      p2D52(%23, v3, v1, a2)
      p2D52(%0E, v3, v2, v1)
    FI
    p61CA(v1)
    p61CA(v2)
  END p9F5E

  pA124 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r1 PSPEC, r2 PSPEC)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    v1 := pF6C8(a1)
    IF v1 = 1 THEN
      v2 := 1
      v1b := 7
    ELSE
      v2 := pEFB8(a2)
      v1b := pED82(v1)
    FI
    r1 := pEE1A(0, v1, pED52(v1, v1b), v2, pEFE4(a2))
    IF v1 = 1 THEN
      r2 := pEE1A(0, 1, 3, 1, 0)
    ELSE
      IF pF720(a1) = 0 THEN
        r2 := pEE1A(0, v1, 0, 0, 0)
      ELSE
        r2 := pEE1A(2, v1, 0, 0, 0)
      FI
    FI
    r1, r2 := pCD4E(a1, r1, r2)
  END pA124

  pA238 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  ENTRY
    IF pF74C(a1) = 1 THEN
      r := pF7D0(a1, 1)
    ELSE
      r := pF7D0(a1, 0)
    FI
  END pA238

GLOBAL

  pA27A PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
    v4 BYTE
    v5 INTEGER
    v6 PNODE
  ENTRY
    v1, v2 := pA124(a1, a2)
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    r := p9CE0(r, v1, a1)
    v3 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    r, v1, v3, v2 := pCCCA(a1, r, v1, v3, v2)
    pDFAC
    p2F6E(v3)
    r := p9D86(r, v1, a1)
    pE044
    p2F6E(r)
    v3 := p569E(v3, v2)
    p9E5A(v3, pF720(a1))
    v4 := pF6C8(a1)
    IF pF720(a1) = 1 THEN
      IF v4 = 1 THEN v4 := 3 FI
      p2D52(9, v4, r, v3)
    ELSE
      v6 := pA238(a1)
      IF pF672(v6) = 0 THEN
        IF pF6C8(a1)
        CASE 1 THEN
          v5 := 1
        CASE 3 THEN
          v5 := INTEGER pF778(v6)
        CASE 7 THEN
          v5 := 1
        FI
        IF v5 >= 0 THEN
          IF v4 = 1 THEN v4 := 3 FI
          p2D52(9, v4, r, v3)
        ELSE
          p9F5E(r, v3, a1)
        FI
      ELSE
        p9F5E(r, v3, a1)
      FI
    FI
    p9ED6(r, a1)
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v3)
  END pA27A

END multiply

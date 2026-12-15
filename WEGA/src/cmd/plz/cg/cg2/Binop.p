! Binop.p: /usr/lib/plzcg2 0x3472..0x3bf6 (PLZ/SYS), its data 0x62e6..0x6362. !

binop MODULE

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
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pCCCA PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  pCD4E PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pEF8C PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFB8 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFE4 PROCEDURE (PSPEC) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  x03B3 BYTE
  d66D2 DESC
  d6702 DESC
  d6722 DESC
  d6742 DESC
  d6752 DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Binop.p%T1.1 11/05/81 12:05:35 - 87wega3.2c.%00'

INTERNAL

  p3472 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %30 THEN
      r := 0
    CASE %31 THEN
      r := %23
    CASE %35 THEN
      r := 1
    CASE %36 THEN
      r := %17
    CASE %37 THEN
      r := %25
    ELSE
      p13F6(%23)
    FI
  END p3472

  p34CE PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := 0
    IF pF6C8(a1) = 7 THEN
      IF pF69C(a1)
      CASE %35 %36 %37 THEN
        r := 1
      FI
    FI
  END p34CE

  p351A PROCEDURE (a1 BYTE, a2 PDESC, a3 PDESC)
  LOCAL
    v1 PDESC
    v2 PDESC
  ENTRY
    v1 := p6130(2, 3)
    v2 := p6130(2, 3)
    p5ECE(v1, pE50C(p5C5E(a2), %40))
    p5ECE(v2, pE50C(p5C5E(a3), %40))
    p2D52(a1, 3, v1, v2)
    p5ECE(v1, pE50C(p5C5E(a2), %30))
    p5ECE(v2, pE50C(p5C5E(a3), %30))
    p2D52(a1, 3, v1, v2)
    p61CA(v1)
    p61CA(v2)
  END p351A

  p35F4 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r1 PSPEC, r2 PSPEC)
  ENTRY
    r1 := pEE1A(0, pF6C8(a1), pEF8C(a2), pEFB8(a2), pEFE4(a2))
    IF p34CE(a1) = 1 THEN
      r2 := pEE1A(0, pF6C8(a1), 0, 0, 0)
    ELSE
      r2 := pEE1A(2, pF6C8(a1), 0, 0, 0)
    FI
    r1, r2 := pCD4E(a1, r1, r2)
  END p35F4

GLOBAL

  p36BE PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
  ENTRY
    v1, v2 := p35F4(a1, a2)
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(r)
    v3 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    r, v1, v3, v2 := pCCCA(a1, r, v1, v3, v2)
    pDFAC
    p2F6E(v3)
    r := p569E(r, v1)
    pE044
    pDFAC
    p2F6E(r)
    v3 := p569E(v3, v2)
    pE044
    IF p34CE(a1) = 1 THEN
      p351A(p3472(pF69C(a1)), r, v3)
    ELSE
      p2D52(p3472(pF69C(a1)), pF6C8(a1), r, v3)
    FI
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v3)
  END p36BE

  p3816 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 WORD
  ENTRY
    v1 := pEE1A(0, x03B3, pEF8C(a2), 1, pEFE4(a2))
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    r := p569E(r, v1)
    v2 := p5C5E(r)
    v2 := pE50C(v2, %30)
    v2 := pE50C(v2, %40)
    p3E3E(v2)
    pEEF2(v1)
  END p3816

INTERNAL

  p38E0 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %39 THEN
      r := %15
    CASE %3A THEN
      r := 5
    ELSE
      p13F6(%24)
    FI
  END p38E0

GLOBAL

  p3924 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PDESC
    v3 BYTE
    v3b BYTE
  ENTRY
    v3 := pF6C8(a1)
    v1 := pEE1A(0, v3, pEF8C(a2), pEFB8(a2), pEFE4(a2))
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    r := p569E(r, v1)
    IF v3 = 7 THEN
      v2 := p6130(2, 3)
      p5ECE(v2, pE50C(p5C5E(r), %30))
    ELSE
      v2 := r
    FI
    v3b := pF69C(a1)
    IF v3b = %38 THEN
      IF v3
      CASE 1 THEN
        p2D52(2, 1, v2, #d6722)
      CASE 3 7 THEN
        p2D52(2, 3, v2, #d6742)
      FI
      IF v3 = 7 THEN
        p2D52(%0D, 0, #d6752, #d6702)
      ELSE
        p2D52(%0D, 0, #d6752, #d66D2)
        v3b := %39
      FI
    FI
    IF v3
    CASE 1 3 THEN
      p2D52(p38E0(v3b), v3, v2, NIL)
    CASE 7 THEN
      IF v3b
      CASE %3A THEN
        p2D52(5, 3, v2, NIL)
        p5ECE(v2, pE50C(p5C5E(v2), %10))
        p2D52(5, 3, v2, NIL)
        p61CA(v2)
      CASE %39 THEN
        pDFAC
        p2F6E(r)
        p61CA(v2)
        v2 := p4330(v1)
        p3E3E(p5C5E(v2))
        p2D52(%23, 7, v2, r)
        pE044
        p61CA(r)
        r := v2
      CASE %38 THEN
        pDFAC
        p2F6E(r)
        p61CA(v2)
        v2 := p4330(v1)
        p3E3E(p5C5E(v2))
        p2D52(%23, 7, v2, r)
        p2D52(%0E, 7, r, v2)
        pE044
        p61CA(v2)
      ELSE
      FI
    FI
    pEEF2(v1)
  END p3924

END binop

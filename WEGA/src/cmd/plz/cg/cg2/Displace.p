! Displace.p: /usr/lib/plzcg2 0x620e..0x6ba4 (PLZ/SYS), its data 0x69f6..0x6a6a. !

displace MODULE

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
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B88 PROCEDURE (PDESC) RETURNS (BYTE)
  p5BBC PROCEDURE (PDESC) RETURNS (WORD)
  p5C06 PROCEDURE (PDESC) RETURNS (WORD)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5CB6 PROCEDURE (PDESC) RETURNS (WORD)
  p5D42 PROCEDURE (PDESC) RETURNS (WORD)
  p5D9A PROCEDURE (PDESC BYTE)
  p5E90 PROCEDURE (PDESC BYTE WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p5F2E PROCEDURE (PDESC WORD)
  p5F5E PROCEDURE (PDESC BYTE)
  p5F8E PROCEDURE (PDESC WORD)
  p603A PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pCDA6 PROCEDURE (PNODE PDESC PDESC) RETURNS (PDESC PDESC)
  pCDFE PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE352 PROCEDURE (WORD) RETURNS (BYTE)
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pF178 PROCEDURE RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  x03B2 BYTE
  x03B3 BYTE
  x03B4 BYTE
  x03BA WORD
  x03BC WORD
  s9F12 SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Displace.p%T1.1 11/05/81 12:09:45 - 87wega3.2c.%00'

INTERNAL

  p620E PROCEDURE (a1 WORD) RETURNS (r BYTE)
  ENTRY
    r := pE352(a1)
  END p620E

  p622E PROCEDURE (a1 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    r := p6130(2, x03B4)
    v1 := p5CB6(a1)
    p5ECE(r, v1)
  END p622E

  p626A PROCEDURE (a1 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    r := p6130(2, x03B4)
    v1 := p5C06(a1)
    IF x03B2 = 1 THEN v1 := pE50C(v1, %40) FI
    p5ECE(r, v1)
  END p626A

  p62BE PROCEDURE (a1 PDESC, a2 PDESC) RETURNS (r PDESC)
  ENTRY
    IF p5AEE(a2)
    CASE 1 THEN
      p603A(a1, p5D42(a2))
    ELSE
      pDFAC
      p2F6E(a1)
      a2 := p569E(a2, #s9F12)
      pE044
      p5D9A(a1, 5)
      p5F2E(a1, p5C5E(a2))
    FI
    p61CA(a2)
    r := a1
  END p62BE

  p635E PROCEDURE (a1 PDESC, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
  ENTRY
    IF p5AEE(a2)
    CASE 1 THEN
      p603A(a1, p5D42(a2))
    CASE 2 THEN
      p5D9A(a1, 7)
      p5F2E(a1, p5C5E(a2))
    ELSE
      IF p620E(p5C06(a1)) = 1 THEN
        v1 := p626A(a1)
        p2D52(0, x03B4, v1, a2)
        p61CA(v1)
      ELSE
        pDFAC
        p2F6E(a1)
        a2 := p569E(a2, #s9F12)
        pE044
        p5D9A(a1, 7)
        p5F2E(a1, p5C5E(a2))
      FI
    FI
    p61CA(a2)
    r := a1
  END p635E

  p645A PROCEDURE (a1 PDESC, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
  ENTRY
    IF p5AEE(a2)
    CASE 1 THEN
      p603A(a1, p5D42(a2))
    CASE 2 THEN
      v1 := p622E(a1)
      p2D52(0, x03B4, a2, v1)
      p61CA(v1)
      IF p5B88(a1) = 4 ANDIF p5CB6(a1) = x03BC THEN p603A(a1, pF178) FI
      p5F2E(a1, p5C5E(a2))
    ELSE
      IF p620E(p5CB6(a1)) = 1 THEN
        v1 := p622E(a1)
        p2D52(0, x03B4, v1, a2)
        p61CA(v1)
      ELSE
        pDFAC
        p2F6E(a1)
        a2 := p569E(a2, #s9F12)
        pE044
        v1 := p622E(a1)
        p2D52(0, x03B4, a2, v1)
        p61CA(v1)
        IF p5B88(a1) = 4 ANDIF p5CB6(a1) = x03BC THEN p603A(a1, pF178) FI
        p5F2E(a1, p5C5E(a2))
      FI
    FI
    p61CA(a2)
    r := a1
  END p645A

  p65E0 PROCEDURE (a1 PDESC, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
  ENTRY
    IF p5AEE(a2)
    CASE 1 THEN
      p5D9A(a1, 6)
      p5F8E(a1, p5D42(a2))
    CASE 2 THEN
      IF p620E(p5C06(a1)) = 1 THEN
        v1 := p626A(a1)
        p2D52(0, x03B4, v1, a2)
        p61CA(v1)
      ELSE
        p5D9A(a1, 7)
        p5F2E(a1, p5C5E(a2))
      FI
    ELSE
      IF p620E(p5C06(a1)) = 1 THEN
        v1 := p626A(a1)
        p2D52(0, x03B4, v1, a2)
        p61CA(v1)
      ELSE
        pDFAC
        p2F6E(a1)
        a2 := p569E(a2, #s9F12)
        pE044
        p5D9A(a1, 7)
        p5F2E(a1, p5C5E(a2))
      FI
    FI
    p61CA(a2)
    r := a1
  END p65E0

  p6724 PROCEDURE (a1 PDESC, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
  ENTRY
    IF p5AEE(a2)
    CASE 1 THEN
      p603A(a1, p5D42(a2))
    CASE 2 THEN
      IF p620E(p5CB6(a1)) = 1 THEN
        v1 := p622E(a1)
        p2D52(0, x03B4, v1, a2)
        p61CA(v1)
      ELSE
        v1 := p622E(a1)
        p2D52(0, x03B4, a2, v1)
        p61CA(v1)
        p5F2E(a1, p5C5E(a2))
      FI
    ELSE
      IF p620E(p5CB6(a1)) = 1 THEN
        v1 := p622E(a1)
        p2D52(0, x03B4, v1, a2)
        p61CA(v1)
      ELSE
        pDFAC
        p2F6E(a1)
        a2 := p569E(a2, #s9F12)
        pE044
        v1 := p622E(a1)
        p2D52(0, x03B4, a2, v1)
        p61CA(v1)
        p5F2E(a1, p5C5E(a2))
      FI
    FI
    p61CA(a2)
    r := a1
  END p6724

GLOBAL

  p6892 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PSPEC
    v4 PSPEC
    v5 PDESC
    v6 PDESC
    v7 PDESC
    v8 PDESC
  ENTRY
    v3 := pEE1A(5, x03B3, 0, 0, 1)
    v4 := pEE1A(2, x03B4, 0, 0, 1)
    v1, v2 := pCDFE(a1, v3, v4)
    pDFAC
    v5 := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(v5)
    v6 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    v7, v8 := pCDA6(a1, v5, v6)
    pDFAC
    p2F6E(v8)
    v7 := p569E(v7, v3)
    pE044
    pDFAC
    p2F6E(v7)
    v8 := p569E(v8, v4)
    pE044
    IF p5AEE(v7)
    CASE 4 THEN
      r := p62BE(v7, v8)
    CASE 6 THEN
      r := p635E(v7, v8)
    CASE 3 THEN
      r := p65E0(v7, v8)
    CASE 5 THEN
      r := p645A(v7, v8)
    CASE 7 THEN
      r := p6724(v7, v8)
    FI
    pEEF2(v1)
    pEEF2(v2)
  END p6892

  p6A1A PROCEDURE (a1 PDESC)
  LOCAL
    v1 PDESC
    v2 PDESC
    v3 WORD
  ENTRY
    IF a1 <> NIL ANDIF p5AEE(a1) = 7 THEN
      IF p5B88(a1) = 4 ANDIF p5C06(a1) = x03BA THEN
        v3 := pF178
      ELSE
        v3 := 0
      FI
      IF p5D42(a1) + p5BBC(a1) + v3 <> 0 THEN
        v2 := p6130(1, x03B4)
        p5F8E(v2, p5D42(a1) + v3)
        p5E90(v2, p5B88(a1), p5BBC(a1))
        p5F5E(a1, 0)
        p5E90(a1, 0, 0)
        IF p620E(p5CB6(a1)) = 1 THEN
          v1 := p622E(a1)
          p2D52(0, x03B4, v1, v2)
          p61CA(v1)
        ELSE
          pDFAC
          p2F6E(a1)
          v2 := p569E(v2, #s9F12)
          pE044
          v1 := p622E(a1)
          p2D52(0, x03B4, v2, v1)
          p61CA(v1)
          p5F2E(a1, p5C5E(v2))
        FI
        p61CA(v2)
      FI
    FI
  END p6A1A

END displace

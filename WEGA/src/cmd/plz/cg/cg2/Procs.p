! Procs.p: /usr/lib/plzcg2 0xd96e..0xdfac (PLZ/SYS), its data 0x9b1e..0x9c50. !

procs MODULE

TYPE
  PB ^BYTE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p0A68 PROCEDURE (BYTE)
  p0AB0 PROCEDURE (WORD)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p32C0 PROCEDURE
  p3344 PROCEDURE (PSPEC PDESC) RETURNS (PDESC)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5922 PROCEDURE (BYTE)
  p5E62 PROCEDURE (PDESC BYTE)
  p5E90 PROCEDURE (PDESC BYTE WORD)
  p5EFE PROCEDURE (PDESC WORD)
  p5F8E PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  p7712 PROCEDURE
  p7932 PROCEDURE
  pB1A8 PROCEDURE (WORD)
  pB604 PROCEDURE (PNODE WORD) RETURNS (INTEGER)
  pBBCA PROCEDURE (PNODE PDESC) RETURNS (PDESC)
  pBDE0 PROCEDURE (PNODE PDESC) RETURNS (PDESC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pE9DA PROCEDURE
  pF010 PROCEDURE (PSPEC WORD)
  pF038 PROCEDURE (PSPEC WORD)
  pF060 PROCEDURE (PSPEC WORD)
  pF088 PROCEDURE (PSPEC WORD)
  pF1F2 PROCEDURE (WORD)
  pF240 PROCEDURE
  pF28C PROCEDURE
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF6F4 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF82C PROCEDURE (PNODE) RETURNS (WORD)
  pF858 PROCEDURE (PNODE) RETURNS (WORD)
  pF884 PROCEDURE (PNODE) RETURNS (BYTE)
  pF8B0 PROCEDURE (PNODE) RETURNS (WORD)
  pF8DC PROCEDURE (PNODE) RETURNS (BYTE)
  x03B2 BYTE
  x03BE WORD
  x03DC ARRAY [256 BYTE]
  x04DC BYTE
  d66A2 DESC
  d66B2 DESC
  x9B18 WORD
  s9F22 SPEC
  s9F62 SPEC
  s9F72 SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/Procs.p%T1.2 02/07/82 11:12:52 - 87wega3.2c.%00'

GLOBAL
  x9B5A WORD

INTERNAL
  y9B5C ARRAY [19 BYTE] := [%FE 8 %0D 6 %19 7 3 %0E 2 %0C %FD 6 %19 7 3 %0E 2 %0C %FD]
  x9B6F ARRAY [59 BYTE] := [6 %19 7 3 %0E 2 %0C 6 %0E 7 2 %0C 2 %0E %FE 8 %0F %FD 9 %0B 3 2 %0F 1 0 1 0 4 %FE %0B %0D
      7 %1B 0 %0C 0 1 0 8 %FD 9 %0B 3 2 %0F 1 0 1 0 4 7 %1B 0 %0C 0 1 0 8 %FD]
  x9BAA ARRAY [70 BYTE] := [6 %0E 7 2 %0E 2 %0C 6 %18 7 2 %0C 3 %0E 7 %1B 0 %0C 0 1 0 8 %FD 6 %18 3 2 0 3 %0F %FE 8
      %0F 6 %19 3 3 %0F 2 0 6 %19 3 3 %0F 2 %0E 6 %0E 3 2 %0E 2 %0F %FD 6 %19 3 3 %0F 2 %0E 6 %0E 3 2 %0E 2 %0F %FD]
  x9BF0 ARRAY [62 BYTE] := [6 %19 3 3 %0F 2 %0E 6 %0E 3 2 %0E 2 %0F %FE 8 %0F %FD 6 %18 3 2 %0E 3 %0F 6 %18 3 2 1 3
      %0F %FE %0B %0F 9 %0C 0 %0C 0 1 0 8 3 1 %FD 6 %18 3 2 %0E 3 %0F 7 %1B 0 %0C 0 1 0 8 %FD]
  x9C2E ARRAY [24 BYTE] := [6 %0E 3 2 %0F 2 %0E 6 %18 3 2 %0E 3 %0F 7 %1B 0 %0C 0 1 0 8 %FD 0]

INTERNAL

  pD96E PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD)
  ENTRY
    IF a3 > 0 THEN
      IF a3 > %10 THEN
        IF a1 = %0B THEN
          a1 := 0
        ELSE
          a1 := %23
        FI
      FI
      p0A68(a1)
      p0A68(3)
      p0A68(2)
      p0A68(a2)
      p0A68(1)
      p0A68(0)
      p0A68(1)
      p0AB0(a3)
    FI
  END pD96E

  pD9E6 PROCEDURE (a1 PB, a2 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    DO
      IF a1^
      CASE %FD THEN
        EXIT
      CASE %FE THEN
        p0A68(%FF)
        a1 := INC a1
        v1 := a1^
        a1 := INC a1
        v1b := a1^
        pD96E(v1, v1b, a2)
        a1 := INC a1
      ELSE
        v2 := a1^
        a1 := INC a1
        p0A68(%FF)
        DO
          IF v2 = 0 THEN EXIT FI
          p0A68(a1^)
          a1 := INC a1
          v2 -= 1
        OD
      FI
    OD
  END pD9E6

GLOBAL

  pDA8A PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PB
    u1 ARRAY [6 BYTE]
  ENTRY
    x03DC[x04DC] := 0
    x9B5A := pF778(a1)
    pE9DA
    IF x03B2 = 1 THEN
      v1 := #x9B6F[0]
    ELSE
      v1 := #x9BF0[0]
    FI
    pD9E6(v1, x9B5A + %0C)
    p5922(1)
    p7712
    r := NIL
  END pDA8A

  pDB06 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PB
  ENTRY
    p7932
    IF x03DC[x04DC] = 1 THEN p5922(0) FI
    IF x03B2 = 1 THEN
      v1 := #x9BAA[0]
    ELSE
      v1 := #x9C2E[0]
    FI
    pD9E6(v1, pF778(a1))
    p0A68(%FC)
    r := NIL
    x04DC += 1
  END pDB06

  pDB7E PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PSPEC
    v4 PNODE
    k BYTE
    v6 WORD
    v7 WORD
    v8 WORD
    v9 PDESC
    v10 WORD
    v11 BYTE
  ENTRY
    p32C0
    v1 := #s9F22
    pF240
    v10 := WORD pB604(a1, x9B18)
    k := 0
    v11 := 0
    DO
      v4 := pF7D0(a1, k)
      IF v4 = NIL THEN EXIT FI
      IF pF6C8(v4) = %FF ANDIF k = 0 THEN
        k += 1
      ELSE
        IF pF884(v4) > 1 ANDIF (pF884(v4) <> 2 ORIF pF672(v4) <> %22) THEN v11 += 1 FI
        IF v11 > 1 THEN EXIT FI
        k += 1
      FI
    OD
    k := 0
    v6 := 0
    v2 := #s9F62
    v3 := #s9F72
    DO
      v4 := pF7D0(a1, k)
      IF v4 = NIL THEN EXIT FI
      pDFAC
      r := p6F2E(v4, v1)
      IF k = 0 ANDIF r = NIL ORIF r = NIL THEN
        k += 1
        pE044
      ELSE
        IF v11 > 1 THEN
          IF pF82C(v4) <> %FFFF THEN
            r := p569E(r, v1)
            v7 := pF8B0(v4)
            v7 += v7 AND 1
            v6 += v7
          ELSE
            pF038(v3, pF858(v4) + v6)
            pF060(v3, pF8B0(v4))
            r := p569E(r, v3)
          FI
        ELSE
          IF pF82C(v4) <> %FFFF THEN
            pF010(v2, pF82C(v4))
            pF060(v2, pF8B0(v4))
            r := p569E(r, v2)
          ELSE
            pF038(v3, pF858(v4))
            pF060(v3, pF8B0(v4))
            r := p569E(r, v3)
          FI
        FI
        p61CA(r)
        pE044
        k += 1
      FI
    OD
    IF v11 > 1 THEN
      k := pF8DC(a1) - 1
      v8 := v6
      DO
        IF SHORT_INTEGER k < 0 THEN EXIT FI
        v4 := pF7D0(a1, k)
        IF pF6C8(v4) = %FF ANDIF k = 0 THEN EXIT FI
        IF pF672(v4) = %22 THEN
          k -= 1
        ELSE
          r := p6130(8, 3)
          p5E62(r, 1)
          p5EFE(r, x03BE)
          IF pF82C(v4) <> %FFFF THEN
            pF010(v2, pF82C(v4))
            pF060(v2, pF8B0(v4))
            pF088(v2, v8)
            v9 := p569E(r, v2)
            p61CA(v9)
          FI
          v7 := pF8B0(v4)
          v7 += v7 AND 1
          v8 -= v7
          k -= 1
        FI
      OD
    FI
    r := p6130(4, 0)
    p5E90(r, pF6F4(a1), pF778(a1))
    p2D52(3, 0, r, NIL)
    p61CA(r)
    pB1A8(-v10)
    pF1F2(-v10)
    r := #d66A2
    r := pBBCA(a1, r)
    pF28C
    r := pBDE0(a1, r)
    r := p3344(a2, r)
  END pDB7E

  pDF62 PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    v1 := pF778(a1)
    p5F8E(#d66B2, v1)
    IF v1 <= %10 THEN
      v2 := 8
    ELSE
      v2 := %23
    FI
    r := NIL
  END pDF62

END procs

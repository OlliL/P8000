! Coerce.p: /usr/lib/plzcg2 0x4120..0x5922 (PLZ/SYS), its data 0x63ea..0x65da. !

coerce MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p2E62 PROCEDURE (BYTE BYTE PDESC PDESC)
  p2EC2 PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  p4068 PROCEDURE (WORD PSPEC) RETURNS (BYTE)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B22 PROCEDURE (PDESC) RETURNS (BYTE)
  p5B56 PROCEDURE (PDESC) RETURNS (BYTE)
  p5C06 PROCEDURE (PDESC) RETURNS (WORD)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5CB6 PROCEDURE (PDESC) RETURNS (WORD)
  p5D9A PROCEDURE (PDESC BYTE)
  p5E32 PROCEDURE (PDESC BYTE)
  p5E62 PROCEDURE (PDESC BYTE)
  p5E90 PROCEDURE (PDESC BYTE WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p5EFE PROCEDURE (PDESC WORD)
  p5F2E PROCEDURE (PDESC WORD)
  p5F5E PROCEDURE (PDESC BYTE)
  p5F8E PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  pB1A8 PROCEDURE (WORD)
  pE260 PROCEDURE (BYTE BYTE BYTE) RETURNS (WORD)
  pE352 PROCEDURE (WORD) RETURNS (BYTE)
  pE3A6 PROCEDURE (WORD BYTE)
  pE448 PROCEDURE (WORD)
  pE50C PROCEDURE (WORD BYTE) RETURNS (WORD)
  pE560 PROCEDURE (WORD) RETURNS (BYTE)
  pE5D2 PROCEDURE (WORD WORD) RETURNS (BYTE)
  pE632 PROCEDURE (WORD) RETURNS (WORD)
  pEB92 PROCEDURE (PDESC) RETURNS (PDESC)
  pED52 PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pEF36 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEF60 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEF8C PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFB8 PROCEDURE (PSPEC) RETURNS (BYTE)
  pEFE4 PROCEDURE (PSPEC) RETURNS (BYTE)
  pF0B0 PROCEDURE (PSPEC) RETURNS (WORD)
  pF0DC PROCEDURE (PSPEC) RETURNS (WORD)
  pF108 PROCEDURE (PSPEC) RETURNS (WORD)
  pF1A8 PROCEDURE (INTEGER)
  x03B2 BYTE
  x03B3 BYTE
  x03B4 BYTE
  x03BE WORD
  x03C0 WORD
  d6652 DESC
  d6682 DESC
  d66B2 DESC
  d66C2 DESC
  d66F2 DESC
  s9F32 SPEC
  s9F42 SPEC
  s9F52 SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/Coerce.p%T1.2 02/07/82 11:06:43 - 87wega3.2c.%00'
  x6427 ARRAY [10 ARRAY [2 ARRAY [9 BYTE]]] := [[[1 2 6 %0F 3 3 3 3 1] [1 1 1 2 2 2 2 2 9]] [[1 ...] ...] [[1 0 6 %0F
      3 3 3 3 1] [1 1 1 %10 %10 %10 2 2 9]] [[1 1 7 0 0 0 %0E %0E 1] [1 1 1 8 8 8 8 8 %0A]] [[1 0 6 %0F 3 3 3 3 1] [1
      1 1 %10 %10 %10 %10 %10 9]] [[1 1 7 0 0 0 0 0 1] [1 1 1 8 8 8 8 8 %0A]] [[1 4 4 4 5 5 5 5 1] [1 1 1 %0C %0C %0C
      %0D %0D 0]] [[1 0 6 %0F 3 3 3 3 1] [1 1 1 2 2 2 2 2 %0B]] [[1 %16 %16 %16 %15 %15 %15 %15 1] [1 1 1 %16 %16 %16
      %16 %16 %11]] [[1 %17 %17 %17 %18 %18 %18 %18 1] [1 1 1 %19 %19 %19 %1A %1A %12]]]

INTERNAL

  p4120 PROCEDURE (a1 WORD, a2 BYTE) RETURNS (r WORD)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := pE560(a1)
    r := a1
    DO
      IF v1 <= a2 THEN EXIT FI
      r := pE50C(r, %40)
      v1 := pE560(r)
    OD
  END p4120

  p417E PROCEDURE (a1 PSPEC) RETURNS (r WORD)
  ENTRY
    r := pE260(pED52(pEF60(a1), pEF8C(a1)), pEFB8(a1), pEFE4(a1))
    IF r = 0 THEN p13F6(%38) FI
    IF pEF8C(a1) > pEF60(a1) THEN r := p4120(r, pEF60(a1)) FI
    pE3A6(r, 0)
  END p417E

  p422E PROCEDURE (a1 PDESC) RETURNS (r WORD)
  ENTRY
    r := p5C06(a1)
    IF r = 0 ORIF pE352(r) = 0 THEN r := 0 FI
    IF r = 0 ANDIF x03B3 = x03B4 THEN
      r := p5CB6(a1)
      IF r = 0 ORIF pE352(r) = 0 THEN r := 0 FI
    FI
  END p422E

  p42A0 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r WORD)
  ENTRY
    r := p422E(a1)
    IF p4068(r, a2) = 0 THEN r := 0 FI
    IF r = 0 THEN r := pE260(x03B3, pEFB8(a2), pEFE4(a2)) FI
    IF r = 0 THEN p13F6(%38) FI
    pE3A6(r, 0)
  END p42A0

GLOBAL

  p4330 PROCEDURE (a1 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p417E(a1)
    r := p6130(2, pEF60(a1))
    p5ECE(r, v1)
  END p4330

INTERNAL

  p4372 PROCEDURE (a1 WORD, a2 PSPEC) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
  ENTRY
    r := 0
    v1 := pEF8C(a2)
    IF v1
    CASE 0 THEN
      r := 1
    CASE 1 3 7 %0F THEN
      DO
        IF a1 = 0 THEN RETURN FI
        IF pE560(a1) = v1 THEN EXIT FI
        a1 := pE50C(a1, 0)
        a1 := pE50C(a1, %20)
      OD
      IF pE352(a1) = 1 THEN r := 1 FI
    FI
  END p4372

  p4402 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    IF p4068(p5C5E(a1), a2) <> 1 ORIF p4372(p5C5E(a1), a2) <> 1 THEN
      r := p4330(a2)
      p2D52(%0E, pEF60(a2), r, a1)
      p61CA(a1)
    ELSE
      r := a1
    FI
  END p4402

GLOBAL

  p448C PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    IF pE560(p5C5E(a1)) = x03B3 THEN
      r := p6130(3, x03B3)
      p5EFE(r, p5C5E(a1))
    ELSE
      p13F6(%39)
    FI
    p61CA(a1)
  END p448C

INTERNAL

  p44EA PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    r := p6130(2, x03B3)
    p5ECE(r, p5C06(a1))
    p61CA(a1)
  END p44EA

  p452A PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    u1 WORD
  ENTRY
    IF p5AEE(a1) = 3 ANDIF p5B56(a1) = 0 THEN a1 := p44EA(a1, a2) FI
    IF p5AEE(a1) = 2 ANDIF p5B22(a1) = 1 THEN
      a1 := p4402(a1, #s9F52)
      v1 := p5C5E(a1)
      v1 := pE50C(v1, %20)
      p5ECE(a1, v1)
      p5E32(a1, 3)
    FI
    IF p5AEE(a1)
    CASE 1 THEN
      p2D52(%1A, 3, #d6682, a1)
      IF p5B22(a1) = 7 THEN p2D52(%1A, 3, #d6682, #d66C2) FI
    ELSE
      p2D52(%19, p5B22(a1), #d6682, a1)
    FI
    IF p5B22(a1)
    CASE 1 3 THEN
      pF1A8(2)
    CASE 7 THEN
      pF1A8(4)
    FI
    r := NIL
    p61CA(a1)
  END p452A

GLOBAL

  p4674 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
  ENTRY
    v1 := pEB92(a1)
    IF v1 = a1 THEN
      r := p4330(a2)
      p2D52(%0E, pEF60(a2), r, v1)
      p61CA(v1)
    ELSE
      IF pE352(p5C5E(v1)) = 0 THEN
        r := p4330(a2)
        p2D52(%0E, pEF60(a2), r, v1)
        p61CA(v1)
      ELSE
        r := p4402(v1, a2)
      FI
    FI
  END p4674

INTERNAL

  p4720 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p42A0(a1, a2)
    r := p6130(2, x03B3)
    p5ECE(r, v1)
    p2D52(%0F, 0, r, a1)
    p61CA(a1)
  END p4720

  p477C PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    r := pEB92(a1)
  END p477C

  p479E PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p42A0(a1, a2)
    r := p6130(2, x03B3)
    p5ECE(r, v1)
    p2D52(%0E, x03B3, r, a1)
    p5ECE(r, 0)
    p5D9A(r, 3)
    p5EFE(r, v1)
    p61CA(a1)
  END p479E

GLOBAL

  p481E PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 BYTE
    u1 BYTE
    v2 BYTE
    v2b BYTE
    v3 PSPEC
    v4 BYTE
  ENTRY
    v2 := pEF60(a2)
    v1 := pEF8C(a2)
    v4 := pEFB8(a2)
    v2b := v2
    IF v2b = 1 THEN
      v2b := 3
      v4 := 1
    FI
    v3 := pEE1A(0, v2b, v1, v4, pEFE4(a2))
    r := p4330(v3)
    p2D52(%18, v2b, r, a1)
    IF v2 = 1 THEN
      p5ECE(r, pE50C(p5C5E(r), %40))
      p5E32(r, 1)
    FI
    IF v2b
    CASE 3 THEN
      pF1A8(-2)
    CASE 7 THEN
      pF1A8(-4)
    FI
    p61CA(a1)
    pEEF2(v3)
  END p481E

INTERNAL

  p4920 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    r := p481E(a1, a2)
    r := p448C(r, a2)
  END p4920

  p4956 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    IF pEF60(a2) = 1 THEN
      r := p481E(a1, a2)
    ELSE
      r := a1
    FI
  END p4956

GLOBAL

  p49A0 PROCEDURE (a1 PDESC, a2 PDESC) RETURNS (r BYTE)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
  ENTRY
    IF p5AEE(a1) = 8 THEN
      v1 := p5C06(a1)
    ELSE
      p13F6(%3A)
    FI
    IF p5AEE(a2)
    CASE 3 6 7 THEN
      v2 := p5C06(a2)
    ELSE
      v2 := 0
    FI
    IF p5AEE(a2)
    CASE 5 7 THEN
      v3 := p5CB6(a2)
    ELSE
      v3 := 0
    FI
    IF pE5D2(v1, v2) = 1 ORIF pE5D2(v1, v3) = 1 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p49A0

INTERNAL

  p4A6E PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    IF p5B22(a1)
    CASE 1 THEN
      a1 := p4674(a1, #s9F52)
      p5E32(a1, 3)
      p5ECE(a1, pE50C(p5C5E(a1), %20))
    CASE 7 THEN
      IF p49A0(#d6652, a1) = 1 THEN a1 := p4674(a1, #s9F32) FI
    FI
    p2D52(%19, p5B22(a1), #d6682, a1)
    IF p5B22(a1)
    CASE 3 THEN
      pF1A8(2)
    CASE 7 THEN
      pF1A8(4)
    FI
    p61CA(a1)
    r := NIL
  END p4A6E

  p4B52 PROCEDURE (a1 PDESC, a2 PSPEC, a3 WORD) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
  ENTRY
    v1 := p6130(5, p5B22(a1))
    p5F2E(v1, x03BE)
    p5E90(v1, 4, pF0DC(a2))
    IF p5B22(a1)
    CASE 1 THEN
      a1 := p4674(a1, #s9F52)
      p5E32(a1, 3)
      p5ECE(a1, pE50C(p5C5E(a1), %20))
    CASE 3 THEN
      a1 := p4674(a1, #s9F42)
    CASE 7 THEN
      a1 := p4674(a1, #s9F32)
    FI
    IF a3 = 0 THEN
      p2D52(%19, p5B22(a1), #d6682, a1)
    ELSE
      p2D52(%20, p5B22(a1), v1, a1)
    FI
    IF a3 = 0 THEN
      IF p5B22(a1)
      CASE 3 THEN
        pF1A8(2)
      CASE 7 THEN
        pF1A8(4)
      FI
    FI
    p61CA(a1)
    p61CA(v1)
    r := NIL
  END p4B52

  p4CA4 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    v2 PDESC
  ENTRY
    v1 := pF0B0(a2)
    r := p6130(2, pE560(v1))
    p5ECE(r, v1)
    v2 := p6130(5, 3)
    p5E90(v2, 4, 1)
    p5F2E(v2, x03BE)
    p2E62(%0E, 1, r, v2)
    pB1A8(%FFFE)
    pF1A8(-2)
    p61CA(v2)
    p61CA(a1)
  END p4CA4

  p4D46 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    r := p6130(2, 3)
    p5ECE(r, pF0B0(a2))
    p2E62(%18, 3, r, a1)
    pF1A8(-2)
    p61CA(a1)
  END p4D46

  p4DA2 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    u1 WORD
  ENTRY
    r := p6130(2, 7)
    p5ECE(r, pF0B0(a2))
    p2E62(%18, 7, r, a1)
    pF1A8(-4)
    p61CA(a1)
  END p4DA2

  p4DFE PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
    v2 PDESC
  ENTRY
    r := p6130(2, 3)
    p5ECE(r, %0102)
    v1 := p6130(3, x03B3)
    p5EFE(v1, x03BE)
    v2 := #d66F2
    p2EC2(%13, 0, r, v1, v2, NIL)
    pB1A8(%FFF8)
    pF1A8(-8)
    p61CA(v1)
    p61CA(a1)
  END p4DFE

  p4E98 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := pF0B0(a2)
    IF pE560(v1)
    CASE 1 THEN
      r := p4CA4(a1, a2)
    CASE 3 THEN
      r := p4D46(a1, a2)
    CASE 7 THEN
      r := p4DA2(a1, a2)
    CASE %0F THEN
      r := p4DFE(a1, a2)
    ELSE
      p13F6(%3B)
    FI
  END p4E98

  p4F26 PROCEDURE (a1 PDESC, a2 PSPEC, a3 BYTE) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
    v2 PDESC
    v3 PDESC
    v4 WORD
    v5 WORD
  ENTRY
    IF a3 = 3 THEN
      v5 := 2
    ELSE
      v5 := 4
    FI
    v4 := pF0DC(a2)
    v1 := p6130(2, a3)
    p5ECE(v1, v5)
    v2 := p6130(3, x03B3)
    p5EFE(v2, x03BE)
    p5E62(v2, 1)
    v3 := p6130(5, a3)
    p5F2E(v3, x03BE)
    p5E90(v3, 4, v4)
    p2E62(%18, a3, v1, v2)
    IF a3 = 3 THEN
      pF1A8(-2)
    ELSE
      pF1A8(-4)
    FI
    IF v4 <> 0 THEN
      p2E62(%20, a3, v3, v1)
      r := v3
      p61CA(v2)
    ELSE
      p2E62(%20, a3, v2, v1)
      r := v2
      p61CA(v3)
    FI
    p61CA(v1)
    p61CA(a1)
  END p4F26

  p506E PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
    u1 WORD
    v5 WORD
    v6 PDESC
    v7 PDESC
    v8 PDESC
    v9 PSPEC
  ENTRY
    v3 := pF108(a2)
    IF v3
    CASE 2 THEN
      r := p4F26(a1, a2, 3)
    CASE 4 THEN
      r := p4F26(a1, a2, 7)
    ELSE
      v3 += v3 AND 1
      v9 := pEE1A(0, 3, 3, 1, 0)
      IF x03B2 = 1 THEN
        v1 := p417E(#s9F32)
      ELSE
        v1 := p417E(v9)
      FI
      v2 := p417E(v9)
      pEEF2(v9)
      v5 := pF0DC(a2)
      r := p6130(2, x03B3)
      p5EFE(r, v1)
      p5ECE(r, v1)
      v7 := p6130(2, x03B3)
      p5ECE(v7, x03BE)
      v6 := p6130(2, 3)
      p5ECE(v6, v2)
      v8 := #d66B2
      p5F5E(v8, 1)
      p5F8E(v8, v3 / 2)
      p2E62(%0E, 3, v6, v8)
      p2E62(%0E, x03B3, r, v7)
      p5F8E(v8, v3 + v5)
      IF x03B2 = 1 THEN p5ECE(r, p5C5E(r) + 2) FI
      p2E62(0, 3, r, v8)
      p5E62(r, 1)
      p5D9A(r, 3)
      p2EC2(%2B, 3, r, a1, v6, NIL)
      p61CA(v6)
      p61CA(v7)
      p61CA(a1)
      pE448(v2)
      pE448(v1)
    FI
  END p506E

  p5298 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 BYTE
    u1 ARRAY [3 BYTE]
    v3 PDESC
  ENTRY
    IF p5AEE(a1) = 3 ANDIF p5B56(a1) = 0 THEN a1 := p44EA(a1, a2) FI
    IF pF108(a2)
    CASE 1 THEN
      v1 := 1
    CASE 2 THEN
      v1 := 3
    CASE 4 THEN
      v1 := 7
    CASE 8 THEN
      v1 := %0F
    FI
    r := p6130(2, v1)
    p5ECE(r, pF0B0(a2))
    IF v1 = %0F THEN
      v3 := #d66F2
      p2EC2(%13, 0, r, a1, v3, NIL)
    ELSE
      p2E62(%0E, v1, r, a1)
    FI
    p61CA(a1)
  END p5298

  p538C PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 WORD
  ENTRY
    v1 := pF0B0(a2)
    r := p6130(2, x03B3)
    p5ECE(r, v1)
    p2E62(%0F, 0, r, a1)
    p61CA(a1)
  END p538C

  p53E4 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    u1 ARRAY [4 BYTE]
    v3 PDESC
    v4 PDESC
    v5 BYTE
  ENTRY
    IF p5AEE(a1) = 3 ANDIF p5B56(a1) = 0 THEN a1 := p44EA(a1, a2) FI
    v5 := p5B22(a1)
    v3 := p6130(5, v5)
    p5F2E(v3, x03C0)
    IF p5AEE(a1)
    CASE 1 THEN
      IF v5 = 7 THEN
        p5E90(v3, 4, pF0DC(a2) + 2)
        p2D52(%0E, 3, v3, a1)
      ELSE
        IF v5 = 1 THEN
          v4 := p6130(2, 3)
          p5ECE(v4, 2)
          p2D52(%12, 0, v4, a1)
          p5E32(v4, 1)
          p5ECE(v4, pE632(1))
          p5E90(v3, 4, pF0DC(a2))
          p2D52(%20, 1, v3, v4)
          p61CA(v4)
        ELSE
          p5E90(v3, 4, pF0DC(a2))
          p2D52(%20, v5, v3, a1)
        FI
      FI
    ELSE
      p5E90(v3, 4, pF0DC(a2))
      p2D52(%20, v5, v3, a1)
    FI
    p61CA(v3)
    r := NIL
    p61CA(a1)
  END p53E4

  p55A2 PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PDESC
    v2 PDESC
  ENTRY
    v1 := p6130(5, p5B22(a1))
    p5F2E(v1, x03C0)
    p5E90(v1, 4, pF0DC(a2))
    v2 := p6130(2, p5B22(a1))
    IF p5B22(a1)
    CASE 1 THEN
      p5ECE(v2, pE632(1))
    CASE 3 THEN
      p5ECE(v2, 2)
    CASE 7 THEN
      p5ECE(v2, 4)
    FI
    p2D52(%0E, p5B22(a1), v2, a1)
    p2D52(%20, p5B22(a1), v1, v2)
    p61CA(a1)
    p61CA(v1)
    p61CA(v2)
    r := NIL
  END p55A2

GLOBAL

  p569E PROCEDURE (a1 PDESC, a2 PSPEC) RETURNS (r PDESC)
  ENTRY
    IF x6427[pEF36(a2)][p5B56(a1)][p5AEE(a1)]
    CASE 3 THEN
      r := p4720(a1, a2)
    CASE %0E THEN
      r := p4720(a1, a2)
      r := p448C(r, a2)
    CASE 2 THEN
      r := p4674(a1, a2)
    CASE 6 THEN
      r := p4402(a1, a2)
    CASE 7 THEN
      r := p448C(a1, a2)
    CASE %0F THEN
      r := p44EA(a1, a2)
    CASE 8 THEN
      r := p479E(a1, a2)
    CASE 4 THEN
      r := p452A(a1, a2)
    CASE 5 THEN
      r := p4720(a1, a2)
      r := p452A(r, a2)
    CASE %0C THEN
      r := p4A6E(a1, a2)
    CASE %0D THEN
      r := p4B52(a1, a2, 0)
    CASE 9 THEN
      r := p481E(a1, a2)
    CASE %0A THEN
      r := p4920(a1, a2)
    CASE %0B THEN
      r := p4956(a1, a2)
    CASE %10 THEN
      r := p477C(a1, a2)
    CASE 0 THEN
      r := a1
    CASE %11 THEN
      r := p4E98(a1, a2)
    CASE %12 THEN
      r := p506E(a1, a2)
    CASE %13 THEN
      r := a1
    CASE %15 THEN
      r := p538C(a1, a2)
    CASE %16 THEN
      r := p5298(a1, a2)
    CASE %17 THEN
      r := p53E4(a1, a2)
    CASE %18 THEN
      r := p4720(a1, a2)
      r := p53E4(a1, a2)
    CASE %19 THEN
      r := p55A2(a1, a2)
    CASE %1A THEN
      r := p4B52(a1, a2, 1)
    ELSE
      p13F6(%37)
    FI
  END p569E

END coerce

! FormTab.p: /usr/lib/plzcg2 0x71d8..0x7b70 (PLZ/SYS), its data 0x6f4e..0x846a. !

formtab MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  FORM RECORD [b0 BYTE size WORD w4 WORD w6 WORD w8 WORD]
  PFORM ^FORMS
  FORMS ARRAY [256 FORM]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p2E62 PROCEDURE (BYTE BYTE PDESC PDESC)
  p2EC2 PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  p5D9A PROCEDURE (PDESC BYTE)
  p5E32 PROCEDURE (PDESC BYTE)
  p5E62 PROCEDURE (PDESC BYTE)
  p5E90 PROCEDURE (PDESC BYTE WORD)
  p5ECE PROCEDURE (PDESC WORD)
  p5EFE PROCEDURE (PDESC WORD)
  p5F2E PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p61CA PROCEDURE (PDESC)
  pB1A8 PROCEDURE (WORD)
  pB85E PROCEDURE
  pB870 PROCEDURE
  pB8E8 PROCEDURE (WORD BYTE) RETURNS (WORD WORD)
  pBA60 PROCEDURE
  pE560 PROCEDURE (WORD) RETURNS (BYTE)
  pE632 PROCEDURE (WORD) RETURNS (WORD)
  pE682 PROCEDURE (WORD) RETURNS (BYTE)
  x03B2 BYTE
  x03B3 BYTE
  x03B8 WORD
  x03BC WORD
  x03BE WORD
  d66F2 DESC
  d6732 DESC
  x9B5A WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]FormTab.p%T1.3 02/03/82 15:16:41 - 87wega3.2c.%00'
  y6F80 ARRAY [126 BYTE]
  x6FFE BYTE
  x6FFF BYTE
  x7000 BYTE
  x7002 FORMS
  x7A02 FORMS
  x8402 WORD
  x8404 WORD
  x8406 WORD

GLOBAL

  p71D8 PROCEDURE
  ENTRY
    x6FFF := 0
    x7000 := 0
    x8402 := 0
    x8404 := 0
  END p71D8

  p71FC PROCEDURE (a1 BYTE, a2 WORD, a3 WORD)
  ENTRY
    x6FFF += 1
    x7002[x6FFF].b0 := a1
    x7002[x6FFF].size := a2
    x7002[x6FFF].w4 := a3
    a2 += a2 AND 1
    x8402 += a2
  END p71FC

  p726C PROCEDURE (a1 BYTE, a2 WORD, a3 WORD)
  ENTRY
    x7000 += 1
    x7A02[x7000].b0 := a1
    x7A02[x7000].size := a2
    x7A02[x7000].w4 := a3
    a2 += a2 AND 1
    x8404 += a2
  END p726C

  p72DC PROCEDURE
  LOCAL
    v1 BYTE
    v2 WORD
    v3 WORD
    v4 WORD
    v5 WORD
    u1 WORD
    v7 WORD
    v8 BYTE
    v8b BYTE
    v9 BYTE
    v10 PFORM
  ENTRY
    v8 := 1
    v4 := 0
    v5 := 0
    DO
      IF v8
      CASE 1 THEN
        v1 := 1
        pBA60
        pB85E
        x8406 := 0
        v10 := #x7002
        v8b := x6FFF
        v9 := 0
      CASE 2 THEN
        v1 := 1
        pBA60
        pB870
        x8406 := 0
        v10 := #x7A02
        v8b := x7000
        v9 := 1
      ELSE
        EXIT
      FI
      DO
        IF v1 > v8b THEN EXIT FI
        v2 := v10^[v1].size
        v3, v7 := pB8E8(v2, v9)
        v10^[v1].w6 := v3
        IF v3 = %FFFF THEN v10^[v1].w8 := v7 FI
        v1 += 1
      OD
      v1 := v8b
      DO
        IF v1 < 1 THEN EXIT FI
        IF v10^[v1].w6 = %FFFF THEN
          v1 -= 1
        ELSE
          v2 := v10^[v1].size
          v5 += v2
          x8406 += v2
          v10^[v1].w8 := -v5
          IF v2 = 1 THEN
            v5 += 1
            x8406 += 1
          FI
          v1 -= 1
        FI
      OD
      v8 += 1
    OD
  END p72DC

  p747A PROCEDURE (a1 WORD, a2 WORD)
  LOCAL
    v1 PDESC
    u1 WORD
    v3 PDESC
    v4 PDESC
    v5 PDESC
    v6 PDESC
  ENTRY
    v3 := p6130(8, x03B3)
    p5E62(v3, 1)
    p5EFE(v3, x03BE)
    v1 := p6130(2, pE560(a1))
    p5ECE(v1, a1)
    IF a2
    CASE 1 THEN
      IF pE682(a1) = 1 THEN
        v4 := p6130(2, 1)
        p5ECE(v4, pE632(5))
        p5ECE(v1, pE632(a1))
        p2E62(%0E, 1, v4, v1)
        p5ECE(v4, 6)
        p5E32(v4, 3)
        p2E62(%19, 3, v3, v4)
        p61CA(v4)
      ELSE
        a1 += 1
        p5ECE(v1, a1)
        p5E32(v1, 3)
        p2E62(%19, 3, v3, v1)
      FI
      p61CA(v1)
      p61CA(v3)
    CASE 2 THEN
      p2E62(%19, 3, v3, v1)
      p61CA(v1)
      p61CA(v3)
    CASE 4 THEN
      p2E62(%19, 7, v3, v1)
      p61CA(v1)
      p61CA(v3)
    CASE 8 THEN
      p61CA(v1)
      p61CA(v3)
      v3 := p6130(2, 3)
      p5ECE(v3, %0102)
      v6 := p6130(2, x03B3)
      IF x03B2 = 1 THEN
        p5ECE(v6, 2)
      ELSE
        p5ECE(v6, 4)
      FI
      v4 := p6130(2, x03B3)
      p5ECE(v4, x03BE)
      p2E62(%0E, x03B3, v6, v4)
      v5 := #d6732
      p2E62(%0B, x03B3, v6, v5)
      p5D9A(v6, 3)
      v5 := #d66F2
      p2EC2(%13, 0, v6, v3, v5, NIL)
      p61CA(v3)
      p61CA(v4)
      p61CA(v6)
    ELSE
      p61CA(v1)
      p61CA(v3)
    FI
  END p747A

  p7712 PROCEDURE
  LOCAL
    v1 BYTE
    v2 WORD
    v3 WORD
    u1 WORD
  ENTRY
    v1 := x6FFF
    DO
      IF v1 < 1 THEN EXIT FI
      v2 := x7002[v1].w6
      v3 := x7002[v1].size
      IF v2 = %FFFF THEN
        v1 -= 1
      ELSE
        p747A(v2, v3)
        v1 -= 1
      FI
    OD
    pB1A8(x8406)
  END p7712

INTERNAL

  p7786 PROCEDURE (a1 WORD, a2 WORD, a3 WORD)
  LOCAL
    v1 BYTE
    v2 PDESC
    v3 PDESC
    v4 PDESC
    u1 WORD
  ENTRY
    IF a2
    CASE %0C THEN
      a2 := %0A
    CASE %0104 THEN
      a2 := %0102
    CASE %010C THEN
      a2 := %010A
    CASE %0108 THEN
      IF a3
      CASE 8 THEN
        a2 := %0102
      ELSE
        p13F6(%FF)
      FI
    FI
    IF a3
    CASE 1 THEN
      v1 := 1
    CASE 2 THEN
      v1 := 3
    CASE 4 THEN
      v1 := 7
    CASE 8 THEN
      v1 := 0
    ELSE
      p13F6(%FF)
    FI
    v2 := p6130(2, v1)
    p5ECE(v2, a2)
    v3 := p6130(5, v1)
    a1 := a1 - %0C - x9B5A
    p5E90(v3, 4, a1)
    p5F2E(v3, x03BC)
    IF a3
    CASE 1 THEN
      p5E32(v2, 3)
      p5ECE(v2, pE632(a2))
      p2E62(%0E, 1, v2, v3)
    CASE 2 4 THEN
      p2E62(%0E, v1, v2, v3)
    CASE 8 THEN
      v4 := #d66F2
      p2EC2(%13, 0, v2, v3, v4, NIL)
    ELSE
      p13F6(%FF)
    FI
    p61CA(v2)
    p61CA(v3)
  END p7786

GLOBAL

  p7932 PROCEDURE
  LOCAL
    v1 BYTE
    v2 WORD
    v3 WORD
    v4 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 > x7000 THEN EXIT FI
      v2 := x7A02[v1].w6
      IF v2 = %FFFF THEN EXIT FI
      v3 := x7A02[v1].w8
      v4 := x7A02[v1].size
      p7786(v3, v2, v4)
      v1 += 1
    OD
  END p7932

  p79A8 PROCEDURE (a1 WORD) RETURNS (r1 WORD, r2 WORD)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 WORD
    v4 WORD
  ENTRY
    r1 := %FFFF
    IF a1 >= 0 ANDIF a1 < x9B5A THEN
      r2 := %FFF4 - x9B5A + a1
    ELSE
      IF a1 >= x9B5A ANDIF x9B5A + x8402 > a1 THEN
        v1 := 1
        DO
          IF v1 > x6FFF THEN EXIT FI
          v4 := x7002[v1].w4
          IF v4 <= a1 ANDIF x7002[v1].size + v4 > a1 THEN
            v3 := x7002[v1].w8
            v2 := x7002[v1].w6
            IF INTEGER v3 >= 0 THEN
              r2 := v3 + x03B8 + (a1 - v4)
              RETURN
            FI
            r2 := v3 - %0C - x9B5A + (a1 - v4)
            IF x6FFE <> 0 THEN RETURN FI
            r1 := v2
            RETURN
          FI
          v1 += 1
        OD
        p13F6(%FE)
      ELSE
        IF x9B5A + x8402 <= a1 ANDIF x9B5A + x8402 + x8404 > a1 THEN
          v1 := 1
          DO
            IF v1 > x7000 THEN EXIT FI
            v4 := x7A02[v1].w4
            IF v4 <= a1 ANDIF x7A02[v1].size + v4 > a1 THEN
              v3 := x7A02[v1].w8
              IF INTEGER v3 >= 0 THEN
                r2 := v3 + x03B8 + (a1 - v4)
                RETURN
              FI
              r2 := v3 - %0C - x9B5A + (a1 - v4)
              RETURN
            FI
            v1 += 1
          OD
          p13F6(%FE)
        ELSE
          p13F6(%FE)
        FI
      FI
    FI
  END p79A8

END formtab

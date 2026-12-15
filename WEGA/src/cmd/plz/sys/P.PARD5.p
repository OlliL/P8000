! P.PARD5.p: /usr/bin/plzsys 0x94d4..0x9d6a (PLZ/SYS), its data 0x82e2..0x834a. !

pard5 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p04A4 PROCEDURE (POBJ POBJ BYTE WORD)
  p05D4 PROCEDURE (WORD)
  p062E PROCEDURE (BYTE WORD)
  p06A4 PROCEDURE (WORD WORD)
  p071A PROCEDURE (WORD WORD)
  p075C PROCEDURE (WORD)
  p07CE PROCEDURE
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p67D2 PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B4E PROCEDURE
  p8556 PROCEDURE (POBJ WORD)
  p85F6 PROCEDURE (WORD)
  p8680 PROCEDURE (POBJ BYTE) RETURNS (BYTE)
  p9D6A PROCEDURE
  p9DB4 PROCEDURE RETURNS (POBJ POBJ POBJ BYTE)
  p9E12 PROCEDURE RETURNS (POBJ)
  p9EB8 PROCEDURE RETURNS (PB WORD BYTE WORD)
  p9F02 PROCEDURE (PB WORD BYTE WORD)
  pA384 PROCEDURE RETURNS (BYTE)
  pA4E8 PROCEDURE (POBJ) RETURNS (BYTE)
  x71BA PB
  x760A BYTE
  x785A POBJ
  x7B10 BYTE
  x7B14 PB
  x8286 BYTE
  x837C BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD5.p%T1.1 11/05/81 11:25:26 - 87wega3.2c.%00'

INTERNAL

  p94D4 PROCEDURE (a1 BYTE, a2 WORD, a3 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 WORD
  ENTRY
    r := 0
    IF a1
    CASE 1 4 THEN
      IF a2 > %FF ANDIF a2 < %FF80 THEN
        p4AE0(%78)
        r := 1
      ELSE
        p062E(BYTE a2, 1)
      FI
    CASE 2 5 THEN
      p06A4(a2, 1)
    CASE 3 THEN
      p071A(0, a2)
    CASE 6 THEN
      IF a2 < %8000 THEN
        v1 := 0
      ELSE
        v1 := %FFFF
      FI
      p071A(v1, a2)
    CASE 7 THEN
      IF a3 = 0 THEN
        IF x785A^.size = 2 THEN
          p06A4(a2, 1)
        ELSE
          p071A(0, a2)
        FI
      ELSE
        p4AE0(%8D)
        r := 1
      FI
    ELSE
      p4AE0(%8D)
      r := 1
    FI
  END p94D4

GLOBAL

  p95CC PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  LOCAL
    v1 POBJ
    v2 POBJ
    v3 BYTE
    v3b BYTE
    v4 POBJ
    v5 POBJ
  ENTRY
    p7404(%66)
    r := 0
    IF x837C
    CASE %0E %92 THEN
      IF p63E0(a1) <> 7 THEN
        p4AE0(%8D)
        r := 1
      ELSE
        v3b := x837C
        v4, v5, v2, v3 := p9DB4
        IF p67D2(v4, a1^.link) = 0 THEN
          p4AE0(%8D)
          r := 1
        ELSE
          IF v3b = %92 THEN
            v1 := POBJ v5^.size
          ELSE
            v1 := v5
          FI
          p04A4(v1, v2, v3, 1)
        FI
      FI
    CASE %51 %93 THEN
      v3b := x837C
      v4, v5, v2, v3 := p9DB4
      IF p67D2(v4, a1) = 0 THEN
        p4AE0(%8D)
        r := 1
      ELSE
        IF v3b = %93 THEN
          v1 := POBJ v5^.size
        ELSE
          v1 := v5
        FI
        IF v3 <> 8 ANDIF WORD p64B4(v4) = x785A^.size THEN
          p04A4(v1, v2, v3, 1)
        ELSE
          r := p94D4(p63E0(v4), WORD v1 + WORD v2, 0)
        FI
      FI
    CASE %13 THEN
      p05D4(a1^.size)
      p9D6A
    CASE %3F THEN
      p9D6A
      IF p63E0(a1) <> 7 THEN
        p4AE0(%8D)
        r := 1
      ELSE
        p062E(0, x785A^.size)
      FI
    CASE %0C %0B THEN
      p4AE0(%50)
      r := 1
    CASE 2 THEN
      v1 := p9E12
      r := p94D4(p63E0(a1), WORD v1, 1)
    ELSE
      p4AE0(%FC)
    FI
  END p95CC

INTERNAL

  p97F0 PROCEDURE (a1 BYTE, a2 POBJ) RETURNS (r1 WORD, r2 POBJ, r3 POBJ)
  ENTRY
    IF a1 = %10 THEN
      r1 := WORD x8286 * a2^.size
      r2 := a2
    ELSE
      r1 := a2^.size
      r3 := a2^.link
      r2 := r3^.typ
    FI
  END p97F0

  p9860 PROCEDURE (a1 BYTE, a2 WORD, a3 POBJ, a4 POBJ, a5 POBJ) RETURNS (r1 WORD, r2 POBJ, r3 POBJ)
  LOCAL
    v1 WORD
  ENTRY
    IF a1 = 9 THEN
      r3 := a4^.link
      IF r3 <> NIL THEN
        r2 := r3^.typ
        v1 := r3^.size - a4^.size
      ELSE
        r2 := NIL
        v1 := a5^.size - a4^.size
      FI
      p062E(0, v1 - a3^.size)
      r1 := a2 + v1
    ELSE
      r1 := a3^.size + a2
      r3 := a4
      r2 := a3
    FI
  END p9860

GLOBAL

  p992A PROCEDURE (a1 BYTE, a2 POBJ) RETURNS (r BYTE)
  LOCAL
    v1 WORD
    v2 WORD
    v3 BYTE
    v4 PB
    v5 WORD
    v6 WORD
    v7 POBJ
    v8 POBJ
  ENTRY
    p7404(%66)
    r := 0
    IF x837C <> %0B THEN
      p4AE0(%2B)
      r := 1
    ELSE
      v3 := %FF
      p9D6A
      v1 := 0
      v2, v7, v8 := p97F0(a1, a2)
      DO
        IF x837C = %0C ORIF v1 >= v2 THEN EXIT FI
        IF x837C = %26 THEN
          IF a1 = 8 ANDIF v8^.id = PB 1 THEN
            p4AE0(%52)
            v1 := v2
          ELSE
            IF v3 = %FF ORIF v3 = %13 THEN
              p8556(a2, v2 - v1)
            ELSE
              IF a1 = 8 ANDIF p63E0(v7) < 7 ANDIF p64B4(v7) <= 2 THEN
                p075C(v2 - v1)
              ELSE
                DO
                  IF v1 >= v2 ORIF r = 1 THEN EXIT FI
                  p9F02(v4, v5, v3, v6)
                  r := pA4E8(v7)
                  v1, v7, v8 := p9860(a1, v1, v7, v8, a2)
                OD
              FI
            FI
            v1 := v2
          FI
          p9D6A
          EXIT
        FI
        v4, v5, v3, v6 := p9EB8
        r := pA4E8(v7)
        v1, v7, v8 := p9860(a1, v1, v7, v8, a2)
      OD
      IF x837C <> %0C THEN
        p4AE0(%52)
        DO
          p9D6A
          IF x837C = %0C ORIF x71BA >= #x760A THEN EXIT FI
        OD
      FI
      p9D6A
      IF a1 = 8 ANDIF v8^.id = PB 1 THEN
        a2^.size := v1
        v8^.size := v1 / v7^.size
        IF v1 = 0 THEN p4AE0(2) FI
      ELSE
        p8556(a2, v2 - v1)
      FI
    FI
  END p992A

INTERNAL

  p9B84 PROCEDURE (a1 POBJ)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    v2 := p63E0(a1^.link^.typ)
    IF v2 <> 1 ANDIF v2 <> 4 THEN p4ABA(%8C) FI
    v1 := 0
    DO
      IF x7B10 <> 3 THEN EXIT FI
      v1 += WORD x7B14^
      p07CE
      p6ED6
    OD
    a1^.size := v1
    a1^.link^.size := v1
  END p9B84

GLOBAL

  p9C0A PROCEDURE (a1 POBJ, a2 BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    p7404(%65)
    IF x7B10 = 3 ANDIF p63E0(a1) = 8 ANDIF a1^.link^.id = PB 1 THEN
      p9B84(a1)
      v1b := p8680(a1, a2)
    ELSE
      v1 := pA384
      v1b := p8680(a1, a2)
      IF v1 = 0 THEN
        IF x8286 > 1 THEN
          v1 := p992A(%10, a1)
        ELSE
          v1 := pA4E8(a1)
        FI
        IF v1b = 1 THEN
          IF v1 = 1 THEN a1^.size := 0 FI
          p85F6(a1^.size)
        FI
      ELSE
        p4AE0(%52)
        p7B4E
      FI
    FI
  END p9C0A

  p9CEA PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x71BA <= #x760A THEN
      r := x71BA^
      x71BA := INC x71BA
    ELSE
      p4AE0(%F3)
    FI
  END p9CEA

  p9D2C PROCEDURE RETURNS (r POBJ)
  LOCAL
    v1 PB
  ENTRY
    v1 := PB #r
    v1^ := p9CEA
    v1 := INC v1
    v1^ := p9CEA
  END p9D2C

END pard5

! P.PARD4.p: /usr/bin/plzsys 0x8c02..0x94d4 (PLZ/SYS), its data 0x824e..0x82e2. !

pard4 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p0F32 PROCEDURE (POBJ BYTE)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p4E92 PROCEDURE (PB BYTE) RETURNS (POBJ)
  p507A PROCEDURE RETURNS (POBJ)
  p5098 PROCEDURE RETURNS (POBJ BYTE)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p6C9A PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B4E PROCEDURE
  p7B8A PROCEDURE (BYTE)
  p7D9C PROCEDURE RETURNS (BYTE WORD)
  p8326 PROCEDURE (WORD BYTE) RETURNS (WORD)
  p838E PROCEDURE (POBJ WORD) RETURNS (WORD)
  p885A PROCEDURE (BYTE) RETURNS (POBJ)
  p8BAC PROCEDURE (POBJ)
  x784E POBJ
  x785A POBJ
  x785C POBJ
  x785E POBJ
  x7B10 BYTE
  x7B14 PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD4.p%T1.1 11/05/81 11:24:22 - 87wega3.2c.%00'
  x8280 POBJ

GLOBAL
  x8282 POBJ
  x8284 POBJ
  x8286 BYTE

GLOBAL

  p8C02 PROCEDURE RETURNS (r POBJ)
  ENTRY
    p4CD2
    r := x8284
    IF r <> NIL THEN
      x8284 := x8284^.link
      r^.link := NIL
    FI
  END p8C02

  p8C48 PROCEDURE RETURNS (r POBJ)
  ENTRY
    p4CD2
    r := x8284
  END p8C48

  p8C72 PROCEDURE (a1 POBJ) RETURNS (r POBJ)
  ENTRY
    p4CD2
    IF a1 = NIL THEN
      r := NIL
    ELSE
      r := a1^.link
    FI
  END p8C72

  p8CB2 PROCEDURE
  ENTRY
    p4CD2
    x8286 := 0
    x8282 := NIL
    x8284 := NIL
  END p8CB2

  p8CD4 PROCEDURE
  LOCAL
    v1 POBJ
    v2 POBJ
    v3 BYTE
  ENTRY
    p7404(%29)
    p4CD2
    DO
      IF x7B10 <> 1 THEN EXIT FI
      p8CB2
      v2, v3 := p5098
      IF v3 <> %FF ANDIF v2^.kind <> %0C THEN p4ABA(v3) FI
      p8BAC(v2)
      p6ED6
      v1 := p885A(3)
      IF v1 = NIL THEN
        p4ABA(%3C)
        p7B4E
      ELSE
        IF v1 <> v2 THEN
          v2 := p8C02
          v2^.typ := v1
          v2^.size := v1^.size
          v2^.kind := 3
          v2^.link := v1^.link
        FI
      FI
    OD
  END p8CD4

  p8D9E PROCEDURE (a1 BYTE) RETURNS (r POBJ)
  LOCAL
    v1 POBJ
    v2 BYTE
    v2b BYTE
  ENTRY
    p7404(%2B)
    p4CD2
    IF x7B10
    CASE %0F THEN
      v2b := 0
      IF a1
      CASE 3 THEN
        r := p8C02
      CASE 6 4 7 THEN
        v2b := 1
        r := p4E92(NIL, 1)
      ELSE
        r := p4E92(NIL, 1)
      FI
      r^.typ := x785A
      r^.size := x785A^.size
      r^.kind := 3
      p6ED6
      v1 := p885A(9)
      IF v1 <> NIL THEN
        IF v1^.kind
        CASE 3 %0C %FF THEN
        ELSE
          p4AE0(%44)
          v1 := NIL
        FI
      ELSE
        IF x7B10 = 1 THEN
          v1, v2 := p5098
          p6ED6
          IF v2 = %FF THEN
            v1^.kind := %0C
          ELSE
            IF v1^.kind <> %0C THEN
              p4AE0(%44)
              v1 := NIL
            FI
          FI
        ELSE
          p4AE0(%44)
          v1 := NIL
        FI
      FI
      r^.link := v1
      p0F32(r, v2b)
    CASE 1 THEN
      r := p507A
      IF r <> NIL THEN
        IF p63E0(r) <> 7 THEN
          r := NIL
        ELSE
          p6ED6
        FI
      FI
    ELSE
      r := NIL
    FI
  END p8D9E

INTERNAL

  p8F30 PROCEDURE (a1 POBJ)
  ENTRY
    DO
      a1 := a1^.link
      IF a1 = NIL THEN RETURN FI
      IF p6C9A(x7B14, a1^.id, 0) = 1 THEN EXIT FI
    OD
    p4ABA(%61)
  END p8F30

  p8F7C PROCEDURE (a1 POBJ) RETURNS (r WORD)
  LOCAL
    v1 POBJ
    v2 POBJ
    v3 POBJ
    v4 POBJ
    v5 WORD
    v6 BYTE
    v6b BYTE
  ENTRY
    p7404(%2C)
    p4CD2
    v3 := a1
    v4 := v3
    r := 0
    v6 := 1
    DO
      IF x7B10 <> 1 THEN EXIT FI
      DO
        IF x7B10 <> 1 THEN EXIT FI
        v2 := p507A
        IF v2 <> NIL ANDIF v2^.kind = 3 THEN EXIT FI
        p8F30(a1)
        v2 := p4E92(x7B14, 1)
        v3^.link := v2
        v3 := v2
        v3^.link := NIL
        p6ED6
      OD
      v1 := p885A(5)
      IF v1 = NIL ORIF v1 = a1 THEN
        p4ABA(%43)
        v1 := x784E
      FI
      DO
        IF v4^.link = NIL THEN EXIT FI
        v4 := v4^.link
        v4^.typ := v1
        v6b := BYTE p838E(v1, 1) + 1
        IF v6b > v6 THEN v6 := v6b FI
        v5 := p8326(r, v6b)
        v4^.size := r + v5
        r += v1^.size + v5
        v4^.kind := 5
      OD
    OD
    r += p8326(r, v6)
  END p8F7C

GLOBAL

  p90E0 PROCEDURE (a1 BYTE) RETURNS (r POBJ)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    p7404(%2D)
    p4CD2
    IF x7B10
    CASE %70 THEN
      v2 := 0
      IF a1
      CASE 3 THEN
        r := p8C02
      CASE 4 7 6 THEN
        r := p4E92(NIL, 1)
        v2 := 1
      ELSE
        r := p4E92(NIL, 1)
      FI
      r^.typ := x785E
      r^.kind := 3
      p6ED6
      IF x7B10 <> %0B THEN
        p4AE0(%2B)
      ELSE
        p6ED6
      FI
      v1 := p8F7C(r)
      IF v1 = 0 THEN p4ABA(3) FI
      r^.size := v1
      IF x7B10 <> %0C THEN
        p4AE0(%2A)
      ELSE
        p6ED6
      FI
      p0F32(r, v2)
    CASE 1 THEN
      r := p507A
      IF r <> NIL THEN
        IF p63E0(r) <> 9 THEN
          r := NIL
        ELSE
          p6ED6
        FI
      FI
    ELSE
      r := NIL
    FI
  END p90E0

  p9218 PROCEDURE (a1 BYTE) RETURNS (r POBJ)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
    v4 POBJ
    v5 POBJ
    v6 BYTE
  ENTRY
    p7404(%2E)
    p4CD2
    IF x7B10
    CASE %5F THEN
      v6 := 0
      IF a1
      CASE 3 THEN
        r := p8C02
      CASE 4 7 6 THEN
        r := p4E92(NIL, 1)
        v6 := 1
      ELSE
        r := p4E92(NIL, 1)
      FI
      r^.typ := x785C
      r^.kind := 3
      p6ED6
      IF x7B10 <> %0B THEN
        p4AE0(%2B)
      ELSE
        p6ED6
      FI
      IF x7B10 = 7 THEN
        IF x8286 <> 1 ORIF a1 <> 1 ANDIF a1 <> 0 THEN p4ABA(%3F) FI
        v1 := 1
        v2 := %FFFF
        r^.link := p4E92(NIL, 1)
        x8280 := r^.link
        x8280^.kind := %0B
        x8280^.id := PB 1
        x8280^.link := NIL
        x8280^.size := %FFFF
        p6ED6
      ELSE
        v1 := 0
        v2 := 1
        v5 := r
        DO
          v1b, v3 := p7D9C
          IF v1b = %FF THEN EXIT FI
          IF v3 = 0 THEN p4ABA(2) FI
          v1 += 1
          x8280 := p4E92(NIL, 1)
          v5^.link := x8280
          x8280^.size := v3
          x8280^.kind := %0B
          x8280^.id := NIL
          v5 := x8280
          v2 := v2 * v3
        OD
        v5^.link := NIL
        IF v1 = 0 THEN
          p4ABA(%41)
          r^.typ := x784E
          r^.size := 1
          p7B8A(%0C)
          p6ED6
          RETURN
        FI
      FI
      v4 := p885A(9)
      IF v4 = NIL ORIF v4 = r THEN
        p4ABA(%42)
        p7B8A(%0C)
        v4 := x784E
      FI
      x8280 := r^.link
      x8280^.typ := v4
      IF v2 <> %FFFF THEN r^.size := v4^.size * v2 FI
      IF x7B10 <> %0C THEN
        p4AE0(%2A)
      ELSE
        p6ED6
      FI
      p0F32(r, v6)
    CASE 1 THEN
      r := p507A
      IF r <> NIL THEN
        IF p63E0(r) <> 8 THEN
          r := NIL
        ELSE
          p6ED6
        FI
      FI
    ELSE
      r := NIL
    FI
  END p9218

END pard4

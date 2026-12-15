! P.GEND2.p: /usr/bin/plzsys 0x0838..0x1452 (PLZ/SYS), its data 0x00dc..0x019e. !

gend2 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p0030 PROCEDURE
  p0056 PROCEDURE (BYTE)
  p0086 PROCEDURE (WORD)
  p00AC PROCEDURE
  p0314 PROCEDURE
  p05D4 PROCEDURE (WORD)
  p4AE0 PROCEDURE (BYTE)
  p4C86 PROCEDURE
  p4CD2 PROCEDURE
  p545A PROCEDURE (BYTE PB WORD)
  p54DE PROCEDURE (WORD)
  p5508 PROCEDURE (BYTE BYTE)
  p58E8 PROCEDURE (WORD WORD)
  p5946 PROCEDURE (WORD WORD)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p644C PROCEDURE (POBJ) RETURNS (POBJ)
  p6A40 PROCEDURE (BYTE PB)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p7404 PROCEDURE (BYTE)
  pA630 PROCEDURE
  x0068 BYTE
  x0069 BYTE
  x006A BYTE
  x006B BYTE
  x0086 WORD
  x0088 WORD
  x008A WORD
  x008C WORD
  x01E6 WORD
  x01E8 WORD
  x01EA WORD
  x01EC WORD
  x01EE BYTE
  x01FD BYTE
  x01FE BYTE
  x0262 PB
  x0674 WORD
  x6554 BYTE
  x6558 BYTE
  x6559 BYTE
  x655A BYTE
  x6592 POBJ
  x6E33 BYTE
  x6E37 BYTE
  x6E38 BYTE
  x6ED6 WORD
  x71BA PB
  x71BC PB
  x71BE ARRAY [99 BYTE]
  x7222 ARRAY [1000 BYTE]
  x7684 WORD
  x81F0 WORD
  x84DA WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GEND2.p%T1.1 11/05/81 10:12:52 - 87wega3.2c.%00'

GLOBAL
  x010E WORD := 1

INTERNAL
  x0110 ARRAY [7 WORD] := [0 2 6 %0A 4 8 %0C]
  x011E BYTE
  x011F BYTE
  x0120 WORD
  x0122 WORD
  x0124 ARRAY [2 BYTE]
  x0126 WORD
  x0128 BYTE
  x0129 BYTE := 7
  x012A WORD
  x012C WORD
  x012E ARRAY [2 BYTE] := [%52 0]
  x0130 ARRAY [10 ARRAY [2 WORD]]
  x0158 BYTE
  y0159 ARRAY [1 BYTE]
  x015A BYTE
  x015B BYTE
  x015C WORD
  x015E WORD
  x0160 ARRAY [2 BYTE]
  x0162 WORD
  x0164 PB := PB #x015C
  x0166 BYTE
  x0167 BYTE
  x0168 WORD
  x016A BYTE := %5F
  x016B BYTE := %5F

GLOBAL

  p0838 PROCEDURE
  ENTRY
    p4CD2
    IF x6554 = 0 THEN
      p0314
      p0056(%FF)
    ELSE
      IF x81F0 AND 1 <> 0 THEN
        p05D4(1)
        x81F0 += 1
      FI
      p0314
      p0056(%0F)
      p0056(1)
    FI
    p00AC
  END p0838

INTERNAL

  p089A PROCEDURE
  ENTRY
    p4CD2
    p0314
    IF x6554 = 0 THEN
      p0086(%3BFF)
    ELSE
      IF x7684 AND 1 <> 0 THEN
        p0056(%20)
        p0056(%39)
        x7684 += 1
      FI
      p0056(3)
    FI
    p00AC
  END p089A

  p08FA PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    p54DE(a1)
    p0030
    p0086(a2)
    p00AC
  END p08FA

GLOBAL

  p0922 PROCEDURE (a1 WORD, a2 WORD) RETURNS (r BYTE)
  ENTRY
    IF a1 + a2 < a1 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p0922

  p0960 PROCEDURE
  ENTRY
    p4CD2
    p4C86
    pA630
    p5508(x6E37, x6E38)
    p089A
    x7684 += x84DA
    IF x6554 = 0 THEN
      p54DE(3)
      p0086(x81F0)
      p0086(x7684)
      p0086(x84DA)
      p00AC
    ELSE
      IF x6554 = 1 THEN
        p54DE(x0086 - 2)
        IF p0922(x81F0, x7684) = 1 THEN
          p0086(1)
        ELSE
          p0086(0)
        FI
      ELSE
        p54DE(x0086)
      FI
      p0086(x81F0 + x7684)
      p00AC
      p08FA(x0088, x84DA)
      p08FA(x008A, x81F0)
      p08FA(x008C, x7684)
    FI
  END p0960

INTERNAL

  p0A40 PROCEDURE
  ENTRY
    p545A(x6E37, #x0128, 1)
    p545A(x6E37, #x0129, 1)
    p545A(x6E37, PB #x012A, 2)
    p545A(x6E37, PB #x012C, 2)
    p545A(x6E37, #x012E[0], 1)
  END p0A40

  p0A92 PROCEDURE
  ENTRY
    p545A(x6E37, #x011E, 1)
    p545A(x6E37, #x011F, 1)
    p545A(x6E37, PB #x0120, 2)
    p545A(x6E37, PB #x0122, 2)
    p545A(x6E37, #x0124[0], 1)
    p545A(x6E37, PB #x0126, 2)
  END p0A92

  p0AF2 PROCEDURE
  ENTRY
    p545A(x6E37, PB #x0130[1][0], 4 * WORD x0158)
  END p0AF2

  p0B16 PROCEDURE
  ENTRY
    p545A(x6E37, #x015A, 1)
    p545A(x6E37, #x015B, 1)
    p545A(x6E37, PB #x015C, 2)
    p545A(x6E37, PB #x015E, 2)
    p545A(x6E37, #x0160[0], 1)
    p545A(x6E37, PB #x0162, 2)
  END p0B16

  p0B76 PROCEDURE
  ENTRY
    p545A(x6E37, #x0166, 1)
    p545A(x6E37, #x0167, 1)
    p545A(x6E37, PB #x0168, 2)
  END p0B76

GLOBAL

  p0BAC PROCEDURE (a1 WORD) RETURNS (r WORD)
  LOCAL
    v1 PB
  ENTRY
    v1 := PB #r
    v1^ := BYTE (a1 / %0100)
    v1 := INC v1
    v1^ := BYTE a1
  END p0BAC

  p0BF0 PROCEDURE
  ENTRY
    IF x6554 = 0 THEN
      x006B := %0D
      x006A := %0E
      x0068 := %0F
      x0069 := %10
    FI
    x011E := x006B
    x0128 := x006A
    x0166 := x0069
  END p0BF0

  p0C34 PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    x0158 += 1
    x0130[x0158][0] := p0BAC(a2 + x7684)
    IF x0158 >= 9 ORIF a1 AND %8000 <> 0 THEN
      x012A := p0BAC(1)
      x0129 := 7 - 2 + 4 * x0158
      x012E[0] := BYTE (a1 AND %8000 / %0800) + %52
      p0A40
      p0AF2
      x0158 := 0
    FI
  END p0C34

  p0CCE PROCEDURE (a1 WORD)
  ENTRY
    IF x6558 = 1 THEN
      IF x01E6 = %FFFF THEN
        x01E6 := x010E
        x010E += 1
      ELSE
        p5946(x01E6, x01E8)
      FI
      x01E8 := x6ED6
      p58E8(x01E6, x01E8)
      x01E6 := x01E6 OR a1
    FI
  END p0CCE

INTERNAL

  p0D32 PROCEDURE (a1 PB) RETURNS (r WORD)
  ENTRY
    r := p6C32(a1, PB x6592) / %0A + %64
  END p0D32

  p0D70 PROCEDURE (a1 POBJ) RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v2 POBJ
  ENTRY
    IF a1^.kind = 8 THEN
      r := 0
    ELSE
      v2 := p644C(a1)
      r := p0D32(PB v2)
      v1 := p63E0(v2)
      IF v1
      CASE 7 THEN
        v1 := p63E0(v2^.link)
        IF v1 >= 1 ANDIF v1 <= 5 THEN r := x0110[v1] + 1 FI
      CASE %0A THEN
        r := %2C
      ELSE
        IF v1 < 7 THEN r := x0110[v1] FI
      FI
    FI
  END p0D70

  p0E2A PROCEDURE (a1 POBJ) RETURNS (r WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 POBJ
  ENTRY
    IF p63E0(a1) = %0A THEN
      v3 := a1^.link
      v1 := 0
      v2 := 0
      DO
        IF v3 = NIL THEN EXIT FI
        IF v3^.kind = 4 THEN
          v1 += v3^.typ^.size
        ELSE
          IF v3^.kind = 7 THEN v2 += v3^.typ^.size FI
        FI
        v3 := v3^.link
      OD
      IF v1 > %7F THEN v1 := %7F FI
      IF v2 > %7F THEN v2 := %7F FI
      r := v1 * %80 + %C000 + v2
    ELSE
      r := p0D70(a1)
      IF r > %37 THEN
        r := a1^.typ^.size
        IF r > %3FFF THEN r := %3FFF FI
        r += %4000
      FI
    FI
  END p0E2A

GLOBAL

  p0F32 PROCEDURE (a1 POBJ, a2 BYTE)
  LOCAL
    v1 POBJ
    v2 WORD
  ENTRY
    IF x6558 <> 0 THEN
      x0120 := p0BAC(p0D32(PB a1))
      x0124[0] := a2
      IF p63E0(a1)
      CASE 7 THEN
        x0126 := p0D70(a1^.link)
        IF x0126 > %0C ORIF x0126 AND 1 <> 0 THEN
          x0126 := p0BAC(x0126)
          x011F := 7
          x0124[0] += %41
          p0A92
        FI
      CASE 9 THEN
        x0124[0] += %21
        DO
          a1 := a1^.link
          IF a1 = NIL THEN EXIT FI
          x011F := a1^.id^ + 7
          x0122 := p0BAC(a1^.size)
          x0126 := p0BAC(p0D70(a1^.typ))
          p0A92
          p545A(x6E37, INC a1^.id, WORD a1^.id^)
        OD
      CASE 8 THEN
        a1 := a1^.link
        v1 := a1
        x0124[0] += %31
        x0122 := p0BAC(v1^.typ^.size)
        x0126 := p0BAC(p0D70(v1^.typ))
        x011F := 7
        DO
          IF v1 = NIL THEN EXIT FI
          x011F += 2
          v1 := v1^.link
        OD
        p0A92
        v1 := a1
        DO
          IF v1 = NIL THEN EXIT FI
          v2 := p0BAC(v1^.size)
          p545A(x6E37, PB #v2, 2)
          v1 := v1^.link
        OD
      FI
    FI
  END p0F32

  p1106 PROCEDURE (a1 POBJ)
  LOCAL
    v1 PB
    v2 BYTE
  ENTRY
    p7404(%F7)
    v2 := 0
    v1 := a1^.id
    x015C := 0
    x015E := a1^.size
    x0162 := p0D70(a1)
    x015B := v1^ + 7
    IF a1^.kind
    CASE 0 THEN
      x015A := x0068
      x0160[0] := 0
      IF x0162 = %2C THEN x015C := p0BAC(1) FI
      IF x6554 <> 0 THEN x0162 := p0E2A(a1) FI
      IF x6554 <> 0 THEN
        v2 := 1
        x015B += 1
      FI
    CASE 2 THEN
      IF x6554 <> 0 THEN x0162 := p0E2A(a1) FI
      x0168 := p0BAC(x0162)
      x0167 := v1^ + 2 + 1
      p0B76
      p545A(x6E37, #x016A, 1)
      p545A(x6E37, INC v1, WORD v1^)
      RETURN
    CASE 8 THEN
      IF x6559 = 0 THEN RETURN FI
      x015A := x006B
      x0160[0] := 1
    ELSE
      IF x6558 = 0 ANDIF x0162 <> %2C THEN RETURN FI
      x015A := x006B
      x0160[0] := 2
      IF a1^.kind
      CASE 1 THEN
        x015A := x006A
        x0160[0] := 1
        IF x0162 = %2C THEN x015C := p0BAC(1) FI
      CASE 6 THEN
        x0164^ := 2
      CASE 7 THEN
        x0164^ := 1
      CASE 4 THEN
      ELSE
        p4AE0(%F9)
      FI
    FI
    x0162 := p0BAC(x0162)
    x015E := p0BAC(x015E)
    p0B16
    IF v2 = 1 THEN p545A(x6E37, #x016B, 1) FI
    p545A(x6E37, INC v1, WORD v1^)
  END p1106

  p131A PROCEDURE (a1 BYTE)
  ENTRY
    p4CD2
    IF x655A = 1 THEN p6A40(x6E33, PB (WORD a1)) FI
    IF x01FD <> 1 THEN
      x01FE := 1
      IF x01EE = 0 THEN
        x0262^ := a1
        x0262 := INC x0262
        IF #x71BE[%64] = x0262 THEN
          p4AE0(%E9)
          x0262 := #x71BE[0]
        FI
        x01EC += 1
      ELSE
        x71BA^ := a1
        x71BA := INC x71BA
        IF x71BA >= x71BC THEN
          p4AE0(%E8)
          x71BA := #x7222[1]
        FI
        x01EA += 1
      FI
    ELSE
      IF x01FE = 1 THEN
        IF x0674 = 0 THEN p4AE0(8) FI
        x01FE := 0
      FI
    FI
  END p131A

  p13E0 PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    p4CD2
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    p131A(v1)
    p131A(v1b)
  END p13E0

  p1416 PROCEDURE (a1 WORD)
  ENTRY
    IF a1 < %80 THEN
      p131A(BYTE a1)
    ELSE
      p13E0(a1 OR %8000)
    FI
  END p1416

END gend2

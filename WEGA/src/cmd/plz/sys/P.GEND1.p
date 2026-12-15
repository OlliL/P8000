! P.GEND1.p: /usr/bin/plzsys 0x0030..0x0838 (PLZ/SYS), its data 0x0036..0x00dc. !

gend1 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p0BF0 PROCEDURE
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p545A PROCEDURE (BYTE PB WORD)
  x6554 BYTE
  x6558 BYTE
  x6E37 BYTE
  x785A POBJ
  x7B14 PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GEND1.p%T1.1 11/05/81 09:57:19 - 87wega3.2c.%00'

GLOBAL
  x0068 BYTE := 5
  x0069 BYTE := 7
  x006A BYTE := %0A
  x006B BYTE := %0B

INTERNAL
  x006C ARRAY [9 BYTE] := [%FD 0 9 0 ...]
  x0075 BYTE
  y0076 ARRAY [6 BYTE]
  x007C BYTE := 5
  x007E WORD
  x0080 WORD
  x0082 WORD
  x0084 WORD

GLOBAL
  x0086 WORD
  x0088 WORD
  x008A WORD
  x008C WORD

INTERNAL
  x008E ARRAY [20 BYTE]
  x00A2 PB := #x008E[0]
  x00A4 WORD

GLOBAL

  p0030 PROCEDURE
  ENTRY
    x00A4 := 0
    x00A2 := #x008E[0]
  END p0030

  p0056 PROCEDURE (a1 BYTE)
  ENTRY
    x00A2^ := a1
    x00A4 += 1
    x00A2 := INC x00A2
    x0084 += 1
  END p0056

  p0086 PROCEDURE (a1 WORD)
  ENTRY
    p0056(BYTE (a1 / %0100))
    p0056(BYTE a1)
  END p0086

  p00AC PROCEDURE
  ENTRY
    p545A(x6E37, #x008E[0], x00A4)
    p0030
  END p00AC

INTERNAL

  p00CC PROCEDURE
  ENTRY
    p545A(x6E37, #x008E[0], x00A4)
  END p00CC

  p00E8 PROCEDURE
  ENTRY
    p00AC
    p545A(x6E37, INC x7B14, WORD x7B14^)
    x0084 += WORD x7B14^
  END p00E8

  p013A PROCEDURE (a1 BYTE) RETURNS (r WORD)
  LOCAL
    v1 PB
  ENTRY
    p0056(4)
    p0056(x7B14^ + 5)
    p0056(0)
    r := x0084
    p0086(0)
    p00E8
    p0056(%5F)
    v1 := INC x7B14
    p0056(a1 AND %DF OR v1^ AND %20)
    p00AC
  END p013A

GLOBAL

  p01BA PROCEDURE
  ENTRY
    p4CD2
    p0BF0
    IF x6554 = 0 THEN
      IF x6558 = 1 THEN x0075 := 1 FI
      p545A(x6E37, #x006C[0], %10)
    ELSE
      x0082 := 0
      IF x6554 = 1 THEN
        p0056(1)
        p0056(x7B14^ + 4)
        p0086(0)
      ELSE
        p0056(2)
        p0056(x7B14^ + 2)
      FI
      x0086 := x0084
      p0086(0)
      p00E8
      p0056(%0C)
      p0056(7)
      p0056(%8F)
      p0056(1)
      x0088 := x0084
      p0086(0)
      IF x6558 = 1 THEN
        p0056(1)
      ELSE
        p0056(0)
      FI
      p0056(%0A)
      p0056(1)
      x008A := p013A(%44)
      x008C := p013A(%50)
      p0056(%0D)
      p0056(0)
      p0056(%0F)
      p0056(0)
    FI
    p0056(x006A)
    p0056(x7B14^ + 7)
    p0086(0)
    p0086(0)
    p0056(0)
    p0086(%2F)
    p00E8
  END p01BA

  p0314 PROCEDURE
  ENTRY
    IF x0080 <> 0 THEN
      IF x007C
      CASE 1 THEN
        IF x6554 = 0 THEN
          IF x0080 > 1 THEN
            p0056(2)
            p0056(BYTE x0080)
          ELSE
            p0056(0)
          FI
        ELSE
          IF x0080 > 1 THEN
            p0056(%40)
            p0056(BYTE x0080)
          FI
          p0056(%20)
        FI
        p0056(BYTE x007E)
      CASE 2 THEN
        IF x6554 = 0 THEN
          IF x0080 > 1 THEN
            p0056(4)
            p0056(BYTE x0080)
          ELSE
            p0056(3)
          FI
        ELSE
          IF x0080 > 1 THEN
            p0056(%40)
            p0056(BYTE x0080)
          FI
          p0056(%21)
        FI
        p0086(x007E)
      CASE 4 THEN
      CASE 3 THEN
        IF x6554 = 0 THEN
          p0056(5)
          p0086(x0080)
        ELSE
          p0056(%10)
          p0086(x0082)
        FI
      CASE 5 THEN
        RETURN
      ELSE
        p4AE0(%F9)
      FI
      p00AC
      x007C := 5
    FI
  END p0314

INTERNAL

  p0438 PROCEDURE
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    IF x0080 >= %FF THEN
      v1 := x0080
      v2 := x007C
      x0080 := %FF
      DO
        IF v1 < %FF THEN EXIT FI
        p0314
        x007C := v2
        v1 -= %FF
      OD
      x0080 := v1
      IF x0080 = 0 THEN x007C := 5 FI
    FI
  END p0438

GLOBAL

  p04A4 PROCEDURE (a1 POBJ, a2 POBJ, a3 BYTE, a4 WORD)
  LOCAL
    v1 WORD
  ENTRY
    p4CD2
    p0314
    v1 := WORD a1 + WORD a2
    IF x6554 <> 0 THEN
      IF a3
      CASE 0 1 THEN
        IF x6554 = 1 THEN
          p0056(%25)
          p0056(0)
        ELSE
          p0056(%43)
          p0056(%21)
        FI
        p0086(v1)
      CASE 2 THEN
        IF a2 <> NIL THEN
          p0056(%45)
          p0086(WORD a2)
        FI
        p0056(%23)
        p0086(WORD a1)
      ELSE
        p4AE0(%F8)
      FI
    ELSE
      IF a3
      CASE 0 1 THEN
        p0056(6)
        p0086(v1)
      CASE 2 THEN
        p0056(7)
        p0086(WORD a1)
        p0086(WORD a2)
      ELSE
        p4AE0(%F8)
      FI
    FI
    x0082 += x785A^.size * a4
    DO
      IF a4 = 0 THEN EXIT FI
      a4 -= 1
      p00CC
    OD
    p0030
  END p04A4

  p05D4 PROCEDURE (a1 WORD)
  ENTRY
    p4CD2
    IF a1 <> 0 THEN
      IF x007C = 3 THEN
        x0080 += a1
      ELSE
        p0314
        x007C := 3
        x0080 := a1
      FI
      x0082 += a1
    FI
  END p05D4

  p062E PROCEDURE (a1 BYTE, a2 WORD)
  ENTRY
    p4CD2
    IF a2 <> 0 THEN
      IF x007C = 1 ANDIF WORD a1 = x007E THEN
        x0080 += a2
      ELSE
        p0314
        x007C := 1
        x007E := WORD a1
        x0080 := a2
      FI
      p0438
      x0082 += a2
    FI
  END p062E

  p06A4 PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    p4CD2
    IF a2 <> 0 THEN
      IF x007C = 2 ANDIF x007E = a1 THEN
        x0080 += a2
      ELSE
        p0314
        x007C := 2
        x007E := a1
        x0080 := a2
      FI
      p0438
      x0082 += a2 * 2
    FI
  END p06A4

  p071A PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    IF x6554 = 0 THEN
      p06A4(a2, 1)
      p06A4(a1, 1)
    ELSE
      p06A4(a1, 1)
      p06A4(a2, 1)
    FI
  END p071A

  p075C PROCEDURE (a1 WORD)
  ENTRY
    IF x007C
    CASE 2 THEN
      x0080 += a1 / 2
    CASE 1 3 THEN
      x0080 += a1
    ELSE
      p4AE0(%F5)
    FI
    IF x007C <> 3 THEN p0438 FI
    x0082 += a1
  END p075C

  p07CE PROCEDURE
  ENTRY
    p4CD2
    p0314
    IF x6554 = 0 THEN
      p0056(1)
      p0056(x7B14^)
    ELSE
      p0056(%41)
      p0056(x7B14^)
      p0056(%20)
    FI
    p00E8
    x0082 += WORD x7B14^
  END p07CE

END gend1

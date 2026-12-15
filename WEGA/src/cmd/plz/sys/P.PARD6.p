! P.PARD6.p: /usr/bin/plzsys 0x9d6a..0xa52e (PLZ/SYS), its data 0x834a..0x83dc. !

pard6 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p28BA PROCEDURE (PB) RETURNS (WORD)
  p290A PROCEDURE (PB WORD)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p507A PROCEDURE RETURNS (POBJ)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p644C PROCEDURE (POBJ) RETURNS (POBJ)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p6C60 PROCEDURE (POBJ) RETURNS (BYTE)
  p6C80 PROCEDURE RETURNS (POBJ)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7D9C PROCEDURE RETURNS (BYTE WORD)
  p8908 PROCEDURE (BYTE) RETURNS (POBJ WORD WORD BYTE)
  p95CC PROCEDURE (POBJ) RETURNS (BYTE)
  p992A PROCEDURE (BYTE POBJ) RETURNS (BYTE)
  p9CEA PROCEDURE RETURNS (BYTE)
  p9D2C PROCEDURE RETURNS (POBJ)
  pA52E PROCEDURE RETURNS (BYTE POBJ WORD WORD BYTE BYTE)
  x71BA PB
  x7222 ARRAY [1000 BYTE]
  x760A BYTE
  x785A POBJ
  x7866 POBJ
  x7868 POBJ
  x7B10 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD6.p%T1.1 11/05/81 11:26:36 - 87wega3.2c.%00'

GLOBAL
  x837C BYTE

INTERNAL
  x837E WORD
  x8380 PB
  x8382 WORD

GLOBAL

  p9D6A PROCEDURE
  ENTRY
    p7404(%72)
    x837E := 1
    IF x71BA < #x760A THEN
      x71BA := INC x71BA
      x837C := x71BA^
    ELSE
      p4AE0(%F3)
    FI
  END p9D6A

  p9DB4 PROCEDURE RETURNS (r1 POBJ, r2 POBJ, r3 POBJ, r4 BYTE)
  ENTRY
    x837E := 1
    x71BA := INC x71BA
    r1 := p6C80
    r2 := p6C80
    r3 := p9D2C
    r4 := p9CEA
    x837C := x71BA^
  END p9DB4

  p9E12 PROCEDURE RETURNS (r POBJ)
  LOCAL
    v1 WORD
  ENTRY
    IF x837E = 1 THEN
      IF x71BA^ <> 2 THEN p4AE0(%FE) FI
      x71BA := INC x71BA
      v1 := WORD p9D2C
      x8382 := v1 AND %7FFF
      x837E := v1 AND %8000
    FI
    IF x837E = %8000 THEN
      r := p9D2C
    ELSE
      r := POBJ (WORD p9CEA)
    FI
    x8382 -= 1
    IF x8382 = 0 THEN
      x837C := x71BA^
      x837E := 1
    ELSE
      IF x8382 < 0 THEN p4AE0(%F1) FI
    FI
  END p9E12

  p9EB8 PROCEDURE RETURNS (r1 PB, r2 WORD, r3 BYTE, r4 WORD)
  ENTRY
    r1 := x71BA
    r2 := x837E
    r3 := x837C
    r4 := x8382
  END p9EB8

  p9F02 PROCEDURE (a1 PB, a2 WORD, a3 BYTE, a4 WORD)
  ENTRY
    x71BA := a1
    x837E := a2
    x837C := a3
    x8382 := a4
  END p9F02

INTERNAL

  p9F42 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    p7404(%6F)
    r := 0
    IF x71BA < #x760A THEN
      x71BA^ := a1
      x71BA := INC x71BA
    ELSE
      p4AE0(%EA)
      r := 1
    FI
  END p9F42

GLOBAL

  p9F9A PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  LOCAL
    v1 PB
  ENTRY
    v1 := PB #a1
    r := p9F42(v1^)
    v1 := INC v1
    r := p9F42(v1^)
  END p9F9A

INTERNAL

  p9FE2 PROCEDURE RETURNS (r1 BYTE, r2 WORD, r3 WORD, r4 BYTE, r5 BYTE)
  LOCAL
    v1 WORD
  ENTRY
    r5 := 0
    r1, v1 := p7D9C
    r2 := v1
    r4 := 8
    r3 := 0
    IF r1 <> 2 THEN
      p4ABA(%50)
      r5 := 1
      p6ED6
    FI
  END p9FE2

GLOBAL

  pA03E PROCEDURE RETURNS (r1 BYTE, r2 POBJ, r3 WORD, r4 WORD, r5 BYTE, r6 BYTE)
  LOCAL
    v1 WORD
    v2 POBJ
    v3 POBJ
    u1 WORD
    v5 BYTE
  ENTRY
    p7404(%75)
    p4CD2
    r6 := 0
    IF x7B10
    CASE %0E THEN
      p6ED6
      IF x7B10 = 1 THEN v3 := p507A FI
      r2, v1, r4, r5 := p8908(0)
      r3 := v1
      IF r2 = NIL THEN
        r6 := 1
        p4AE0(%50)
      ELSE
        IF r2 = x7866 THEN
          r2 := r2^.link
          IF r3 = %FFFF THEN
            r3 := WORD v3
            r1 := %92
          ELSE
            r1 := %0E
          FI
        ELSE
          IF r2 = x7868 THEN
            r1 := %51
          ELSE
            p4AE0(%FD)
          FI
        FI
      FI
    CASE %3B %39 THEN
      v5 := x7B10
      p6ED6
      r1, r2, r3, r4, r5, r6 := pA03E
      IF r6 <> 1 THEN
        v2 := p644C(r2)
        IF (r1 = %51 ORIF r1 = %93) ANDIF v2 <> NIL ANDIF v2^.typ = x785A THEN
          v2 := v2^.link
        ELSE
          IF r1
          CASE %0E %92 THEN
          ELSE
            p4AE0(%97)
            r6 := 1
            RETURN
          FI
        FI
        IF v5 = %3B THEN
          r4 += v2^.size
        ELSE
          r4 -= v2^.size
        FI
      FI
    CASE 1 THEN
      v3 := p507A
      IF v3 <> NIL ANDIF v3^.kind = 3 THEN
        r1, r2, r3, r4, r5, r6 := pA52E
      ELSE
        r1, r3, r4, r5, r6 := p9FE2
      FI
    CASE %3F %13 THEN
      r1 := x7B10
      p6ED6
      IF r1 = %3F THEN
        r2 := x785A
      ELSE
        r2 := NIL
      FI
      r3 := 0
      r4 := 0
      r5 := 8
    CASE %4B %91 %52 %79 %54 %8E THEN
      r1, r2, r3, r4, r5, r6 := pA52E
    CASE 2 THEN
      r1, r3, r4, r5, r6 := p9FE2
    ELSE
      r1, r3, r4, r5, r6 := p9FE2
    FI
  END pA03E

INTERNAL

  pA2E0 PROCEDURE (a1 WORD) RETURNS (r BYTE)
  LOCAL
    v1 POBJ
  ENTRY
    IF a1 > %FF THEN
      v1 := POBJ %8000
    ELSE
      v1 := NIL
    FI
    IF WORD v1 <> x837E THEN
      r := p9F42(2)
      x8380 := x71BA
      r := p9F9A(v1)
      x837E := WORD v1
    FI
    IF x837E = %8000 THEN
      r := p9F9A(POBJ a1)
    ELSE
      r := p9F42(BYTE a1)
    FI
    p290A(x8380, p28BA(x8380) + 1)
  END pA2E0

GLOBAL

  pA384 PROCEDURE RETURNS (r BYTE)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
    v4 BYTE
    v4b BYTE
    u1 WORD
    v6 POBJ
    v7 PB
  ENTRY
    p7404(%6E)
    r := 0
    x71BA := #x7222[0]
    v2 := 0
    x837E := 1
    DO
      IF x7B10
      CASE %0B THEN
        v2 += 1
        r := p9F42(x7B10)
        x837E := 1
        p6ED6
      CASE %0C THEN
        v2 -= 1
        r := p9F42(x7B10)
        x837E := 1
        p6ED6
      CASE %13 %26 %3F THEN
        r := p9F42(x7B10)
        x837E := 1
        p6ED6
      ELSE
        v4, v6, v1, v3, v4b, r := pA03E
        IF r = 0 THEN
          IF v4
          CASE %0E %51 %92 %93 THEN
            x837E := 1
            r := p9F42(v4)
            r := p6C60(v6)
            r := p6C60(POBJ v1)
            r := p9F9A(POBJ v3)
            r := p9F42(v4b)
          CASE 2 THEN
            r := pA2E0(v1)
          ELSE
            p4AE0(%FB)
          FI
        FI
      FI
      IF r = 1 ORIF v2 = 0 THEN EXIT FI
    OD
    v7 := DEC x71BA
    x71BA := DEC #x7222[0]
    p9D6A
  END pA384

  pA4E8 PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  ENTRY
    IF p64B4(a1) <> 0 THEN
      r := p95CC(a1)
    ELSE
      r := p992A(p63E0(a1), a1)
    FI
  END pA4E8

END pard6

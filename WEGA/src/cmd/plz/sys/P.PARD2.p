! P.PARD2.p: /usr/bin/plzsys 0x7e58..0x838e (PLZ/SYS), its data 0x8134..0x81ba. !

pard2 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p01BA PROCEDURE
  p0838 PROCEDURE
  p1106 PROCEDURE (POBJ)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p507A PROCEDURE RETURNS (POBJ)
  p5098 PROCEDURE RETURNS (POBJ BYTE)
  p55C8 PROCEDURE
  p6372 PROCEDURE (PB) RETURNS (PB)
  p68FA PROCEDURE
  p6C9A PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B4E PROCEDURE
  p7CBE PROCEDURE RETURNS (BYTE)
  p7D9C PROCEDURE RETURNS (BYTE WORD)
  p8908 PROCEDURE (BYTE) RETURNS (POBJ WORD WORD BYTE)
  p8A94 PROCEDURE
  p8CD4 PROCEDURE
  x7B10 BYTE
  x7B12 WORD
  x7B14 PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD2.p%T1.1 11/05/81 11:22:40 - 87wega3.2c.%00'

GLOBAL
  x8166 BYTE

GLOBAL

  p7E58 PROCEDURE RETURNS (r1 BYTE, r2 WORD)
  LOCAL
    v1 POBJ
    v2 BYTE
  ENTRY
    p4CD2
    p7404(%10)
    r1 := 2
    r2 := x7B12
    IF x7B10
    CASE 2 THEN
      p6ED6
    CASE 3 THEN
      IF x7B14^ > 2 THEN p4ABA(%79) FI
      p6ED6
    CASE 1 THEN
      v1 := p507A
      IF v1 <> NIL THEN
        IF v1^.kind = 8 THEN
          r2 := v1^.size
          p6ED6
        ELSE
          r1 := %FF
        FI
      ELSE
        p4ABA(%32)
        p6ED6
      FI
    CASE %73 THEN
      p6ED6
      v1, r2, r2, v2 := p8908(1)
      r2 := v1^.link^.size
      IF r2 = %FFFF THEN p4AE0(%65) FI
    ELSE
      r1 := %FF
    FI
  END p7E58

INTERNAL

  p7F4C PROCEDURE RETURNS (r1 BYTE, r2 WORD)
  LOCAL
    v1 BYTE
  ENTRY
    p7404(%0F)
    p4CD2
    IF x7B10
    CASE 5 6 %3D %38 THEN
      v1 := x7B10
      p6ED6
      r1, r2 := p7F4C
      IF r1 = %FF THEN p4AE0(%70) FI
      IF v1
      CASE 5 THEN
      CASE 6 THEN
        r2 := -r2
      CASE %3D THEN
        r2 := NOT r2
      CASE %38 THEN
        r2 := WORD (ABS (INTEGER r2))
      FI
    ELSE
      IF x7B10 = 9 THEN
        p6ED6
        r1, r2 := p7D9C
        IF r1 = %FF THEN p4AE0(%70) FI
        IF x7B10 <> %0A THEN p4AE0(%28) FI
        p6ED6
      ELSE
        r1, r2 := p7E58
      FI
    FI
  END p7F4C

GLOBAL

  p8044 PROCEDURE RETURNS (r1 BYTE, r2 WORD)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    p7404(%0E)
    p4CD2
    r1, r2 := p7F4C
    IF r1 <> %FF THEN
      DO
        v1 := p7CBE
        IF v1 = %FF THEN EXIT FI
        r1, v2 := p7F4C
        IF r1 <> %FF THEN
          IF v1
          CASE 7 THEN
            r2 := r2 * v2
          CASE 8 THEN
            r2 := r2 / v2
          CASE %37 THEN
            r2 := r2 AND v2
          CASE %3C THEN
            r2 := r2 MOD v2
          FI
        ELSE
          p4AE0(%70)
        FI
      OD
    FI
  END p8044

INTERNAL

  p8124 PROCEDURE
  LOCAL
    v1 POBJ
    v2 BYTE
    v2b BYTE
    v3 WORD
  ENTRY
    p7404(%0C)
    p4CD2
    DO
      IF x7B10 <> 1 THEN EXIT FI
      v1, v2b := p5098
      IF v2b <> %FF THEN
        p4ABA(v2b)
        v1 := NIL
      FI
      p6ED6
      IF x7B10 <> %21 THEN
        p4ABA(%2C)
      ELSE
        p6ED6
      FI
      v2, v3 := p7D9C
      IF v2 = %FF THEN
        p4ABA(%50)
      ELSE
        IF v1 <> NIL THEN
          v1^.size := v3
          v1^.kind := 8
          p1106(v1)
        FI
      FI
    OD
  END p8124

  p81CE PROCEDURE
  ENTRY
    p7404(%0B)
    p4CD2
    IF x7B10
    CASE %83 THEN
      p6ED6
      x8166 := 2
      p8A94
    CASE %6E THEN
      p6ED6
      x8166 := 0
      p8A94
    CASE %84 THEN
      p6ED6
      x8166 := 1
      p8A94
    CASE %82 THEN
      p6ED6
      x8166 := 8
      p8124
    CASE %51 THEN
      p6ED6
      x8166 := 3
      p8CD4
    ELSE
      p4ABA(%3E)
      p7B4E
    FI
  END p81CE

GLOBAL

  p825A PROCEDURE
  LOCAL
    v1 PB
  ENTRY
    p7404(%0A)
    p4CD2
    p6ED6
    IF x7B10 <> 1 THEN
      p4ABA(%3D)
      p7B4E
    ELSE
      v1 := p6372(x7B14)
      p01BA
      p6ED6
      IF x7B10 = %6F THEN
        p6ED6
      ELSE
        p4ABA(%3D)
        p7B4E
      FI
    FI
    DO
      IF x7B10 = %3A THEN EXIT FI
      p81CE
    OD
    p6ED6
    IF x7B10 = 1 THEN
      IF p6C9A(x7B14, v1, 0) = 0 THEN p4ABA(5) FI
    ELSE
      p4ABA(%3D)
    FI
    p6ED6
    IF x7B10 <> 4 THEN
      p4ABA(%C6)
      DO
        p6ED6
        IF x7B10 = 4 THEN EXIT FI
      OD
    FI
    p55C8
    p0838
    p68FA
  END p825A

  p8326 PROCEDURE (a1 WORD, a2 BYTE) RETURNS (r WORD)
  ENTRY
    IF a2 = 1 THEN
      r := 0
    ELSE
      r := WORD a2 - a1 MOD WORD a2
      IF WORD a2 = r THEN r := 0 FI
    FI
  END p8326

END pard2

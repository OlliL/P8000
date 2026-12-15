! P.PARD1.p: /usr/bin/plzsys 0x7b30..0x7e58 (PLZ/SYS), its data 0x8066..0x8134. !

pard1 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p507A PROCEDURE RETURNS (POBJ)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p73C8 PROCEDURE RETURNS (BYTE)
  p7404 PROCEDURE (BYTE)
  p8044 PROCEDURE RETURNS (BYTE WORD)
  pB618 PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  x7862 POBJ
  x7B10 BYTE
  x7B17 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD1.p%T1.1 11/05/81 11:21:56 - 87wega3.2c.%00'

INTERNAL

  p7B30 PROCEDURE
  ENTRY
    IF x7B17 >= 4 THEN
      p6ED6
    ELSE
      x7B17 += 1
    FI
  END p7B30

GLOBAL

  p7B4E PROCEDURE
  ENTRY
    p7404(4)
    p4CD2
    DO
      IF x7B10
      CASE %6E %82 %83 %84 %51 THEN
        EXIT
      FI
      p6ED6
    OD
    p7B30
  END p7B4E

  p7B8A PROCEDURE (a1 BYTE)
  ENTRY
    p7404(5)
    p4CD2
    DO
      IF a1 = x7B10 THEN EXIT FI
      p6ED6
    OD
    p7B30
  END p7B8A

  p7BB8 PROCEDURE
  LOCAL
    v1 POBJ
    v2 WORD
  ENTRY
    p7404(6)
    p4CD2
    p7B30
    DO
      IF x7B10
      CASE %28 %50 %4C %2A %29 %2B %72 %4E %71 %3A THEN
        EXIT
      CASE %4D THEN
        p6ED6
        EXIT
      CASE %21 %22 %23 THEN
        p6ED6
        IF x7B10 = 1 THEN
          v1 := p507A
          IF v1 <> NIL ANDIF p63E0(v1) = %0A THEN
            p6ED6
            IF x7B10 <> 9 THEN EXIT FI
            p7B8A(%0A)
            p6ED6
            EXIT
          FI
        FI
        v1, v2, v2, v2 := pB618(x7862)
        EXIT
      FI
      p6ED6
    OD
  END p7BB8

  p7C56 PROCEDURE RETURNS (r BYTE)
  ENTRY
    p7404(%14)
    p4CD2
    IF x7B10
    CASE 5 6 THEN
      IF p73C8 = 1 THEN p4ABA(0) FI
      r := x7B10
      p6ED6
    CASE %2C %3E THEN
      r := x7B10
      p6ED6
    ELSE
      r := %FF
    FI
  END p7C56

  p7CBE PROCEDURE RETURNS (r BYTE)
  ENTRY
    p7404(%13)
    p4CD2
    IF x7B10
    CASE 7 8 %3C %37 THEN
      r := x7B10
      p6ED6
    ELSE
      r := %FF
    FI
  END p7CBE

  p7D08 PROCEDURE RETURNS (r BYTE)
  ENTRY
    p7404(%12)
    p4CD2
    IF x7B10
    CASE %10 %20 %11 %12 %1E %1F THEN
      r := x7B10
      p6ED6
    ELSE
      r := %FF
    FI
  END p7D08

  p7D52 PROCEDURE RETURNS (r BYTE)
  ENTRY
    p7404(%11)
    p4CD2
    IF x7B10
    CASE 5 6 %38 %3D %3B %39 THEN
      r := x7B10
      p6ED6
    ELSE
      r := %FF
    FI
  END p7D52

  p7D9C PROCEDURE RETURNS (r1 BYTE, r2 WORD)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    p7404(%0D)
    p4CD2
    r1, r2 := p8044
    IF r1 <> %FF THEN
      DO
        v1 := p7C56
        IF v1 = %FF THEN EXIT FI
        r1, v2 := p8044
        IF r1 <> %FF THEN
          IF v1
          CASE 5 THEN
            r2 += v2
          CASE 6 THEN
            r2 -= v2
          CASE %2C THEN
            r2 := r2 OR v2
          CASE %3E THEN
            r2 := r2 XOR v2
          FI
        ELSE
          p4AE0(%70)
        FI
      OD
    FI
  END p7D9C

END pard1

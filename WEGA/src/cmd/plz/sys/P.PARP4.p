! P.PARP4.p: /usr/bin/plzsys 0xb848..0xbe18 (PLZ/SYS), its data 0x85b8..0x8620. !

parp4 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]
  PPOBJ ^POBJ

EXTERNAL
  p19C6 PROCEDURE
  p19EA PROCEDURE
  p1BB4 PROCEDURE
  p1C98 PROCEDURE (BYTE WORD)
  p1FDE PROCEDURE (BYTE)
  p21D6 PROCEDURE (WORD)
  p21F4 PROCEDURE (WORD)
  p2212 PROCEDURE RETURNS (BYTE PB PB)
  p2262 PROCEDURE (PB PB)
  p269C PROCEDURE (POBJ BYTE)
  p36B8 PROCEDURE (BYTE POBJ)
  p3F42 PROCEDURE (WORD)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p507A PROCEDURE RETURNS (POBJ)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p67D2 PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B8A PROCEDURE (BYTE)
  p7BB8 PROCEDURE
  p8636 PROCEDURE (POBJ)
  pB618 PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  pC220 PROCEDURE (POBJ) RETURNS (POBJ)
  x0674 WORD
  x6554 BYTE
  x6557 BYTE
  x7860 POBJ
  x7862 POBJ
  x7B10 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP4.p%T1.2 04/21/82 11:39:16 - 87wega3.2c.%00'
  x85EA ARRAY [32 BYTE]
  x860A PPOBJ
  x860C PPOBJ
  x860E BYTE

INTERNAL

  pB848 PROCEDURE
  ENTRY
    p4CD2
    x860E := 0
    x860A := PPOBJ #x85EA[0]
    x860C := PPOBJ #x85EA[0]
  END pB848

  pB87A PROCEDURE (a1 POBJ)
  ENTRY
    p4CD2
    IF x860E = %10 THEN
      p4ABA(%E9)
    ELSE
      x860C^ := a1
      x860C := INC x860C
      x860E += 1
    FI
  END pB87A

  pB8BC PROCEDURE RETURNS (r POBJ)
  ENTRY
    p4CD2
    IF x860A = x860C THEN
      r := NIL
    ELSE
      r := x860A^
      x860A := INC x860A
    FI
  END pB8BC

GLOBAL

  pB8FE PROCEDURE (a1 POBJ, a2 BYTE) RETURNS (r POBJ)
  LOCAL
    v1 POBJ
    v2 WORD
    v3 WORD
    v4 WORD
    v5 WORD
    v6 POBJ
    v7 POBJ
    v8 POBJ
    v9 BYTE
    v10 WORD
    v11 WORD
    u1 ARRAY [3 BYTE]
    v13b BYTE
  ENTRY
    p7404(%56)
    p4CD2
    p6ED6
    v2 := 0
    v3 := 0
    v4 := 0
    v5 := 0
    v1 := a1^.link
    v6 := v1
    DO
      IF v1 = NIL ORIF v1^.kind <> 4 THEN EXIT FI
      v2 += 1
      v1 := v1^.link
    OD
    v7 := v1
    DO
      IF v1 = NIL THEN EXIT FI
      v3 += 1
      v11 := v1^.typ^.size
      v4 += v11 AND 1 + v11
      IF x6554 <> 0 THEN v5 += v11 FI
      v1 := v1^.link
    OD
    v9 := 5
    IF a2 = 1 THEN
      IF v3 <> 1 THEN
        p4AE0(%82)
        p7BB8
        r := NIL
        RETURN
      FI
      v9 := p64B4(v7)
    FI
    IF a2 = 0 ANDIF v3 <> 0 THEN
      p4AE0(%83)
      p7BB8
      r := NIL
    ELSE
      p3F42(v4)
      IF v4 <> 0 THEN p1C98(5, v5) FI
      IF x7B10 = 9 THEN
        p6ED6
        DO
          IF x7B10 = %0A THEN EXIT FI
          IF v2 = 0 THEN
            p4ABA(%88)
            p7B8A(%0A)
          ELSE
            v2 -= 1
            v8, v10, v10, v10 := pB618(v6^.typ)
            IF v8 = x7862 THEN
              v13b := p63E0(v6^.typ)
              IF v13b = 1 ORIF v13b = 4 THEN p1C98(4, 0) FI
            FI
            IF v8 <> NIL THEN
              IF p67D2(v8, v6^.typ) = 0 THEN p4AE0(%9C) FI
            ELSE
              p4ABA(%9D)
              IF x7B10 <> %0A THEN p6ED6 FI
            FI
          FI
          v6 := v6^.link
        OD
        p6ED6
      FI
      IF v2 > 0 THEN p4AE0(%87) FI
      p8636(a1)
      p269C(a1, v9)
      IF a2 = 1 THEN
        r := v7^.typ
      ELSE
        r := NIL
        IF a2 <> 0 THEN
          DO
            v1 := pB8BC
            IF v1 = NIL THEN EXIT FI
            IF v3 = 0 THEN
              p4AE0(%86)
              EXIT
            FI
            IF p67D2(v7^.typ, v1) = 0 THEN p4AE0(%9E) FI
            v3 -= 1
            v7 := v7^.link
          OD
          IF v3 > 0 THEN p4AE0(%85) FI
        FI
      FI
    FI
  END pB8FE

  pBBBE PROCEDURE (a1 POBJ)
  LOCAL
    v1 POBJ
    v2 POBJ
    v3 WORD
    v4 BYTE
    v5 WORD
    v6 BYTE
    v6b BYTE
    v7 PB
    v8 PB
  ENTRY
    p7404(%54)
    p4CD2
    pB848
    p19C6
    v1 := pC220(a1)
    v6 := p64B4(v1)
    IF x7B10 = %10 THEN
      p4ABA(%2C)
      x7B10 := %21
    FI
    IF x7B10
    CASE %21 %22 %23 THEN
      IF x7B10 <> %21 ANDIF (p63E0(v1) = 7 ORIF v6 = 0) THEN p4ABA(%2C) FI
      v4 := x7B10
      p6ED6
      p19EA
      v5 := x0674
      v2, v3, v3, v3 := pB618(v1)
      IF x0674 = v5 THEN
        IF v2 <> NIL THEN
          IF v2 <> POBJ 1 THEN
            IF p67D2(v2, v1) = 1 THEN
              v6b, v7, v8 := p2212
              IF v6b = 1 THEN p2262(v7, v8) FI
              p1BB4
              IF x6557 <> 0 ANDIF v6 = 0 THEN p4AE0(%99) FI
              IF v6b = 1 THEN
                p21F4(v1^.size)
              ELSE
                p36B8(v4, v1)
              FI
            ELSE
              p4AE0(%A0)
            FI
          ELSE
            p4AE0(%73)
          FI
        ELSE
          p4ABA(%73)
        FI
      FI
    CASE 1 THEN
      pB87A(v1)
      DO
        IF v6 <> 0 THEN
          p1FDE(v6)
        ELSE
          p21D6(v1^.size)
        FI
        IF x7B10 <> 1 THEN EXIT FI
        a1 := p507A
        IF a1 = NIL THEN
          p4ABA(%32)
          p6ED6
        ELSE
          v1 := pC220(a1)
          pB87A(v1)
          v6 := p64B4(v1)
        FI
      OD
      IF x7B10 = %21 THEN
        p19EA
        p6ED6
        a1 := p507A
        IF a1 = NIL THEN
          p4ABA(%33)
          p7BB8
        ELSE
          IF a1^.typ = x7860 THEN
            a1 := pB8FE(a1, 2)
            p1BB4
          ELSE
            p4ABA(%84)
            p7BB8
          FI
        FI
      ELSE
        p4ABA(%2C)
      FI
    ELSE
      p4ABA(%2C)
    FI
  END pBBBE

END parp4

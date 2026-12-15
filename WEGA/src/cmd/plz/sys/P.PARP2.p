! P.PARP2.p: /usr/bin/plzsys 0xad3a..0xb434 (PLZ/SYS), its data 0x84dc..0x856a. !

parp2 MODULE

TYPE
  PB ^BYTE
  PW ^WORD
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]
  PPOBJ ^POBJ

EXTERNAL
  p1782 PROCEDURE (WORD PB)
  p27AA PROCEDURE (WORD)
  p27F0 PROCEDURE (WORD WORD)
  p2ADA PROCEDURE (WORD) RETURNS (WORD WORD)
  p2B6E PROCEDURE (BYTE BYTE WORD WORD)
  p2CB0 PROCEDURE (WORD WORD) RETURNS (WORD)
  p2D1E PROCEDURE (BYTE BYTE PW WORD)
  p30AC PROCEDURE (WORD)
  p313C PROCEDURE (WORD)
  p4090 PROCEDURE (POBJ)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p4E92 PROCEDURE (PB BYTE) RETURNS (POBJ)
  p507A PROCEDURE RETURNS (POBJ)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7BB8 PROCEDURE
  p7D9C PROCEDURE RETURNS (BYTE WORD)
  pB434 PROCEDURE
  pB794 PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  pB8FE PROCEDURE (POBJ BYTE) RETURNS (POBJ)
  pBBBE PROCEDURE (POBJ)
  x01EA WORD
  x0674 WORD
  x7222 ARRAY [1000 BYTE]
  x7862 POBJ
  x7864 POBJ
  x7B10 BYTE
  x7B14 PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP2.p%T1.1 11/05/81 11:30:54 - 87wega3.2c.%00'

GLOBAL
  x850E WORD
  x8510 WORD := %FFFF

INTERNAL
  x8512 WORD

GLOBAL

  pAD3A PROCEDURE
  LOCAL
    v1 POBJ
  ENTRY
    p7404(%3D)
    p4CD2
    IF x7B10 <> %4F THEN
      p2D1E(%F8, 2, #x8512, 0)
    ELSE
      p6ED6
      v1 := p507A
      IF v1 <> NIL ANDIF v1^.kind = %0A THEN
        p6ED6
        p2D1E(%F8, 2, PW #v1^.link, 0)
      ELSE
        p4AE0(%18)
        p6ED6
      FI
    FI
  END pAD3A

  pADBE PROCEDURE
  ENTRY
    p7404(%3E)
    p4CD2
    p2D1E(%F8, 2, #x850E, 0)
  END pADBE

  pADE8 PROCEDURE
  LOCAL
    v1 POBJ
  ENTRY
    p7404(%45)
    p4CD2
    IF x7B10 = %4F THEN
      p6ED6
      v1 := p507A
      IF v1 <> NIL ANDIF v1^.kind = %0A THEN
        p6ED6
        p2B6E(%F8, 2, v1^.size, 0)
      ELSE
        p4AE0(%18)
        p6ED6
      FI
    ELSE
      p2B6E(%F8, 2, x8510, 0)
    FI
  END pADE8

  pAE6C PROCEDURE
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    p7404(%3F)
    p4CD2
    v1 := x8512
    v2 := x8510
    p30AC(0)
    x8510 := x01EA
    x8512 := 0
    DO
      IF x7B10 = %2B THEN
        p2B6E(%F8, 2, x8510, 0)
        p6ED6
        EXIT
      FI
      IF x7B10 = %3A THEN
        p4AE0(%15)
        EXIT
      FI
      pB434
    OD
    p313C(x8512)
    x8512 := v1
    x8510 := v2
  END pAE6C

INTERNAL

  pAF04 PROCEDURE (a1 POBJ)
  LOCAL
    v1 PPOBJ
  ENTRY
    p7404(%40)
    p4CD2
    p6ED6
    IF x7B10 <> %2A THEN
      p4AE0(%32)
      p7BB8
    ELSE
      p6ED6
      a1^.size := x01EA
      a1^.kind := %0A
      a1^.typ := x7864
      v1 := #a1^.link
      v1^ := NIL
      pAE6C
      p313C(WORD v1^)
    FI
    a1^.id := NIL
  END pAF04

GLOBAL

  pAF92 PROCEDURE
  LOCAL
    v1 POBJ
    v2 POBJ
  ENTRY
    p7404(%41)
    p4CD2
    v1 := p507A
    IF v1 <> NIL THEN
      IF p63E0(v1) = %0A THEN
        v2 := v1^.link
        DO
          IF v2 = NIL THEN
            v2 := pB8FE(v1, 0)
            RETURN
          FI
          IF v2^.kind = 7 THEN
            pBBBE(v1)
            RETURN
          FI
          v2 := v2^.link
        OD
      FI
      pBBBE(v1)
    ELSE
      v1 := p4E92(x7B14, 1)
      pAF04(v1)
    FI
  END pAF92

INTERNAL

  pB03A PROCEDURE (a1 POBJ)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
    v4 WORD
    v5 WORD
    v6 BYTE
    v7 WORD
    v8 WORD
  ENTRY
    p7404(%42)
    p4CD2
    v8 := 0
    p27AA(0)
    v5 := WORD p64B4(a1)
    v3, v4 := p2ADA(v5)
    v2 := 0
    DO
      v1 := 0
      p6ED6
      DO
        IF x7B10 = %50 THEN
          p6ED6
        ELSE
          v6, v7 := p7D9C
          p27AA(v7)
          v1 += 1
          IF v6 <> %FF THEN
            IF p63E0(a1)
            CASE 3 THEN
              p27AA(0)
              REPEAT
            CASE 6 THEN
              IF v7 < %8000 THEN
                p27AA(0)
                REPEAT
              FI
              p27AA(%FFFF)
              REPEAT
            CASE 1 THEN
              IF v7 <= %FF THEN REPEAT FI
              p4AE0(%78)
              REPEAT
            CASE 4 THEN
              IF v7 <= %7F ORIF v7 >= %FF80 THEN REPEAT FI
              p4AE0(%78)
              REPEAT
            FI
            REPEAT
          FI
          p4ABA(%71)
          p7BB8
          IF x7B10 <> %50 THEN
            p4AE0(%20)
          ELSE
            p6ED6
          FI
        FI
        EXIT
      OD
      p30AC(0)
      IF v1 = 0 THEN p4AE0(%71) FI
      p27AA(x01EA)
      p27AA(v1)
      DO
        IF x7B10
        CASE %4D %29 %4C %3A THEN
          EXIT
        FI
        pB434
      OD
      p2D1E(%F8, 2, #v8, 0)
      v2 += v1
      IF x7B10
      CASE %4D %29 %3A THEN
        EXIT
      FI
    OD
    p30AC(0)
    IF v3 <> 0 THEN p1782(x01EA - v4 OR %8000, #x7222[v3]) FI
    p27F0(v5, v2)
    IF x7B10 = %4D THEN
      p6ED6
      DO
        IF x7B10 = %29 THEN
          p6ED6
          EXIT
        FI
        IF x7B10 = %3A THEN
          p4AE0(%1F)
          EXIT
        FI
        pB434
      OD
    ELSE
      IF x7B10 = %29 THEN
        p6ED6
      ELSE
        p4AE0(%1F)
      FI
    FI
    p313C(v8)
  END pB03A

GLOBAL

  pB268 PROCEDURE
  LOCAL
    v1 POBJ
    v2 WORD
    v3 WORD
    v4 WORD
    v5 WORD
    v6 BYTE
    v6b BYTE
    v7 WORD
  ENTRY
    p7404(%44)
    p4CD2
    v5 := 0
    v7 := x0674
    v1, v3, v2, v4 := pB794(x7862)
    p4090(v1)
    v2 := p2CB0(v4, v2)
    IF x7B10
    CASE %50 %4C THEN
      v6b := 0
    ELSE
      v6b := 1
      p7BB8
    FI
    IF x7B10
    CASE %50 THEN
      IF v1 <> POBJ 1 ORIF v6b = 1 THEN
        v6 := 1
        IF v7 = x0674 THEN p4AE0(%6F) FI
      ELSE
        p313C(v3)
        v6 := 0
      FI
      p6ED6
      DO
        IF x7B10
        CASE %4D THEN
          p2D1E(%F8, 2, #v5, 0)
          EXIT
        CASE %29 %3A THEN
          EXIT
        FI
        pB434
      OD
      IF v6 = 0 THEN p313C(v2) FI
      IF x7B10
      CASE %4D THEN
        p6ED6
        DO
          IF x7B10 = %29 THEN
            p6ED6
            EXIT
          FI
          IF x7B10 = %3A THEN
            p4AE0(%1F)
            EXIT
          FI
          pB434
        OD
        p313C(v5)
      CASE %29 THEN
        p6ED6
      ELSE
        p4AE0(%1F)
      FI
    CASE %4C THEN
      IF (v1 = NIL ORIF v1 = POBJ 1 ORIF p63E0(v1) = 7 ORIF v6b = 1) ANDIF v7 = x0674 THEN p4AE0(%6E) FI
      pB03A(v1)
    ELSE
      p4AE0(%20)
    FI
  END pB268

END parp2

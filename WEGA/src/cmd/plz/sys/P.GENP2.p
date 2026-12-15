! P.GENP2.p: /usr/bin/plzsys 0x1dc0..0x28ba (PLZ/SYS), its data 0x02ec..0x03d8. !

genp2 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]
  TW ARRAY [2 BYTE]

EXTERNAL
  p131A PROCEDURE (BYTE)
  p13E0 PROCEDURE (WORD)
  p1416 PROCEDURE (WORD)
  p1452 PROCEDURE (BYTE WORD)
  p1810 PROCEDURE (BYTE BYTE BYTE WORD)
  p1868 PROCEDURE
  p1C98 PROCEDURE (BYTE WORD)
  p28BA PROCEDURE (PB) RETURNS (WORD)
  p290A PROCEDURE (PB WORD)
  p3FC4 PROCEDURE (PB)
  p41B4 PROCEDURE (WORD WORD POBJ)
  p44C4 PROCEDURE (WORD)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p67D2 PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  p7404 PROCEDURE (BYTE)
  x01D0 BYTE
  x01D1 BYTE
  x01D2 BYTE
  x01D4 WORD
  x01E0 PB
  x01E2 PB
  x01E4 PB
  x01EA WORD
  x0674 WORD
  x71BA PB
  x71BC PB
  x7222 ARRAY [1000 BYTE]
  x7852 POBJ
  x7862 POBJ
  x786A POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP2.p%T1.1 11/05/81 10:20:42 - 87wega3.2c.%00'
  x031E ARRAY [3 TW] := [[%79 ...] [%78 ...] [%47 ...]]
  x0324 ARRAY [3 TW] := [[%7B 6] [%7A 5] [%48 %12]]
  x032A ARRAY [3 TW] := [[%10 %7D] [0 %7C] [%49 ...]]
  x0330 ARRAY [3 TW] := [[%73 ...] [%72 ...] [%44 ...]]
  x0336 ARRAY [3 TW] := [[%75 9] [%74 8] [%45 %13]]
  x033C ARRAY [3 TW] := [[%77 ...] [%76 ...] [%46 ...]]

INTERNAL

  p1DC0 PROCEDURE (a1 BYTE)
  ENTRY
    IF a1 = 4 THEN
      p1452(%3F, 0)
    ELSE
      p1452(2 - a1 + %29, 0)
    FI
  END p1DC0

GLOBAL

  p1DF6 PROCEDURE (a1 BYTE)
  LOCAL
    v1 WORD
    v2 BYTE
    v2b BYTE
  ENTRY
    v1 := x01D4
    IF a1 = 4 THEN
      v2 := 2
    ELSE
      v2 := a1 - 1
    FI
    IF x01D0
    CASE %6F THEN
      p1868
      p1452(x031E[v2][0], v1)
      p1416(v1)
    CASE %70 THEN
      p1868
      v2b := x0324[v2][0]
      IF v1 < %8000 THEN
        p1452(v2b, v1)
      ELSE
        p1810(%3A, x0324[v2][1], v2b, v1)
        v1 -= %8000
      FI
      p1416(v1)
    CASE %71 THEN
      p1868
      v2b := x032A[v2][1]
      IF v1 < %10 ANDIF a1 <> 4 THEN
        p1810(0, x032A[v2][0] + BYTE v1, v2b, v1)
      ELSE
        p1452(v2b, v1)
        p1416(v1)
      FI
    CASE %69 THEN
      IF a1 = 4 THEN
        p1452(%3F, 0)
      ELSE
        p1868
        p1452(2 - a1 + %6C, v1)
        p1416(v1)
      FI
    CASE %6E THEN
      IF WORD a1 = x01D4 ANDIF a1 <> 4 THEN
        p1868
        p1452(2 - a1 + %2D, 0)
      ELSE
        p1DC0(a1)
      FI
    ELSE
      p1DC0(a1)
    FI
  END p1DF6

INTERNAL

  p1FA8 PROCEDURE (a1 BYTE)
  ENTRY
    IF a1 = 4 THEN
      p1452(%40, 0)
    ELSE
      p1452(2 - a1 + %2B, 0)
    FI
  END p1FA8

GLOBAL

  p1FDE PROCEDURE (a1 BYTE)
  LOCAL
    v1 WORD
    v2 BYTE
    v2b BYTE
  ENTRY
    v1 := x01D4
    IF a1 = 4 THEN
      v2 := 2
    ELSE
      v2 := a1 - 1
    FI
    IF x01D0
    CASE %6F THEN
      p1868
      p1452(x0330[v2][0], v1)
      p1416(v1)
    CASE %70 THEN
      p1868
      v2b := x0336[v2][0]
      IF v1 < %8000 THEN
        p1452(v2b, v1)
      ELSE
        p1810(%3A, x0336[v2][1], v2b, v1)
        v1 -= %8000
      FI
      p1416(v1)
    CASE %71 THEN
      p1868
      p1452(x033C[v2][0], v1)
      p1416(v1)
    CASE %69 THEN
      IF a1 = 4 THEN
        p1452(%40, 0)
      ELSE
        p1868
        p1452(2 - a1 + %6A, v1)
        p1416(v1)
      FI
    CASE %6E THEN
      IF WORD a1 = x01D4 ANDIF a1 <> 4 THEN
        p1868
        p1452(2 - a1 + %2F, 0)
      ELSE
        p1FA8(a1)
      FI
    ELSE
      p1FA8(a1)
    FI
  END p1FDE

INTERNAL

  p2152 PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD)
  ENTRY
    IF a3 < %8000 THEN
      IF a3 <> 0 THEN p1452(a1, a3) FI
    ELSE
      p1810(%3A, a2, a1, a3)
      a3 -= %8000
    FI
    p1416(a3)
  END p2152

GLOBAL

  p21B8 PROCEDURE (a1 WORD)
  ENTRY
    p2152(%4B, %14, a1)
  END p21B8

  p21D6 PROCEDURE (a1 WORD)
  ENTRY
    p2152(%4C, %15, a1)
  END p21D6

  p21F4 PROCEDURE (a1 WORD)
  ENTRY
    p2152(%55, %0A, a1)
  END p21F4

  p2212 PROCEDURE RETURNS (r1 BYTE, r2 PB, r3 PB)
  ENTRY
    IF x01D0 = %4B THEN
      r1 := 1
      r2 := x01E0
      r3 := DEC x71BA
    ELSE
      r1 := 0
    FI
  END p2212

  p2262 PROCEDURE (a1 PB, a2 PB)
  ENTRY
    IF a1^ <> %3A ANDIF a1^ <> %4B THEN p4AE0(%F7) FI
    IF a1 = x01E0 THEN
      p1868
    ELSE
      IF a1 = x01E2 THEN
        x01D1 := %4A
      ELSE
        IF a1 = x01E4 THEN x01D2 := %4A FI
      FI
      DO
        IF a1 > a2 THEN EXIT FI
        a1^ := %39
        a1 := INC a1
      OD
    FI
  END p2262

  p22E4 PROCEDURE (a1 BYTE, a2 POBJ, a3 POBJ) RETURNS (r POBJ)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v3b BYTE
  ENTRY
    p7404(%E6)
    p4CD2
    r := a2
    IF r = x7862 THEN
      v1 := p63E0(a3)
    ELSE
      v1 := p63E0(a2)
    FI
    IF a1
    CASE %3B %39 THEN
      IF v1 <> 7 ORIF a2 = x786A THEN
        p4AE0(%97)
      ELSE
        a2 := a2^.link
        IF a1 = %3B THEN
          p44C4(a2^.size)
        ELSE
          p44C4(-a2^.size)
        FI
      FI
    ELSE
      IF v1 < 7 ORIF v1 = %0B THEN
        IF x01D0 = %7F THEN
          v2 := x01D4
          v3b := x01D0
          p1868
          IF a1
          CASE %38 THEN
            v2 := WORD (ABS (INTEGER v2))
          CASE %3D THEN
            v2 := NOT v2
          CASE 6 THEN
            v2 := -v2
          FI
          p41B4(0, v2, x7852)
        ELSE
          IF a1
          CASE %38 THEN
            v3b := 9
          CASE %3D THEN
            v3b := %0B
          CASE 6 THEN
            v3b := %0A
          FI
          IF v1
          CASE 3 6 %0B THEN
            v3 := %16
          ELSE
            v3 := 0
          FI
          p1810(%3B, v3b + v3, v3b, 0)
          IF v1 = %0B ANDIF v3 <> 0 THEN p3FC4(x01E0) FI
        FI
      ELSE
        p4AE0(%97)
      FI
    FI
  END p22E4

  p24BA PROCEDURE (a1 BYTE, a2 POBJ, a3 POBJ, a4 POBJ) RETURNS (r POBJ)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v2b BYTE
  ENTRY
    p7404(%E5)
    p4CD2
    IF p67D2(a2, a3) = 0 THEN
      p4AE0(%96)
    ELSE
      IF a2 = x7862 THEN
        r := a3
      ELSE
        r := a2
      FI
      IF r = x7862 THEN
        v1 := p63E0(a4)
      ELSE
        v1 := p63E0(r)
      FI
      IF v1
      CASE 1 2 THEN
        v2b := 1
        v2 := 0
      CASE 5 4 THEN
        v2b := 0
        v2 := 0
      CASE %0B 3 THEN
        v2b := 1
        v2 := %16
      CASE 6 THEN
        v2b := 0
        v2 := %16
      ELSE
        p4AE0(%98)
      FI
      IF a1
      CASE 5 THEN
        IF v2 = 0 THEN
          p1452(%31, 0)
        ELSE
          p1810(0, %41, %31, 0)
        FI
      CASE 6 THEN
        IF v2 = 0 THEN
          p1452(%32, 0)
        ELSE
          p1810(0, %42, %32, 0)
        FI
      ELSE
        IF a1
        CASE 7 THEN
          v1b := 0
        CASE 8 THEN
          v1b := 2
        CASE %3C THEN
          v1b := 4
        CASE %37 THEN
          v1b := 6
          v2b := 0
        CASE %2C THEN
          v1b := 7
          v2b := 0
        CASE %3E THEN
          v1b := 8
          v2b := 0
        ELSE
          p4AE0(%FE)
        FI
        p1810(%3B, v1b + v2b + v2, v1b, 0)
      FI
      IF v1 = %0B ANDIF v2 <> 0 THEN p3FC4(x01E0) FI
    FI
  END p24BA

  p269C PROCEDURE (a1 POBJ, a2 BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
  ENTRY
    p7404(%E1)
    p4CD2
    IF a1^.kind
    CASE 2 THEN
      IF a2 = 1 THEN
        v1 := %52
      ELSE
        v1 := %51
      FI
      p1452(v1, 0)
      p1416(a1^.size)
    CASE 1 0 THEN
      IF a2 = 1 THEN
        v1 := %A0
        v1b := %50
      ELSE
        v1 := %98
        v1b := %4F
      FI
      v2 := a1^.size
      IF v2 <= 8 THEN
        p1452(BYTE v2 - 1 + v1, 0)
      ELSE
        p1452(v1b, 0)
        p1416(v2)
      FI
      x01D0 := v1
    ELSE
      p4AE0(%FD)
    FI
    IF a2 = 4 THEN p1C98(3, 0) FI
  END p269C

INTERNAL

  p2788 PROCEDURE RETURNS (r WORD)
  ENTRY
    x71BC := INC INC x71BC
    r := p28BA(x71BC)
  END p2788

GLOBAL

  p27AA PROCEDURE (a1 WORD)
  ENTRY
    p290A(x71BC, a1)
    x71BC := DEC DEC x71BC
    IF x71BC <= x71BA THEN
      p4AE0(%E8)
      x71BA := #x7222[1]
    FI
  END p27AA

  p27F0 PROCEDURE (a1 WORD, a2 WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
  ENTRY
    p7404(%E0)
    p4CD2
    IF x0674 = 0 THEN
      IF a1 = 4 THEN
        v1 := 2
      ELSE
        v1 := 2 - a1
      FI
      p1C98(%0B, v1)
      p1416(a2)
      DO
        v2 := p2788
        IF v2 = 0 THEN EXIT FI
        v3 := p2788
        DO
          IF v2 = 0 THEN EXIT FI
          v2 -= 1
          IF a1 = 1 THEN
            p131A(BYTE p2788)
          ELSE
            IF a1 = 4 THEN p13E0(p2788) FI
            p13E0(p2788)
          FI
          p13E0(v3 - (x01EA + 2))
        OD
      OD
    FI
  END p27F0

END genp2

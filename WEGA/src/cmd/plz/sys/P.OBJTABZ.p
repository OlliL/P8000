! P.OBJTABZ.p: /usr/bin/plzsys 0x65ea..0x6a40 (PLZ/SYS), its data 0x786c..0x7926. !

objtabz MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p4C92 PROCEDURE
  p4CD2 PROCEDURE
  p4E92 PROCEDURE (PB BYTE) RETURNS (POBJ)
  p545A PROCEDURE (BYTE PB WORD)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p7404 PROCEDURE (BYTE)
  x6554 BYTE
  x6592 POBJ
  x6594 POBJ
  x6596 POBJ
  x6598 POBJ
  x784C PB
  x784E POBJ
  x7850 POBJ
  x7852 POBJ
  x7854 POBJ
  x7856 POBJ
  x7858 POBJ
  x785A POBJ
  x785C POBJ
  x785E POBJ
  x7860 POBJ
  x7862 POBJ
  x7864 POBJ
  x7866 POBJ
  x7868 POBJ
  x786A POBJ
  x795A BYTE
  x7968 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.OBJTABZ.p%T1.1 11/05/81 10:39:07 - 87wega3.2c.%00'
  x78A0 POBJ
  x78A2 ARRAY [46 BYTE] := [2 %2A %42 2 %2A %57 2 %2A %58 2 %2A %53 2 %2A %49 2 %2A %45 2 %2A %5E 2 %2A %41 2 %2A %52
      2 %2A %50 2 %2A %43 2 %2A %4C 2 %2A %20 2 %2A %54 2 %2A %4E 0]
  x78D0 ARRAY [16 WORD] := [1 2 4 1 2 4 2 0 0 0 2 0 2 2 2 0]

GLOBAL
  x78F0 PB
  x78F2 POBJ

INTERNAL
  x78F4 WORD := %FFFF

GLOBAL

  p65EA PROCEDURE
  LOCAL
    v1 POBJ
    v2 BYTE
    v2b BYTE
    v3 BYTE
  ENTRY
    p4CD2
    p4C92
    x6594 := DEC x6592
    IF x6554 = 1 THEN
      x78D0[7 - 1] := 4
      x78D0[%0D - 1] := 4
      x78D0[%0E - 1] := 4
      x78D0[%0F - 1] := 4
    FI
    v2 := 0
    v2b := 0
    DO
      v3 := v2 + 1
      IF x78A2[v2b] = 0 THEN EXIT FI
      v1 := p4E92(#x78A2[v2b], 1)
      v1^.kind := 3
      v1^.size := x78D0[v2]
      v1^.link := POBJ (WORD v3)
      IF v3
      CASE 1 THEN
        x784E := v1
      CASE 4 THEN
        x7850 := v1
      CASE 2 THEN
        x7852 := v1
      CASE 5 THEN
        x7854 := v1
      CASE 3 THEN
        x7856 := v1
      CASE 6 THEN
        x7858 := v1
      CASE 7 THEN
        x785A := v1
      CASE 8 THEN
        x785C := v1
      CASE 9 THEN
        x785E := v1
      CASE %0A THEN
        x7860 := v1
      CASE %0B THEN
        x7862 := v1
      CASE %0C THEN
        x7864 := v1
      CASE %0D THEN
        x7866 := v1
        v1^.typ := x785A
        v1^.link := NIL
      CASE %0E THEN
        x7868 := v1
        v1^.typ := x785A
        v1^.link := x784E
      CASE %0F THEN
        x786A := v1
        v1^.typ := x785A
        v1^.link := NIL
      FI
      v2 += 1
      v2b += 3
    OD
    x6596 := INC x6594
    x78A0 := POBJ x784C
    x6598 := x6596
  END p65EA

  p67D2 PROCEDURE (a1 POBJ, a2 POBJ) RETURNS (r BYTE)
  LOCAL
    v1 POBJ
  ENTRY
    p7404(%46)
    p4CD2
    IF a1 = a2 THEN
      r := 1
    ELSE
      r := 0
      IF a2 = x7862 ORIF a2 = x7866 ORIF a2 = x7868 ORIF a2 = x786A THEN
        v1 := a2
        a2 := a1
        a1 := v1
      FI
      IF a1 = x7862 THEN
        IF p63E0(a2) < 7 THEN r := 1 FI
      ELSE
        IF p63E0(a1) = 7 ANDIF p63E0(a2) = 7 THEN
          IF a1 = x786A THEN
            r := 1
          ELSE
            IF a1 = x7868 THEN
              IF p64B4(a2^.link) = 1 THEN r := 1 FI
            ELSE
              IF a1 = x7866 ORIF a1^.id = a2^.id THEN r := p67D2(a1^.link, a2^.link) FI
            FI
          FI
        FI
      FI
    FI
  END p67D2

  p68FA PROCEDURE
  LOCAL
    v1 WORD
  ENTRY
    v1 := p6C32(x784C, PB INC x6594)
    IF v1 < x78F4 THEN x78F4 := v1 FI
  END p68FA

  p6930 PROCEDURE RETURNS (r BYTE)
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    v1 := p6C32(PB x78A0, PB x6596)
    v2 := (v1 + %32) / %64
    r := BYTE (%64 - (v2 / 2 + x78F4) / v2)
    IF SHORT_INTEGER r < 0 THEN r := 0 FI
  END p6930

  p69A4 PROCEDURE (a1 BYTE, a2 BYTE)
  ENTRY
    p545A(a1, #a2, 1)
  END p69A4

  p69C4 PROCEDURE (a1 BYTE, a2 PB, a3 WORD)
  ENTRY
    p545A(a1, a2, a3)
  END p69C4

  p69E6 PROCEDURE (a1 BYTE, a2 PB)
  LOCAL
    v1 WORD
    v2 PB
  ENTRY
    v1 := 0
    v2 := a2
    DO
      IF v2^ = x795A ORIF v1 = x7968 THEN EXIT FI
      v1 += 1
      v2 := INC v2
    OD
    p545A(a1, a2, v1)
  END p69E6

END objtabz

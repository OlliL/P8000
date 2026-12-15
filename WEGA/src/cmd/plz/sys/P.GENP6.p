! P.GENP6.p: /usr/bin/plzsys 0x3ef8..0x4930 (PLZ/SYS), its data 0x0546..0x063e. !

genp6 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]
  PPB ^PB

EXTERNAL
  p0BAC PROCEDURE (WORD) RETURNS (WORD)
  p13E0 PROCEDURE (WORD)
  p1416 PROCEDURE (WORD)
  p1452 PROCEDURE (BYTE WORD)
  p1782 PROCEDURE (WORD PB)
  p1810 PROCEDURE (BYTE BYTE BYTE WORD)
  p1868 PROCEDURE
  p1C98 PROCEDURE (BYTE WORD)
  p28BA PROCEDURE (PB) RETURNS (WORD)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p7404 PROCEDURE (BYTE)
  x01D0 BYTE
  x01D1 BYTE
  x01D4 WORD
  x01E0 PB
  x6554 BYTE
  x6557 BYTE
  x785A POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP6.p%T1.1 11/05/81 10:27:01 - 87wega3.2c.%00'
  x0578 ARRAY [16 PB]
  x0598 PPB := #x0578[0]
  x059A PPB := #x0578[0]
  x059C BYTE
  x059D ARRAY [5 ARRAY [5 BYTE]] := [[0 %36 %22 %0F 1] [%0C 0 %13 %0D 1] [%23 %35 0 %12 1] [%10 %0E %14 0 1] [1 ...]]

GLOBAL

  p3EF8 PROCEDURE (a1 WORD)
  ENTRY
    p7404(%F5)
    p4CD2
    IF a1 = 0 THEN
      p1452(%33, a1)
    ELSE
      p1810(0, %53, %33, a1)
      p1416(a1)
    FI
  END p3EF8

  p3F42 PROCEDURE (a1 WORD)
  ENTRY
    p7404(%F4)
    p4CD2
    IF a1
    CASE 0 THEN
    CASE 2 THEN
      p1810(0, %92, %91, a1)
    CASE 4 THEN
      p1810(0, %93, %91, a1)
    ELSE
      p1810(0, %4E, %91, a1)
      p1416(a1)
    FI
  END p3F42

  p3FC4 PROCEDURE (a1 PB)
  ENTRY
    IF x059C = %10 THEN
      p4ABA(%EC)
    ELSE
      x059A^ := a1
      x059A := INC x059A
      x059C += 1
    FI
  END p3FC4

INTERNAL

  p4002 PROCEDURE RETURNS (r PB)
  ENTRY
    IF x0598 = x059A THEN
      r := NIL
    ELSE
      r := x0598^
      x0598 := INC x0598
      x059C -= 1
    FI
  END p4002

GLOBAL

  p4044 PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x0598 = x059A THEN
      r := 1
    ELSE
      r := 0
    FI
    x059C := 0
    x059A := #x0578[0]
    x0598 := #x0578[0]
  END p4044

  p4090 PROCEDURE (a1 POBJ)
  LOCAL
    v1 WORD
    v2 PB
    v3 WORD
    v4 PB
    v5 BYTE
  ENTRY
    IF p63E0(a1)
    CASE 3 6 THEN
      v5 := p4044
    ELSE
      DO
        v4 := p4002
        IF v4 = NIL THEN EXIT FI
        IF v4^
        CASE %3E THEN
          v4^ := %39
        CASE %3B THEN
          v4 := INC v4
          v4^ -= %16
        CASE %41 THEN
          v4^ := %31
        CASE %42 THEN
          v4^ := %32
        ELSE
          v2 := INC INC INC v4
          v1 := p0BAC(p28BA(v2))
          IF INTEGER v1 < 0 THEN
            v3 := NOT v1
            v4^ := %7E
          ELSE
            v3 := v1
            v4^ := %7F
          FI
          v4 := INC v4
          IF v3 < %80 THEN
            p1782(v3 * %0100 + %39, v4)
          ELSE
            p1782(v3 OR %8000, v4)
          FI
          p1782(%3939, INC INC v4)
        FI
      OD
    FI
  END p4090

  p41B4 PROCEDURE (a1 WORD, a2 WORD, a3 POBJ)
  LOCAL
    v1 BYTE
  ENTRY
    p7404(%F2)
    p4CD2
    v1 := p63E0(a3)
    IF v1 = 7 ANDIF x785A^.size = 4 THEN v1 := 3 FI
    IF x6557 <> 0 ANDIF v1 = %0B THEN v1 := 2 FI
    IF v1
    CASE 3 6 %0B THEN
      IF a1 = 0 ANDIF a2 <= %10 THEN
        p1810(%3E, BYTE a2 + %80, %3D, a2)
      ELSE
        IF a1 = %FFFF ANDIF a2 = %FFFF THEN
          p1810(%3E, %20, %3D, %FFFF)
        ELSE
          p1452(%3D, a2)
          p13E0(a1)
          p13E0(a2)
        FI
      FI
      IF v1 = %0B THEN p3FC4(x01E0) FI
    ELSE
      IF INTEGER a2 >= 0 THEN
        IF a2 <= %10 THEN
          p1810(0, BYTE (a2 + %80), %7F, a2)
        ELSE
          p1452(%7F, a2)
          p1416(a2)
        FI
      ELSE
        IF a2 = %FFFF THEN
          p1810(0, %20, %7F, %FFFF)
        ELSE
          p1810(0, %7E, %7F, a2)
          p1416(NOT a2)
        FI
      FI
    FI
  END p41B4

INTERNAL

  p432C PROCEDURE (a1 WORD)
  ENTRY
    p4CD2
    p1452(%6F, a1)
    p1416(a1)
  END p432C

GLOBAL

  p4352 PROCEDURE (a1 WORD)
  ENTRY
    p7404(%ED)
    p4CD2
    IF a1 < %8000 THEN
      p1452(%70, a1)
      p1416(a1)
    ELSE
      p1810(%3A, 7, %70, a1)
      p1416(a1 - %8000)
    FI
  END p4352

INTERNAL

  p43B8 PROCEDURE (a1 WORD)
  ENTRY
    p4CD2
    p1452(%71, a1)
    p1416(a1)
  END p43B8

GLOBAL

  p43DE PROCEDURE (a1 POBJ)
  ENTRY
    p7404(%EC)
    p4CD2
    IF a1^.kind
    CASE 1 0 THEN
      p4352(a1^.size)
    CASE 2 THEN
      p432C(a1^.size)
    CASE 6 4 7 THEN
      p43B8(a1^.size)
    ELSE
      p4AE0(%FF)
    FI
  END p43DE

  p4450 PROCEDURE (a1 BYTE, a2 WORD)
  ENTRY
    IF a1
    CASE 0 THEN
      p432C(a2)
    CASE 1 THEN
      p4352(a2)
    CASE 2 THEN
      p43B8(a2)
    ELSE
      p4AE0(%FF)
    FI
  END p4450

  p449E PROCEDURE
  ENTRY
    IF x01D0 <> %3D THEN p1810(%3B, %24, %24, 0) FI
  END p449E

  p44C4 PROCEDURE (a1 WORD)
  LOCAL
    v1 WORD
  ENTRY
    p7404(%F1)
    p4CD2
    IF a1 <> 0 THEN
      v1 := x01D4
      IF x01D0
      CASE %69 THEN
        p1868
        p44C4(a1 + v1)
      CASE %70 THEN
        p1868
        p4352(a1 + v1)
      CASE %71 THEN
        p1868
        p43B8(a1 + v1)
      ELSE
        IF INTEGER a1 > 0 THEN
          IF INTEGER a1 <= 4 THEN
            p1810(0, BYTE (a1 - 1 + %21), %69, a1)
          ELSE
            p1452(%69, a1)
            p1416(a1)
          FI
        ELSE
          IF INTEGER a1 >= -4 THEN
            p1810(0, BYTE ((-a1) - 1 + %25), %69, a1)
          ELSE
            p1810(0, %68, %69, a1)
            p1416(-a1)
          FI
        FI
      FI
    FI
  END p44C4

  p45D4 PROCEDURE (a1 WORD)
  LOCAL
    v1 WORD
  ENTRY
    p7404(%EF)
    p4CD2
    IF x01D0 = %7F THEN
      v1 := x01D4
      p1868
      p44C4(v1 * a1)
    ELSE
      p1452(%6E, a1)
      p1416(a1)
    FI
  END p45D4

  p4632 PROCEDURE
  ENTRY
    IF x6554 = 0 THEN
      p1452(%35, 0)
    ELSE
      p1810(%3B, %22, %22, 0)
    FI
  END p4632

INTERNAL

  p4664 PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  ENTRY
    IF p63E0(a1)
    CASE 4 THEN
      r := 2
    CASE 8 9 THEN
      r := 4
    ELSE
      r := p64B4(a1) - 1
    FI
  END p4664

GLOBAL

  p46B6 PROCEDURE (a1 POBJ, a2 POBJ)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    p4CD2
    v1 := p4664(a2)
    v1b := p4664(a1)
    IF v1 > 4 ORIF v1b > 4 THEN
      p4AE0(%A3)
    ELSE
      v2 := x059D[v1b][v1]
      IF v2
      CASE 0 THEN
      CASE 1 THEN
        IF a1^.size <> a2^.size THEN p4AE0(%A3) FI
      CASE %36 THEN
        p1452(%36, 0)
      CASE %22 THEN
        IF x6554 = 0 THEN
          p1452(%35, 0)
        ELSE
          p1810(%3B, v2, v2, 0)
        FI
      CASE %23 THEN
        IF x6554 <> 0 THEN p1810(%3B, v2, v2, 0) FI
      CASE %13 THEN
        IF x6554 = 0 THEN
          p1810(%3B, %0C, %0C, 0)
          p1452(%35, 0)
        ELSE
          p1810(%3B, v2, v2, 0)
        FI
      CASE %35 THEN
        IF x6554 = 0 THEN
          IF x01D0 = %35 ANDIF x01D1 <> %4A THEN p1868 FI
          p1C98(%35, 0)
        FI
        p1452(%35, 0)
      ELSE
        IF v2 >= %0C ANDIF v2 <= %15 THEN
          IF v2 = %0D ANDIF p63E0(a1) = 5 THEN v2 := %11 FI
          p1810(%3B, v2, v2, 0)
        ELSE
          p4AE0(%FA)
        FI
      FI
    FI
  END p46B6

END genp6

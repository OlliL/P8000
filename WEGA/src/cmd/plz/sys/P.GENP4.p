! P.GENP4.p: /usr/bin/plzsys 0x313c..0x37e0 (PLZ/SYS), its data 0x043c..0x0494. !

genp4 MODULE

TYPE
  PB ^BYTE
  PW ^WORD
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p1416 PROCEDURE (WORD)
  p1452 PROCEDURE (BYTE WORD)
  p1810 PROCEDURE (BYTE BYTE BYTE WORD)
  p1868 PROCEDURE
  p1FDE PROCEDURE (BYTE)
  p21D6 PROCEDURE (WORD)
  p2956 PROCEDURE (WORD) RETURNS (WORD WORD)
  p2A9C PROCEDURE (PB) RETURNS (WORD)
  p2B6E PROCEDURE (BYTE BYTE WORD WORD)
  p2CB0 PROCEDURE (WORD WORD) RETURNS (WORD)
  p2D1E PROCEDURE (BYTE BYTE PW WORD)
  p2FD8 PROCEDURE (WORD)
  p30AC PROCEDURE (WORD)
  p41B4 PROCEDURE (WORD WORD POBJ)
  p4450 PROCEDURE (BYTE WORD)
  p4AE0 PROCEDURE (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p7404 PROCEDURE (BYTE)
  x01D0 BYTE
  x01D1 BYTE
  x01D2 BYTE
  x01D4 WORD
  x01D6 WORD
  x01D8 WORD
  x01E0 PB
  x01E2 PB
  x01EA WORD
  x01FD BYTE
  x040A PW
  x7222 ARRAY [1000 BYTE]
  x784E POBJ
  x7852 POBJ
  x7856 POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP4.p%T1.1 11/05/81 10:25:19 - 87wega3.2c.%00'

GLOBAL

  p313C PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
    v5 WORD
    v6 BYTE
    v7 WORD
    u1 WORD
  ENTRY
    p7404(%DD)
    IF x040A^ = a1 THEN
      v6 := 1
    ELSE
      v6 := 0
    FI
    IF x01D0 = %37 ANDIF x01D4 <> 0 ANDIF x01FD = 0 THEN
      a1 := p2CB0(a1, x01D4)
      p1868
    FI
    v2 := p2A9C(x01E0)
    IF v2 = a1 ANDIF x7222[v2] AND %F8 = %F8 THEN
      a1, v5 := p2956(v2)
      x01FD := 0
      x01D0 := %B5
      p1868
      x040A := NIL
    ELSE
      v2 := p2A9C(x01E2)
      IF x01E2^ = %3E THEN
        IF x7222[v2] < %A8 THEN
          v1 := 0
          v7 := WORD x7222[v2 + 2]
          IF v7 > %80 THEN v7 := (v7 - %80) * %0100 + WORD x7222[v2 + 3] FI
        ELSE
          v1 := 4
        FI
      ELSE
        v1 := 2
      FI
      IF x01FD = 1 ANDIF v2 = a1 THEN
        a1, v5 := p2956(a1)
        v3 := x7222[v2] AND %F8
        x01FD := 0
        x01D0 := %B5
        IF x01D4 = 0 THEN
          v2 := p2A9C(x01E0)
          IF x040A^ = v2 THEN
            x040A^, v5 := p2956(v2)
            p1868
            p1868
            p2D1E(v3, v1, x040A, v7)
          ELSE
            p4AE0(%F8)
          FI
        ELSE
          v4 := x01D4 + x01EA
          p1868
          p1868
          p2B6E(v3, v1, v4, v7)
        FI
        IF v3 = %F8 THEN
          IF x040A <> NIL THEN
            x040A^, v5 := p2956(p6C32(x01E0, #x7222[0]))
          FI
          p1868
        ELSE
          p2FD8(p2A9C(x01E0))
        FI
      FI
    FI
    IF v6 = 1 THEN x040A := NIL FI
    IF a1 <> 0 THEN p30AC(a1) FI
  END p313C

INTERNAL

  p336E PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD)
  ENTRY
    IF a1
    CASE 0 THEN
      RETURN
    CASE %FF THEN
      p1452(a2 + %5C + a2 + a3, a4)
    CASE 1 THEN
      p1452(a2 + %62 + a2 + a3, a4)
    FI
    p1416(a4)
  END p336E

  p33DE PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    IF a2 = 4 THEN
      r := 0
    ELSE
      IF x01D1 = %7F ANDIF (INTEGER (-1) <= INTEGER x01D6 ANDIF INTEGER x01D6 <= 1 ORIF a2 = 1 ANDIF ABS (SHORT_INTEGER x01D6) <= 1) ANDIF x01D0 >= %6F ANDIF x01D0 <= %71 ANDIF x01D4 <= %7FFF THEN
        r := 1
        v2 := x01D4
        v1 := x01D0 - %6F
        IF x01D6 = 0 THEN
          a1 := 0
        ELSE
          IF SHORT_INTEGER x01D6 < 0 THEN a1 := -a1 FI
        FI
        p1868
        p1868
        p336E(a1, v1, a2, v2)
      ELSE
        r := 0
      FI
    FI
  END p33DE

  p34BE PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    IF a1 = 4 THEN
      r := 0
    ELSE
      IF x01D6 = 0 ANDIF x01D1 = %7F ANDIF x01D0 >= %6F ANDIF x01D0 <= %71 ANDIF x01D4 <= %7FFF THEN
        r := 1
        v1 := x01D4
        v2 := x01D0 - %6F
        p1868
        p1868
        p1452(v2 + %56 + v2 + a1, v1)
        p1416(v1)
      ELSE
        r := 0
      FI
    FI
  END p34BE

  p3562 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 WORD
    v2 INTEGER
    v3 POBJ
    v4 BYTE
  ENTRY
    IF x01D4 = x01D8 ANDIF x01D1 = %69 ANDIF x01D0 >= %6F ANDIF x01D0 <= %71 ANDIF a1 <> 4 ANDIF (x01D0 - %6F = (x01D2 - %78) / 2 ORIF x01D0 - %6F = x01D2 - %47) THEN
      r := 1
      v2 := INTEGER x01D6
      v1 := x01D4
      v4 := x01D0 - %6F
      p1868
      p1868
      p1868
      IF a1 = 4 THEN
        v3 := x7856
      ELSE
        IF a1 = 2 THEN
          v3 := x7852
        ELSE
          v3 := x784E
        FI
      FI
      IF v2 < 0 THEN
        p41B4(%FFFF, WORD v2, v3)
      ELSE
        p41B4(0, WORD v2, v3)
      FI
      p4450(v4, v1)
      IF p33DE(1, a1) = 0 THEN
        IF a1 <> 4 THEN
          p1452(a1 + %94, 0)
        ELSE
          p1810(%3E, %94, %94, 0)
        FI
      FI
    ELSE
      r := 0
    FI
  END p3562

GLOBAL

  p36B8 PROCEDURE (a1 BYTE, a2 POBJ)
  LOCAL
    v1 BYTE
  ENTRY
    IF p64B4(a2)
    CASE 0 THEN
      p21D6(a2^.size)
      RETURN
    CASE 1 THEN
      v1 := 1
    CASE 2 THEN
      v1 := 0
    CASE 4 THEN
      v1 := 4
    ELSE
      p4AE0(%99)
    FI
    IF a1
    CASE %22 THEN
      IF p33DE(1, v1) = 0 THEN
        IF v1 <> 4 THEN
          p1452(v1 + %94, 0)
        ELSE
          p1810(%3E, %94, %94, 0)
        FI
      FI
    CASE %23 THEN
      IF p33DE(%FF, v1) = 0 THEN
        IF v1 <> 4 THEN
          p1452(v1 + %96, 0)
        ELSE
          p1810(%3E, %96, %96, 0)
        FI
      FI
    ELSE
      IF p3562(v1) = 0 ANDIF p34BE(v1) = 0 THEN p1FDE(p64B4(a2)) FI
    FI
  END p36B8

END genp4

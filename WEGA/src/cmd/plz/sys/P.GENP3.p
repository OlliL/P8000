! P.GENP3.p: /usr/bin/plzsys 0x28ba..0x313c (PLZ/SYS), its data 0x03d8..0x043c. !

genp3 MODULE

TYPE
  PB ^BYTE
  PW ^WORD

EXTERNAL
  p0BAC PROCEDURE (WORD) RETURNS (WORD)
  p131A PROCEDURE (BYTE)
  p13E0 PROCEDURE (WORD)
  p1416 PROCEDURE (WORD)
  p1782 PROCEDURE (WORD PB)
  p1810 PROCEDURE (BYTE BYTE BYTE WORD)
  p1868 PROCEDURE
  p1C98 PROCEDURE (BYTE WORD)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p7404 PROCEDURE (BYTE)
  x01D0 BYTE
  x01D4 WORD
  x01E0 PB
  x01EA WORD
  x01FC BYTE
  x01FD BYTE
  x0674 WORD
  x71BA PB
  x7222 ARRAY [1000 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP3.p%T1.1 11/05/81 10:23:29 - 87wega3.2c.%00'

GLOBAL
  x040A PW

INTERNAL
  x040C ARRAY [6 BYTE] := [0 3 2 0 %0E 0]

GLOBAL

  p28BA PROCEDURE (a1 PB) RETURNS (r WORD)
  LOCAL
    v1 PB
    v2 PB
  ENTRY
    v1 := a1
    v2 := PB #r
    v2^ := v1^
    v1 := INC v1
    v2 := INC v2
    v2^ := v1^
  END p28BA

  p290A PROCEDURE (a1 PB, a2 WORD)
  LOCAL
    v1 PB
    v2 PB
  ENTRY
    v1 := a1
    v2 := PB #a2
    v1^ := v2^
    v1 := INC v1
    v2 := INC v2
    v1^ := v2^
  END p290A

  p2956 PROCEDURE (a1 WORD) RETURNS (r1 WORD, r2 WORD)
  ENTRY
    IF a1 = 0 THEN
      r1 := 0
      r2 := 0
    ELSE
      r2 := a1 + 2
      IF x7222[a1] < %A8 THEN
        IF x7222[r2] >= %80 THEN
          r2 += 2
        ELSE
          r2 += 1
        FI
      FI
      r1 := p28BA(#x7222[r2])
    FI
  END p2956

  p29C8 PROCEDURE (a1 WORD, a2 WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
    v4 WORD
    v5 WORD
    v6 WORD
  ENTRY
    p7404(%DF)
    p4CD2
    IF x0674 = 0 THEN
      DO
        IF a1 = 0 THEN EXIT FI
        v4 := p0BAC(p28BA(#x7222[a1]))
        v3 := v4 AND %07FF
        v2 := v4 AND %F800
        v5 := a2 - v3
        IF INTEGER v5 < -%0400 ORIF INTEGER v5 > %03FF THEN
          p4AE0(%FC)
          EXIT
        FI
        v1 := v5 AND %07FF OR v2
        p1782(v1, #x7222[a1])
        a1, v6 := p2956(a1)
        p1782(%3C * %0100, #x7222[v6])
      OD
      x01FC := 0
    FI
  END p29C8

  p2A9C PROCEDURE (a1 PB) RETURNS (r WORD)
  ENTRY
    r := p6C32(a1, #x7222[0])
    IF a1^ = %3E THEN r += 1 FI
  END p2A9C

  p2ADA PROCEDURE (a1 WORD) RETURNS (r1 WORD, r2 WORD)
  ENTRY
    p7404(%E2)
    p4CD2
    IF x01FD = 1 THEN
      r1 := 0
    ELSE
      p1810(%3A, x040C[a1], x040C[a1], 0)
      p13E0(0)
      r1 := p2A9C(DEC DEC x71BA)
      r2 := x01EA
      x01FD := 1
    FI
  END p2ADA

  p2B6E PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD, a4 WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 BYTE
  ENTRY
    IF x01FD <> 1 THEN
      v1 := a3 - (x01EA + 2)
      IF a1 <> %F8 THEN
        IF a2 = 4 THEN
          v1 -= 1
        ELSE
          IF a2 = 0 THEN
            IF a4 < %80 THEN
              v1 -= 2
            ELSE
              v1 -= 3
            FI
          FI
        FI
      FI
      IF INTEGER v1 < -%0400 ORIF INTEGER v1 > %03FF THEN p4AE0(%FC) FI
      v2 := v1 AND %07FF
      IF x01FC = 1 ANDIF a1 = %F8 THEN
        p29C8(x01D4, a3)
        p1868
        IF x01FD = 1 THEN RETURN FI
      FI
      v3 := BYTE (v2 / %0100) + a1
      IF a1 <> %F8 ANDIF (a2 = 4 ORIF a2 = 0) THEN
        p1810(%3E, v3, a1, v1)
        p131A(BYTE v2)
        IF a2 = 0 THEN p1416(a4) FI
      ELSE
        p1810(0, v3, a1, v1)
        p131A(BYTE v2)
      FI
      IF a1 = %F8 THEN
        x01FD := 1
        x040A := NIL
      FI
    FI
  END p2B6E

  p2CB0 PROCEDURE (a1 WORD, a2 WORD) RETURNS (r WORD)
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    p4CD2
    IF x0674 = 0 THEN
      IF a1 = 0 THEN
        r := a2
      ELSE
        r := a1
        v1 := r
        DO
          v1, v2 := p2956(v1)
          IF v1 = 0 THEN EXIT FI
        OD
        p290A(#x7222[v2], a2)
      FI
    FI
  END p2CB0

  p2D1E PROCEDURE (a1 BYTE, a2 BYTE, a3 PW, a4 WORD)
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    p7404(%DC)
    p4CD2
    IF x01FD <> 1 THEN
      IF x01FC = 1 ANDIF a1 = %F8 THEN
        a3^ := p2CB0(x01D4, a3^)
        p1868
        IF x01FD = 1 THEN RETURN FI
      FI
      IF a1 = %F8 THEN a2 := 2 FI
      IF a2
      CASE 4 THEN
        v2 := x01EA + 3
        p1810(%3E, BYTE (v2 / %0100) + a1, a1, 0)
        p131A(BYTE v2)
      CASE 0 THEN
        IF a4 < %80 THEN
          v2 := x01EA + 4
        ELSE
          v2 := x01EA + 5
        FI
        p1810(%3E, BYTE (v2 / %0100) + a1, a1, 0)
        p131A(BYTE v2)
        p1416(a4)
      ELSE
        v2 := x01EA + 2
        p1810(0, BYTE (v2 / %0100) + a1, a1, 0)
        p131A(BYTE v2)
      FI
      v1 := a3^
      a3^ := p2A9C(x01E0)
      p1C98(2, v1)
      IF a1 = %F8 THEN
        x01FD := 1
        x040A := a3
      FI
    FI
  END p2D1E

  p2E92 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE) RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    p7404(%E4)
    p4CD2
    IF a2 = 0 THEN
      v1b := %28
    ELSE
      v1b := 0
    FI
    IF a1
    CASE %20 THEN
      v1 := %A8
      v1b := 0
    CASE %10 THEN
      v1 := %D0
      v1b := 0
    CASE %1F THEN
      v1 := %C0
    CASE %1E THEN
      v1 := %C8
    CASE %12 THEN
      v1 := %B0
    CASE %11 THEN
      v1 := %B8
    ELSE
      p4AE0(%FB)
    FI
    r := 0
    p2D1E(v1 + v1b, a3, #r, 0)
  END p2E92

  p2F48 PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD) RETURNS (r WORD)
  LOCAL
    v1 BYTE
  ENTRY
    p7404(%DB)
    p4CD2
    IF a2 = 1 THEN
      a2 := 0
    ELSE
      a2 := %70 - %98
    FI
    IF a1
    CASE %20 THEN
      v1 := %98
    CASE %10 THEN
      v1 := %A0
    ELSE
      p4AE0(%A4)
    FI
    r := 0
    p2D1E(v1 + a2, 0, #r, a3)
  END p2F48

  p2FD8 PROCEDURE (a1 WORD)
  LOCAL
    v1 WORD
  ENTRY
    p7404(%DE)
    p4CD2
    IF a1 <> 0 ANDIF x0674 = 0 THEN
      v1 := WORD x7222[a1] AND %F8
      IF v1 <= %F0 THEN
        IF v1 >= %D8 THEN
          v1 := %01C8 - v1
        ELSE
          IF v1 >= %A8 THEN
            v1 := %0178 - v1
          ELSE
            IF v1 >= %98 THEN
              v1 := %0138 - v1
            ELSE
              IF v1 = %70 THEN
                v1 := %78
              ELSE
                IF v1 = %78 THEN
                  v1 := %70
                ELSE
                  p4AE0(%F6)
                FI
              FI
            FI
          FI
        FI
      ELSE
        p4AE0(%F6)
      FI
      x7222[a1] := BYTE v1 OR x7222[a1] AND 7
    FI
  END p2FD8

  p30AC PROCEDURE (a1 WORD)
  ENTRY
    p7404(%F3)
    p4CD2
    x01FD := 0
    IF x01D0 = %37 ANDIF (x01D4 = 0 ANDIF a1 = 0 ORIF x01D4 <> 0 ANDIF a1 <> 0) THEN
      x01D4 := p2CB0(a1, x01D4)
    ELSE
      IF x01D0 = %37 ANDIF a1 = 0 THEN
        a1 := x01D4
        x01D4 := 0
      FI
      p1C98(%37, a1)
    FI
  END p30AC

END genp3

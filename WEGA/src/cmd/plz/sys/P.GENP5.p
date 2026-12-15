! P.GENP5.p: /usr/bin/plzsys 0x37e0..0x3ef8 (PLZ/SYS), its data 0x0494..0x0546. !

genp5 MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p1416 PROCEDURE (WORD)
  p1452 PROCEDURE (BYTE WORD)
  p1810 PROCEDURE (BYTE BYTE BYTE WORD)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p545A PROCEDURE (BYTE PB WORD)
  p69A4 PROCEDURE (BYTE BYTE)
  p69E6 PROCEDURE (BYTE PB)
  p6A40 PROCEDURE (BYTE PB)
  p6C04 PROCEDURE (PB WORD) RETURNS (PB)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p7404 PROCEDURE (BYTE)
  x01FD BYTE
  x01FE BYTE
  x0674 WORD
  x655A BYTE
  x6E33 BYTE
  x6E38 BYTE
  x71BA PB
  x7222 ARRAY [1000 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP5.p%T1.1 11/05/81 10:26:03 - 87wega3.2c.%00'
  x04C6 BYTE := %0C
  x04C7 BYTE
  x04C8 BYTE
  x04C9 BYTE := %0C
  x04CA BYTE := 3
  x04CB BYTE
  x04CC BYTE
  x04CD BYTE
  x04CE BYTE := %41
  x04CF BYTE
  y04D0 ARRAY [2 BYTE] := [%20 0]
  x04D2 BYTE := %0C
  x04D3 BYTE := 6
  x04D4 BYTE
  x04D5 BYTE
  x04D6 WORD
  x04D8 WORD
  x04DA BYTE := %0C
  x04DB BYTE := 2
  x04DC BYTE
  x04DD BYTE
  x04DE ARRAY [16 BYTE] := [%67 %68 %6F %73 %74 %5F %66 %36 %20 %65 %72 %72 %6F %72 %0D %2F]
  x04EE ARRAY [16 BYTE] := [%67 %68 %6F %73 %74 %5F %66 %32 %20 %65 %72 %72 %6F %72 %0D %2F]
  x04FE ARRAY [12 BYTE] := [%63 %61 %73 %65 %20 %65 %72 %72 %6F %72 %0D %2F]

INTERNAL

  p37E0 PROCEDURE (a1 PB) RETURNS (r WORD)
  ENTRY
    r := WORD INC a1
    IF a1^ AND %80 <> 0 THEN r += 1 FI
  END p37E0

  p381E PROCEDURE (a1 PB, a2 WORD)
  LOCAL
    v1 WORD
  ENTRY
    x04CF := BYTE a2
    p545A(x6E38, #x04CE, 3)
    p545A(x6E38, a1, a2)
    IF x655A <> 0 THEN
      v1 := 0
      DO
        IF v1 >= a2 THEN EXIT FI
        p6A40(x6E33, PB (WORD a1^))
        a1 := INC a1
        v1 += 1
      OD
      p69A4(x6E33, %0D)
    FI
  END p381E

  p38A0 PROCEDURE (a1 PB, a2 WORD) RETURNS (r PB)
  LOCAL
    v1 WORD
  ENTRY
    r := a1
    v1 := WORD r^
    IF v1 >= %80 THEN
      r := INC r
      v1 := (v1 - %80) * %0100 + WORD r^
    FI
    r := INC r
    v1 := p6C32(r, a1) + (a2 + 2) * v1
    r := p6C04(a1, v1)
    DO
      IF v1 <= %FF THEN EXIT FI
      p381E(a1, %FF)
      a1 := p6C04(a1, %FF)
      v1 -= %FF
    OD
    p381E(a1, v1)
  END p38A0

  p3968 PROCEDURE (a1 PB) RETURNS (r PB)
  LOCAL
    v1 WORD
  ENTRY
    v1 := 0
    x04C7 := 1
    r := INC a1
    IF a1^
    CASE %3C THEN
      x04C7 := r^
      IF r^ <> 0 THEN
        p4ABA(%F2)
        p69E6(x6E33, #x04DE[0])
      FI
      r := INC r
    CASE %37 THEN
      x04C8 := 0
    CASE %4A THEN
      IF r^
      CASE 1 THEN
        x04C8 := 4
      CASE 2 THEN
        x04C8 := 8
      CASE 4 THEN
        x04CB := %10
        r := INC r
        x04CC := r^
        r := INC r
        x04CD := r^
        r := INC r
        p545A(x6E38, #x04C9, WORD x04CA + 2)
        RETURN
      ELSE
        p4ABA(%F2)
        p69E6(x6E33, #x04EE[0])
      FI
      r := INC r
    ELSE
      x04C8 := a1^ - %0A
      IF x04C8
      CASE 2 THEN
        v1 := 1
      CASE 1 THEN
        v1 := 2
      CASE 3 THEN
        v1 := 4
      ELSE
        p4ABA(%F2)
        p69E6(x6E33, #x04FE[0])
      FI
    FI
    p545A(x6E38, #x04C6, WORD x04C7 + 2)
    IF v1 <> 0 THEN r := p38A0(r, v1) FI
  END p3968

  p3AEA PROCEDURE (a1 PB) RETURNS (r WORD)
  LOCAL
    v1 BYTE
  ENTRY
    r := WORD a1
    v1 := a1^
    IF v1 = %20 ORIF v1 >= %80 ANDIF %80 + %10 >= v1 ORIF v1 = %94 ORIF v1 = %96 THEN
      r += 1
    ELSE
      IF v1 >= %21 ANDIF v1 <= %23 ORIF v1 >= %A8 ANDIF %F0 + 8 > v1 THEN
        r += 2
      ELSE
        IF v1 >= %28 ANDIF v1 <= %30 THEN
          r += 1
          r := p37E0(PB r)
          r += 1
        ELSE
          IF v1 >= %98 ANDIF v1 < %A8 ORIF v1 >= %70 ANDIF v1 < %80 THEN
            r += 2
            r := p37E0(PB r)
          ELSE
            p4ABA(%F1)
          FI
        FI
      FI
    FI
  END p3AEA

  p3BD2 PROCEDURE (a1 PB) RETURNS (r1 PB, r2 WORD, r3 BYTE)
  LOCAL
    v1 WORD
    v2 PB
    v3 BYTE
  ENTRY
    r1 := a1
    v2 := p6C04(a1, %FF - 5)
    r3 := 0
    v1 := 0
    DO
      IF r1 <> x71BA THEN
        v3 := r1^
        IF v3
        CASE %37 %3C %4A THEN
          r3 := 1
        ELSE
          IF v3 < %3A ORIF v3 >= %3F ANDIF v3 <= %42 ORIF v3 >= %80 ANDIF v3 < %A8 THEN
            r1 := INC r1
          ELSE
            IF v3 = %3A THEN
              r1 := INC r1
              IF r1^
              CASE %0C %0B %0D THEN
                r3 := 1
                v1 := 1
                EXIT
              FI
              r1 := INC r1
              v3 := r1^
              r1 := PB p37E0(r1)
              IF v3 >= %0F ANDIF v3 <= %11 THEN r1 := INC r1 FI
            ELSE
              IF v3 = %3B THEN
                r1 := INC INC r1
              ELSE
                IF v3 = %3D THEN
                  r1 := INC INC INC INC INC r1
                ELSE
                  IF v3 = %3E THEN
                    r1 := INC r1
                    r1 := PB p3AEA(r1)
                  ELSE
                    IF v3 < %80 THEN
                      r1 := INC r1
                      r1 := PB p37E0(r1)
                    ELSE
                      r1 := INC INC r1
                    FI
                  FI
                FI
              FI
            FI
          FI
          IF r1 <= v2 THEN REPEAT FI
        FI
      FI
      EXIT
    OD
    r2 := p6C32(r1, a1) - v1
  END p3BD2

GLOBAL

  p3D62 PROCEDURE
  LOCAL
    v1 PB
    v2 WORD
    v3 PB
    v4 BYTE
  ENTRY
    p4CD2
    IF x655A = 1 THEN p69A4(x6E33, %0D) FI
    v1 := #x7222[1]
    v2 := p6C32(x71BA, #x7222[1])
    DO
      v3, v2, v4 := p3BD2(v1)
      IF v2 > 0 THEN p381E(v1, v2) FI
      IF v3 = x71BA THEN EXIT FI
      IF v4 = 1 THEN v3 := p3968(v3) FI
      v1 := v3
    OD
  END p3D62

  p3DFA PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD, a4 WORD)
  ENTRY
    x04D4 := a1
    x04D5 := a2
    x04D6 := a3
    x04D8 := a4
    p545A(x6E38, #x04D2, WORD x04D3 + 2)
  END p3DFA

  p3E52 PROCEDURE (a1 BYTE, a2 BYTE)
  ENTRY
    x04DC := a1
    x04DD := a2
    p545A(x6E38, #x04DA, WORD x04DB + 2)
  END p3E52

  p3E8A PROCEDURE (a1 WORD)
  ENTRY
    p7404(%F6)
    p4CD2
    IF x01FD = 1 THEN
      IF x01FE = 1 ANDIF x0674 = 0 THEN p4AE0(8) FI
      x01FD := 0
    FI
    IF a1 = 0 THEN
      p1452(%34, 0)
    ELSE
      p1810(0, %54, %34, a1)
      p1416(a1)
    FI
  END p3E8A

END genp5

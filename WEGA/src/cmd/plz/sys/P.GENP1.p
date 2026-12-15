! P.GENP1.p: /usr/bin/plzsys 0x1604..0x1dc0 (PLZ/SYS), its data 0x0228..0x02ec. !

genp1 MODULE

TYPE
  PB ^BYTE
  PW ^WORD

EXTERNAL
  p0BAC PROCEDURE (WORD) RETURNS (WORD)
  p0C34 PROCEDURE (WORD WORD)
  p131A PROCEDURE (BYTE)
  p13E0 PROCEDURE (WORD)
  p1452 PROCEDURE (BYTE WORD)
  p29C8 PROCEDURE (WORD WORD)
  p3D62 PROCEDURE
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p545A PROCEDURE (BYTE PB WORD)
  p5946 PROCEDURE (WORD WORD)
  p69E6 PROCEDURE (BYTE PB)
  p6A40 PROCEDURE (BYTE PB)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p7404 PROCEDURE (BYTE)
  p7422 PROCEDURE (PB WORD WORD WORD PB WORD)
  x010E WORD
  x01D0 BYTE
  x01D1 BYTE
  x01D2 BYTE
  x01D4 WORD
  x01D6 WORD
  x01D8 WORD
  x01DA WORD
  x01DC WORD
  x01DE WORD
  x01E0 PB
  x01E2 PB
  x01E4 PB
  x01E6 WORD
  x01E8 WORD
  x01EA WORD
  x01EC WORD
  x01EE BYTE
  x01F0 WORD
  x01F2 WORD
  x01F4 WORD
  x01F6 WORD
  x01F8 WORD
  x01FA WORD
  x01FC BYTE
  x01FD BYTE
  x01FE BYTE
  x040A PW
  x6554 BYTE
  x6558 BYTE
  x655A BYTE
  x71BA PB
  x71BC PB
  x71BE ARRAY [99 BYTE]
  x7222 ARRAY [1000 BYTE]
  x760A BYTE
  x7959 BYTE
  x7DE1 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP1.p%T1.1 11/05/81 10:17:02 - 87wega3.2c.%00'
  x025A BYTE
  x025C WORD
  x025E PB
  x0260 WORD

GLOBAL
  x0262 PB
  x0264 WORD

INTERNAL
  x0266 ARRAY [2 BYTE] := [%0D %2F]
  x0268 ARRAY [2 BYTE] := [%0D %2F]
  x026A ARRAY [* BYTE] := '3:/'
  x026D ARRAY [* BYTE] := '2:/'
  x0270 ARRAY [* BYTE] := '1:/'
  x0273 ARRAY [* BYTE] := 'PC,FILE,UFLPOS,PREV_JP,PJQP^/'
  x0290 ARRAY [* BYTE] := 'LIN2, LIN1, LIN0, STMT0, STMT_NUM/'
  x02B2 ARRAY [2 BYTE] := [%0D %2F]
  x02B4 ARRAY [* BYTE] := 'Entering BACKUP/'

INTERNAL

  p1604 PROCEDURE (a1 PB)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    a1 := PB (WORD a1 - 8)
    v1 := 1
    DO
      IF v1 > 8 THEN EXIT FI
      p6A40(x7DE1, PB (WORD a1^))
      a1 := INC a1
      v1 += 1
    OD
    v1b := x7959
    x7959 := 7
    p6A40(x7DE1, a1)
    x7959 := v1b
    p69E6(x7DE1, #x0266[0])
  END p1604

GLOBAL

  p1680 PROCEDURE (a1 PB)
  ENTRY
    IF x655A = 1 THEN
      p69E6(x7DE1, a1)
      p69E6(x7DE1, #x0268[0])
      p7422(#x026A[0], WORD x01D2, x01D8, x01DE, x01E4, x01F4)
      p7422(#x026D[0], WORD x01D1, x01D6, x01DC, x01E2, x01F2)
      p7422(#x0270[0], WORD x01D0, x01D4, x01DA, x01E0, x01F0)
      p7422(#x0273[0], x01EA, WORD x01EE, WORD x01FC, PB (WORD x01FD), x040A^)
      p7422(#x0290[0], x01F8, x01F6, x01E8, PB x01E6, x010E)
      p1604(x71BA)
      p69E6(x7DE1, #x02B2[0])
    FI
  END p1680

  p1782 PROCEDURE (a1 WORD, a2 PB)
  ENTRY
    a2^ := BYTE (a1 / %0100)
    a2 := INC a2
    a2^ := BYTE a1
  END p1782

  p17BA PROCEDURE
  ENTRY
    IF x01FC
    CASE 0 THEN
    CASE 1 THEN
      p29C8(x01D4, x01DA)
    CASE 2 THEN
      p29C8(x01D6, x01DC)
    CASE 3 THEN
      p29C8(x01D8, x01DE)
    FI
    x01FC := 0
  END p17BA

  p1810 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD)
  ENTRY
    IF a1 <> 0 THEN
      p1452(a1, a4)
      p131A(a2)
    ELSE
      p1452(a2, a4)
    FI
    IF x01FD <> 1 ORIF a2 = %37 THEN x01D0 := a3 FI
  END p1810

  p1868 PROCEDURE
  ENTRY
    p7404(%FE)
    p4CD2
    p1680(#x02B4[0])
    IF x01FD <> 1 ANDIF x01D0 <> %4A THEN
      IF #x7222[1] <= x01E0 ANDIF x01E0 < #x760A THEN
        x01EA := x01DA
        x71BA := x01E0
      ELSE
        x01EC := x01DA
        x0262 := x01E0
        x0264 -= 1
      FI
      IF x6558 = 1 THEN
        IF x01EE = 1 ANDIF x01D0 <> %37 THEN
          IF x01E6 <> %FFFF THEN
            p5946(x01E6, x01E8)
            x010E := x01E6
            x01E6 := x010E AND %8000 OR x01F0
          ELSE
            x01E6 := x01F0
            x01E8 := x01F6
          FI
        FI
        x01F0 := x01F2
        x01F2 := x01F4
        x01F4 := %FFFF
        x01F6 := x01F8
        x01F8 := x01FA
      FI
      x01DA := x01DC
      x01DC := x01DE
      x01E0 := x01E2
      x01E2 := x01E4
      x01D0 := x01D1
      x01D1 := x01D2
      x01D2 := %4A
      x01D4 := x01D6
      x01D6 := x01D8
      IF x01FC > 0 THEN x01FC -= 1 FI
      IF x01E0^ AND %F8 = %F8 THEN
        x01FD := 1
        x01D0 := %F8
      FI
    FI
  END p1868

  p19C6 PROCEDURE
  ENTRY
    p7404(%FD)
    p4CD2
    x01EE := 0
    x01D0 := %4A
  END p19C6

  p19EA PROCEDURE
  ENTRY
    p7404(%FC)
    p4CD2
    IF x01EE = 0 THEN
      x025A := x01D0
      x025C := x01D4
      x025E := x01E0
      x0260 := x01DA
    FI
    x01EE := 1
    x01D0 := %4A
  END p19EA

  p1A42 PROCEDURE
  ENTRY
    p7404(%FB)
    p4CD2
    x01EA := 0
    x71BA := #x7222[1]
    x71BC := #x7222[%03E6]
    x0262 := #x71BE[0]
    x01EC := 0
    x0264 := 0
    x01D0 := %4A
    x01FD := 0
    x01FE := 1
    x040A := NIL
    x01FC := 0
    x01E6 := %FFFF
    x01F0 := %FFFF
    x01F2 := %FFFF
    x01F4 := %FFFF
  END p1A42

  p1AC6 PROCEDURE
  ENTRY
    p7404(%FA)
    p4CD2
    p17BA
    IF x01F4 <> %FFFF THEN p0C34(x01F4, x01DE) FI
    IF x01F2 <> %FFFF THEN p0C34(x01F2, x01DC) FI
    IF x01F0 <> %FFFF THEN p0C34(x01F0, x01DA) FI
    IF x6554 = 0 THEN
      p545A(7, #x7222[1], p6C32(x71BA, #x7222[1]))
    ELSE
      p3D62
    FI
  END p1AC6

INTERNAL

  p1B5E PROCEDURE (a1 PB, a2 PB)
  ENTRY
    DO
      IF a1 >= a2 THEN EXIT FI
      x71BA^ := a1^
      x71BA := INC x71BA
      a1 := INC a1
      IF x71BA >= x71BC THEN
        p4AE0(%E8)
        x71BA := #x7222[1]
      FI
    OD
  END p1B5E

GLOBAL

  p1BB4 PROCEDURE
  LOCAL
    v1 BYTE
  ENTRY
    p7404(%F9)
    p4CD2
    IF x01FD <> 1 THEN
      IF x0264 > 0 THEN
        IF x01EE = 0 THEN
          x025A := x01D0
          x025C := x01D4
          x025E := x01E0
          x0260 := x01DA
        FI
        p1B5E(#x71BE[0], x025E)
        x01EA += x0260
        v1 := x01EE
        x01EE := 1
        p1452(x025E^, x025C)
        x01EE := v1
        x01D0 := x025A
        IF x0264 > 1 THEN x01D1 := %4A FI
        p1B5E(INC x025E, x0262)
        x01EA += x01EC - x0260 - 1
      FI
      x0262 := #x71BE[0]
      x01EC := 0
      x0264 := 0
    FI
  END p1BB4

  p1C98 PROCEDURE (a1 BYTE, a2 WORD)
  LOCAL
    v1 WORD
  ENTRY
    IF x01FD <> 1 THEN
      IF a1
      CASE %0B THEN
        p1810(%3A, BYTE a2 + %0B, %4A, 0)
        v1 := 2
      CASE %35 THEN
        p1452(%4A, 0)
        p131A(0)
        v1 := 2
      CASE %37 THEN
        p1452(%37, a2)
        v1 := 1
      CASE 2 THEN
        p13E0(p0BAC(a2))
        v1 := 2
      CASE 3 THEN
        p131A(%4A)
        p131A(1)
        v1 := 2
      CASE 4 THEN
        IF x6554 = 0 THEN RETURN FI
        p131A(%4A)
        p131A(2)
        v1 := 2
      CASE 5 THEN
        IF x6554 = 0 THEN RETURN FI
        p131A(%4A)
        p131A(4)
        p13E0(a2)
        v1 := 4
      ELSE
        p4AE0(%F1)
      FI
      IF x01EE = 1 THEN
        x01EA -= v1
      ELSE
        x01EC -= v1
      FI
    FI
  END p1C98

END genp1

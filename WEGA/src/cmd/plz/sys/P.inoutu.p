! P.inoutu.p: /usr/bin/plzsys 0x5230..0x589c (PLZ/SYS), its data 0x6e00..0x7150. !

inoutu MODULE

TYPE
  PB ^BYTE
  LINE ARRAY [137 BYTE]
  PLINE ^LINE

EXTERNAL
  p4930 PROCEDURE
  p4AE0 PROCEDURE (BYTE)
  p4B3E PROCEDURE (BYTE)
  p4C86 PROCEDURE
  p4CD2 PROCEDURE
  p589C PROCEDURE (PB BYTE) RETURNS (PB)
  p5A70 PROCEDURE
  GETSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  OPEN PROCEDURE (BYTE PB BYTE) RETURNS (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  DELETE PROCEDURE (BYTE PB) RETURNS (BYTE)
  CLOSE PROCEDURE (BYTE) RETURNS (BYTE)
  BGETSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  BPUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  getpid PROCEDURE RETURNS (WORD)
  x0671 BYTE
  x0672 BYTE
  x0674 WORD
  x0678 BYTE
  x655A BYTE
  x655B BYTE
  x7222 ARRAY [1000 BYTE]
  x7640 BYTE
  x7642 WORD
  x7B16 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.inoutu.p%T1.1 11/05/81 10:41:44 - 87wega3.2c.%00'

GLOBAL
  x6E33 BYTE := 2

INTERNAL
  x6E34 BYTE := 3

GLOBAL
  x6E35 BYTE := 4
  x6E36 BYTE := 5
  x6E37 BYTE := 6
  x6E38 BYTE := 7
  x6E39 BYTE := 8
  x6E3A WORD := %FFFF
  x6E3C WORD := %FFFF

INTERNAL
  x6E3E LINE := [%70 %6C %7A %73 %79 %73 %20 %30 %2E %30 %30 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20
      %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %0D 0 ...]

GLOBAL
  x6EC8 PLINE := #x6E3E

INTERNAL
  y6ECA ARRAY [2 BYTE] := [%6E %52]

GLOBAL
  x6ECC PB := #x6E3E[%0C]
  x6ECE PB := #x6E3E[7]

INTERNAL
  x6ED0 BYTE

GLOBAL
  x6ED2 WORD := %2A
  x6ED4 BYTE
  x6ED6 WORD := 1
  x6ED8 WORD := %0C

INTERNAL
  x6EDA LINE := [%20 ...]
  x6F63 BYTE
  x6F64 BYTE
  x6F66 PLINE := #x6EDA
  x6F68 ARRAY [190 BYTE] := [%69 %2F %6F %20 %65 %72 %72 %6F %72 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20
      %20 %20 %20 %20 %20 %20 %20 %0D %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %0D
      %73 %74 %61 %6E %64 %61 %72 %64 %20 %6F %75 %74 %70 %75 %74 %20 %20 %20 %20 %0D %73 %74 %61 %6E %64 %61 %72 %64
      %20 %65 %72 %72 %6F %72 %20 %20 %20 %20 %20 %0D %73 %6F %75 %72 %63 %65 %20 %66 %69 %6C %65 %20 %20 %20 %20 %20
      %20 %20 %20 %0D %6C %69 %73 %74 %69 %6E %67 %20 %66 %69 %6C %65 %20 %20 %20 %20 %20 %20 %20 %0D %7A %63 %6F %64
      %65 %20 %66 %69 %6C %65 %20 %20 %20 %20 %20 %20 %20 %20 %20 %0D %74 %65 %6D %70 %6F %72 %61 %72 %79 %20 %66 %69
      %6C %65 %20 %20 %20 %20 %20 %0D %65 %72 %72 %6F %72 %20 %66 %69 %6C %65 %20 %20 %20 %20 %20 %20 %20 %20 %20 %0D]
  x7026 ARRAY [9 WORD] := [%6F72 %6F86 %6F9A %6FAE %6FC2 %6FD6 %6FEA %6FFE %7012]
  x7038 PB := #x6EDA[%0C]
  x703A ARRAY [256 BYTE]
  x713A WORD
  x713C BYTE := %80
  x713E PB
  x7140 ARRAY [* BYTE] := '/tmp/p'
  x7146 ARRAY [10 BYTE] := [%20 %20 %20 %20 %20 %20 %20 %20 %20 0]

GLOBAL

  p5230 PROCEDURE (a1 WORD, a2 PB, a3 BYTE, a4 BYTE) RETURNS (r1 PB, r2 BYTE)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 PB
    v4 PB
  ENTRY
    r2 := 0
    r1 := a2
    v2 := WORD a3
    IF v2 > 1 THEN
      DO
        v1 := BYTE (a1 MOD v2)
        IF v1 >= %0A THEN
          v1 += %37
        ELSE
          v1 += %30
        FI
        r1^ := v1
        r2 += 1
        r1 := INC r1
        a1 := a1 / v2
        IF a1 = 0 THEN EXIT FI
        IF a4 <> 0 ANDIF r2 >= a4 THEN
          r1 := p589C(a2, a4)
          RETURN
        FI
      OD
      DO
        IF r2 >= a4 THEN EXIT FI
        r1^ := %20
        r1 := INC r1
        r2 += 1
      OD
      v3 := a2
      v4 := DEC r1
      DO
        IF v3 >= v4 THEN EXIT FI
        v1 := v3^
        v3^ := v4^
        v4^ := v1
        v3 := INC v3
        v4 := DEC v4
      OD
    FI
  END p5230

  p537A PROCEDURE (a1 BYTE)
  LOCAL
    v1 BYTE
    u1 ARRAY [4 BYTE]
  ENTRY
    IF x7640 <> %80 ANDIF x7640 <> %82 THEN
      x7642, v1 := PUTSEQ(x6E33, #x6F68[0], %0A)
      x7642, v1 := PUTSEQ(x6E33, PB x7026[a1], %14)
      IF x7640 AND %40 <> 0 THEN p5A70 FI
    FI
  END p537A

  p53E4 PROCEDURE (a1 PB)
  LOCAL
    v1 PB
    v2 BYTE
  ENTRY
    v1, v2 := p5230(getpid, #x7146[0], %0A, 0)
    v1^ := %0D
    x7640 := OPEN(x6E38, #x7140[0], 1)
    p537A(x6E38)
  END p53E4

  p543E PROCEDURE
  ENTRY
    x7640 := DELETE(x6E38, #x7140[0])
  END p543E

  p545A PROCEDURE (a1 BYTE, a2 PB, a3 WORD)
  ENTRY
    IF x0674 = 0 ORIF a1 <> x6E38 ANDIF a1 <> x6E37 ORIF x655A = 1 ORIF x655B = 1 THEN
      IF a1 = x6E38 ORIF a1 = x6E37 THEN
        x7642, x7640 := BPUTSEQ(a1, a2, a3)
      ELSE
        x7642, x7640 := PUTSEQ(a1, a2, a3)
      FI
      p537A(a1)
    FI
  END p545A

  p54DE PROCEDURE (a1 WORD)
  ENTRY
    x7640 := SEEK(x6E37, 0, a1, 0)
    p537A(x6E37)
  END p54DE

  p5508 PROCEDURE (a1 BYTE, a2 BYTE)
  ENTRY
    x7640 := CLOSE(x6E38)
    p537A(x6E38)
    x7640 := OPEN(x6E38, #x7140[0], 0)
    p537A(x6E38)
    DO
      x7642, x7640 := BGETSEQ(a2, #x7222[0], %03E8)
      IF x7640 = %C9 THEN
        p545A(a1, #x7222[0], x7642)
        EXIT
      FI
      p537A(a2)
      p545A(a1, #x7222[0], x7642)
    OD
  END p5508

INTERNAL

  p5592 PROCEDURE (a1 PB, a2 BYTE)
  ENTRY
    DO
      IF a2 <= 0 THEN EXIT FI
      a1^ := %20
      a2 -= 1
      a1 := INC a1
    OD
  END p5592

GLOBAL

  p55C8 PROCEDURE
  LOCAL
    v1 PLINE
    v2 PB
    v3 BYTE
  ENTRY
    p4C86
    IF x6ED6 > 1 THEN
      v2, v3 := p5230(x6ED6 - 1, PB x6EC8, %0A, 4)
      IF x6E3C = %FFFF THEN
        p5592(v2, 4)
      ELSE
        v2, v3 := p5230(x6E3C, v2, %0A, 4)
      FI
    FI
    p545A(x6E36, PB x6EC8, x6ED2)
    IF x6ED0 = 1 THEN p545A(x6E34, PB x6EC8, x6ED2) FI
    IF x0671 = 1 ORIF x0672 = 1 THEN
      p4B3E(x6E36)
      IF x6ED0 = 1 THEN
        p4B3E(x6E34)
      ELSE
        p545A(x6E33, PB x6EC8, x6ED2)
        p4B3E(x6E33)
      FI
      IF x6ED4 = 1 THEN
        p545A(x6E39, PB x6EC8, x6ED2)
        p4B3E(x6E39)
      FI
    FI
    IF x6ED6 = 1 THEN p5592(#x6EC8^[8], 4) FI
    x6ED6 += 1
    v1 := x6EC8
    x6EC8 := x6F66
    x6F66 := v1
    p4930
    x6ED2 := x6ED8
    x6ED8 := %0C
    x7038 := #x6F66^[%0C]
    x7038^ := %0D
    x6E3C := x6E3A
    x6E3A := %FFFF
  END p55C8

INTERNAL

  p572C PROCEDURE
  ENTRY
    p4CD2
    IF x7B16 = %0D THEN x6F63 := 1 FI
    IF x6ED8 >= %85 THEN
      x6ED8 -= 1
      x7038 := DEC x7038
    FI
    x7038^ := x7B16
    x6ED8 += 1
    x7038 := INC x7038
  END p572C

  p5778 PROCEDURE RETURNS (r1 WORD, r2 BYTE, r3 BYTE)
  ENTRY
    IF x713A = 0 THEN
      DO
        IF x713C = %80 THEN
          x713A, x713C := GETSEQ(x6E35, #x703A[0], %0100)
          IF x713A > 0 THEN EXIT FI
        FI
        r1 := 0
        r2 := x713C
        RETURN
      OD
      x713E := #x703A[0]
    FI
    r3 := x713E^
    x713E := INC x713E
    x713A -= 1
    r2 := %80
    r1 := 1
  END p5778

GLOBAL

  p5802 PROCEDURE
  ENTRY
    p4CD2
    IF x6F64 = 1 THEN
      p4AE0(%C7)
      x7B16 := %0D
      p572C
      p55C8
      p55C8
      p5A70
    FI
    x7642, x7640, x7B16 := p5778
    IF x7640 = %C9 THEN
      IF x6F63 <> 1 THEN
        x7B16 := %0D
      ELSE
        x7B16 := 0
        x6F64 := 1
      FI
    ELSE
      p537A(x6E35)
    FI
    IF x6F63 = 1 THEN
      x6F63 := 0
      x0678 := 1
      p55C8
    FI
    x7B16 := x7B16 AND %7F
    p572C
  END p5802

END inoutu

! P.mainu.p: /usr/bin/plzsys 0x59a2..0x6372 (PLZ/SYS), its data 0x760c..0x7818. !

mainu MODULE

TYPE
  PB ^BYTE
  LINE ARRAY [137 BYTE]
  PLINE ^LINE

EXTERNAL
  p0960 PROCEDURE
  p4C86 PROCEDURE
  p4CC6 PROCEDURE
  p4CD2 PROCEDURE
  p4CDE PROCEDURE (PB PB WORD)
  p4D1E PROCEDURE
  p5118 PROCEDURE (BYTE)
  p5230 PROCEDURE (WORD PB BYTE BYTE) RETURNS (PB BYTE)
  p537A PROCEDURE (BYTE)
  p53E4 PROCEDURE (PB)
  p543E PROCEDURE
  p545A PROCEDURE (BYTE PB WORD)
  p5802 PROCEDURE
  p65EA PROCEDURE
  p6930 PROCEDURE RETURNS (BYTE)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  PUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  OPEN PROCEDURE (BYTE PB BYTE) RETURNS (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  DELETE PROCEDURE (BYTE PB) RETURNS (BYTE)
  CLOSE PROCEDURE (BYTE) RETURNS (BYTE)
  TRUNC PROCEDURE (BYTE) RETURNS (BYTE)
  Exit PROCEDURE (WORD)
  p825A PROCEDURE
  x0674 WORD
  x0676 WORD
  x6550 PB
  x6552 WORD
  x6554 BYTE
  x6555 BYTE
  x6556 BYTE
  x6557 BYTE
  x6558 BYTE
  x6559 BYTE
  x655A BYTE
  x655B BYTE
  x6E33 BYTE
  x6E35 BYTE
  x6E36 BYTE
  x6E37 BYTE
  x6E39 BYTE
  x6EC8 PLINE
  x6ECC PB
  x6ECE PB
  x6ED2 WORD
  x6ED4 BYTE
  x7222 ARRAY [1000 BYTE]
  x7DE1 BYTE
  x7E4A PB
  x81F0 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.mainu.p%T1.1 11/05/81 10:42:40 - 87wega3.2c.%00'
  x763E BYTE
  x763F BYTE

GLOBAL
  x7640 BYTE
  x7642 WORD

INTERNAL
  x7644 ARRAY [64 BYTE]

GLOBAL
  x7684 WORD

INTERNAL
  x7686 BYTE
  x7688 PB
  y768A ARRAY [2 BYTE] := [%72 %22]
  x768C PB := #x7222[0]
  y768E ARRAY [2 BYTE] := [%72 %22]
  x7690 PB := #x7222[0]
  x7692 PB
  x7694 ARRAY [114 BYTE] := [%65 %6E %64 %20 %6F %66 %20 %63 %6F %6D %70 %69 %6C %61 %74 %69 %6F %6E %3A %20 %20 %20
      %30 %20 %65 %72 %72 %6F %72 %28 %73 %29 %20 %20 %20 %20 %20 %20 %30 %20 %77 %61 %72 %6E %69 %6E %67 %28 %73 %29
      %0D %20 %20 %20 %20 %30 %20 %64 %61 %74 %61 %20 %62 %79 %74 %65 %73 %20 %20 %20 %20 %20 %20 %30 %20 %7A %2D %63
      %6F %64 %65 %20 %62 %79 %74 %65 %73 %20 %20 %20 %20 %73 %79 %6D %62 %6F %6C %20 %74 %61 %62 %6C %65 %20 %20 %30
      %25 %20 %66 %75 %6C %6C %0D 0]
  x7706 PB := #x7694[%33]
  x7708 PB := #x7694[%45]
  x770A PB := #x7694[%13]
  x770C PB := #x7694[%23]
  x770E PB := #x7694[%67]
  x7710 ARRAY [* BYTE] := 'plzsys: illegal option: '
  x7728 ARRAY [* BYTE] := 'plzsys: file not found: '
  x7740 ARRAY [* BYTE] := 'plzsys: no file name%R'
  x7755 ARRAY [* BYTE] := 'plzsys: abort%R'
  x7763 ARRAY [* BYTE] := 'U8000'
  x7768 ARRAY [* BYTE] := '-SM-4'
  x776D ARRAY [* BYTE] := '/dev/null '
  x7777 BYTE := %0D

INTERNAL

  p59A2 PROCEDURE
  ENTRY
    x7640 := CLOSE(x6E35)
    x7640 := CLOSE(x6E36)
    IF x0674 <> 0 ANDIF x655B = 0 ANDIF x655A = 0 THEN
      x7640 := SEEK(x6E37, 0, 0, 0)
      x7640 := TRUNC(x6E37)
    FI
    x7640 := CLOSE(x6E37)
    p543E
    IF x655A = 1 THEN x7640 := CLOSE(x7DE1) FI
    IF x6ED4 = 1 THEN
      IF x0674 + x0676 > 0 THEN
        x7640 := CLOSE(x6E39)
      ELSE
        x7640 := DELETE(x6E39, #x7644[0])
        x7640 := CLOSE(x6E39)
      FI
    FI
    p4CC6
  END p59A2

GLOBAL

  p5A70 PROCEDURE
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    x0674 += 1
    p59A2
    v2, v1 := PUTSEQ(x6E33, #x7755[0], %0E)
    p4D1E
  END p5A70

INTERNAL

  p5A9E PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1 >= %61 ANDIF a1 <= %7A THEN
      r := a1 + %E0
    ELSE
      r := a1
    FI
  END p5A9E

  p5AD8 PROCEDURE (a1 PB, a2 PB, a3 BYTE) RETURNS (r BYTE)
  ENTRY
    r := 0
    DO
      IF r >= a3 ORIF p5A9E(a1^) <> a2^ THEN EXIT FI
      a1 := INC a1
      a2 := INC a2
      r += 1
    OD
  END p5AD8

  p5B2C PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 1
    x768C := x7688
    DO
      IF x7688^
      CASE %20 9 %0D THEN
        EXIT
      FI
      x7688 := INC x7688
    OD
    x7688 := DEC x7688
  END p5B2C

  p5B7E PROCEDURE (a1 PB)
  LOCAL
    v1 PB
  ENTRY
    v1 := #x7644[0]
    DO
      v1^ := a1^
      IF v1^
      CASE %20 9 %0D THEN
        EXIT
      FI
      a1 := INC a1
      v1 := INC v1
    OD
  END p5B7E

  p5BD2 PROCEDURE RETURNS (r BYTE)
  LOCAL
    v1 BYTE
  ENTRY
    r := 1
    x6550 := x7688
    v1 := p5AD8(x6550, #x7763[0], 5)
    IF v1 = 3 THEN
      x6554 := 0
      x6555 := 1
      x7688 := INC INC x7688
      x6556 := 1
      x6552 := p6C32(INC x7688, x6550)
      x6557 := %FF
    ELSE
      IF v1 = 5 THEN
        x7688 := INC INC INC INC INC x7688
        IF x7688^ AND %DF
        CASE %53 THEN
          x6554 := 1
          x6555 := 2
          x6556 := 0
          x6557 := 0
          x6552 := p6C32(INC x7688, x6550)
          RETURN
        CASE %4E THEN
          x7688 := INC x7688
          IF x7688^ AND %DF = %53 THEN
            x6554 := 2
            x6555 := 2
            x6556 := 0
            x6557 := 0
            x6552 := p6C32(INC x7688, x6550)
            RETURN
          FI
        FI
      FI
      v1 := p5AD8(x6550, #x7768[0], 5)
      IF v1 = 5 THEN
        x7688 := INC INC INC INC x7688
        x6554 := 2
        x6555 := 2
        x6556 := 1
        x6557 := 0
        x6552 := p6C32(INC x7688, x6550)
      ELSE
        r := 0
      FI
    FI
  END p5BD2

  p5D36 PROCEDURE
  LOCAL
    v1 PB
    v2 WORD
    v3 BYTE
    v3b BYTE
  ENTRY
    p4CD2
    DO
      IF x7688^
      CASE %0D %3B THEN
        p545A(x6E33, #x7740[0], %15)
        p5A70
      CASE %20 9 THEN
        x7688 := INC x7688
      ELSE
        EXIT
      FI
    OD
    v1 := #x7222[0]
    v2 := 0
    v3 := x7688^
    DO
      IF x7688^
      CASE %20 %0D 9 %3B THEN
        EXIT
      FI
      v1^ := x7688^
      v1 := INC v1
      x7688 := INC x7688
      v2 += 1
    OD
    x7688 := DEC x7688
    v1^ := %0D
    v2 += 1
    v1 := DEC v1
    v3b := 1
    IF v1^
    CASE %50 %70 THEN
      v1 := DEC v1
      IF v1^ = %2E THEN v3b := 0 FI
      v1 := INC v1
    FI
    IF v3b = 1 THEN
      v1 := INC v1
      v1^ := %2E
      v1 := INC v1
      v1^ := v3 AND %20 OR %50
      v1 := INC v1
      v1^ := %0D
      v1 := DEC v1
      v2 += 2
    FI
    x7692 := v1
    p4C86
    x7640 := OPEN(x6E35, #x7222[0], 0)
    IF x7640 = %C7 THEN
      p545A(x6E33, #x7728[0], %18)
      p545A(x6E33, #x7222[0], v2)
      p5A70
    FI
    p537A(x6E35)
  END p5D36

  p5EB4 PROCEDURE
  LOCAL
    v1 PB
  ENTRY
    v1 := x7692
    v1^ -= %50 - %4C
    p4C86
    IF x763E = 1 THEN
      x7640 := OPEN(x6E36, x7690, 1)
    ELSE
      x7640 := OPEN(x6E36, #x776D[0], 1)
    FI
    p537A(x6E36)
    v1^ += %5A - %4C
    p4C86
    x7640 := OPEN(x6E37, x768C, 1)
    p537A(x6E37)
    IF x6ED4 = 1 THEN
      v1^ += %45 - %5A
      p4C86
      x7640 := OPEN(x6E39, x7690, 1)
      p5B7E(x7690)
      p537A(x6E39)
    FI
    IF x655A = 1 THEN
      v1^ := %58
      x7DE1 := 9
      p4C86
      x7640 := OPEN(x7DE1, x7690, 1)
      p537A(x7DE1)
    FI
    x7690^ := %3B
    p53E4(x7690)
  END p5EB4

  p5FDA PROCEDURE
  LOCAL
    u1 BYTE
    v1b BYTE
    v2 BYTE
    v3 PB
    v4 WORD
  ENTRY
    p4CD2
    x763F := 0
    x7686 := 0
    x655A := 0
    x6ED4 := 0
    x763F := 0
    x763E := 0
    v2 := 1
    DO
      IF x7688^
      CASE %0D %3B THEN
        p5EB4
        RETURN
      CASE %20 9 THEN
      ELSE
        v3 := x7688
        IF x7688^ <> %2D THEN
          p5D36
        ELSE
          x7688 := INC x7688
          v1b := x7688^ AND %DF
          IF v1b
          CASE %4F %54 THEN
            x7688 := INC x7688
            IF x7688^
            CASE %20 9 THEN
              x7688 := INC x7688
            ELSE
              EXIT
            FI
            DO
              IF x7688^
              CASE %20 9 THEN
                x7688 := INC x7688
              ELSE
                EXIT
              FI
            OD
            IF v1b
            CASE %54 THEN
              v2 := p5BD2
            CASE %4F THEN
              v2 := p5B2C
            FI
            IF v2 = 0 THEN EXIT FI
          CASE %4C THEN
            x763E := 1
          CASE %45 THEN
            x6ED4 := 1
          CASE %56 THEN
            x763F := 1
          CASE %58 THEN
            x655A := 1
          CASE %53 THEN
            x7686 := 1
          CASE %4E THEN
            x7688 := INC x7688
            IF x7688^ AND %DF
            CASE %43 THEN
              x6559 := 0
            CASE %44 THEN
              x6559 := 0
              x6558 := 0
            ELSE
              x7688 := DEC x7688
              EXIT
            FI
          ELSE
            EXIT
          FI
        FI
      FI
      x7688 := INC x7688
    OD
    p545A(x6E33, #x7710[0], %18)
    v4 := p6C32(INC x7688, v3)
    p545A(x6E33, v3, v4)
    p545A(x6E33, #x7777, 1)
    p5A70
  END p5FDA

GLOBAL

  p61BA PROCEDURE (a1 PB)
  LOCAL
    v1 PB
    v2 BYTE
  ENTRY
    p4CD2
    p4C86
    x7688 := a1
    p5FDA
    IF x763F = 1 THEN
      p4CDE(x7E4A, x6ECE, 4)
      p4CDE(x6550, x6ECC, x6552)
      p545A(x6E33, PB x6EC8, x6ED2)
    FI
    IF x6ED4 = 1 THEN p545A(x6E39, PB x6EC8, x6ED2) FI
    p5802
    p65EA
    p825A
    IF x0674 = 0 ORIF x655B = 1 ORIF x655A = 1 THEN
      p0960
      v1, v2 := p5230(x81F0, x7706, %0A, 5)
      v1, v2 := p5230(x7684, x7708, %0A, 5)
    FI
    v1, v2 := p5230(x0674, x770A, %0A, 4)
    v1, v2 := p5230(x0676, x770C, %0A, 4)
    v1, v2 := p5230(WORD p6930, x770E, %0A, 3)
    IF x763F = 1 THEN
      p545A(x6E33, #x7694[0], %71)
      p545A(x6E36, #x7694[0], %71)
    FI
    IF x6ED4 = 1 ANDIF x0674 + x0676 > 0 THEN p545A(x6E39, #x7694[0], %71) FI
    IF x7686 = 1 THEN
      p5118(x6E36)
      p5118(x6E33)
    FI
    p59A2
    IF x0674 <> 0 THEN
      Exit(1)
    ELSE
      Exit(0)
    FI
  END p61BA

END mainu

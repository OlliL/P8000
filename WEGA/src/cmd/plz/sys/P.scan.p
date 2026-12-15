! P.scan.p: /usr/bin/plzsys 0x6c80..0x71b6 (PLZ/SYS), its data 0x79dc..0x7d6a. !

scan MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]
  BA ARRAY [256 BYTE]
  PBA ^BA

EXTERNAL
  p4ABA PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p5802 PROCEDURE
  p71B6 PROCEDURE (BYTE)
  p71D6 PROCEDURE
  p720E PROCEDURE
  p72CA PROCEDURE RETURNS (BYTE BYTE)
  p7324 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p9D2C PROCEDURE RETURNS (POBJ)
  x0678 BYTE
  x6557 BYTE
  x6ED8 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.scan.p%T1.1 11/05/81 10:43:48 - 87wega3.2c.%00'
  x7A0D ARRAY [257 BYTE]
  x7B0E PB

GLOBAL
  x7B10 BYTE := %FF
  x7B12 WORD := %FFFF
  x7B14 PB := #x7A0D[0]
  x7B16 BYTE
  x7B17 BYTE
  x7B18 BYTE
  x7B19 BYTE
  x7B1A BYTE
  x7B1B BYTE
  x7B1C ARRAY [478 BYTE] := [1 0 0 0 0 0 0 0 0 4 4 0 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 4 4 0 5 0 3 0 2 5 5 5 5
      4 5 5 5 8 8 8 8 8 8 8 8 8 8 4 4 5 5 5 5 0 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 5 0 5 5 9 0 6 6 6
      6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 0 0 0 0 4 5 %0F 1 %2B 1 %2D 1 %2A 1 %2F 1 %28 1 %29 1 %5B 1 %5D 1
      %2E 1 %23 1 %5E 1 %3D 1 %3C 1 %3E 1 %3F %1E 7 2 %3C %3D 2 %3E %3D 2 %3C %3E 2 %3A %3D 2 %2B %3D 2 %2D %3D 2 %2E
      %2E %28 5 2 %49 %46 2 %46 %49 2 %44 %4F 2 %4F %44 2 %4F %52 %37 9 3 %41 %4E %44 3 %41 %42 %53 3 %44 %45 %43 3
      %45 %4E %44 3 %49 %4E %43 3 %4D %4F %44 3 %4E %4F %54 3 %58 %4F %52 3 %4E %49 %4C %4B %0A 4 %42 %59 %54 %45 4
      %43 %41 %53 %45 4 %45 %4C %53 %45 4 %45 %58 %49 %54 4 %46 %52 %4F %4D 4 %54 %48 %45 %4E 4 %54 %59 %50 %45 4 %57
      %4F %52 %44 4 %4F %52 %49 %46 4 %4C %4F %4E %47 %5F 4 5 %41 %52 %52 %41 %59 5 %45 %4E %54 %52 %59 5 %4C %4F %43
      %41 %4C 5 %41 %4E %44 %49 %46 %6E 6 6 %47 %4C %4F %42 %41 %4C 6 %4D %4F %44 %55 %4C %45 6 %52 %45 %43 %4F %52
      %44 6 %52 %45 %50 %45 %41 %54 6 %52 %45 %54 %55 %52 %4E 6 %53 %49 %5A %45 %4F %46 %79 2 7 %49 %4E %54 %45 %47
      %45 %52 7 %52 %45 %54 %55 %52 %4E %53 %82 3 8 %43 %4F %4E %53 %54 %41 %4E %54 8 %45 %58 %54 %45 %52 %4E %41 %4C
      8 %49 %4E %54 %45 %52 %4E %41 %4C %8C 1 9 %50 %52 %4F %43 %45 %44 %55 %52 %45 %8E 2 %0C %4C %4F %4E %47 %5F %49
      %4E %54 %45 %47 %45 %52 %0C %4C %4F %4E %47 %7F %49 %4E %54 %45 %47 %45 %52 %91 2 %0D %53 %48 %4F %52 %54 %5F
      %49 %4E %54 %45 %47 %45 %52 %0D %53 %48 %4F %52 %54 %7F %49 %4E %54 %45 %47 %45 %52 0]

INTERNAL
  x7CFA ARRAY [15 WORD] := [0 0 %7BD3 %7BE4 %7C0A %7C3E %7C58 %7C84 %7C96 %7CB3 0 0 %7CBF %7CDB 0]
  x7D18 PBA := PBA #x7B1C[%80]
  x7D1A PBA := PBA #x7B1C[%A0]

GLOBAL

  p6C80 PROCEDURE RETURNS (r POBJ)
  ENTRY
    r := p9D2C
  END p6C80

  p6C9A PROCEDURE (a1 PB, a2 PB, a3 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := a2^
    IF a2^ <> a1^ THEN
      r := 0
    ELSE
      DO
        IF v1 = 0 THEN
          r := 1
          EXIT
        FI
        a2 := INC a2
        a1 := INC a1
        IF a2^ XOR a3 <> a1^ THEN
          r := 0
          EXIT
        FI
        v1 -= 1
      OD
    FI
  END p6C9A

INTERNAL

  p6D16 PROCEDURE RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    p4CD2
    r := 0
    p5802
    IF x7B16
    CASE %52 %72 THEN
      x7B16 := %0D
    CASE %4C %6C THEN
      x7B16 := %0A
    CASE %50 %70 THEN
      x7B16 := %0C
    CASE %54 %74 THEN
      x7B16 := 9
    CASE %51 %71 THEN
      x7B16 := %27
    CASE %25 THEN
      x7B16 := %25
    CASE %27 THEN
      p4ABA(%0C)
      x7B16 := %25
      r := 1
    ELSE
      v1, v1b := p72CA
      IF v1b = 0 THEN
        p5802
        x7B16, v1b := p72CA
        IF v1b = 0 THEN
          x7B16 += v1 * %10
          RETURN
        FI
      FI
      p71B6(%0C)
    FI
  END p6D16

  p6DD6 PROCEDURE
  ENTRY
    p4CD2
    IF x7B14^ = 0 - 1 THEN
      p71B6(%E6)
      x7B14^ := 0
      x7B0E := INC x7B14
    ELSE
      x7B0E^ := x7B16
      x7B14^ += 1
      x7B0E := INC x7B0E
    FI
  END p6DD6

  p6E30 PROCEDURE (a1 PBA, a2 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    p4CD2
    IF a1 = NIL THEN
      r := %FF
    ELSE
      r := a1^[0]
      v1b := a1^[1] + r
      v1 := a1^[2] + 1
      v2 := 2
      DO
        IF r >= v1b THEN
          r := %FF
          EXIT
        FI
        IF p6C9A(x7B14, #a1^[v2], a2) = 1 THEN EXIT FI
        r += 1
        v2 += v1
      OD
    FI
  END p6E30

GLOBAL

  p6ED6 PROCEDURE
  LOCAL
    v1 BYTE
    v2 PB
    v3 BYTE
  ENTRY
    p7404(1)
    p4CD2
    x7B1B := x7B16
    x7B17 := 0
    x7B18 := 0
    x7B14^ := 0
    x7B0E := INC x7B14
    x0678 := 0
    DO
      IF x7B1C[x7B16]
      CASE 4 THEN
        IF x7B16 = %21 THEN
          DO
            p5802
            IF x7B16 = %21 THEN EXIT FI
          OD
          p5802
        ELSE
          IF x7B16 = %3A THEN
            p5802
            IF x7B16 <> %3D THEN REPEAT FI
            p5802
            x7B10 := %21
            EXIT
          FI
          p5802
        FI
      CASE 7 6 THEN
        DO
          p6DD6
          p5802
          IF x7B1C[x7B16] < 6 THEN EXIT FI
        OD
        p71D6
        IF x7B14^ > %0D THEN
          x7B10 := 1
          IF x7B14^ <= %7F THEN EXIT FI
          x7B14^ := %7F
          EXIT
        FI
        v2 := INC x7B14
        IF v2^ > %5A THEN
          v1 := %20
        ELSE
          v1 := 0
        FI
        x7B10 := p6E30(PBA x7CFA[x7B14^], v1)
        IF x7B10 = %FF THEN x7B10 := 1 FI
        IF x7B10 = %92 THEN x7B10 := %91 FI
        IF x7B10 = %8F THEN x7B10 := %8E FI
        IF x6557 = 0 ORIF x7B10 <> %8E ANDIF x7B10 <> %54 THEN EXIT FI
        x7B10 := 1
        EXIT
      CASE 5 THEN
        p6DD6
        p5802
        IF x7B1C[x7B16] = 5 THEN
          p6DD6
          x7B10 := p6E30(x7D1A, 0)
          IF x7B10 = %24 THEN
            p5802
            p6DD6
            IF x7B16 <> %2E THEN p71B6(%0B) FI
            x7B10 := %26
            p5802
            EXIT
          FI
          IF x7B10 <> %FF THEN
            p5802
            EXIT
          FI
          x7B0E := DEC x7B0E
          x7B14^ -= 1
        FI
        x7B10 := p6E30(x7D18, 0)
        IF x7B10 <> %FF THEN EXIT FI
        p71B6(%0B)
        p5802
      CASE 8 THEN
        p720E
        EXIT
      CASE 3 THEN
        p7324
        EXIT
      CASE 2 THEN
        DO
          p5802
          IF x7B16 = %25 THEN
            v3 := p6D16
            IF v3 = 1 THEN
              p6DD6
              EXIT
            FI
          ELSE
            IF x7B16 = %27 THEN EXIT FI
          FI
          p6DD6
        OD
        x7B10 := 3
        p5802
        p71D6
        v2 := INC x7B14
        x7B12 := WORD v2^
        IF x7B14^
        CASE 0 THEN
          p71B6(%0E)
          EXIT
        CASE 1 THEN
          EXIT
        FI
        v2 := INC v2
        x7B12 += WORD v2^ * %0100
        EXIT
      CASE 1 THEN
        x7B10 := 4
        x7B16 := %20
        EXIT
      ELSE
        p71B6(%0F)
        p5802
      FI
    OD
    x7B19 := x7B1A
    x7B1A := x6ED8 - 2
  END p6ED6

END scan

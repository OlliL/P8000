! P.HASHLOOK.p: /usr/bin/plzsys 0x4cde..0x5230 (PLZ/SYS), its data 0x655c..0x6e00. !

hashlook MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p55C8 PROCEDURE
  p5A70 PROCEDURE
  p6372 PROCEDURE (PB) RETURNS (PB)
  p69A4 PROCEDURE (BYTE BYTE)
  p69E6 PROCEDURE (BYTE PB)
  p6A40 PROCEDURE (BYTE PB)
  p6C04 PROCEDURE (PB WORD) RETURNS (PB)
  p6C32 PROCEDURE (PB PB) RETURNS (WORD)
  p6C9A PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  p7404 PROCEDURE (BYTE)
  Exit PROCEDURE (BYTE)
  x784C PB
  x7959 BYTE
  x7B14 PB
  x7B18 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.HASHLOOK.p%T1.1 11/05/81 10:37:01 - 87wega3.2c.%00'

GLOBAL
  x6592 POBJ
  x6594 POBJ
  x6596 POBJ
  x6598 POBJ

INTERNAL
  x659A POBJ
  x659C POBJ
  x659E POBJ
  x65A0 ARRAY [1024 WORD] := [%FFFF ...]
  x6DA0 WORD
  x6DA2 WORD
  x6DA4 WORD
  x6DA6 WORD
  x6DA8 WORD
  x6DAA ARRAY [* BYTE] := 'LOOKUPS, HASHLOOKUPS, SYMBOLCOUNT, COLLISIONS/'
  x6DD8 ARRAY [26 BYTE] := [%2C %20 %4C %4F %43 %41 %4C %5F %53 %54 %52 %49 %4E %47 %5F %43 %4F %4D %50 %41 %52 %45
      %53 %3A %0D %2F]
  x6DF2 ARRAY [14 BYTE] := [%0D %48 %41 %53 %48 %20 %54 %41 %42 %4C %45 %3A %0D %2F]

GLOBAL

  p4CDE PROCEDURE (a1 PB, a2 PB, a3 WORD)
  ENTRY
    DO
      IF a3 = 0 THEN EXIT FI
      a2^ := a1^
      a3 -= 1
      a2 := INC a2
      a1 := INC a1
    OD
  END p4CDE

  p4D1E PROCEDURE
  ENTRY
    Exit(1)
  END p4D1E

INTERNAL

  p4D32 PROCEDURE (a1 PB) RETURNS (r WORD)
  LOCAL
    v1 WORD
    v2 PB
    v3 PB
  ENTRY
    v1 := WORD a1^
    IF v1 = 0 THEN
      r := 0
    ELSE
      v2 := p6C04(a1, WORD (INTEGER v1 / 2))
      v3 := p6C04(a1, v1)
      a1 := INC a1
      r := (WORD a1^ * WORD v2^ * WORD v3^ + v1) AND %03FF
    FI
  END p4D32

  p4DC0 PROCEDURE (a1 PB) RETURNS (r1 POBJ, r2 WORD)
  ENTRY
    x6DA0 += 1
    r2 := p4D32(a1)
    DO
      IF x65A0[r2] = %FFFF THEN
        r1 := NIL
        EXIT
      FI
      r1 := POBJ p6C04(PB x6592, x65A0[r2])
      IF p6C9A(a1, r1^.id, 0) = 1 THEN EXIT FI
      x6DA4 += 1
      r2 += 1
      IF r2 >= %0400 THEN r2 := 0 FI
    OD
  END p4DC0

GLOBAL

  p4E54 PROCEDURE
  ENTRY
    IF DEC x784C <= PB INC x6594 THEN
      p4AE0(%E7)
      p55C8
      p55C8
      p5A70
    FI
  END p4E54

  p4E92 PROCEDURE (a1 PB, a2 BYTE) RETURNS (r POBJ)
  LOCAL
    v1 POBJ
    v2 WORD
  ENTRY
    p4CD2
    x6594 := INC x6594
    p4E54
    x6594^.id := p6372(a1)
    x6594^.typ := NIL
    x6594^.size := %FFFF
    x6594^.kind := %FF
    x6594^.link := NIL
    r := x6594
    IF a2 = 0 THEN
      v1, v2 := p4DC0(a1)
      IF v1 <> NIL THEN
        p4ABA(%F4)
      ELSE
        x6DA2 += 1
        x65A0[v2] := p6C32(PB r, PB x6592)
        IF x6DA2 >= %0400 THEN p4ABA(%E4) FI
      FI
    FI
  END p4E92

INTERNAL

  p4F5A PROCEDURE (a1 POBJ) RETURNS (r POBJ)
  LOCAL
    v1 WORD
  ENTRY
    p4CD2
    x6DA6 += 1
    r := NIL
    IF x7B18 = 1 ANDIF x659C = x6594 THEN
      IF x659A = NIL THEN
        IF x659E <= a1 THEN
          p7404(%30)
          RETURN
        FI
      ELSE
        IF a1 <= x659A THEN r := x659A FI
        p7404(%30)
        RETURN
      FI
    FI
    IF x6598 > x6596 THEN
      r := x6594
      DO
        IF r < x6598 THEN
          r := NIL
          EXIT
        FI
        x6DA8 += 1
        IF r^.kind <> %0B ANDIF p6C9A(x7B14, r^.id, 0) = 1 ANDIF r^.kind <> 5 THEN EXIT FI
        r := DEC r
      OD
    FI
    IF r = NIL ANDIF a1 = x6596 THEN
      r, v1 := p4DC0(x7B14)
    FI
    x659A := r
    x659E := a1
    x659C := x6594
    x7B18 := 1
    p7404(%31)
  END p4F5A

GLOBAL

  p507A PROCEDURE RETURNS (r POBJ)
  ENTRY
    r := p4F5A(x6596)
  END p507A

  p5098 PROCEDURE RETURNS (r1 POBJ, r2 BYTE)
  ENTRY
    p4CD2
    r1 := p4F5A(x6598)
    IF r1 <> NIL THEN
      r2 := %63
    ELSE
      r2 := %FF
      IF x6598 = x6596 THEN
        r1 := p4E92(x7B14, 0)
      ELSE
        r1 := p4E92(x7B14, 1)
      FI
      x659A := r1
      x659C := x6594
    FI
  END p5098

  p5118 PROCEDURE (a1 BYTE)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 WORD
  ENTRY
    v1 := x7959
    x7959 := 7
    p69E6(a1, #x6DAA[0])
    p69E6(a1, #x6DD8[0])
    p6A40(a1, PB x6DA6)
    p6A40(a1, PB x6DA0)
    p6A40(a1, PB x6DA2)
    p6A40(a1, PB x6DA4)
    p6A40(a1, PB x6DA8)
    p69E6(a1, #x6DF2[0])
    v2 := 0
    DO
      IF v2 >= %0400 THEN EXIT FI
      v3 := v2 + %40
      IF v3 > %0400 THEN v3 := %0400 + 1 FI
      p6A40(a1, PB v2)
      p69A4(a1, %20)
      DO
        IF v2 >= v3 THEN EXIT FI
        IF x65A0[v2] = %FFFF THEN
          p69A4(a1, %2E)
        ELSE
          p69A4(a1, %2A)
        FI
        v2 += 1
      OD
      p69A4(a1, %0D)
    OD
    x7959 := v1
  END p5118

END hashlook

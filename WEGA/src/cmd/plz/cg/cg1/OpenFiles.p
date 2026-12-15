! OpenFiles.p: /usr/bin/plzcg 0x29ce..0x2d04 (PLZ/SYS), its data 0x60f0..0x618c. !

openfiles MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  x01FC ARRAY [9 PB]
  x03CC BYTE
  x03CD BYTE
  x03CE BYTE
  x03CF BYTE
  x03D0 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]OpenFiles.p%T1.1 11/05/81 11:56:39 - 87wega3.2c.%00'
  y6124 ARRAY [2 BYTE]

GLOBAL
  x6126 PB

INTERNAL
  x6128 BYTE := %20

GLOBAL
  x612A PB
  x612C ARRAY [* BYTE] := '.Z%00'
  x612F ARRAY [* BYTE] := 't.out%00'
  x6135 BYTE
  x6136 ARRAY [* BYTE] := '.L%00'
  x6139 ARRAY [* BYTE] := '.D%00'

INTERNAL

  p29CE PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %3B %0D %20 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p29CE

  p2A08 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %20 9 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p2A08

GLOBAL

  p2A42 PROCEDURE (a1 PB, a2 PB) RETURNS (r1 PB, r2 PB)
  LOCAL
    v1 BYTE
  ENTRY
    DO
      v1 := a1^
      IF p2A08(v1) = 1 ORIF p29CE(v1) = 1 THEN EXIT FI
      a2^ := v1
      a1 := INC a1
      a2 := INC a2
    OD
    a2^ := %20
    r2 := INC a2
    r1 := DEC a1
  END p2A42

  p2AC0 PROCEDURE
  ENTRY
    DO
      IF p2A08(x6126^) <> 1 THEN EXIT FI
      x6126 := INC x6126
    OD
  END p2AC0

INTERNAL

  p2AEE PROCEDURE (a1 BYTE)
  ENTRY
    p2AC0
    x01FC[a1] := x612A
    x6126, x612A := p2A42(x6126, x612A)
  END p2AEE

GLOBAL

  p2B32 PROCEDURE (a1 PB) RETURNS (r BYTE)
  LOCAL
    v1 PB
  ENTRY
    r := 0
    v1 := a1
    DO
      IF v1^ = %20 THEN EXIT FI
      v1 := INC v1
    OD
    v1 := DEC v1
    IF v1^ OR %20 = %7A THEN
      v1 := DEC v1
      IF v1^ = %2E THEN r := 1 FI
    FI
  END p2B32

  p2B98 PROCEDURE (a1 PB, a2 PB)
  LOCAL
    v1 PB
    v2 PB
    v3 BYTE
  ENTRY
    v1 := a1
    DO
      IF v1^ = %20 THEN EXIT FI
      v1 := INC v1
    OD
    v2 := v1
    v1 := DEC v1
    IF v1^ = %5A THEN x6128 := 0 FI
    IF v1^ OR %20 = %7A THEN
      v1 := DEC v1
      IF v1^ = %2E THEN
        x612A := v1
      ELSE
        x612A := v2
      FI
    ELSE
      x612A := v2
    FI
    DO
      IF a2^ = 0 THEN EXIT FI
      v3 := a2^
      IF v3 <> %2E THEN v3 := v3 OR x6128 FI
      x612A^ := v3
      x612A := INC x612A
      a2 := INC a2
    OD
    x612A^ := %20
    x612A := INC x612A
  END p2B98

  p2C62 PROCEDURE
  ENTRY
    DO
      IF x6126^
      CASE %0D %3B THEN
        EXIT
      CASE %20 9 THEN
      CASE %2D THEN
        x6126 := INC x6126
        IF x6126^
        CASE %6F %4F THEN
          x6126 := INC x6126
          p2AEE(5)
        CASE %6C %4C THEN
          x03CC := 1
        CASE %74 %54 THEN
          x03CD := 1
        CASE %73 %53 THEN
          x03CE := 1
        CASE %76 %56 THEN
          x03CF := 1
        CASE %64 %44 THEN
          x03D0 := 1
        ELSE
          p13F6(3)
        FI
      ELSE
        p2AEE(4)
      FI
      x6126 := INC x6126
    OD
  END p2C62

END openfiles

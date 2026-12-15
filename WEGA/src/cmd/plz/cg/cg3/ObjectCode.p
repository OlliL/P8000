! ObjectCode.p: /usr/lib/plzcg3 0x67ec..0x6a52 (PLZ/SYS), its data 0x70c6..0x7128. !

objectcode MODULE

EXTERNAL
  p0B46 PROCEDURE (BYTE)
  p0B92 PROCEDURE (WORD)
  p6782 PROCEDURE
  x03B2 BYTE
  x715C ARRAY [46 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ObjectCode.p%T1.1 11/05/81 12:43:39 - 87wega3.2c.%00'

GLOBAL
  x70FC ARRAY [21 WORD]
  x7126 WORD

GLOBAL

  p67EC PROCEDURE
  ENTRY
    x7126 := 0
  END p67EC

  p67FE PROCEDURE (a1 WORD)
  ENTRY
    IF %14 + 1 = x7126 THEN p6782 FI
    x70FC[x7126] := a1
    x7126 += 1
  END p67FE

INTERNAL

  p683C PROCEDURE (a1 BYTE)
  ENTRY
    p6782
    p0B46(%20)
    p0B46(a1)
  END p683C

  p685E PROCEDURE (a1 WORD, a2 WORD, a3 BYTE, a4 BYTE)
  ENTRY
    IF x03B2 = 1 THEN
      IF a4 = 1 THEN p0B46(%48) FI
      p0B46(%4A)
      p0B46(%25)
      p0B46(a3)
      p0B92(0)
      IF a4 = 1 THEN
        p0B46(%20)
        p0B46(BYTE (a1 + a2))
      ELSE
        p0B46(%21)
        p0B92(a1 + a2)
      FI
    ELSE
      p0B46(%21)
      p0B92(a1 + a2)
    FI
  END p685E

GLOBAL

  p6904 PROCEDURE (a1 WORD, a2 WORD, a3 BYTE)
  ENTRY
    p6782
    IF a3 = 2 THEN
      p685E(a1, a2, a3, 0)
    ELSE
      IF a1 <> 0 THEN
        p0B46(%45)
        p0B92(a1)
      FI
      IF x03B2 = 1 THEN
        p0B46(%25)
        p0B46(a3)
      ELSE
        p0B46(%42)
        p0B46(a3)
        p0B46(%21)
      FI
      p0B92(a2)
    FI
  END p6904

  p6988 PROCEDURE (a1 WORD, a2 WORD, a3 BYTE)
  ENTRY
    p6782
    IF a3 = 2 THEN
      p685E(a1, a2, a3, 1)
    ELSE
      IF x03B2 = 1 THEN p0B46(%48) FI
      p6904(a1, a2, a3)
    FI
  END p6988

  p69DC PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    p6782
    IF a1 <> 0 THEN
      p0B46(%45)
      p0B92(a1)
    FI
    p0B46(%23)
    p0B92(a2)
  END p69DC

  p6A18 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1 = %33 ORIF a1 = %34 THEN
      r := 3
    ELSE
      r := x715C[a1]
    FI
  END p6A18

END objectcode

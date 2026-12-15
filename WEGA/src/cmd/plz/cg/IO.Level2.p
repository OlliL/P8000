! IO.Level2.p: /usr/bin/plzcg 0x08d0..0x0d94 (PLZ/SYS), its data 0x052e..0x0d7c. !

io_level2 MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p069E PROCEDURE (BYTE PB WORD)
  p0882 PROCEDURE (BYTE PB WORD) RETURNS (WORD)
  p08AE PROCEDURE (BYTE PB WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]IO.Level2.p%T1.1 11/05/81 11:40:47 - 87wega3.2c.%00'
  x0562 WORD
  x0564 ARRAY [512 BYTE]
  x0764 WORD
  x0766 WORD
  x0768 ARRAY [512 BYTE]
  x0968 WORD
  x096A ARRAY [512 BYTE]
  x0B6A WORD
  x0B6C WORD
  x0B6E ARRAY [512 BYTE]
  x0D6E WORD

INTERNAL

  p08D0 PROCEDURE (a1 BYTE)
  ENTRY
    IF a1
    CASE 6 THEN
      IF x0B6A <> 0 THEN
        p08AE(6, #x096A[0], x0B6A)
        x0B6A := 0
      FI
      x0B6C := 0
    CASE 5 THEN
      IF x0968 <> 0 THEN
        p08AE(5, #x0768[0], x0968)
        x0968 := 0
      FI
    CASE 8 THEN
      IF x0D6E <> 0 THEN
        p08AE(8, #x0B6E[0], x0D6E)
        x0D6E := 0
      FI
    FI
  END p08D0

GLOBAL

  p095C PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x0764 = x0766 THEN
      x0766 := p0882(4, #x0564[0], %0200)
      x0764 := 0
    FI
    r := x0564[x0764]
    x0764 += 1
  END p095C

  p09AE PROCEDURE RETURNS (w WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1b := p095C
    v1 := p095C
    w := WORD v1 + WORD v1b * %0100
  END p09AE

INTERNAL

  p09E2 PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x0B6A = x0B6C THEN
      x0B6C := p0882(6, #x096A[0], %0200)
      x0B6A := 0
    FI
    r := x096A[x0B6A]
    x0B6A += 1
  END p09E2

  p0A34 PROCEDURE RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1b := p09E2
    v1 := p09E2
    r := WORD v1 + WORD v1b * %0100
  END p0A34

  p0A68 PROCEDURE (a1 BYTE)
  ENTRY
    IF x0B6A = %0200 THEN
      p08AE(6, #x096A[0], %0200)
      x0B6A := 0
    FI
    x096A[x0B6A] := a1
    x0B6A += 1
  END p0A68

  p0AB0 PROCEDURE (a1 WORD)
  ENTRY
    p0A68(BYTE (a1 / %0100))
    p0A68(BYTE a1)
  END p0AB0

  p0AD6 PROCEDURE (a1 PB, a2 WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      p0A68(a1^)
      a2 -= 1
      a1 := INC a1
    OD
  END p0AD6

  p0B0E PROCEDURE (a1 PB, a2 WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      a1^ := p09E2
      a2 += 1
      a1 := INC a1
    OD
  END p0B0E

GLOBAL

  p0B46 PROCEDURE (a1 BYTE)
  ENTRY
    IF x0968 = %0200 THEN
      p08AE(5, #x0768[0], %0200)
      x0968 := 0
    FI
    x0768[x0968] := a1
    x0968 += 1
    x0562 += 1
  END p0B46

  p0B92 PROCEDURE (a1 WORD)
  ENTRY
    p0B46(BYTE (a1 / %0100))
    p0B46(BYTE a1)
  END p0B92

INTERNAL

  p0BB8 PROCEDURE (a1 BYTE)
  ENTRY
    IF x0D6E = %0200 THEN
      p08AE(8, #x0B6E[0], %0200)
      x0D6E := 0
    FI
    x0B6E[x0D6E] := a1
    x0D6E += 1
  END p0BB8

GLOBAL

  p0C00 PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := p095C
    p0B46(r)
  END p0C00

  p0C22 PROCEDURE RETURNS (w WORD)
  ENTRY
    w := p09AE
    p0B92(w)
  END p0C22

  p0C44 PROCEDURE (a1 BYTE)
  ENTRY
    DO
      IF a1 = 0 THEN EXIT FI
      p0B46(p095C)
      a1 -= 1
    OD
  END p0C44

  p0C6A PROCEDURE (a1 PB, a2 BYTE)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      a1^ := p095C
      a1 := INC a1
      a2 -= 1
    OD
  END p0C6A

  p0CA2 PROCEDURE (a1 PB, a2 BYTE)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      p0B46(a1^)
      a1 := INC a1
      a2 -= 1
    OD
  END p0CA2

  p0CDA PROCEDURE RETURNS (r WORD)
  ENTRY
    r := x0562
  END p0CDA

  p0D00 PROCEDURE
  ENTRY
    x0562 := 0
    x0764 := 0
    x0766 := 0
    x0B6A := 0
    x0B6C := 0
    x0968 := 0
    x0D6E := 0
  END p0D00

  p0D36 PROCEDURE (a1 BYTE, a2 BYTE)
  ENTRY
    IF a1 = 8 THEN
      p0BB8(a2)
    ELSE
      p069E(a1, #a2, 1)
    FI
  END p0D36

  p0D68 PROCEDURE (a1 BYTE, a2 BYTE)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      p0D36(a1, %20)
      a2 -= 1
    OD
  END p0D68

END io_level2

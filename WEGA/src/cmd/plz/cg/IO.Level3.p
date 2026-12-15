! IO.Level3.p: /usr/bin/plzcg 0x0d94..0x104a (PLZ/SYS), its data 0x0d7c..0x0db0. !

io_level3 MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p0D36 PROCEDURE (BYTE BYTE)
  p0D68 PROCEDURE (BYTE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]IO.Level3.p%T1.1 11/05/81 11:41:01 - 87wega3.2c.%00'

GLOBAL

  p0D94 PROCEDURE (a1 BYTE, a2 WORD)
  ENTRY
    IF a2 > 9 THEN p0D94(a1, a2 / %0A) FI
    p0D36(a1, BYTE (a2 MOD %0A) + %30)
  END p0D94

  p0DE4 PROCEDURE (a1 BYTE, a2 WORD)
  ENTRY
    IF a2 > %0F THEN p0DE4(a1, a2 / %10) FI
    a2 := a2 AND %0F
    IF a2 < %0A THEN
      p0D36(a1, BYTE a2 + %30)
    ELSE
      p0D36(a1, BYTE (a2 - %0A) + %41)
    FI
  END p0DE4

INTERNAL

  p0E52 PROCEDURE (a1 BYTE, a2 WORD, a3 BYTE)
  ENTRY
    IF a3 <> 0 THEN
      IF a2 > 9 THEN
        p0E52(a1, a2 / %0A, a3 - 1)
      ELSE
        p0D68(a1, a3 - 1)
      FI
      p0D36(a1, BYTE (a2 MOD %0A) + %30)
    FI
  END p0E52

  p0ED6 PROCEDURE (a1 BYTE, a2 WORD, a3 BYTE)
  ENTRY
    IF a3 <> 0 THEN
      IF a2 > %0F THEN
        p0ED6(a1, a2 / %10, a3 - 1)
      ELSE
        p0D68(a1, a3 - 1)
      FI
      a2 := a2 AND %0F
      IF a2 < %0A THEN
        p0D36(a1, BYTE a2 + %30)
      ELSE
        p0D36(a1, BYTE (a2 - %0A) + %41)
      FI
    FI
  END p0ED6

GLOBAL

  p0F78 PROCEDURE (a1 BYTE, a2 PB)
  ENTRY
    DO
      IF a2^ = 0 THEN EXIT FI
      p0D36(a1, a2^)
      a2 := INC a2
    OD
  END p0F78

INTERNAL

  p0FB2 PROCEDURE (a1 BYTE, a2 WORD, a3 BYTE)
  ENTRY
    IF a3 > 1 THEN p0FB2(a1, a2 / %0100, a3 - 1) FI
    p0DE4(a1, WORD (BYTE a2 / %10))
    p0DE4(a1, WORD (BYTE a2 AND %0F))
  END p0FB2

  p102A PROCEDURE (a1 BYTE, a2 WORD)
  ENTRY
    p0FB2(a1, a2, 2)
  END p102A

END io_level3

! P.INOUTZ.p: /usr/bin/plzsys 0x589c..0x59a2 (PLZ/SYS), its data 0x7150..0x7184. !

inoutz MODULE

TYPE
  PB ^BYTE

EXTERNAL
  x6E3A WORD
  x6E3C WORD
  x6ED6 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.INOUTZ.p%T1.1 11/05/81 10:37:51 - 87wega3.2c.%00'

GLOBAL

  p589C PROCEDURE (a1 PB, a2 BYTE) RETURNS (r PB)
  LOCAL
    v1 BYTE
  ENTRY
    r := a1
    v1 := 1
    DO
      IF v1 > a2 THEN EXIT FI
      r^ := %2A
      r := INC r
      v1 += 1
    OD
  END p589C

  p58E8 PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    a1 := a1 AND %7FFF
    IF a2 = x6ED6 THEN
      IF x6E3A > a1 THEN x6E3A := a1 FI
    ELSE
      IF x6ED6 - 1 = a2 ANDIF x6E3C > a1 THEN x6E3C := a1 FI
    FI
  END p58E8

  p5946 PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    a1 := a1 AND %7FFF
    IF a2 = x6ED6 THEN
      IF a1 = x6E3A THEN x6E3A := %FFFF FI
    ELSE
      IF x6ED6 - 1 = a2 ANDIF a1 = x6E3C THEN x6E3C := %FFFF FI
    FI
  END p5946

END inoutz

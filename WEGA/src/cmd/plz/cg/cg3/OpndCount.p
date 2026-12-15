! OpndCount.p: /usr/lib/plzcg3 0x6a52..0x6dd2 (PLZ/SYS), its data 0x7128..0x7224. !

opndcount MODULE

TYPE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p432C PROCEDURE (PINST) RETURNS (BYTE)
  p4384 PROCEDURE (PINST) RETURNS (PINST)
  p43DC PROCEDURE (PINST BYTE) RETURNS (POPND)
  p447E PROCEDURE (PINST BYTE)
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  x03B3 BYTE
  x03B4 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]OpndCount.p%T1.1 11/05/81 12:43:50 - 87wega3.2c.%00'

GLOBAL
  x715C ARRAY [46 BYTE] := [2 2 2 1 1 1 2 2 2 2 1 2 2 2 2 2 2 2 2 3 2 1 0 2 2 2 2 1 2 2 2 2 2 2 3 2 1 2 4 4 2 1 2 3 4
      1]

INTERNAL
  x718A ARRAY [54 BYTE] := [3 3 2 1 1 1 3 5 2 3 1 2 7 8 3 3 4 3 2 6 3 1 %0A 3 %14 3 3 9 5 5 5 5 %14 %0B 6 3 1 3 %0F 0
      0 0 8 %0E %0F 0 0 0 0 0 0 0 6 0]

INTERNAL

  p6A52 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a2
    CASE 1 %0B %0C THEN
    CASE 2 3 THEN
      a1 := 0
    CASE 4 5 9 THEN
      a1 := x03B3
    CASE 6 %0D THEN
      a1 := x03B4
    CASE 7 THEN
      a1 := 3
    ELSE
      p13F6(%8C)
    FI
    IF a1
    CASE 0 THEN
      r := 0
    CASE 1 THEN
      r := 2
    CASE 3 THEN
      r := 2
    CASE 7 THEN
      r := 4
    FI
  END p6A52

GLOBAL

  p6AE8 PROCEDURE (a1 PINST)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 POPND
    v3 POPND
  ENTRY
    DO
      IF a1 = NIL THEN EXIT FI
      IF p4302(a1) = %33 THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        v1b := p6A52(p432C(a1), p465E(PADRO v2)) + 4 + p6A52(p432C(a1), p465E(PADRO v3))
        p447E(a1, v1b)
        a1 := p4384(a1)
        EXIT
      FI
      v1 := p4302(a1)
      IF x718A[p4302(a1)]
      CASE 0 THEN
        v1b := 0
      CASE 1 2 %14 THEN
        v2 := p43DC(a1, 1)
        v1b := p6A52(p432C(a1), p465E(PADRO v2)) + 2
      CASE 3 7 THEN
        v3 := p43DC(a1, 2)
        v1b := p6A52(p432C(a1), p465E(PADRO v3)) + 2
      CASE 4 8 9 %0A THEN
        v1b := 2
      CASE 5 THEN
        v2 := p43DC(a1, 1)
        v1b := p6A52(p432C(a1), p465E(PADRO v2)) + 4
      CASE 6 THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        v1b := p6A52(p432C(a1), p465E(PADRO v2)) + 4 + p6A52(p432C(a1), p465E(PADRO v3))
      CASE %0B THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        v1b := p6A52(p432C(a1), p465E(PADRO v2)) + 2 + p6A52(p432C(a1), p465E(PADRO v3))
      CASE %0E %0F THEN
        v1b := 4
      ELSE
        p13F6(%90)
      FI
      p447E(a1, v1b)
      a1 := p4384(a1)
    OD
  END p6AE8

END opndcount

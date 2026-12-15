! Format.p: /usr/lib/plzcg3 0x40c8..0x4302 (PLZ/SYS), its data 0x6548..0x6586. !

format MODULE

TYPE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  p11CE PROCEDURE (WORD BYTE) RETURNS (PREGO)
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p432C PROCEDURE (PINST) RETURNS (BYTE)
  p4384 PROCEDURE (PINST) RETURNS (PINST)
  p43DC PROCEDURE (PINST BYTE) RETURNS (POPND)
  p58FE PROCEDURE (BYTE BYTE BYTE WORD PREGO PADRO POPND POPND)
  p5D0A PROCEDURE (BYTE BYTE BYTE WORD PADRO PREGO PADRO POPND)
  p61BE PROCEDURE (BYTE BYTE BYTE WORD PREGO PREGO PREGO POPND)
  p6692 PROCEDURE (BYTE BYTE) RETURNS (BYTE WORD)
  p6782 PROCEDURE
  p67EC PROCEDURE
  p6A18 PROCEDURE (BYTE) RETURNS (BYTE)
  x03B5 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Format.p%T1.1 11/05/81 12:41:44 - 87wega3.2c.%00'

GLOBAL

  p40C8 PROCEDURE (a1 PINST)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v2b BYTE
    v3 POPND
    v4 POPND
    v5 POPND
    v6 POPND
    v7 WORD
  ENTRY
    p67EC
    DO
      IF a1 = NIL THEN EXIT FI
      v1 := p4302(a1)
      IF v1
      CASE %29 %28 %2D THEN
        a1 := p4384(a1)
      ELSE
        v1b := p432C(a1)
        v2b, v7 := p6692(v1b, v1)
        v2 := p6A18(v1)
        IF v2 > 0 THEN v3 := p43DC(a1, 1) FI
        IF v2 > 1 THEN v4 := p43DC(a1, 2) FI
        IF v2 > 2 THEN v5 := p43DC(a1, 3) FI
        IF v2 > 3 THEN v6 := p43DC(a1, 4) FI
        IF v2b <= %0C THEN
          p58FE(v1, v2b, v1b, v7, PREGO v3, PADRO v4, v5, v6)
        ELSE
          IF v2b <= %18 ORIF v2b = %1D THEN
            p5D0A(v1, v2b, v1b, v7, PADRO v3, PREGO v4, PADRO v5, v6)
          ELSE
            p61BE(v1, v2b, v1b, v7, PREGO v3, PREGO v4, PREGO v5, v6)
          FI
        FI
        a1 := p4384(a1)
      FI
    OD
    p6782
  END p40C8

  p4252 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r PINST)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    v1 := WORD p6A18(a1) * 2 + %0A
    r := PINST p11CE(v1, x03B5)
    r^.op := a1
    r^.b1 := a2
    r^.b2 := 0
    r^.next := NIL
    r^.prev := NIL
    v2 := 0
    DO
      IF p6A18(a1) = v2 THEN EXIT FI
      r^.opnds[v2] := NIL
      v2 += 1
    OD
  END p4252

END format

! CreateInst.p: /usr/lib/plzcg3 0x3462..0x396c (PLZ/SYS), its data 0x6194..0x61ca. !

createinst MODULE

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
  p4252 PROCEDURE (BYTE BYTE) RETURNS (PINST)
  p44F6 PROCEDURE (PINST BYTE POPND)
  p453E PROCEDURE (BYTE) RETURNS (PREGO)
  p4564 PROCEDURE (BYTE) RETURNS (PREGO)
  p4A36 PROCEDURE (PREGO BYTE)
  p4B12 PROCEDURE (PADRO BYTE WORD)
  p4B8E PROCEDURE (PADRO BYTE WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]CreateInst.p%T1.1 11/05/81 12:41:01 - 87wega3.2c.%00'

GLOBAL

  p3462 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(1)
    p4B8E(PADRO v2, 1, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p3462

  p34D6 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 BYTE) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(3)
    p4A36(v2, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p34D6

  p3548 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(%0A)
    p4B8E(PADRO v2, 1, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p3548

INTERNAL

  p35BC PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(4)
    p4B12(PADRO v2, 6, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p35BC

GLOBAL

  p3630 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(4)
    p4B12(PADRO v2, 2, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p3630

  p36A4 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 BYTE, a5 BYTE, a6 WORD) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
    v3 PREGO
    v4 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(3)
    p4A36(v2, a4)
    v3 := p453E(a5)
    v4 := p4564(%0C)
    p4B8E(PADRO v4, 1, a6)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
    p44F6(r, 3, POPND v3)
    p44F6(r, 4, POPND v4)
  END p36A4

INTERNAL

  p3764 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD, a5 BYTE) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(5)
    p4A36(v2, a5)
    p4B12(PADRO v2, 6, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p3764

GLOBAL

  p37E6 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD, a5 BYTE) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p453E(a3)
    v2 := p4564(5)
    p4A36(v2, a5)
    p4B12(PADRO v2, 2, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p37E6

  p3868 PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD, a4 BYTE) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p4564(%0C)
    p4B8E(PADRO v1, 1, a3)
    v2 := p4564(3)
    p4A36(v2, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p3868

  p38E8 PROCEDURE (a1 BYTE, a2 BYTE, a3 WORD, a4 WORD) RETURNS (r PINST)
  LOCAL
    v1 PREGO
    v2 PREGO
  ENTRY
    r := p4252(a1, a2)
    v1 := p4564(%0C)
    p4B8E(PADRO v1, 1, a3)
    v2 := p4564(%0A)
    p4B8E(PADRO v2, 1, a4)
    p44F6(r, 1, POPND v1)
    p44F6(r, 2, POPND v2)
  END p38E8

END createinst

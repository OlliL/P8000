! PeepOptim.p: /usr/lib/plzcg3 0x6dd2..0x731e (PLZ/SYS), its data 0x7224..0x727e. !

peepoptim MODULE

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
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p432C PROCEDURE (PINST) RETURNS (BYTE)
  p4384 PROCEDURE (PINST) RETURNS (PINST)
  p43DC PROCEDURE (PINST BYTE) RETURNS (POPND)
  p447E PROCEDURE (PINST BYTE)
  p44F6 PROCEDURE (PINST BYTE POPND)
  p453E PROCEDURE (BYTE) RETURNS (PREGO)
  p4564 PROCEDURE (BYTE) RETURNS (PREGO)
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  p4688 PROCEDURE (PREGO) RETURNS (BYTE)
  p496E PROCEDURE (PADRO) RETURNS (WORD)
  p4B8E PROCEDURE (PADRO BYTE WORD)
  p4CC6 PROCEDURE (PINST PINST)
  p4D46 PROCEDURE (PINST) RETURNS (PINST)
  p4D92 PROCEDURE (PINST PINST)
  p7518 PROCEDURE (POPND POPND) RETURNS (BYTE)
  p75B8 PROCEDURE (POPND) RETURNS (BYTE)
  p7642 PROCEDURE (POPND) RETURNS (BYTE)
  p76D2 PROCEDURE (POPND) RETURNS (BYTE)
  p7762 PROCEDURE (POPND BYTE) RETURNS (BYTE)
  p7816 PROCEDURE (POPND) RETURNS (BYTE)
  x03B2 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]PeepOptim.p%T1.1 11/05/81 12:44:02 - 87wega3.2c.%00'

INTERNAL

  p6DD2 PROCEDURE (a1 POPND, a2 BYTE) RETURNS (r PINST)
  LOCAL
    v1 PINST
    v2 PREGO
  ENTRY
    IF a2
    CASE 1 3 THEN
      r := p4252(%25, a2)
    CASE 7 THEN
      r := p4252(%25, 3)
    FI
    p447E(r, 2)
    p44F6(r, 1, a1)
    p44F6(r, 2, a1)
    IF a2 = 7 THEN
      v1 := p4252(%25, 3)
      p447E(v1, 2)
      v2 := p453E(p4688(PREGO a1) + 1)
      p44F6(v1, 1, POPND v2)
      p44F6(v1, 2, POPND v2)
      p4D92(r, v1)
    FI
  END p6DD2

  p6EB8 PROCEDURE (a1 POPND, a2 POPND) RETURNS (r PINST)
  ENTRY
    r := p4252(%12, 3)
    p447E(r, 2)
    p44F6(r, 1, a1)
    p44F6(r, 2, a2)
  END p6EB8

  p6F0A PROCEDURE (a1 POPND, a2 POPND, a3 BYTE) RETURNS (r PINST)
  ENTRY
    r := p4252(%0B, a3)
    p447E(r, 2)
    p44F6(r, 1, a1)
    p44F6(r, 2, a2)
  END p6F0A

  p6F5E PROCEDURE (a1 POPND, a2 POPND, a3 BYTE) RETURNS (r PINST)
  ENTRY
    r := p4252(8, a3)
    p447E(r, 2)
    p44F6(r, 1, a1)
    p44F6(r, 2, a2)
  END p6F5E

  p6FB2 PROCEDURE (a1 PADRO, a2 BYTE)
  LOCAL
    v1 WORD
  ENTRY
    v1 := p496E(a1)
    IF a2
    CASE 1 THEN
      v1 := -(v1 OR %FF00)
    CASE 3 THEN
      v1 := -v1
    FI
    p4B8E(a1, 1, v1)
  END p6FB2

GLOBAL

  p701E PROCEDURE (a1 PINST)
  LOCAL
    v1 PINST
    v2 POPND
    v3 POPND
    v4 PREGO
    v5 PREGO
    v6 BYTE
  ENTRY
    DO
      IF a1 = NIL THEN EXIT FI
      v1 := NIL
      IF p4302(a1)
      CASE %0E THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        IF p465E(PADRO v2) = 2 THEN
          IF p75B8(v3) = 1 THEN
            v1 := p6DD2(v2, p432C(a1))
          ELSE
            IF p7642(v3) = 1 ANDIF p432C(a1) = 3 THEN v1 := p6EB8(v2, v3) FI
          FI
        FI
      CASE 0 THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        IF p75B8(v3) = 1 THEN
          a1 := p4D46(a1)
        ELSE
          v6 := p432C(a1)
          IF v6 = 1 ORIF v6 = 3 THEN
            IF p76D2(v3) = 1 THEN
              v1 := p6F0A(v2, v3, v6)
            ELSE
              IF p7762(v3, v6) = 1 THEN
                p6FB2(PADRO v3, v6)
                v1 := p6F5E(v2, v3, v6)
              FI
            FI
          FI
        FI
      CASE %23 THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        IF p75B8(v3) = 1 THEN
          a1 := p4D46(a1)
        ELSE
          v6 := p432C(a1)
          IF v6 = 1 ORIF v6 = 3 THEN
            IF p76D2(v3) = 1 THEN
              v1 := p6F5E(v2, v3, v6)
            ELSE
              IF p7762(v3, v6) = 1 THEN
                p6FB2(PADRO v3, v6)
                v1 := p6F0A(v2, v3, v6)
              FI
            FI
          FI
        FI
      CASE %0F THEN
        v2 := p43DC(a1, 1)
        v3 := p43DC(a1, 2)
        IF p7518(v2, v3) = 1 ANDIF p7816(v3) = 1 THEN
          v5 := p4564(1)
          p4B8E(PADRO v5, 1, p496E(PADRO v3))
          IF x03B2 = 1 THEN
            v4 := p453E(p4688(PREGO v2) + 1)
          ELSE
            v4 := PREGO v2
          FI
          v1 := p6F0A(POPND v4, POPND v5, 3)
        FI
      FI
      IF v1 <> NIL THEN p4CC6(a1, v1) FI
      a1 := p4384(a1)
    OD
  END p701E

END peepoptim

! Pred.p: /usr/lib/plzcg3 0x7518..0x7898 (PLZ/SYS), its data 0x72d0..0x7330. !

pred MODULE

TYPE
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE b1 BYTE b2 BYTE]

EXTERNAL
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  p4688 PROCEDURE (PREGO) RETURNS (BYTE)
  p470C PROCEDURE (PRXO) RETURNS (BYTE)
  p4778 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p48C4 PROCEDURE (PADRO) RETURNS (BYTE WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Pred.p%T1.1 11/05/81 12:44:23 - 87wega3.2c.%00'

GLOBAL

  p7518 PROCEDURE (a1 POPND, a2 POPND) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    r := 0
    IF p465E(PADRO a1)
    CASE 2 3 5 %0D THEN
      v1 := p4688(PREGO a1)
    CASE 6 THEN
      v1 := p470C(PRXO a1)
    ELSE
      RETURN
    FI
    IF p465E(PADRO a2)
    CASE 2 3 5 %0D THEN
      v1b := p4688(PREGO a2)
    CASE 6 THEN
      v1b := p470C(PRXO a2)
    ELSE
      RETURN
    FI
    IF v1 = v1b THEN r := 1 FI
  END p7518

  p75B8 PROCEDURE (a1 POPND) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
  ENTRY
    r := 0
    IF p465E(PADRO a1) = 1 THEN
      v1, v2 := p4778(PADRO a1)
      IF v1 = 0 ORIF v1 = 4 THEN
        v1b, v3 := p48C4(PADRO a1)
        IF v1b = 0 ORIF v1b = 1 THEN
          IF v2 + v3 = 0 THEN
            r := 1
          ELSE
            r := 0
          FI
        FI
      FI
    FI
  END p75B8

  p7642 PROCEDURE (a1 POPND) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
  ENTRY
    r := 0
    IF p465E(PADRO a1) = 1 THEN
      v1, v2 := p4778(PADRO a1)
      v1b, v3 := p48C4(PADRO a1)
      IF (v1 = 0 ORIF v1 = 4) ANDIF v1b = 1 ANDIF v3 + v2 >= 0 ANDIF v3 + v2 < %10 THEN r := 1 FI
    FI
  END p7642

  p76D2 PROCEDURE (a1 POPND) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
  ENTRY
    r := 0
    IF p465E(PADRO a1) = 1 THEN
      v1, v2 := p4778(PADRO a1)
      v1b, v3 := p48C4(PADRO a1)
      IF (v1 = 0 ORIF v1 = 4) ANDIF v1b = 1 ANDIF v3 + v2 > 0 ANDIF v3 + v2 <= %10 THEN r := 1 FI
    FI
  END p76D2

  p7762 PROCEDURE (a1 POPND, a2 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
  ENTRY
    IF p465E(PADRO a1) = 1 THEN
      v1, v2 := p4778(PADRO a1)
      v1b, v3 := p48C4(PADRO a1)
      IF v1 = 0 ANDIF v1b = 1 THEN
        IF a2
        CASE 1 THEN
          v3 := -(v3 OR %FF00)
        CASE 3 THEN
          v3 := -v3
        CASE 7 THEN
          RETURN
        FI
        IF v3 > 0 ANDIF v3 <= %10 THEN
          r := 1
          RETURN
        FI
      FI
    FI
    r := 0
  END p7762

  p7816 PROCEDURE (a1 POPND) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
  ENTRY
    r := 0
    v1, v2 := p4778(PADRO a1)
    v1b, v3 := p48C4(PADRO a1)
    IF (v1 = 0 ORIF v1 = 4) ANDIF v1b = 1 ANDIF v3 + v2 > 0 ANDIF v3 + v2 <= %10 THEN r := 1 FI
  END p7816

END pred

! RegNote.p: /usr/lib/plzcg2 0xe6c2..0xeb92 (PLZ/SYS), its data 0x9d8a..0x9e60. !

regnote MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PRN ^RN
  RN RECORD [w0 WORD b2 BYTE w4 WORD next PRN]

EXTERNAL
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B88 PROCEDURE (PDESC) RETURNS (BYTE)
  p5BBC PROCEDURE (PDESC) RETURNS (WORD)
  p5C06 PROCEDURE (PDESC) RETURNS (WORD)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5CB6 PROCEDURE (PDESC) RETURNS (WORD)
  p5D0E PROCEDURE (PDESC) RETURNS (BYTE)
  pE19A PROCEDURE
  pE49C PROCEDURE (WORD)
  pE4D2 PROCEDURE (WORD)
  pE5D2 PROCEDURE (WORD WORD) RETURNS (BYTE)
  x03BA WORD
  x03BC WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]RegNote.p%T1.1 11/05/81 12:18:29 - 87wega3.2c.%00'
  x9DBC ARRAY [16 RN]

GLOBAL
  x9E3C RN

INTERNAL
  x9E44 RN
  x9E4C RN

GLOBAL

  pE6C2 PROCEDURE
  LOCAL
    v1 BYTE
  ENTRY
    pE19A
    x9E3C.next := NIL
    x9E44.next := #x9E3C
    x9E4C.next := #x9DBC[0]
    v1 := 0
    DO
      IF v1 = %0F THEN EXIT FI
      x9DBC[v1].next := #x9DBC[v1 + 1]
      v1 += 1
    OD
    x9DBC[%0F].next := NIL
  END pE6C2

INTERNAL

  pE72C PROCEDURE
  LOCAL
    v1 PRN
  ENTRY
    IF x9E4C.next = NIL THEN
      v1 := x9E3C.next
      x9E3C.next := v1^.next
      IF x9E3C.next = NIL THEN x9E44.next := #x9E3C FI
      v1^.next := x9E4C.next
      x9E4C.next := v1
    FI
  END pE72C

  pE782 PROCEDURE (a1 WORD, a2 BYTE, a3 WORD)
  LOCAL
    v1 PRN
  ENTRY
    v1 := x9E4C.next
    x9E4C.next := v1^.next
    x9E44.next^.next := v1
    x9E44.next := v1
    v1^.next := NIL
    v1^.w0 := a1
    v1^.b2 := a2
    v1^.w4 := a3
  END pE782

  pE7F0 PROCEDURE (a1 PRN, a2 PRN)
  ENTRY
    a2^.next := a1^.next
    IF a2^.next = NIL THEN x9E44.next := a2 FI
    a1^.next := x9E4C.next
    x9E4C.next := a1
  END pE7F0

  pE842 PROCEDURE (a1 WORD, a2 WORD)
  LOCAL
    v1 PRN
  ENTRY
    v1 := x9E3C.next
    DO
      IF v1 = NIL THEN EXIT FI
      IF v1^.w0 = a2 THEN
        IF x9E4C.next = NIL THEN EXIT FI
        pE782(a1, v1^.b2, v1^.w4)
      FI
      v1 := v1^.next
    OD
  END pE842

  pE8B6 PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  ENTRY
    IF p5AEE(a1) = 2 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pE8B6

GLOBAL

  pE8E6 PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    u1 ARRAY [4 BYTE]
    v4 WORD
  ENTRY
    r := 0
    IF p5AEE(a1)
    CASE 4 THEN
      v1 := p5B88(a1)
      v1b := p5D0E(a1)
      IF (v1 = 2 ORIF v1 = 3) ANDIF v1b = 0 THEN r := 1 FI
    CASE 5 THEN
      v1 := p5B88(a1)
      v1b := p5D0E(a1)
      v4 := p5CB6(a1)
      IF v1 = 4 ANDIF v1b = 0 ANDIF v4 = x03BC THEN r := 1 FI
    CASE 6 THEN
      v1 := p5B88(a1)
      v1b := p5D0E(a1)
      v4 := p5C06(a1)
      IF v1 = 4 ANDIF v1b = 0 ANDIF v4 = x03BA THEN r := 1 FI
    FI
  END pE8E6

  pE9DA PROCEDURE
  ENTRY
    pE6C2
  END pE9DA

  pE9EA PROCEDURE (a1 WORD, a2 PDESC)
  ENTRY
    IF pE8E6(a2) = 1 THEN
      pE72C
      pE782(a1, p5B88(a2), p5BBC(a2))
      pE49C(a1)
    ELSE
      IF pE8B6(a2) = 1 THEN
        pE842(a1, p5C5E(a2))
        pE49C(a1)
        pE49C(p5C5E(a2))
      FI
    FI
  END pE9EA

  pEA72 PROCEDURE (a1 WORD)
  LOCAL
    v1 PRN
    v2 PRN
  ENTRY
    v1 := x9E3C.next
    v2 := #x9E3C
    DO
      IF v1 = NIL THEN EXIT FI
      IF pE5D2(v1^.w0, a1) = 1 THEN
        pE7F0(v1, v2)
        v1 := v2
      FI
      v2 := v1
      v1 := v1^.next
    OD
    pE4D2(a1)
  END pEA72

  pEAEA PROCEDURE (a1 PDESC)
  LOCAL
    v1 PRN
    v2 PRN
  ENTRY
    IF pE8E6(a1) = 0 THEN
      pE9DA
    ELSE
      v1 := x9E3C.next
      v2 := #x9E3C
      pE19A
      DO
        IF v1 = NIL THEN EXIT FI
        IF p5B88(a1) = v1^.b2 ANDIF p5BBC(a1) = v1^.w4 THEN
          pE7F0(v1, v2)
          v1 := v2
        ELSE
          pE49C(v1^.w0)
        FI
        v2 := v1
        v1 := v1^.next
      OD
    FI
  END pEAEA

END regnote

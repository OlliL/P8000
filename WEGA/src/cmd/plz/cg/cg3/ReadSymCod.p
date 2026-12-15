! ReadSymCod.p: /usr/lib/plzcg3 0x7898..0x7d7a (PLZ/SYS), its data 0x7330..0x73c6. !

readsymcod MODULE

TYPE
  PAIR RECORD [val WORD adr WORD]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE b1 BYTE b2 BYTE]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]
  PPAIR ^PAIR
  PTRIP ^TRIP
  TRIP RECORD [w0 WORD w2 WORD w4 WORD]
  PBW ^BW
  BW RECORD [b0 BYTE w2 WORD]

EXTERNAL
  p09E2 PROCEDURE RETURNS (BYTE)
  p0A34 PROCEDURE RETURNS (WORD)
  p13F6 PROCEDURE (BYTE)
  p4252 PROCEDURE (BYTE BYTE) RETURNS (PINST)
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p432C PROCEDURE (PINST) RETURNS (BYTE)
  p44F6 PROCEDURE (PINST BYTE POPND)
  p453E PROCEDURE (BYTE) RETURNS (PREGO)
  p4564 PROCEDURE (BYTE) RETURNS (PREGO)
  p496E PROCEDURE (PADRO) RETURNS (WORD)
  p4A10 PROCEDURE (PREGO BYTE)
  p4A36 PROCEDURE (PREGO BYTE)
  p4AB0 PROCEDURE (PRXO BYTE)
  p4B12 PROCEDURE (PADRO BYTE WORD)
  p4B8E PROCEDURE (PADRO BYTE WORD)
  p4C6E PROCEDURE (BYTE WORD) RETURNS (PREGO)
  p4C9E PROCEDURE (PBW) RETURNS (PBW)
  p4D92 PROCEDURE (PINST PINST)
  p6A18 PROCEDURE (BYTE) RETURNS (BYTE)
  p6AE8 PROCEDURE (PINST)
  x03B2 BYTE
  x03DC ARRAY [256 BYTE]
  x72B6 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ReadSymCod.p%T1.1 11/05/81 12:44:34 - 87wega3.2c.%00'

INTERNAL

  p7898 PROCEDURE (a1 BYTE) RETURNS (r PREGO)
  LOCAL
    u1 WORD
    v2 BYTE
    v2b BYTE
    v3 WORD
    v4 WORD
    v5 BYTE
  ENTRY
    v5 := p09E2
    IF v5 = 2 THEN
      r := p453E(p09E2)
    ELSE
      r := p4564(v5)
    FI
    IF v5
    CASE 6 7 THEN
      p4AB0(PRXO r, p09E2)
    FI
    IF v5
    CASE 3 5 7 THEN
      p4A36(r, p09E2)
    FI
    IF v5
    CASE 1 %0C 4 5 6 9 THEN
      v2 := p09E2
      IF v2 <> 0 THEN
        v3 := p0A34
      ELSE
        v3 := 0
      FI
      v2b := p09E2
      IF v2b <> 0 THEN
        v4 := p0A34
      ELSE
        v4 := 0
      FI
      p4B12(PADRO r, v2, v3)
      p4B8E(PADRO r, v2b, v4)
    FI
    IF v5 = 1 THEN
      IF a1
      CASE %0B 8 %13 %22 THEN
        p4A10(r, %0B)
      CASE %12 THEN
        p4A10(r, %0B)
      FI
    FI
    IF v5 = 5 ANDIF x03B2 = 1 ANDIF (v2 = 0 ORIF v2 = 4) ANDIF v3 + v4 < %0100 THEN p4A10(r, %0D) FI
  END p7898

  p7A20 PROCEDURE (a1 PINST, a2 BYTE)
  LOCAL
    v1 PREGO
    u1 BYTE
    v2b BYTE
    v3 BYTE
  ENTRY
    v3 := p4302(a1)
    v2b := 1
    DO
      IF p6A18(v3) < v2b THEN EXIT FI
      v1 := p7898(v3)
      p44F6(a1, v2b, POPND v1)
      v2b += 1
    OD
    p6AE8(a1)
  END p7A20

  p7A7C PROCEDURE (a1 PBW, a2 WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      a1^.b0 := p09E2
      a1^.w2 := p0A34
      a1 := INC a1
      a2 -= 1
    OD
  END p7A7C

  p7AC4 PROCEDURE (a1 PPAIR, a2 WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      a1^.val := p0A34
      a1^.adr := p0A34
      a1 := INC a1
      a2 -= 1
    OD
  END p7AC4

  p7B0C PROCEDURE (a1 PTRIP, a2 WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      a1^.w0 := p0A34
      a1^.w2 := p0A34
      a1^.w4 := p0A34
      a1 := INC a1
      a2 -= 1
    OD
  END p7B0C

  p7B64 PROCEDURE (a1 PINST)
  LOCAL
    u1 WORD
    v2 WORD
    v3 PREGO
    v4 PREGO
  ENTRY
    v3 := p7898(p4302(a1))
    p44F6(a1, 1, POPND v3)
    v2 := p496E(PADRO v3)
    IF p432C(a1)
    CASE 1 THEN
      v4 := p4C6E(1, v2)
      p7A7C(p4C9E(PBW v4), v2)
    CASE 3 THEN
      v4 := p4C6E(3, v2)
      p7AC4(PPAIR p4C9E(PBW v4), v2)
    CASE 7 THEN
      v4 := p4C6E(7, v2)
      p7B0C(PTRIP p4C9E(PBW v4), v2)
    FI
    p44F6(a1, 2, POPND v4)
  END p7B64

GLOBAL

  p7C3A PROCEDURE RETURNS (r PINST)
  LOCAL
    v1 BYTE
    u1 BYTE
    v2 BYTE
    v3 PREGO
    v4 PINST
    v5 PINST
  ENTRY
    r := NIL
    IF p09E2
    CASE %FD THEN
      RETURN
    CASE %FF THEN
    ELSE
      p13F6(%8D)
    FI
    DO
      v1 := p09E2
      v2 := p09E2
      IF x72B6 > %FF THEN p13F6(%FF) FI
      IF v1 = %33 ANDIF x03DC[x72B6] = 0 THEN
        v3 := p7898(v1)
        v3 := p7898(v1)
        v3 := p7898(v1)
        IF p09E2 <> %FF THEN p13F6(%8E) FI
      ELSE
        v5 := p4252(v1, v2)
        IF v1 = %28 THEN
          p7B64(v5)
        ELSE
          p7A20(v5, v2)
        FI
        IF r = NIL THEN
          r := v5
        ELSE
          p4D92(v4, v5)
        FI
        v4 := v5
        IF p09E2
        CASE %FD THEN
          p13F6(%8F)
        CASE %FC THEN
          EXIT
        CASE %FF THEN
        ELSE
          p13F6(%8E)
        FI
      FI
    OD
  END p7C3A

END readsymcod

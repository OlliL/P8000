! Fixups.p: /usr/lib/plzcg3 0x396c..0x40c8 (PLZ/SYS), its data 0x61ca..0x6548. !

fixups MODULE

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]
  LABT RECORD [w0 WORD w2 WORD w4 WORD]
  FIXT RECORD [w0 WORD w2 WORD b4 BYTE w6 WORD w8 PINST]
  PPTAB ^PTAB

EXTERNAL
  p0D36 PROCEDURE (BYTE BYTE)
  p0D94 PROCEDURE (BYTE WORD)
  p0F78 PROCEDURE (BYTE PB)
  p13F6 PROCEDURE (BYTE)
  p2A4E PROCEDURE (PINST)
  p2AB6 PROCEDURE (PINST WORD)
  p4252 PROCEDURE (BYTE BYTE) RETURNS (PINST)
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p4358 PROCEDURE (PINST) RETURNS (BYTE)
  p4384 PROCEDURE (PINST) RETURNS (PINST)
  p43DC PROCEDURE (PINST BYTE) RETURNS (POPND)
  p447E PROCEDURE (PINST BYTE)
  p44F6 PROCEDURE (PINST BYTE POPND)
  p4564 PROCEDURE (BYTE) RETURNS (PREGO)
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  p4778 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p48C4 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p4B12 PROCEDURE (PADRO BYTE WORD)
  p4B8E PROCEDURE (PADRO BYTE WORD)
  p4CC6 PROCEDURE (PINST PINST)
  x03B6 BYTE
  x0EBA PPTAB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Fixups.p%T1.1 11/05/81 12:41:25 - 87wega3.2c.%00'
  x61FC ARRAY [51 LABT]
  x632E ARRAY [51 FIXT]
  x652C WORD
  x652E WORD

GLOBAL

  p396C PROCEDURE
  ENTRY
    x652C := 1
    x652E := 1
    x632E[0].w6 := 0
  END p396C

INTERNAL

  p398A PROCEDURE (a1 WORD, a2 WORD)
  ENTRY
    IF x652C > %32 THEN p13F6(%5A) FI
    x61FC[x652C].w0 := a1
    x61FC[x652C].w2 := a2
    x61FC[x652C].w4 := x652E - 1
    x652C += 1
  END p398A

  p39EC PROCEDURE (a1 WORD, a2 WORD, a3 PINST)
  ENTRY
    IF x652E > %32 THEN p13F6(%5B) FI
    x632E[x652E].w0 := a1
    x632E[x652E].w2 := a2
    x632E[x652E].b4 := 0
    x632E[x652E].w6 := 0
    x632E[x652E].w8 := a3
    x652E += 1
  END p39EC

  p3A6A PROCEDURE (a1 WORD) RETURNS (r WORD)
  ENTRY
    r := 1
    DO
      IF r = x652C THEN p13F6(%5C) FI
      IF x61FC[r].w2 = a1 THEN EXIT FI
      r += 1
    OD
  END p3A6A

  p3ABA PROCEDURE
  LOCAL
    v1 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 = x652E THEN EXIT FI
      x632E[v1].w2 := p3A6A(x632E[v1].w2)
      v1 += 1
    OD
  END p3ABA

  p3B02 PROCEDURE RETURNS (r WORD)
  ENTRY
    IF x652C > 1 THEN
      r := x61FC[x652C - 1].w2
    ELSE
      r := 0
    FI
  END p3B02

  p3B42 PROCEDURE
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 = x652E THEN EXIT FI
      p0D94(2, x632E[v1].w2)
      p0D36(2, %20)
      v1 += 1
    OD
    p0D36(2, %0D)
    v2 := 1
    DO
      IF v2 = x652C THEN EXIT FI
      p0D94(2, x61FC[v2].w2)
      p0D36(2, %20)
      v2 += 1
    OD
    p0D36(2, %0D)
  END p3B42

GLOBAL

  p3BD6 PROCEDURE (a1 WORD) RETURNS (r WORD)
  ENTRY
    r := x61FC[p3A6A(a1)].w0
  END p3BD6

INTERNAL

  p3C0E PROCEDURE (a1 WORD) RETURNS (r WORD)
  ENTRY
    r := x61FC[x632E[a1].w2].w0 - x632E[a1].w0
  END p3C0E

  p3C52 PROCEDURE
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 = x652E THEN EXIT FI
      v2 := p3C0E(v1)
      IF INTEGER v2 >= -%FE ANDIF INTEGER v2 <= %0100 THEN
        x632E[v1].b4 := 1
        x632E[v1].w6 := x632E[v1 - 1].w6 + WORD x03B6
      ELSE
        x632E[v1].w6 := x632E[v1 - 1].w6
      FI
      v1 += 1
    OD
  END p3C52

  p3CE4 PROCEDURE
  LOCAL
    v1 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 = x652E THEN EXIT FI
      x632E[v1].w0 -= x632E[v1 - 1].w6
      v1 += 1
    OD
  END p3CE4

  p3D2C PROCEDURE
  LOCAL
    v1 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 = x652C THEN EXIT FI
      x61FC[v1].w0 -= x632E[x61FC[v1].w4].w6
      v1 += 1
    OD
  END p3D2C

  p3D7A PROCEDURE
  LOCAL
    v1 WORD
    v2 PINST
    v3 PINST
    v4 PREGO
  ENTRY
    v1 := 1
    DO
      IF v1 = x652E THEN EXIT FI
      v2 := x632E[v1].w8
      IF x632E[v1].b4 = 1 THEN
        v3 := p4252(%0D, 0)
        p447E(v3, 2)
        v4 := p4564(%0A)
        p4B8E(PADRO v4, 1, WORD (INTEGER (p3C0E(v1) - 2) / 2 AND %FF))
        p44F6(v3, 2, POPND v4)
        p44F6(v3, 1, p43DC(v2, 1))
        p4CC6(v2, v3)
      ELSE
        p447E(v2, x03B6 + 2)
        v4 := p4564(4)
        p4B12(PADRO v4, 6, x61FC[x632E[v1].w2].w0)
        p44F6(v2, 2, POPND v4)
      FI
      v1 += 1
    OD
  END p3D7A

GLOBAL

  p3E94 PROCEDURE RETURNS (r WORD)
  ENTRY
    p3ABA
    p3C52
    p3CE4
    p3D2C
    p3D7A
    r := x632E[x652E - 1].w6
  END p3E94

  p3ED8 PROCEDURE (a1 PINST, a2 WORD) RETURNS (r WORD)
  LOCAL
    v1 PINST
    v2 PINST
    v3 POPND
    v4 BYTE
    v5 WORD
    v6 BYTE
    v7 WORD
  ENTRY
    v1 := a1
    DO
      IF v1 = NIL THEN EXIT FI
      IF p4302(v1)
      CASE %27 THEN
        p2A4E(v1)
      CASE %28 THEN
        v3 := p43DC(v2, 1)
        v4, v5 := p48C4(PADRO v3)
        p2AB6(v1, v5)
      CASE %29 THEN
        v2 := v1
      FI
      v1 := p4384(v1)
    OD
    v1 := a1
    r := a2
    DO
      IF v1 = NIL THEN EXIT FI
      IF p4302(v1)
      CASE %29 THEN
        v3 := p43DC(v1, 1)
        v4, v5 := p48C4(PADRO v3)
        p398A(r, v5)
      CASE %0C THEN
        v3 := p43DC(v1, 2)
        IF p465E(PADRO v3) = 9 THEN
          v4, v5 := p48C4(PADRO v3)
          p39EC(r, v5, v1)
        FI
      CASE 3 THEN
        v3 := p43DC(v1, 1)
        v6, v7 := p4778(PADRO v3)
        IF v6 = 2 THEN
          v7 := x0EBA^[v7 - 1].adr
          p4B12(PADRO v3, 6, v7)
        FI
      FI
      r += WORD p4358(v1)
      v1 := p4384(v1)
    OD
  END p3ED8

  p408E PROCEDURE (a1 PB)
  ENTRY
    p0D36(8, %0D)
    p0F78(2, a1)
    p0D36(8, %0D)
    p13F6(%96)
  END p408E

END fixups

! CaseTables.p: /usr/lib/plzcg3 0x2a3c..0x3462 (PLZ/SYS), its data 0x60f0..0x6194. !

casetables MODULE

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]
  CTAB RECORD [w0 PINST w2 PINST w4 WORD]
  PPAIR ^PAIR
  PTRIP ^TRIP
  TRIP RECORD [w0 WORD w2 WORD w4 WORD]
  PBW ^BW
  BW RECORD [b0 BYTE w2 WORD]

EXTERNAL
  p0B46 PROCEDURE (BYTE)
  p0B92 PROCEDURE (WORD)
  p13F6 PROCEDURE (BYTE)
  p3462 PROCEDURE (BYTE BYTE BYTE WORD) RETURNS (PINST)
  p34D6 PROCEDURE (BYTE BYTE BYTE BYTE) RETURNS (PINST)
  p3548 PROCEDURE (BYTE BYTE BYTE WORD) RETURNS (PINST)
  p3630 PROCEDURE (BYTE BYTE BYTE WORD) RETURNS (PINST)
  p36A4 PROCEDURE (BYTE BYTE BYTE BYTE BYTE WORD) RETURNS (PINST)
  p37E6 PROCEDURE (BYTE BYTE BYTE WORD BYTE) RETURNS (PINST)
  p3868 PROCEDURE (BYTE BYTE WORD BYTE) RETURNS (PINST)
  p38E8 PROCEDURE (BYTE BYTE WORD WORD) RETURNS (PINST)
  p3BD6 PROCEDURE (WORD) RETURNS (WORD)
  p432C PROCEDURE (PINST) RETURNS (BYTE)
  p43DC PROCEDURE (PINST BYTE) RETURNS (POPND)
  p447E PROCEDURE (PINST BYTE)
  p4688 PROCEDURE (PREGO) RETURNS (BYTE)
  p48C4 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p496E PROCEDURE (PADRO) RETURNS (WORD)
  p4C9E PROCEDURE (PBW) RETURNS (PBW)
  p4CC6 PROCEDURE (PINST PINST)
  p4D92 PROCEDURE (PINST PINST)
  p6AE8 PROCEDURE (PINST)
  x03B2 BYTE
  x03B3 BYTE
  x03B6 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]CaseTables.p%T1.1 11/05/81 12:40:29 - 87wega3.2c.%00'
  x6126 ARRAY [10 CTAB]
  x6162 BYTE

GLOBAL

  p2A3C PROCEDURE
  ENTRY
    x6162 := 1
  END p2A3C

  p2A4E PROCEDURE (a1 PINST)
  LOCAL
    v1 POPND
  ENTRY
    IF x6162 > 9 THEN p13F6(%28) FI
    x6126[x6162].w0 := a1
    v1 := p43DC(a1, 4)
    x6126[x6162].w4 := p496E(PADRO v1)
    x6162 += 1
  END p2A4E

  p2AB6 PROCEDURE (a1 PINST, a2 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 POPND
    v3 BYTE
    v4 WORD
  ENTRY
    v1 := 1
    DO
      IF v1 >= x6162 THEN p13F6(%29) FI
      IF x6126[v1].w4 = a2 THEN EXIT FI
      v1 += 1
    OD
    x6126[v1].w2 := a1
    IF p432C(a1)
    CASE 1 3 THEN
      v1b := 2 * x03B6 + %10
    CASE 7 THEN
      v1b := x03B6 + %12
    FI
    v2 := p43DC(a1, 1)
    v3, v4 := p48C4(PADRO v2)
    IF v4 > %0E THEN v1b += 2 FI
    p447E(x6126[v1].w0, v1b)
  END p2AB6

INTERNAL

  p2B98 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 BYTE, a5 BYTE, a6 WORD, a7 WORD) RETURNS (r PINST)
  LOCAL
    v1 PINST
    v2 PINST
  ENTRY
    r := p3630(%0F, 0, a3, a6)
    v1 := r
    IF a5 < %10 THEN
      v2 := p3462(%12, 3, a4, WORD a5)
    ELSE
      v2 := p3462(%0E, 3, a4, WORD a5)
    FI
    p4D92(v1, v2)
    v1 := v2
    v2 := p36A4(%26, a1, a2, a3, a4, 6)
    p4D92(v1, v2)
    v1 := v2
    IF x03B2 = 1 THEN
      v2 := p3462(%1C, 3, a4, 2)
    ELSE
      v2 := p3462(%1C, 3, a4, 1)
    FI
    p4D92(v1, v2)
    v1 := v2
    v2 := p37E6(%0E, x03B3, a3, a7, a4)
    p4D92(v1, v2)
    v1 := v2
    v2 := p3868(%0C, 0, 8, a3)
    p4D92(v1, v2)
  END p2B98

  p2D04 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 BYTE, a5 BYTE, a6 WORD) RETURNS (r PINST)
  LOCAL
    v1 PINST
    v2 PINST
    v3 BYTE
    v4 WORD
  ENTRY
    IF x03B2 = 1 THEN
      v3 := a3 + 1
      v4 := 8
    ELSE
      v3 := a3
      v4 := 6
    FI
    r := p3630(%0F, 0, a3, a6 - v4)
    v1 := r
    IF a5 < %10 THEN
      v2 := p3462(%12, 3, a4, WORD a5)
    ELSE
      v2 := p3462(%0E, 3, a4, WORD a5)
    FI
    p4D92(v1, v2)
    v1 := v2
    v2 := p3462(%0B, 3, v3, v4)
    p4D92(v1, v2)
    v1 := v2
    v2 := p34D6(6, 7, a2, a3)
    p4D92(v1, v2)
    v1 := v2
    v2 := p38E8(%0D, 0, 6, 1)
    p4D92(v1, v2)
    v1 := v2
    v2 := p3548(%2A, 0, a4, 4)
    p4D92(v1, v2)
    v1 := v2
    v2 := p3462(%0B, 3, v3, 4)
    p4D92(v1, v2)
    v1 := v2
    v2 := p34D6(%0E, x03B3, a3, a3)
    p4D92(v1, v2)
    v1 := v2
    v2 := p3868(%0C, 0, 8, a3)
    p4D92(v1, v2)
  END p2D04

GLOBAL

  p2EEE PROCEDURE (a1 PB) RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v2b BYTE
    v3 WORD
    v4 WORD
    v5 BYTE
    v6 WORD
    v7 PINST
    v8 POPND
    v9 BYTE
    v10 WORD
  ENTRY
    r := WORD a1
    v1 := 1
    DO
      IF v1 = x6162 THEN EXIT FI
      v7 := x6126[v1].w2
      v8 := p43DC(v7, 1)
      v9, v10 := p48C4(PADRO v8)
      v6 := v10 + 1
      v7 := x6126[v1].w0
      v5 := p432C(v7)
      v8 := p43DC(v7, 1)
      v1b := p4688(PREGO v8)
      v8 := p43DC(v7, 2)
      v2 := p4688(PREGO v8)
      v8 := p43DC(v7, 3)
      v2b := p4688(PREGO v8)
      v3 := r
      IF v5
      CASE 1 THEN
        IF v6 AND 1 = 1 THEN
          r += v6 + 1
        ELSE
          r += v6
        FI
      CASE 3 THEN
        r += v6 * 2
      CASE 7 THEN
        r += v6 * 4
      FI
      v4 := r
      r += WORD x03B6 * v6
      IF v5
      CASE 3 1 THEN
        v7 := p2B98(v5, v1b, v2, v2b, BYTE v6, v3, v4)
      CASE 7 THEN
        v7 := p2D04(v5, v1b, v2, v2b, BYTE v6, v3)
      FI
      p6AE8(v7)
      p4CC6(x6126[v1].w0, v7)
      v1 += 1
    OD
  END p2EEE

INTERNAL

  p30E6 PROCEDURE (a1 PBW, a2 WORD, a3 WORD)
  LOCAL
    v1 BYTE
  ENTRY
    p0B46(%41)
    IF a2 AND 1 = 1 THEN
      p0B46(BYTE a2 + 1)
    ELSE
      p0B46(BYTE a2 + 2)
    FI
    p0B46(%20)
    v1 := BYTE a2
    DO
      IF v1 = 0 THEN EXIT FI
      p0B46(a1^.b0)
      a1 := INC a1
      v1 -= 1
    OD
    p0B46(0)
    IF a2 AND 1 <> 1 THEN p0B46(0) FI
    p0B46(%25)
    p0B46(1)
    p0B92(p3BD6(a3))
    v1 := BYTE a2
    DO
      IF v1 = 0 THEN EXIT FI
      a1 := DEC a1
      p0B46(%25)
      p0B46(1)
      p0B92(p3BD6(a1^.w2))
      v1 -= 1
    OD
  END p30E6

  p31DA PROCEDURE (a1 PPAIR, a2 WORD, a3 WORD)
  LOCAL
    v1 BYTE
  ENTRY
    p0B46(%41)
    p0B46(BYTE a2 + 1)
    p0B46(%21)
    v1 := BYTE a2
    DO
      IF v1 = 0 THEN EXIT FI
      p0B92(a1^.val)
      a1 := INC a1
      v1 -= 1
    OD
    p0B92(0)
    p0B46(%25)
    p0B46(1)
    p0B92(p3BD6(a3))
    v1 := BYTE a2
    DO
      IF v1 = 0 THEN EXIT FI
      a1 := DEC a1
      p0B46(%25)
      p0B46(1)
      p0B92(p3BD6(a1^.adr))
      v1 -= 1
    OD
  END p31DA

  p329E PROCEDURE (a1 PTRIP, a2 WORD, a3 WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      p0B46(%22)
      p0B92(a1^.w0)
      p0B92(a1^.w2)
      p0B46(%25)
      p0B46(1)
      p0B92(p3BD6(a1^.w4))
      a1 := INC a1
      a2 -= 1
    OD
    p0B46(%22)
    p0B92(0)
    p0B92(0)
    p0B46(%25)
    p0B46(1)
    p0B92(p3BD6(a3))
  END p329E

GLOBAL

  p3340 PROCEDURE
  LOCAL
    v1 BYTE
    v2 PINST
    v3 POPND
    v4 POPND
    v5 BYTE
    v6 WORD
  ENTRY
    v1 := 1
    p0B46(%0F)
    p0B46(0)
    DO
      IF v1 = x6162 THEN EXIT FI
      v2 := x6126[v1].w2
      v3 := p43DC(v2, 1)
      v4 := p43DC(v2, 2)
      v5, v6 := p48C4(PADRO v3)
      IF p432C(v2)
      CASE 1 THEN
        p30E6(p4C9E(PBW v4), v6, x6126[v1].w4)
      CASE 3 THEN
        p31DA(PPAIR p4C9E(PBW v4), v6, x6126[v1].w4)
      CASE 7 THEN
        p329E(PTRIP p4C9E(PBW v4), v6, x6126[v1].w4)
      FI
      v1 += 1
    OD
    p0B46(%0F)
    p0B46(1)
  END p3340

END casetables

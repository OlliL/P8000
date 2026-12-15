! P.PARP1.p: /usr/bin/plzsys 0xa630..0xad3a (PLZ/SYS), its data 0x8422..0x84dc. !

parp1 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p0922 PROCEDURE (WORD WORD) RETURNS (BYTE)
  p0BAC PROCEDURE (WORD) RETURNS (WORD)
  p0CCE PROCEDURE (WORD)
  p1106 PROCEDURE (POBJ)
  p1A42 PROCEDURE
  p1AC6 PROCEDURE
  p313C PROCEDURE (WORD)
  p3DFA PROCEDURE (BYTE BYTE WORD WORD)
  p3E52 PROCEDURE (BYTE BYTE)
  p3E8A PROCEDURE (WORD)
  p3EF8 PROCEDURE (WORD)
  p4044 PROCEDURE RETURNS (BYTE)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p4E92 PROCEDURE (PB BYTE) RETURNS (POBJ)
  p507A PROCEDURE RETURNS (POBJ)
  p5098 PROCEDURE RETURNS (POBJ BYTE)
  p545A PROCEDURE (BYTE PB WORD)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p651A PROCEDURE
  p6548 PROCEDURE
  p656C PROCEDURE
  p65A0 PROCEDURE (POBJ)
  p68FA PROCEDURE
  p6C9A PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B4E PROCEDURE
  p7B8A PROCEDURE (BYTE)
  p8326 PROCEDURE (WORD BYTE) RETURNS (WORD)
  p8680 PROCEDURE (POBJ BYTE) RETURNS (BYTE)
  p885A PROCEDURE (BYTE) RETURNS (POBJ)
  p8BAC PROCEDURE (POBJ)
  p8C02 PROCEDURE RETURNS (POBJ)
  p8CB2 PROCEDURE
  pB434 PROCEDURE
  x010E WORD
  x01EA WORD
  x0674 WORD
  x6554 BYTE
  x6555 BYTE
  x6556 BYTE
  x6557 BYTE
  x6E37 BYTE
  x7684 WORD
  x7860 POBJ
  x7B10 BYTE
  x7B14 PB
  x8166 BYTE
  x8286 BYTE
  x850E WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP1.p%T1.1 11/05/81 11:30:21 - 87wega3.2c.%00'

GLOBAL
  x8454 WORD

INTERNAL
  x8456 WORD
  x8458 POBJ
  x845A BYTE := %41
  x845B BYTE := %21
  x845C BYTE
  x845D BYTE
  x845E ARRAY [1 WORD]
  x8460 ARRAY [120 BYTE]
  x84D8 ARRAY [2 BYTE]

GLOBAL
  x84DA WORD

GLOBAL

  pA630 PROCEDURE
  LOCAL
    v1 BYTE
  ENTRY
    v1 := 1
    DO
      IF v1 > x84D8[0] THEN EXIT FI
      x845E[v1] := p0BAC(x845E[v1] + WORD (x84D8[0] - v1) * 2)
      v1 += 1
    OD
    IF x84D8[0] > 0 THEN
      IF x6554 <> 0 THEN
        p545A(x6E37, #x845A, 1)
        p545A(x6E37, #x84D8[0], 1)
        p545A(x6E37, #x845B, 1)
      FI
      x84DA := WORD x84D8[0] * 2
      p545A(x6E37, #x8460[0], x84DA)
    FI
  END pA630

  pA6E6 PROCEDURE (a1 BYTE)
  LOCAL
    v1 POBJ
    v2 BYTE
  ENTRY
    p4CD2
    p7404(%25)
    p8CB2
    DO
      IF x7B10 <> 1 THEN EXIT FI
      v1 := p507A
      IF v1 <> NIL THEN
        IF v1^.kind = 3 THEN EXIT FI
        v1, v2 := p5098
        IF v2 <> %FF THEN
          p4ABA(v2)
          v1 := p4E92(NIL, a1)
        FI
      ELSE
        v1 := p4E92(x7B14, a1)
        v2 := %FF
      FI
      p8BAC(v1)
      p6ED6
    OD
  END pA6E6

INTERNAL

  pA77E PROCEDURE
  LOCAL
    v1 POBJ
    v2 BYTE
  ENTRY
    p7404(%35)
    p4CD2
    DO
      IF x7B10 <> %61 THEN EXIT FI
      p6ED6
      DO
        IF x7B10 <> 1 THEN EXIT FI
        pA6E6(1)
        v1 := p885A(6)
        IF v1 <> NIL THEN
          v2 := p8680(v1, 6)
        ELSE
          p4AE0(%3C)
          IF x7B10 <> %61 ANDIF x7B10 <> %60 THEN p6ED6 FI
        FI
      OD
    OD
  END pA77E

  pA7F4 PROCEDURE (a1 POBJ, a2 BYTE) RETURNS (r1 POBJ, r2 POBJ)
  LOCAL
    v1 POBJ
    v2 WORD
  ENTRY
    p7404(%37)
    p4CD2
    v1 := p8C02
    r1 := v1
    DO
      IF v1 = NIL THEN EXIT FI
      v1^.typ := a1
      v1^.kind := a2
      r2 := v1
      v1 := p8C02
      r2^.link := v1
      IF a2 = 4 THEN
        v2 := a1^.size
        x8456 += v2 AND 1 + v2
      FI
    OD
  END pA7F4

  pA88E PROCEDURE (a1 BYTE)
  LOCAL
    v1 POBJ
    u1 WORD
  ENTRY
    p7404(%3A)
    p4CD2
    IF x7B10 = 9 THEN
      p6ED6
    ELSE
      p4ABA(%29)
    FI
    DO
      IF x7B10 = %0A THEN
        p6ED6
        EXIT
      FI
      pA6E6(1)
      IF x8286 = 0 THEN
        IF x8166 = 2 THEN
          v1 := p4E92(NIL, 1)
          p8BAC(v1)
        ELSE
          p4AE0(%49)
          p7B8A(%0A)
          x8458^.link := NIL
          REPEAT
        FI
      FI
      v1 := p885A(a1)
      IF v1 = NIL ORIF x6557 <> 0 ANDIF p64B4(v1) = 0 THEN
        p4AE0(%4A)
        p7B8A(%0A)
        x8458^.link := NIL
      ELSE
        x8458^.link, v1 := pA7F4(v1, a1)
        x8458 := v1
      FI
    OD
  END pA88E

GLOBAL

  pA986 PROCEDURE
  LOCAL
    v1 POBJ
    v2 POBJ
    v3 WORD
    v4 WORD
    v5 WORD
    v6 WORD
    v7 BYTE
    v8 WORD
    v9 WORD
  ENTRY
    p7404(%3B)
    p4CD2
    IF x8286 > 1 THEN p4AE0(%46) FI
    IF x8286 < 1 THEN
      p4AE0(%FA)
      p7B4E
    ELSE
      p651A
      p6ED6
      v1 := p8C02
      v1^.typ := x7860
      v1^.kind := x8166
      x8458 := v1
      x8456 := 0
      IF x7B10 = 9 THEN pA88E(4) FI
      IF x7B10 = %7A THEN
        p6ED6
        pA88E(7)
      FI
      p6548
      IF x8166 <> 2 THEN
        p1A42
        x850E := 0
        x8454 := 0
        x010E := 1
        x84D8[0] += 1
        v1^.size := WORD x84D8[0]
        IF x84D8[0] > %3C THEN
          IF %3C + 1 = x84D8[0] THEN p4AE0(%EF) FI
        ELSE
          x845E[x84D8[0]] := x7684
        FI
        p1106(v1)
        pA77E
        x8454 += p8326(x8454, x6555)
        v4 := x8456 + x8454
        v3 := v4
        v2 := v1
        x845D := 0
        x845C := 0
        DO
          v2 := v2^.link
          IF v2 = NIL THEN EXIT FI
          v5 := v2^.typ^.size
          v5 += v5 AND 1
          IF v2^.kind = 4 THEN
            v3 -= v5
            v2^.size := v3
            x845C += 1
          ELSE
            v2^.size := v4
            v4 += v5
            x845D += 1
          FI
          IF x6556 = 0 ANDIF p64B4(v2) = 1 THEN v2^.size += 1 FI
          p1106(v2)
        OD
        IF x6554 <> 0 THEN p3E52(x845C, x845D) FI
        v2 := v1
        DO
          v2 := v2^.link
          IF v2 = NIL THEN EXIT FI
          IF v2^.kind = 7 THEN
            v7 := p63E0(v2)
            v8 := v2^.typ^.size
            v9 := v2^.size
            IF x6554 <> 0 THEN p3DFA(7, v7, v8, v9) FI
          FI
        OD
        v2 := v1
        DO
          v2 := v2^.link
          IF v2 = NIL THEN EXIT FI
          IF v2^.kind = 4 THEN
            v7 := p63E0(v2)
            v8 := v2^.typ^.size
            v9 := v2^.size
            IF x6554 <> 0 THEN p3DFA(4, v7, v8, v9) FI
          FI
        OD
        p3EF8(x8454)
        IF x7B10 <> %3A THEN
          IF x7B10 = %60 THEN
            p6ED6
          ELSE
            p4ABA(%47)
          FI
          DO
            IF x7B10 = %3A THEN EXIT FI
            v6 := x0674
            pB434
            IF p4044 = 0 ANDIF x0674 = v6 THEN p4AE0(%F6) FI
          OD
        FI
        p313C(x850E)
        p0CCE(%8000)
        p3E8A(x8454 + x8456)
        p1AC6
        p6ED6
        IF x7B10 = 1 THEN
          IF p6C9A(x7B14, v1^.id, 0) <> 1 THEN p4AE0(4) FI
          p6ED6
        ELSE
          p4AE0(%48)
        FI
        IF p0922(x7684, x01EA) = 1 THEN p4AE0(%EE) FI
        x7684 += x01EA
        p68FA
      FI
      p656C
      p65A0(v1)
    FI
  END pA986

END parp1

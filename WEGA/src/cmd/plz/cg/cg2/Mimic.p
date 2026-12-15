! Mimic.p: /usr/lib/plzcg2 0x88c0..0x8e68 (PLZ/SYS), its data 0x8572..0x86aa. !

mimic MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  STK RECORD [p PNODE b2 BYTE w4 WORD]
  SB RECORD [b0 BYTE b1 BYTE]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p2F6E PROCEDURE (PDESC)
  p4330 PROCEDURE (PSPEC) RETURNS (PDESC)
  p569E PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  p5B22 PROCEDURE (PDESC) RETURNS (BYTE)
  p61CA PROCEDURE (PDESC)
  p6F2E PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  p833E PROCEDURE (PNODE)
  p87F6 PROCEDURE (PDESC) RETURNS (BYTE)
  p8854 PROCEDURE (BYTE PDESC PDESC) RETURNS (BYTE)
  pCCCA PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  pCD4E PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pDFAC PROCEDURE
  pE044 PROCEDURE
  pEE1A PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  pEEF2 PROCEDURE (PSPEC)
  pF622 PROCEDURE (PNODE PNODE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  x03B3 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Mimic.p%T1.1 11/05/81 12:13:58 - 87wega3.2c.%00'
  x85A2 ARRAY [21 STK]
  x8620 WORD
  x8622 ARRAY [36 SB] := [[0 1] [0 1] [1 ...] [1 ...] [2 1] [1 4] [2 4] [2 4] [3 4] [0 1] [2 1] [0 ...] [0 ...] [0
      ...] [2 0] [2 1] [1 ...] [1 ...] [1 ...] [2 0] [0 ...] [1 0] [%FF 2] [0 3] [0 ...] [0 ...] [0 5] [1 ...] [0
      ...] [0 ...] [1 ...] [2 0] [2 0] [2 0] [1 ...] [2 4]]

INTERNAL

  p88C0 PROCEDURE (a1 BYTE, a2 PDESC, a3 PDESC)
  LOCAL
    v1 PDESC
    v2 PSPEC
    v3 BYTE
    v3b BYTE
  ENTRY
    v3 := p5B22(a3)
    v2 := pEE1A(0, v3, 0, 0, 0)
    pDFAC
    p2F6E(a3)
    p2F6E(a2)
    v1 := p4330(v2)
    pE044
    p2D52(%0E, v3, v1, a2)
    IF a1 = %0E THEN
      v3b := 0
    ELSE
      v3b := %23
    FI
    p2D52(v3b, v3, v1, a3)
    p2D52(%20, v3, a2, v1)
    p61CA(v1)
    pEEF2(v2)
  END p88C0

GLOBAL

  p897A PROCEDURE (a1 PNODE, a2 PSPEC) RETURNS (r PDESC)
  LOCAL
    v1 PSPEC
    v2 PSPEC
    v3 PDESC
    v4 BYTE
  ENTRY
    p833E(a1)
    v1 := pEE1A(3, x03B3, 0, 0, 0)
    v2 := pEE1A(2, pF6C8(a1), 0, 0, 0)
    v1, v2 := pCD4E(a1, v1, v2)
    pDFAC
    r := p6F2E(pF7D0(a1, 0), v1)
    pE044
    pDFAC
    p2F6E(r)
    v3 := p6F2E(pF7D0(a1, 1), v2)
    pE044
    r, v1, v3, v2 := pCCCA(a1, r, v1, v3, v2)
    pDFAC
    p2F6E(v3)
    r := p569E(r, v1)
    pE044
    pDFAC
    p2F6E(r)
    v3 := p569E(v3, v2)
    pE044
    IF p87F6(v3) = 1 THEN
      IF pF69C(a1) = %0E THEN
        v4 := %0B
      ELSE
        v4 := 8
      FI
      p2D52(v4, p5B22(v3), r, v3)
    ELSE
      IF p8854(pF69C(a1), r, v3) <> 1 THEN p88C0(pF69C(a1), r, v3) FI
    FI
    pEEF2(v1)
    pEEF2(v2)
    p61CA(v3)
    p61CA(r)
    r := NIL
  END p897A

INTERNAL

  p8B34 PROCEDURE (a1 PNODE, a2 WORD) RETURNS (r WORD)
  ENTRY
    DO
      IF a2 = 0 THEN EXIT FI
      IF x8620 = 0 THEN p13F6(%1A) FI
      pF622(a1, x85A2[x8620].p)
      IF x85A2[x8620].b2
      CASE 2 THEN
        r := x85A2[x8620].w4
      CASE 3 THEN
        p13F6(%1B)
      ELSE
        r := 0
      FI
      x8620 -= 1
      a2 -= 1
    OD
  END p8B34

  p8BCE PROCEDURE (a1 PNODE) RETURNS (r WORD)
  LOCAL
    v1 WORD
  ENTRY
    DO
      IF x8620 = 0 THEN
        r := 0
        EXIT
      FI
      v1 := x8620
      x8620 -= 1
      pF622(a1, x85A2[v1].p)
      IF x85A2[v1].b2
      CASE 3 THEN
        r := x85A2[v1].w4
        EXIT
      FI
    OD
  END p8BCE

  p8C4E PROCEDURE (a1 PNODE, a2 BYTE, a3 WORD)
  ENTRY
    x8620 += 1
    IF x8620 > %14 THEN p13F6(%19) FI
    x85A2[x8620].b2 := a2
    x85A2[x8620].p := a1
    IF a2
    CASE 2 3 THEN
      x85A2[x8620].w4 := a3
    FI
  END p8C4E

GLOBAL

  p8CCA PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x8620 = 0 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p8CCA

  p8CF2 PROCEDURE
  ENTRY
    x8620 := 0
  END p8CF2

  p8D04 PROCEDURE (a1 PNODE)
  ENTRY
    p8C4E(a1, 1, 0)
  END p8D04

  p8D20 PROCEDURE (a1 PNODE)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
  ENTRY
    v2 := WORD x8622[pF672(a1)].b0
    IF v2 = %FF THEN
      v1 := p8BCE(a1)
    ELSE
      v1 := p8B34(a1, v2)
    FI
    IF x8622[pF672(a1)].b1
    CASE 1 THEN
      p8C4E(a1, 1, 0)
    CASE 5 THEN
    CASE 0 THEN
      IF p8CCA = 0 THEN p13F6(%1C) FI
    CASE 3 THEN
      p8C4E(a1, 3, pF778(a1))
    CASE 4 THEN
      IF pF6C8(a1)
      CASE 1 THEN
        v3 := 2
      CASE 3 THEN
        v3 := 2
      CASE 7 THEN
        v3 := 4
      CASE %10 THEN
        v3 := (pF778(a1) + 1) AND %FFFE
      FI
      IF v1 > v3 THEN p8C4E(a1, 2, v1 - v3) FI
    CASE 2 THEN
      IF v1 > 0 THEN p8C4E(a1, 2, v1) FI
    FI
  END p8D20

END mimic

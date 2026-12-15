! Expand.p: /usr/lib/plzcg2 0xc22a..0xcece (PLZ/SYS), its data 0x97bc..0x99a8. !

expand MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p8CF2 PROCEDURE
  p8D04 PROCEDURE (PNODE)
  pF510 PROCEDURE (BYTE WORD WORD) RETURNS (PNODE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF6F4 PROCEDURE (PNODE) RETURNS (BYTE)
  pF74C PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7A4 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF986 PROCEDURE (PNODE BYTE)
  pFA9E PROCEDURE (PNODE BYTE PNODE)
  x9A0E ARRAY [10 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Expand.p%T1.1 11/05/81 12:10:56 - 87wega3.2c.%00'

INTERNAL

  pC22A PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    v2 PNODE
  ENTRY
    IF pF672(a1)
    CASE %0A THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      v2 := pF510(0, pF778(a1), 0)
      v2 := pF510(%60, 0, 0)
      r := pF510(%98, 0, 0)
    CASE 3 THEN
      p8D04(pF7D0(a1, 0))
      v2 := pF510(0, pF778(a1), 0)
      v2 := pF510(%98, 0, 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %0C
      CASE 1 THEN
        v1 := %0D
      FI
      r := pF510(v1, 0, 0)
    CASE 7 THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      v2 := pF510(0, pF778(a1), 0)
      v2 := pF510(%98, 0, 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %1C
      CASE 1 THEN
        v1 := %1D
      FI
      r := pF510(v1, 0, 0)
    CASE 4 THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      IF pF6C8(a1) = 3 THEN v2 := pF510(%99, 1, 0) FI
      v2 := pF510(%98, 0, 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %0C
      CASE 1 THEN
        v1 := %0D
      FI
      r := pF510(v1, 0, 0)
    CASE 8 THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      p8D04(pF7D0(a1, 2))
      IF pF6C8(a1) = 3 THEN v2 := pF510(%99, 1, 0) FI
      v2 := pF510(%98, 0, 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %1C
      CASE 1 THEN
        v1 := %1D
      FI
      r := pF510(v1, 0, 0)
    CASE 5 THEN
      p8D04(pF7D0(a1, 0))
      IF pF6F4(a1)
      CASE 2 THEN
        v1 := %23
      CASE 3 THEN
        v1 := %24
      CASE 4 THEN
        v1 := %25
      FI
      v2 := pF510(v1, pF778(a1), 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %1C
      CASE 1 THEN
        v1 := %1D
      CASE 7 THEN
        v1 := %1E
      FI
      r := pF510(v1, 0, 0)
    CASE %11 THEN
      p8D04(pF7D0(a1, 0))
      IF pF69C(a1)
      CASE %11 THEN
        v2 := pF510(0, pF778(a1) + 0, 0)
      CASE %3B THEN
        v2 := pF510(0, 0 - pF778(a1), 0)
      FI
      r := pF510(%A8, 0, 0)
    FI
    p8CF2
  END pC22A

  pC612 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    v2 PNODE
  ENTRY
    IF pF672(a1)
    CASE %0C THEN
      v2 := pF510(0, 1, 0)
      IF pF6F4(a1)
      CASE 2 THEN
        v1 := %23
      CASE 3 THEN
        v1 := %24
      CASE 4 THEN
        v1 := %25
      FI
      v2 := pF510(v1, pF778(a1), 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %39
      CASE 1 THEN
        v1 := %3A
      FI
      r := pF510(v1, 0, 0)
    CASE %0D THEN
      v2 := pF510(0, 1, 0)
      IF pF6F4(a1)
      CASE 2 THEN
        v1 := %23
      CASE 3 THEN
        v1 := %24
      CASE 4 THEN
        v1 := %25
      FI
      v2 := pF510(v1, pF778(a1), 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %3B
      CASE 1 THEN
        v1 := %3C
      FI
      r := pF510(v1, 0, 0)
    CASE %0B THEN
      v2 := pF510(0, 0, 0)
      IF pF6F4(a1)
      CASE 2 THEN
        v1 := %23
      CASE 3 THEN
        v1 := %24
      CASE 4 THEN
        v1 := %25
      FI
      v2 := pF510(v1, pF778(a1), 0)
      IF pF6C8(a1)
      CASE 3 THEN
        v1 := %1C
      CASE 1 THEN
        v1 := %1D
      FI
      r := pF510(v1, 0, 0)
    FI
    p8CF2
  END pC612

  pC810 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    v2 PNODE
  ENTRY
    IF pF672(a1)
    CASE %22 THEN
      p8D04(pF7D0(a1, 0))
      IF pF778(a1)
      CASE 1 THEN
        v1 := %0D
      CASE 2 THEN
        v1 := %0C
      CASE 4 THEN
        v1 := %0E
      FI
      r := pF510(v1, 0, 0)
    CASE %23 THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      IF pF778(a1)
      CASE 1 THEN
        v1 := %1D
      CASE 2 THEN
        v1 := %1C
      CASE 4 THEN
        v1 := %1E
      FI
      r := pF510(v1, 0, 0)
    CASE %21 THEN
      p8D04(pF7D0(a1, 0))
      IF pF778(a1)
      CASE 1 THEN
        v1 := %0D
      CASE 2 THEN
        v1 := %0C
      CASE 4 THEN
        v1 := %0E
      FI
      v2 := pF510(v1, 0, 0)
      p8D04(pF7D0(a1, 1))
      IF pF778(a1)
      CASE 1 THEN
        v1 := %1D
      CASE 2 THEN
        v1 := %1C
      CASE 4 THEN
        v1 := %1E
      FI
      r := pF510(v1, 0, 0)
    FI
    p8CF2
  END pC810

  pC9B0 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    v2 PNODE
  ENTRY
    IF pF672(a1)
    CASE %20 THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      IF pF69C(a1)
      CASE %24 THEN
        IF pF7A4(a1)
        CASE 1 THEN
          v1 := %9D
        CASE 2 THEN
          v1 := %9E
        CASE 4 THEN
          v1 := %9F
        FI
      CASE %29 THEN
        IF pF7A4(a1)
        CASE 1 THEN
          v1 := %A0
        CASE 2 THEN
          v1 := %A1
        CASE 4 THEN
          v1 := %A2
        ELSE
        FI
      FI
      r := pF510(v1, pF778(a1), 0)
    CASE %1F THEN
      p8D04(pF7D0(a1, 0))
      IF pF7A4(a1)
      CASE 1 THEN
        v1 := %0D
      CASE 2 THEN
        v1 := %0C
      CASE 4 THEN
        v1 := %0E
      FI
      v2 := pF510(v1, 0, 0)
      p8D04(pF7D0(a1, 1))
      v2 := pF510(v1, 0, 0)
      IF pF69C(a1)
      CASE %24 THEN
        IF pF7A4(a1)
        CASE 1 THEN
          v1 := %9D
        CASE 2 THEN
          v1 := %9E
        CASE 4 THEN
          v1 := %9F
        FI
      CASE %29 THEN
        IF pF7A4(a1)
        CASE 1 THEN
          v1 := %A0
        CASE 2 THEN
          v1 := %A1
        CASE 4 THEN
          v1 := %A2
        ELSE
        FI
      FI
      r := pF510(v1, pF778(a1), 0)
    FI
    p8CF2
  END pC9B0

GLOBAL

  pCBC2 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    u1 WORD
  ENTRY
    v1 := 0
    DO
      IF pF7D0(a1, v1) = NIL THEN EXIT FI
      pFA9E(a1, v1, pCBC2(pF7D0(a1, v1)))
      v1 += 1
    OD
    IF pF672(a1)
    CASE 3 4 5 7 8 %0A %11 THEN
      r := pC22A(a1)
    CASE %0B %0C %0D THEN
      r := pC612(a1)
    CASE %22 %23 %21 THEN
      IF pF778(a1)
      CASE 1 2 4 THEN
        r := pC810(a1)
      ELSE
        r := a1
      FI
    CASE %1F %20 THEN
      IF pF7A4(a1)
      CASE 1 2 4 THEN
        r := pC9B0(a1)
      ELSE
        r := a1
      FI
    ELSE
      r := a1
    FI
  END pCBC2

  pCCCA PROCEDURE (a1 PNODE, a2 PDESC, a3 PSPEC, a4 PDESC, a5 PSPEC) RETURNS (r1 PDESC, r2 PSPEC, r3 PDESC, r4 PSPEC)
  ENTRY
    IF pF74C(a1) = 1 THEN
      r1 := a2
      r3 := a4
      r2 := a3
      r4 := a5
    ELSE
      r1 := a4
      r3 := a2
      r2 := a5
      r4 := a3
    FI
  END pCCCA

  pCD4E PROCEDURE (a1 PNODE, a2 PSPEC, a3 PSPEC) RETURNS (r1 PSPEC, r2 PSPEC)
  ENTRY
    IF pF74C(a1) = 1 THEN
      r1 := a2
      r2 := a3
    ELSE
      r1 := a3
      r2 := a2
    FI
  END pCD4E

  pCDA6 PROCEDURE (a1 PNODE, a2 PDESC, a3 PDESC) RETURNS (r1 PDESC, r2 PDESC)
  ENTRY
    IF pF74C(a1) = 1 THEN
      r1 := a2
      r2 := a3
    ELSE
      r1 := a3
      r2 := a2
    FI
  END pCDA6

  pCDFE PROCEDURE (a1 PNODE, a2 PSPEC, a3 PSPEC) RETURNS (r1 PSPEC, r2 PSPEC)
  ENTRY
    IF pF74C(a1) = 1 THEN
      r1 := a2
      r2 := a3
    ELSE
      r1 := a3
      r2 := a2
    FI
  END pCDFE

INTERNAL

  pCE56 PROCEDURE (a1 PNODE)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := pF69C(a1)
    v1 := x9A0E[v1 - %24]
    pF986(a1, v1)
  END pCE56

  pCE8A PROCEDURE (a1 PNODE)
  LOCAL
    v1 PNODE
  ENTRY
    v1 := pF7D0(a1, 0)
    pFA9E(a1, 0, pF7D0(a1, 1))
    pFA9E(a1, 1, v1)
  END pCE8A

END expand

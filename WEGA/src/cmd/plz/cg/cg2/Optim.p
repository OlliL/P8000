! Optim.p: /usr/lib/plzcg2 0xcf7a..0xd43c (PLZ/SYS), its data 0x99de..0x9a2a. !

optim MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p8CF2 PROCEDURE
  p8D04 PROCEDURE (PNODE)
  pCECE PROCEDURE (PNODE) RETURNS (BYTE)
  pCEFE PROCEDURE (PNODE) RETURNS (BYTE)
  pCF3C PROCEDURE (PNODE) RETURNS (BYTE)
  pF510 PROCEDURE (BYTE WORD WORD) RETURNS (PNODE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF720 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF986 PROCEDURE (PNODE BYTE)
  pF9AE PROCEDURE (PNODE BYTE)
  pFA4E PROCEDURE (PNODE WORD)
  pFA9E PROCEDURE (PNODE BYTE PNODE)
  x9A5A ARRAY [10 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Optim.p%T1.1 11/05/81 12:15:46 - 87wega3.2c.%00'

GLOBAL
  x9A0E ARRAY [* BYTE] := '$&%%(%Q)+*-,'

INTERNAL

  pCF7A PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pCECE(a1) = 1 ANDIF pF778(a1) = 2 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pCF7A

  pCFB8 PROCEDURE (a1 PNODE) RETURNS (r1 BYTE, r2 BYTE)
  LOCAL
    v1 WORD
  ENTRY
    r1 := 0
    IF pCECE(a1) <> 0 ANDIF pF778(a1) >= 2 THEN
      v1 := pF778(a1)
      r2 := 0
      DO
        IF v1 AND 1 <> 0 THEN
          IF v1 / 2 <> 0 THEN EXIT FI
          r1 := 1
          EXIT
        FI
        r2 += 1
        v1 := v1 / 2
      OD
    FI
  END pCFB8

  pD046 PROCEDURE (a1 BYTE) RETURNS (r WORD)
  ENTRY
    r := 1
    DO
      IF a1 = 0 THEN EXIT FI
      r += r
      a1 -= 1
    OD
  END pD046

  pD086 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 PNODE
    v2 BYTE
    v2b BYTE
    v3 BYTE
  ENTRY
    v1 := pF7D0(a1, 1)
    IF pCEFE(v1) = 1 THEN
      r := v1
    ELSE
      IF pCF3C(v1) = 1 THEN
        r := pF7D0(a1, 0)
      ELSE
        v2, v2b := pCFB8(v1)
        IF v2 = 1 THEN
          p8D04(pF7D0(a1, 0))
          IF pF720(a1) = 1 THEN
            v3 := %99
          ELSE
            v3 := %9B
          FI
          r := pF510(v3, WORD v2b, 0)
          p8CF2
          pF9AE(r, pF6C8(a1))
        ELSE
          r := a1
        FI
      FI
    FI
  END pD086

  pD166 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 PNODE
    v2 BYTE
    v2b BYTE
    v3 BYTE
  ENTRY
    v1 := pF7D0(a1, 1)
    IF pCF3C(v1) = 1 THEN
      r := pF7D0(a1, 0)
    ELSE
      v2, v2b := pCFB8(v1)
      IF v2 = 1 THEN
        p8D04(pF7D0(a1, 0))
        IF pF720(a1) = 1 THEN
          v3 := %9A
        ELSE
          v3 := %9C
        FI
        r := pF510(v3, WORD v2b, 0)
        p8CF2
        pF9AE(r, pF6C8(a1))
      ELSE
        r := a1
      FI
    FI
  END pD166

  pD22E PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 PNODE
    v2 BYTE
    v2b BYTE
  ENTRY
    v1 := pF7D0(a1, 1)
    v2, v2b := pCFB8(v1)
    IF v2 = 1 THEN
      p8D04(pF7D0(a1, 0))
      p8D04(pF7D0(a1, 1))
      pFA4E(pF7D0(a1, 1), pD046(v2b) - 1)
      r := pF510(%6C, 0, 0)
      p8CF2
      pF9AE(r, pF6C8(a1))
    ELSE
      r := a1
    FI
  END pD22E

GLOBAL

  pD2EC PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := 0
    DO
      IF pF7D0(a1, v1) = NIL THEN EXIT FI
      pFA9E(a1, v1, pD2EC(pF7D0(a1, v1)))
      v1 += 1
    OD
    r := a1
    IF pF672(a1)
    CASE %0F THEN
      IF pF69C(a1)
      CASE %32 THEN
        r := pD086(a1)
      CASE %33 THEN
        r := pD166(a1)
      CASE %34 THEN
        IF pF720(a1) = 0 THEN r := pD22E(a1) FI
      ELSE
      FI
    FI
  END pD2EC

  pD3C4 PROCEDURE (a1 PNODE)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := pF69C(a1)
    v1 := x9A5A[v1 - %24]
    pF986(a1, v1)
  END pD3C4

  pD3F8 PROCEDURE (a1 PNODE)
  LOCAL
    v1 PNODE
  ENTRY
    v1 := pF7D0(a1, 0)
    pFA9E(a1, 0, pF7D0(a1, 1))
    pFA9E(a1, 1, v1)
  END pD3F8

END optim

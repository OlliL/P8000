! Retype.p: /usr/lib/plzcg2 0xbe68..0xc22a (PLZ/SYS), its data 0x96e0..0x97bc. !

retype MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF9AE PROCEDURE (PNODE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Retype.p%T1.1 11/05/81 12:18:46 - 87wega3.2c.%00'

INTERNAL

  pBE68 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pF69C(a1)
    CASE %3D %41 %48 %3C %44 %49 THEN
      r := 1
    CASE %3E %3F %43 %45 THEN
      r := 3
    CASE %40 %42 %46 %47 THEN
      r := 7
    ELSE
      p13F6(%A0)
    FI
  END pBE68

  pBEB8 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pF69C(a1)
    CASE %3E %42 %49 %45 %46 %48 THEN
      r := 1
    CASE %3D %40 %3C %47 THEN
      r := 3
    CASE %41 %3F %44 %43 THEN
      r := 7
    ELSE
      p13F6(%A0)
    FI
  END pBEB8

  pBF08 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pF672(a1)
    CASE 0 THEN
      IF pF778(a1) < %0100 THEN
        r := %22
      ELSE
        r := %21
      FI
    ELSE
      p13F6(%A1)
    FI
  END pBF08

  pBF5E PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE 1 3 7 %10 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pBF5E

  pBF98 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1 < a2 THEN
      r := a1
    ELSE
      r := a2
    FI
  END pBF98

  pBFC8 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %22 THEN
      r := 1
    CASE %21 THEN
      r := 3
    CASE %20 THEN
      r := 3
    CASE 1 3 7 THEN
      r := a1
    ELSE
      p13F6(%A2)
    FI
  END pBFC8

  pC01E PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    IF pBF5E(a2) = 1 THEN
      r := a2
    ELSE
      IF pBF5E(a1) = 1 THEN
        r := a1
      ELSE
        r := pBFC8(pBF98(a1, a2))
      FI
    FI
  END pC01E

  pC07C PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v2 PNODE
    v3 BYTE
  ENTRY
    r := %FF
    v1 := 0
    DO
      v2 := pF7D0(a1, v1)
      IF v2 = NIL THEN EXIT FI
      v3 := pF6C8(v2)
      IF v3
      CASE %32 THEN
        r := pBEB8(v2)
      CASE %33 THEN
        r := 7
      CASE %30 THEN
        r := pBF98(r, pBF08(v2))
      CASE %31 THEN
        r := pBF98(r, pC07C(v2))
      ELSE
        r := v3
      FI
      IF pBF5E(r) = 1 THEN EXIT FI
      v1 += 1
    OD
  END pC07C

GLOBAL

  pC136 PROCEDURE (a1 PNODE, a2 BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    IF pF672(a1)
    CASE %16 THEN
      IF a2 = %33 THEN pF9AE(a1, 7) FI
      v1 := %20
    ELSE
      v1 := pF6C8(a1)
      IF v1
      CASE %30 THEN
        pF9AE(a1, pBFC8(a2))
      CASE %32 THEN
        v1 := pBE68(a1)
        pF9AE(a1, pBEB8(a1))
      CASE %31 THEN
        v1 := pC01E(a2, pC07C(a1))
        pF9AE(a1, v1)
      FI
    FI
    v1b := 0
    DO
      IF pF7D0(a1, v1b) = NIL THEN EXIT FI
      pC136(pF7D0(a1, v1b), v1)
      v1b += 1
    OD
  END pC136

END retype

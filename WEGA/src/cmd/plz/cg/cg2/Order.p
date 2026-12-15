! Order.p: /usr/lib/plzcg2 0xd43c..0xd820 (PLZ/SYS), its data 0x9a2a..0x9ae2. !

order MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  pD3C4 PROCEDURE (PNODE)
  pD3F8 PROCEDURE (PNODE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF74C PROCEDURE (PNODE) RETURNS (BYTE)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pFA26 PROCEDURE (PNODE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Order.p%T1.1 11/05/81 12:16:01 - 87wega3.2c.%00'

GLOBAL
  x9A5A ARRAY [* BYTE] := '$&%%(%Q)+*-,'

GLOBAL

  pD43C PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v2 PNODE
    v3 BYTE
    v3b BYTE
    v4 BYTE
  ENTRY
    IF pF672(a1)
    CASE 0 9 THEN
      r := 0
    CASE 1 THEN
      r := 1
    CASE %10 %11 %12 %1B %15 %4E THEN
      r := pD43C(pF7D0(a1, 0))
      IF r <> 3 THEN r := 2 FI
    CASE %0F THEN
      v3 := pD43C(pF7D0(a1, 0))
      v3b := pD43C(pF7D0(a1, 1))
      IF v3b = 3 ORIF v3 < v3b THEN
        v4 := 1
        r := v3b
        v3b := v3
        v3 := r
        pD3F8(a1)
      ELSE
        v4 := 0
        r := v3
      FI
      IF r <> 3 THEN r := 2 FI
      IF pF69C(a1)
      CASE %31 %33 %34 %2E THEN
        IF v4 = 1 THEN
          pFA26(a1, 0)
        ELSE
          pFA26(a1, 1)
        FI
      ELSE
        IF v3b = 3 THEN
          pFA26(a1, 0)
        ELSE
          pFA26(a1, 1)
        FI
      FI
    CASE %13 THEN
      v3 := pD43C(pF7D0(a1, 0))
      v3b := pD43C(pF7D0(a1, 1))
      IF v3 < v3b THEN
        r := v3b
        v3b := v3
        v3 := r
        pD3F8(a1)
        pD3C4(a1)
      ELSE
        r := v3
      FI
      IF v3b = 3 THEN
        pFA26(a1, 0)
        pD3C4(a1)
      ELSE
        pFA26(a1, 1)
      FI
      r := %FF
    CASE 2 %22 THEN
      r := pD43C(pF7D0(a1, 0))
      IF r
      CASE 0 THEN
        r := 1
      CASE 1 THEN
        r := 2
      FI
    CASE 6 %0E THEN
      v3 := pD43C(pF7D0(a1, 0))
      v3b := pD43C(pF7D0(a1, 1))
      IF v3 < v3b THEN
        pD3F8(a1)
        IF pF74C(a1)
        CASE 1 THEN
          pFA26(a1, 0)
        CASE 0 %FF THEN
          pFA26(a1, 1)
        FI
      ELSE
        IF pF74C(a1) = %FF THEN pFA26(a1, 0) FI
      FI
      r := 3
    CASE %16 %1E THEN
      v1 := 0
      DO
        v2 := pF7D0(a1, v1)
        IF v2 = NIL THEN EXIT FI
        r := pD43C(v2)
        v1 += 1
      OD
      r := 3
    CASE %14 %17 %18 %19 %1A %1C %1D THEN
      r := %FF
    CASE %20 %1F THEN
      v3 := pD43C(pF7D0(a1, 0))
      v3b := pD43C(pF7D0(a1, 1))
      IF v3 < v3b THEN pD3F8(a1) FI
      r := %FF
    CASE %21 THEN
      v3 := pD43C(pF7D0(a1, 0))
      v3b := pD43C(pF7D0(a1, 1))
      IF v3 < v3b THEN
        pD3F8(a1)
        pFA26(a1, 1)
      ELSE
        pFA26(a1, 0)
      FI
      r := %FF
    CASE %23 THEN
      v3 := pD43C(pF7D0(a1, 0))
      v3b := pD43C(pF7D0(a1, 1))
      IF v3 < v3b THEN
        pD3F8(a1)
        pFA26(a1, 1)
      ELSE
        pFA26(a1, 0)
      FI
      r := %FF
    FI
  END pD43C

END order

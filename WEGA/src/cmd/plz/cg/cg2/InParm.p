! InParm.p: /usr/lib/plzcg2 0xb182..0xb604 (PLZ/SYS), its data 0x8e7c..0x8ed4. !

inparm MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  TMPL ARRAY [7 BYTE]

EXTERNAL
  p0A68 PROCEDURE (BYTE)
  p0AB0 PROCEDURE (WORD)
  pB85E PROCEDURE
  pB8E8 PROCEDURE (WORD BYTE) RETURNS (WORD WORD)
  pBA60 PROCEDURE
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7A4 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF858 PROCEDURE (PNODE) RETURNS (WORD)
  pF8B0 PROCEDURE (PNODE) RETURNS (WORD)
  pFAEC PROCEDURE (PNODE WORD)
  pFB14 PROCEDURE (PNODE WORD)
  pFB3C PROCEDURE (PNODE BYTE)
  pFB64 PROCEDURE (PNODE WORD)
  x03B2 BYTE
  x8996 ARRAY [80 TMPL]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]InParm.p%T1.3 04/22/82 11:30:32 - 87wega3.2c.%00'

GLOBAL

  pB182 PROCEDURE
  ENTRY
    IF x03B2 = 1 THEN
      x8996[%23][2] := 7
      x8996[%24][2] := 7
      x8996[%25][2] := 7
    FI
  END pB182

  pB1A8 PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
  ENTRY
    IF a1 <> 0 THEN
      IF INTEGER a1 > 0 THEN v1 := %23 FI
      IF INTEGER a1 < 0 THEN
        v1 := 0
        a1 := -a1
      FI
      p0A68(%FF)
      p0A68(v1)
      p0A68(3)
      p0A68(2)
      p0A68(%0F)
      p0A68(1)
      p0A68(0)
      p0A68(1)
      p0AB0(a1)
    FI
  END pB1A8

  pB236 PROCEDURE (a WORD) RETURNS (b WORD, c WORD)
  ENTRY
    IF a
    CASE 1 THEN
      b := 9
      c := 0
    CASE 2 THEN
      b := %0A
      c := 0
    CASE 4 THEN
      b := %0C
      c := 0
    CASE 8 THEN
      b := %0108
      c := 0
    ELSE
      b := %FFFF
      c := a
      c += c AND 1
    FI
  END pB236

  pB2C4 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v3 PNODE
  ENTRY
    v1 := 0
    v2 := 0
    DO
      v3 := pF7D0(a1, v2)
      IF v3 = NIL THEN EXIT FI
      v1b := pB2C4(v3)
      IF v1b > v1 THEN v1 := v1b FI
      v2 += 1
    OD
    r := v1 + 1
  END pB2C4

INTERNAL

  pB322 PROCEDURE (a1 PNODE, a2 BYTE)
  LOCAL
    v1 WORD
    v2 WORD
    v3 BYTE
    v4 WORD
    v5 PNODE
  ENTRY
    IF a2 = 0 THEN
      pBA60
      pB85E
    FI
    IF pF6C8(a1) = %FF THEN
      pFAEC(a1, %FFFF)
      pFB14(a1, %FFFF)
      pFB3C(a1, 0)
      pFB64(a1, 0)
    ELSE
      IF pF6C8(a1)
      CASE 1 THEN
        v4 := 1
      CASE 3 THEN
        v4 := 2
      CASE 7 THEN
        v4 := 4
      CASE %33 THEN
        v4 := 4
      CASE %0F THEN
        v4 := 8
      ELSE
        v4 := pF778(a1)
      FI
      v5 := pF7D0(a1, 0)
      IF v5 <> NIL ANDIF pF6C8(v5) = %FF THEN v4 := pF7A4(v5) FI
      v1, v2 := pB8E8(v4, 0)
      pFAEC(a1, v1)
      pFB14(a1, v2)
      pFB64(a1, v4)
      v3 := pB2C4(a1)
      pFB3C(a1, v3)
    FI
  END pB322

  pB44C PROCEDURE (a1 PNODE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v3 PNODE
    v4 PNODE
  ENTRY
    v4 := pF7D0(a1, 0)
    IF pF6C8(v4) = %FF THEN
      v2 := a1^.nsons - 1
    ELSE
      v2 := a1^.nsons
    FI
    v1 := 1
    DO
      IF v1 >= v2 THEN EXIT FI
      v1b := v1
      DO
        IF v1b = 0 ORIF a1^.sons[v1b]^.b14 >= a1^.sons[v1b - 1]^.b14 THEN EXIT FI
        v3 := a1^.sons[v1b]
        a1^.sons[v1b] := a1^.sons[v1b - 1]
        a1^.sons[v1b - 1] := v3
        v1b -= 1
      OD
      v1 += 1
    OD
  END pB44C

GLOBAL

  pB566 PROCEDURE (a1 PNODE) RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v2 PNODE
    v3 WORD
    v4 WORD
  ENTRY
    v1 := 0
    v3 := %FFFF
    DO
      v2 := pF7D0(a1, v1)
      IF v2 = NIL THEN EXIT FI
      pB322(v2, v1)
      v3 := pF858(v2)
      v4 := pF8B0(v2)
      v1 += 1
    OD
    pB44C(a1)
    IF v3 = %FFFF THEN
      r := 0
    ELSE
      r := v3 + v4
      r += r AND 1
    FI
  END pB566

END inparm

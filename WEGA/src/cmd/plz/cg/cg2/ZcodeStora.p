! ZcodeStora.p: /usr/lib/plzcg2 0xf4d2..0xfbbc (PLZ/SYS), its data 0xa2a6..0xa2dc. !

zcodestora MODULE

TYPE
  PB ^BYTE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  TMPL ARRAY [7 BYTE]

EXTERNAL
  p11CE PROCEDURE (WORD BYTE) RETURNS (PNODE)
  p8D20 PROCEDURE (PNODE)
  x8996 ARRAY [80 TMPL]
  xA26F BYTE
  xA272 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ZcodeStora.p%T1.1 11/05/81 12:35:43 - 87wega3.2c.%00'

GLOBAL

  pF4D2 PROCEDURE
  ENTRY
    xA272 := 0
    xA26F := 0
  END pF4D2

  pF4EA PROCEDURE RETURNS (r WORD)
  ENTRY
    r := xA272
  END pF4EA

  pF510 PROCEDURE (a1 BYTE, a2 WORD, a3 WORD) RETURNS (r PNODE)
  ENTRY
    r := p11CE(0, 7)
    r^.b0 := x8996[a1][5]
    r^.b1 := x8996[a1][6]
    r^.b2 := x8996[a1][2]
    r^.b3 := x8996[a1][3]
    r^.b4 := x8996[a1][4]
    r^.b5 := %FF
    r^.w6 := a2
    r^.w8 := a3
    r^.nsons := 0
    r^.w12 := %FFFF
    r^.b18 := 0
    r^.parent := NIL
    p8D20(r)
    r := p11CE(WORD r^.nsons * 2 + %16, 0)
  END pF510

  pF622 PROCEDURE (a1 PNODE, a2 PNODE)
  ENTRY
    a1^.sons[a1^.nsons] := a2
    a2^.parent := a1
    a1^.nsons += 1
  END pF622

  pF672 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b0
  END pF672

  pF69C PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b1
  END pF69C

  pF6C8 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b2
  END pF6C8

  pF6F4 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b3
  END pF6F4

  pF720 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b4
  END pF720

  pF74C PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b5
  END pF74C

  pF778 PROCEDURE (a1 PNODE) RETURNS (r WORD)
  ENTRY
    r := a1^.w6
  END pF778

  pF7A4 PROCEDURE (a1 PNODE) RETURNS (r WORD)
  ENTRY
    r := a1^.w8
  END pF7A4

  pF7D0 PROCEDURE (a1 PNODE, k BYTE) RETURNS (r PNODE)
  ENTRY
    k := a1^.nsons - k - 1
    IF SHORT_INTEGER k < 0 THEN
      r := NIL
    ELSE
      r := a1^.sons[k]
    FI
  END pF7D0

  pF82C PROCEDURE (a1 PNODE) RETURNS (r WORD)
  ENTRY
    r := a1^.w10
  END pF82C

  pF858 PROCEDURE (a1 PNODE) RETURNS (r WORD)
  ENTRY
    r := a1^.w12
  END pF858

  pF884 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b14
  END pF884

  pF8B0 PROCEDURE (a1 PNODE) RETURNS (r WORD)
  ENTRY
    r := a1^.w16
  END pF8B0

  pF8DC PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.nsons
  END pF8DC

  pF908 PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    r := a1^.b18
  END pF908

  pF934 PROCEDURE (a1 PNODE) RETURNS (r PNODE)
  ENTRY
    r := a1^.parent
  END pF934

INTERNAL

  pF960 PROCEDURE (a1 PB, a2 BYTE)
  ENTRY
    a1^ := a2
  END pF960

GLOBAL

  pF986 PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b1 := a2
  END pF986

  pF9AE PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b2 := a2
  END pF9AE

INTERNAL

  pF9D6 PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b3 := a2
  END pF9D6

  pF9FE PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b4 := a2
  END pF9FE

GLOBAL

  pFA26 PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b5 := a2
  END pFA26

  pFA4E PROCEDURE (a1 PNODE, a2 WORD)
  ENTRY
    a1^.w6 := a2
  END pFA4E

  pFA76 PROCEDURE (a1 PNODE, a2 WORD)
  ENTRY
    a1^.w8 := a2
  END pFA76

  pFA9E PROCEDURE (a1 PNODE, k BYTE, a3 PNODE)
  ENTRY
    k := a1^.nsons - k - 1
    IF SHORT_INTEGER k >= 0 THEN a1^.sons[k] := a3 FI
  END pFA9E

  pFAEC PROCEDURE (a1 PNODE, a2 WORD)
  ENTRY
    a1^.w10 := a2
  END pFAEC

  pFB14 PROCEDURE (a1 PNODE, a2 WORD)
  ENTRY
    a1^.w12 := a2
  END pFB14

  pFB3C PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b14 := a2
  END pFB3C

  pFB64 PROCEDURE (a1 PNODE, a2 WORD)
  ENTRY
    a1^.w16 := a2
  END pFB64

  pFB8C PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    a1^.b18 := a1^.b18 OR a2
  END pFB8C

END zcodestora

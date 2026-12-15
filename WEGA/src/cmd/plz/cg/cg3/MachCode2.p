! MachCode2.p: /usr/lib/plzcg3 0x633a..0x6692 (PLZ/SYS), its data 0x6d04..0x6ea0. !

machcode2 MODULE

TYPE
  PB ^BYTE
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE b1 BYTE b2 BYTE]

EXTERNAL
  p408E PROCEDURE (PB)
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  p4688 PROCEDURE (PREGO) RETURNS (BYTE)
  p470C PROCEDURE (PRXO) RETURNS (BYTE)
  p4778 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p48C4 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p67FE PROCEDURE (WORD)
  p6904 PROCEDURE (WORD WORD BYTE)
  p6988 PROCEDURE (WORD WORD BYTE)
  p69DC PROCEDURE (WORD WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MachCode2.p%T1.1 11/05/81 12:43:15 - 87wega3.2c.%00'
  x6D38 ARRAY [* BYTE] := 'RegA:unknown mode%00'
  x6D4A ARRAY [* BYTE] := 'AddrFin:IM:invalid reltag%00'
  x6D64 ARRAY [* BYTE] := 'AddrFin:IM:invalid abstag%00'
  x6D7E ARRAY [* BYTE] := 'AddrFin:bad size%00'
  x6D8F ARRAY [* BYTE] := 'AddrFin:DA:invalid reltag%00'
  x6DA9 ARRAY [* BYTE] := 'AddrFin:X:invalid reltag%00'
  x6DC2 ARRAY [* BYTE] := 'AddrFin:SX:invalid reltag%00'
  x6DDC ARRAY [* BYTE] := 'AddrFin:BA:invalid reltag%00'
  x6DF6 ARRAY [* BYTE] := 'AddrFin:unknown mode%00%00'

GLOBAL

  p633A PROCEDURE (a1 PREGO) RETURNS (r WORD)
  ENTRY
    IF p465E(PADRO a1)
    CASE 2 THEN
      r := WORD p4688(a1)
    CASE 3 THEN
      r := WORD p4688(a1)
    CASE 1 %0B %0C 4 THEN
      r := 0
    CASE 5 %0D THEN
      r := WORD p4688(a1)
    CASE 7 6 THEN
      r := WORD p470C(PRXO a1)
    ELSE
      p408E(#x6D38[0])
    FI
  END p633A

  p63CA PROCEDURE (a1 BYTE, a2 PREGO)
  LOCAL
    v1 WORD
    v2 BYTE
    v3 WORD
    v4 BYTE
    v5 WORD
  ENTRY
    IF p465E(PADRO a2)
    CASE 2 3 THEN
    CASE 1 %0B %0C THEN
      v2, v3 := p4778(PADRO a2)
      IF v2
      CASE 0 4 THEN
      ELSE
        p408E(#x6D4A[0])
      FI
      v4, v5 := p48C4(PADRO a2)
      IF v4
      CASE 0 1 THEN
      ELSE
        p408E(#x6D64[0])
      FI
      v1 := v5 + v3
      IF a1
      CASE 0 3 THEN
        p67FE(v1)
      CASE 1 THEN
        p67FE(v1 * %0100 + v1)
      CASE 7 THEN
        p67FE(0)
        p67FE(v1)
      ELSE
        p408E(#x6D7E[0])
      FI
    CASE 4 THEN
      v2, v3 := p4778(PADRO a2)
      v4, v5 := p48C4(PADRO a2)
      IF v2
      CASE 2 THEN
        p6904(v5, v3, 0)
      CASE 3 THEN
        p69DC(v5, v3)
      CASE 6 THEN
        p6904(v5, v3, 1)
      ELSE
        p408E(#x6D8F[0])
      FI
    CASE 5 THEN
      v2, v3 := p4778(PADRO a2)
      v4, v5 := p48C4(PADRO a2)
      IF v2
      CASE 2 THEN
        p6904(v5, v3, 0)
      CASE 3 THEN
        p69DC(v5, v3)
      CASE 4 THEN
        p6904(v5, v3, 2)
      CASE 6 THEN
        p6904(v5, v3, 1)
      ELSE
        p408E(#x6DA9[0])
      FI
    CASE %0D THEN
      v2, v3 := p4778(PADRO a2)
      v4, v5 := p48C4(PADRO a2)
      IF v2
      CASE 4 THEN
        p6988(v5, v3, 2)
      ELSE
        p408E(#x6DC2[0])
      FI
    CASE 6 THEN
      v2, v3 := p4778(PADRO a2)
      v4, v5 := p48C4(PADRO a2)
      IF v2
      CASE 0 4 THEN
        p67FE(v5 + v3)
      ELSE
        p408E(#x6DDC[0])
      FI
    CASE 7 THEN
      p67FE(WORD p4688(a2) * %0100)
    ELSE
      p408E(#x6DF6[0])
    FI
  END p63CA

END machcode2

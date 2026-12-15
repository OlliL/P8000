! Identify.p: /usr/lib/plzcg2 0xa922..0xace2 (PLZ/SYS), its data 0x8804..0x8966. !

identify MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  RNG RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p8CCA PROCEDURE RETURNS (BYTE)
  pA8C0 PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  pAEEC PROCEDURE (BYTE BYTE BYTE WORD WORD) RETURNS (PNODE)
  pAFD0 PROCEDURE (BYTE PNODE) RETURNS (PNODE)
  pB054 PROCEDURE (BYTE BYTE) RETURNS (PNODE)
  pF356 PROCEDURE RETURNS (BYTE)
  pF3E8 PROCEDURE RETURNS (BYTE BYTE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Identify.p%T1.1 11/05/81 12:12:17 - 87wega3.2c.%00'

GLOBAL
  x8837 ARRAY [40 RNG] := [[0 %0F %7C 0] [%10 %1F %7D 0] [%20 %20 %7F 4] [%21 %24 %69 1] [%25 %28 %68 1] [%33 %33 %53
      0] [%34 %34 %54 0] [%80 %90 %7F 0] [%91 %93 %4E 2] [%98 %9F %4F 1] [%A0 %A7 %50 1] [%A8 %AF %A8 3] [%B0 %B7 %B0
      3] [%B8 %BF %B8 3] [%C0 %C7 %C0 3] [%C8 %CF %C8 3] [%D0 %D7 %D0 3] [%D8 %DF %D8 3] [%E0 %E7 %E0 3] [%E8 %EF %E8
      3] [%F0 %F7 %F0 3] [%F8 %FF %F8 3] [%FF 0 ...] [%70 %77 %70 3] [%78 %7F %78 3] [%80 %90 %3D 0] [%98 %9F %98 3]
      [%A0 %A7 %A0 3] [%A8 %AF %A8 3] [%B0 %B7 %B0 3] [%B8 %BF %B8 3] [%C0 %C7 %C0 3] [%C8 %CF %C8 3] [%D0 %D7 %D0 3]
      [%D8 %DF %D8 3] [%E0 %E7 %E0 3] [%E8 %EF %E8 3] [%F0 %F7 %F0 3] [%FF 0 ...] [0 ...]]

INTERNAL
  x88D7 ARRAY [23 BYTE] := [%F8 %F9 2 3 0 %7A %7B %70 %74 %75 %55 0 0 0 %0E 0 0 0 %48 %45 %4B %4C 0]

INTERNAL

  pA922 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE) RETURNS (r WORD)
  LOCAL
    v1 WORD
  ENTRY
    v1 := WORD (a1 - a2)
    IF a3
    CASE 0 THEN
      r := v1
    CASE 1 THEN
      r := v1 + 1
    CASE 2 THEN
      r := v1 * 2
    CASE 3 THEN
      r := WORD (a1 AND 7)
      IF r > 3 THEN r := r OR %FFF8 FI
    CASE 4 THEN
      r := %FFFF
    ELSE
      p13F6(7)
    FI
  END pA922

  pA9C0 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r1 BYTE, r2 BYTE, r3 WORD)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := pA8C0(a1, a2)
    IF v1 < %27 THEN
      r2 := x8837[v1].b2
      r3 := pA922(a2, x8837[v1].b0, x8837[v1].b3)
      IF x8837[v1].b3
      CASE 0 1 2 4 THEN
        r1 := 1
      ELSE
        r1 := 0
      FI
    ELSE
      r1 := 0
      r3 := 0
      r2 := a2
    FI
  END pA9C0

  pAA8A PROCEDURE (a1 BYTE) RETURNS (r1 WORD, r2 BYTE)
  ENTRY
    IF a1
    CASE 0 THEN
      r1 := %7FFF
    CASE 1 THEN
      r1 := WORD (-%8000)
    CASE 5 6 7 8 9 %0A %12 %13 %14 %15 THEN
      r1 := %8000
    CASE 2 3 %0E THEN
      r1 := 0
    ELSE
      p13F6(8)
    FI
    r2 := x88D7[a1]
  END pAA8A

  pAB02 PROCEDURE (a1 BYTE) RETURNS (r1 WORD, r2 BYTE)
  ENTRY
    r1 := 0
    r2 := a1
  END pAB02

  pAB28 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r1 BYTE, r2 WORD, r3 BYTE)
  ENTRY
    IF a1
    CASE %3A THEN
      r1 := 5
      r2, r3 := pAA8A(a2)
    CASE %3B THEN
      r1 := 4
      r2, r3 := pAB02(a2)
    ELSE
      p13F6(9)
    FI
  END pAB28

GLOBAL

  pAB98 PROCEDURE RETURNS (r1 PNODE, r2 BYTE, r3 BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v2b BYTE
    v3 WORD
    v4 WORD
    v5 BYTE
  ENTRY
    r2 := 0
    r3 := 0
    DO
      v3 := 0
      v1b := 0
      v4 := 0
      v2b, v2, v5 := pF3E8
      IF v2b
      CASE 0 THEN
        IF v2
        CASE %3A %3B THEN
          v1 := v2
          v2 := pF356
          v1b, v4, v2 := pAB28(v1, v2)
        CASE %3E THEN
          v1 := v2
          v2 := pF356
          v1b, v2, v3 := pA9C0(v1, v2)
        ELSE
          v1 := %39
          v1b, v2, v3 := pA9C0(v1, v2)
        FI
        r1 := pAEEC(v1b, v1, v2, v3, v4)
      CASE 3 THEN
        r1 := NIL
        r3 := 1
        EXIT
      CASE %0C THEN
        r1 := pAFD0(v2, r1)
      CASE %20 THEN
        r1 := pB054(v2, v5)
        r2 := 1
      FI
      IF p8CCA = 1 THEN EXIT FI
    OD
  END pAB98

END identify

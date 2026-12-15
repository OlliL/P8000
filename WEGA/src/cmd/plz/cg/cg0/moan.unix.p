! moan.unix.p: /usr/bin/plzcg 0x126a..0x156c (PLZ/SYS), its data 0x0ec8..0x0fb0. !

moan MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p0340 PROCEDURE
  p05B6 PROCEDURE (BYTE PB) RETURNS (BYTE)
  p0684 PROCEDURE (BYTE)
  p076A PROCEDURE (BYTE PB WORD) RETURNS (WORD)
  p07E6 PROCEDURE (BYTE)
  p0856 PROCEDURE (BYTE)
  p0D36 PROCEDURE (BYTE BYTE)
  p0D94 PROCEDURE (BYTE WORD)
  p0DE4 PROCEDURE (BYTE WORD)
  p0F78 PROCEDURE (BYTE PB)
  p11BE PROCEDURE
  p1B44 PROCEDURE
  x02B9 ARRAY [49 BYTE]
  x03D1 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]moan.unix.p%T1.1 11/05/81 11:44:03 - 87wega3.2c.%00'
  x0EFC ARRAY [* BYTE] := 'error abort %00'
  x0F09 ARRAY [* BYTE] := 'plzcg: %00'
  x0F11 ARRAY [2 BYTE] := [%20 0]
  x0F13 ARRAY [* BYTE] := 'plzcg: %00'
  x0F1B ARRAY [* BYTE] := 'can%Qt open %00'
  x0F27 ARRAY [* BYTE] := 'eof encountered on %00'
  x0F3B ARRAY [* BYTE] := 'io error (rio # %%%00'
  x0F4D ARRAY [* BYTE] := ') on %00'
  x0F53 ARRAY [* BYTE] := 'temp file%00%00'

INTERNAL

  p126A PROCEDURE (a1 BYTE)
  ENTRY
    p0F78(2, #x0EFC[0])
    p0D94(2, WORD a1)
  END p126A

  p1294 PROCEDURE
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    DO
      v1 := p076A(7, #v2, 1)
      IF v1 = 0 THEN RETURN FI
      IF v2 = %27 THEN EXIT FI
    OD
    DO
      v1 := p076A(7, #v2, 1)
      IF v1 = 0 ORIF v2 = %27 THEN EXIT FI
      p0D36(2, v2)
    OD
  END p1294

  p12EE PROCEDURE RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
  ENTRY
    v1b := 0
    r := 0
    DO
      v2 := p076A(7, #v1, 1)
      IF v2 = 0 THEN
        r := %FFFF
        RETURN
      FI
      IF v1b = 1 THEN
        IF v1 = %27 THEN v1b := 0 FI
      ELSE
        IF v1
        CASE %30 %31 %32 %33 %34 %35 %36 %37 %38 %39 THEN
          EXIT
        CASE %27 THEN
          v1b := 1
        FI
      FI
    OD
    DO
      IF v1
      CASE %30 %31 %32 %33 %34 %35 %36 %37 %38 %39 THEN
        r := r * %0A + WORD (v1 - %30)
      ELSE
        RETURN
      FI
      v2 := p076A(7, #v1, 1)
      IF v2 = 0 THEN EXIT FI
    OD
    r := %FFFF
  END p12EE

  p13C6 PROCEDURE (a1 BYTE)
  LOCAL
    v1 WORD
  ENTRY
    DO
      v1 := p12EE
      IF v1 = %FFFF THEN RETURN FI
      IF WORD a1 = v1 ORIF v1 = %FF THEN EXIT FI
    OD
    p1294
  END p13C6

GLOBAL

  p13F6 PROCEDURE (a1 BYTE)
  ENTRY
    x03D1 := 1
    p07E6(5)
    p0856(5)
    p0340
    IF a1 <> 0 THEN
      p0F78(2, #x0F09[0])
      p126A(a1)
    FI
    IF p05B6(7, #x02B9[0]) = %80 THEN
      IF a1 <> 0 THEN p0F78(2, #x0F11[0]) FI
      p13C6(a1)
      p0684(7)
    FI
    p0D36(2, %0D)
    x03D1 := 0
    p11BE
    p1B44
  END p13F6

  p148A PROCEDURE (a1 WORD, a2 PB)
  ENTRY
    x03D1 := 1
    p0F78(2, #x0F13[0])
    IF a1
    CASE %C7 THEN
      p0F78(2, #x0F1B[0])
    CASE %C9 THEN
      p0F78(2, #x0F27[0])
    ELSE
      p0F78(2, #x0F3B[0])
      p0DE4(2, a1)
      p0F78(2, #x0F4D[0])
    FI
    IF a2 = NIL THEN
      p0F78(2, #x0F53[0])
    ELSE
      DO
        IF a2^ = 0 ORIF a2^ = %20 THEN EXIT FI
        p0D36(2, a2^)
        a2 := INC a2
      OD
    FI
    p0D36(2, %0D)
    p0340
    p11BE
    x03D1 := 0
    p1B44
  END p148A

END moan

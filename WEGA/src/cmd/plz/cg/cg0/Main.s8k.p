! Main.s8k.p: /usr/bin/plzcg 0x1076..0x1176 (PLZ/SYS), its data 0x0de2..0x0e84. !

main_s8k MODULE

TYPE
  PB ^BYTE

EXTERNAL
  overlay PROCEDURE
  p0340 PROCEDURE
  p0D00 PROCEDURE
  p0D94 PROCEDURE (BYTE WORD)
  p0F78 PROCEDURE (BYTE PB)
  p1176 PROCEDURE
  p11BE PROCEDURE
  p122A PROCEDURE
  pass2 PROCEDURE
  pass3 PROCEDURE RETURNS (WORD WORD)
  openall PROCEDURE (PB)
  procdata PROCEDURE
  prochdr PROCEDURE
  procpet PROCEDURE
  x0295 ARRAY [36 BYTE]
  x03CF BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Main.s8k.p%T1.1 11/05/81 11:41:08 - 87wega3.2c.%00'

GLOBAL
  passno WORD := 1

INTERNAL
  x0E18 ARRAY [* BYTE] := 'Copying Data Section%R%00'
  x0E2E ARRAY [* BYTE] := 'Reading Program Section%R%00'
  x0E47 ARRAY [* BYTE] := ' code bytes produced%T%00'
  x0E5D ARRAY [* BYTE] := ' data bytes produced%R%00%00'

GLOBAL

  p1076 PROCEDURE (a1 PB)
  LOCAL
    v1 WORD
    v2 WORD
  ENTRY
    IF passno
    CASE 1 THEN
      openall(a1)
      IF x03CF = 1 THEN p0F78(2, #x0295[0]) FI
      p0D00
      p1176
      prochdr
      IF x03CF = 1 THEN p0F78(2, #x0E18[0]) FI
      procdata
      procpet
      p122A
      passno := passno + 1
      overlay
    CASE 2 THEN
      IF x03CF = 1 THEN p0F78(2, #x0E2E[0]) FI
      pass2
      passno := passno + 1
      overlay
    CASE 3 THEN
      v1, v2 := pass3
      IF x03CF = 1 THEN
        p0D94(2, v1)
        p0F78(2, #x0E47[0])
        p0D94(2, v2)
        p0F78(2, #x0E5D[0])
      FI
      p0340
      p11BE
    FI
  END p1076

END main_s8k

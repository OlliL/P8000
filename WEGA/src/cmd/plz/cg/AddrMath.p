! AddrMath.p: /usr/bin/plzcg 0x021a..0x0340 (PLZ/SYS), its data 0x0170..0x01b4. !

addrmath MODULE

TYPE
  PB ^BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]AddrMath.p%T1.1 11/05/81 11:39:45 - 87wega3.2c.%00'

GLOBAL

  p021A PROCEDURE (a1 PB, a2 WORD) RETURNS (r PB)
  ENTRY
    r := PB (WORD a1 + a2)
  END p021A

  p0248 PROCEDURE (a1 PB, a2 WORD) RETURNS (r PB)
  ENTRY
    r := PB (WORD a1 - a2)
  END p0248

  p0276 PROCEDURE (a1 PB, a2 WORD) RETURNS (r BYTE)
  ENTRY
    IF WORD a1 + a2 < WORD a1 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p0276

  p02B4 PROCEDURE (a1 PB) RETURNS (r PB)
  ENTRY
    r := PB %FFFF
  END p02B4

  p02CE PROCEDURE (a1 WORD, a2 BYTE) RETURNS (r PB)
  ENTRY
    IF a2
    CASE 0 1 THEN
      r := PB a1
    CASE 3 7 THEN
      IF LONG a1 AND 1 = 1 THEN
        r := PB (a1 + 1)
      ELSE
        r := PB a1
      FI
    FI
  END p02CE

END addrmath

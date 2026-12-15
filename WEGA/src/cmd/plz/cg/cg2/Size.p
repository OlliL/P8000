! Size.p: /usr/lib/plzcg2 0xed52..0xedce (PLZ/SYS), its data 0x9ea0..0x9edc. !

size MODULE

EXTERNAL
  p13F6 PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Size.p%T1.1 11/05/81 12:19:23 - 87wega3.2c.%00'

GLOBAL

  pED52 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1 > a2 THEN
      r := a1
    ELSE
      r := a2
    FI
  END pED52

  pED82 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE 1 THEN
      r := 3
    CASE 3 THEN
      r := 7
    CASE 7 THEN
      r := %0F
    ELSE
      p13F6(%AA)
    FI
  END pED82

END size

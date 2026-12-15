! Size.p: /usr/lib/plzcg2 0xed52..0xedce (PLZ/SYS), its data 0x9ea0..0x9edc: sizes !

size MODULE

CONSTANT
  SBYTE := 1
  SWORD := 3
  SLONG := 7
  SQUAD := %0F

EXTERNAL
  fatal PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Size.p%T1.1 11/05/81 12:19:23 - 87wega3.2c.%00'

GLOBAL

  larger PROCEDURE (a BYTE, b BYTE) RETURNS (r BYTE)
  ENTRY
    IF a > b THEN
      r := a
    ELSE
      r := b
    FI
  END larger

  doubled PROCEDURE (size BYTE) RETURNS (r BYTE)
  ENTRY
    IF size
    CASE SBYTE THEN
      r := SWORD
    CASE SWORD THEN
      r := SLONG
    CASE SLONG THEN
      r := SQUAD
    ELSE
      fatal(170)
    FI
  END doubled

END size

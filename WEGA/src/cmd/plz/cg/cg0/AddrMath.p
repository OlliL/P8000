! AddrMath.p: /usr/bin/plzcg 0x021a..0x0340 (PLZ/SYS), its data 0x0170..0x01b4: unsigned arithmetic with pointers !

addrmath MODULE

CONSTANT
  SNONE := 0
  SBYTE := 1
  SWORD := 3
  SLONG := 7

TYPE
  PB ^BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]AddrMath.p%T1.1 11/05/81 11:39:45 - 87wega3.2c.%00'

GLOBAL

  addptr PROCEDURE (p PB, n WORD) RETURNS (r PB)
  ENTRY
    r := PB (WORD p + n)
  END addptr

  subptr PROCEDURE (p PB, n WORD) RETURNS (r PB)
  ENTRY
    r := PB (WORD p - n)
  END subptr

  ! 1: p + n lies behind the end of the address space. !
  wraps PROCEDURE (p PB, n WORD) RETURNS (yes BYTE)
  ENTRY
    IF WORD p + n < WORD p THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END wraps

  maxptr PROCEDURE (p PB) RETURNS (r PB)
  ENTRY
    r := PB %FFFF
  END maxptr

  ! mask SWORD, SLONG: an even address. !
  align PROCEDURE (p WORD, mask BYTE) RETURNS (r PB)
  ENTRY
    IF mask
    CASE SNONE SBYTE THEN
      r := PB p
    CASE SWORD SLONG THEN
      IF LONG p AND 1 = 1 THEN
        r := PB (p + 1)
      ELSE
        r := PB p
      FI
    FI
  END align

END addrmath

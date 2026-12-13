! longops.p: /bin/as 0x2096..0x250a (PLZ/SYS): the LONG arithmetic of the expressions of as, operands and
  result by pointer: - NOT + - * / MOD AND OR XOR, the relations (TRUE %FF, FALSE 0), the shifts (lshl: n > 0 divides,
  n < 0 multiplies, by 2 to the |n|; lshr the other way). !

longops MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PL ^LONG
  PI ^LONG_INTEGER

INTERNAL
  cnt LONG_INTEGER
  pow LONG
  tmp LONG_INTEGER

GLOBAL
  lneg PROCEDURE (a PL, r PL)
  ENTRY
    r^ := -a^
  END lneg

  lnot PROCEDURE (a PL, r PL)
  ENTRY
    r^ := NOT a^
  END lnot

  ladd PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ + b^
  END ladd

  lsub PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ - b^
  END lsub

  lmul PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ * b^
  END lmul

  ldiv PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ / b^
  END ldiv

  lmod PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ MOD b^
  END lmod

  land PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ AND b^
  END land

  lor PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ OR b^
  END lor

  lxor PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ XOR b^
  END lxor

  leq PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ = b^ THEN t := TRUE ELSE t := FALSE FI
  END leq

  lne PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ <> b^ THEN t := TRUE ELSE t := FALSE FI
  END lne

  llt PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ < b^ THEN t := TRUE ELSE t := FALSE FI
  END llt

  lle PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ <= b^ THEN t := TRUE ELSE t := FALSE FI
  END lle

  lgt PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ > b^ THEN t := TRUE ELSE t := FALSE FI
  END lgt

  lge PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ >= b^ THEN t := TRUE ELSE t := FALSE FI
  END lge

  lshl PROCEDURE (a PL, n PI, r PL)
  ENTRY
    IF n^ <> 0 THEN
      cnt := 0
      pow := 1
      DO
        pow := pow * 2
        cnt := cnt + 1
        IF ABS n^ = cnt THEN EXIT FI
      OD
      IF n^ > LONG_INTEGER 0 THEN r^ := a^ / pow ELSE r^ := a^ * pow FI
    FI
  END lshl

  lshr PROCEDURE (a PL, n PI, r PL)
  ENTRY
    tmp := -n^
    lshl(a, #tmp, r)
  END lshr
END longops

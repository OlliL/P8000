! longmath.p: /bin/as 0x2096..0x250a (PLZ/SYS): the LONG arithmetic of the expressions of as, operands and
  result by pointer: - NOT + - * / MOD AND OR XOR, the relations (TRUE %FF, FALSE 0), the shifts (lshr: n > 0 divides,
  n < 0 multiplies, by 2 to the |n|; lshl the other way). !

longmath MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PL ^LONG
  PI ^LONG_INTEGER

INTERNAL
  RET_BYTE LONG_INTEGER
  pow LONG
  tmp LONG_INTEGER

GLOBAL

  ! r := -a (longs through pointers, for the expressions of pass 1). !
  lneg PROCEDURE (a PL, r PL)
  ENTRY
    r^ := -a^
  END lneg

  ! r := NOT a. !
  lnot PROCEDURE (a PL, r PL)
  ENTRY
    r^ := NOT a^
  END lnot

  ! r := a + b. !
  ladd PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ + b^
  END ladd

  ! r := a - b. !
  lsub PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ - b^
  END lsub

  ! r := a * b. !
  lmul PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ * b^
  END lmul

  ! r := a / b. !
  ldiv PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ / b^
  END ldiv

  ! r := a MOD b. !
  lmod PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ MOD b^
  END lmod

  ! r := a AND b. !
  land PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ AND b^
  END land

  ! r := a OR b. !
  lor PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ OR b^
  END lor

  ! r := a XOR b. !
  lxor PROCEDURE (a PL, b PL, r PL)
  ENTRY
    r^ := a^ XOR b^
  END lxor

  ! a = b. !
  leq PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ = b^ THEN t := TRUE ELSE t := FALSE FI
  END leq

  ! a <> b. !
  lne PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ <> b^ THEN t := TRUE ELSE t := FALSE FI
  END lne

  ! a < b. !
  llt PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ < b^ THEN t := TRUE ELSE t := FALSE FI
  END llt

  ! a <= b. !
  lle PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ <= b^ THEN t := TRUE ELSE t := FALSE FI
  END lle

  ! a > b. !
  lgt PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ > b^ THEN t := TRUE ELSE t := FALSE FI
  END lgt

  ! a >= b. !
  lge PROCEDURE (a PL, b PL) RETURNS (t BYTE)
  ENTRY
    IF a^ >= b^ THEN t := TRUE ELSE t := FALSE FI
  END lge

  ! r := a shifted right by n (left for n < 0) through a power of 2; for n = 0 r is not written (execop then gives
    0: a quirk of the original). !
  lshr PROCEDURE (a PL, n PI, r PL)
  ENTRY
    IF n^ <> 0 THEN
      RET_BYTE := 0
      pow := 1
      DO
        pow := pow * 2
        RET_BYTE := RET_BYTE + 1
        IF ABS n^ = RET_BYTE THEN EXIT FI
      OD
      IF n^ > LONG_INTEGER 0 THEN r^ := a^ / pow ELSE r^ := a^ * pow FI
    FI
  END lshr

  ! r := a shifted left by n (lshr by -n). !
  lshl PROCEDURE (a PL, n PI, r PL)
  ENTRY
    tmp := -n^
    lshr(a, #tmp, r)
  END lshl
END longmath

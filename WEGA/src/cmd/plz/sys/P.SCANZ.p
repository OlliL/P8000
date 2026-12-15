! P.SCANZ.p: /usr/bin/plzsys 0x71b6..0x7404 (PLZ/SYS), its data 0x7d6a..0x7dae: the parts of the scanner: numbers, the
  check behind a word !

scanz MODULE

CONSTANT
  NUMBER := 2

EXTERNAL
  error PROCEDURE (BYTE)
  empty3 PROCEDURE
  nextch PROCEDURE
  noext BYTE
  nextlen BYTE
  tok BYTE
  tokval WORD
  ch BYTE
  tokpos BYTE
  prevch BYTE
  cclass ARRAY [128 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.SCANZ.p%T1.1 11/05/81 10:41:11 - 87wega3.2c.%00'

GLOBAL

  ! An error at the current character. !
  scanerr PROCEDURE (err BYTE)
  ENTRY
    tokpos := nextlen - 1
    error(err)
  END scanerr

  ! Warning 1 when no delimiter stands behind a word or number. !
  chkdelim PROCEDURE
  ENTRY
    empty3
    IF cclass[ch]
    CASE 6 7 8 3 2 THEN
      scanerr(1)
    FI
  END chkdelim

  decimal PROCEDURE
  LOCAL
    d WORD
    v WORD
    u1 WORD
  ENTRY
    empty3
    tok := NUMBER
    tokval := WORD (ch - '0')
    DO
      nextch
      IF cclass[ch] <> 8 THEN EXIT FI
      IF tokval > %1999 THEN
        IF noext = 0 THEN
          scanerr(240)
        ELSE
          scanerr(10)
        FI
        tokval := 0
      FI
      v := tokval * %0A
      d := WORD (ch - '0')
      IF %FFFF - d < v THEN
        IF noext = 0 THEN
          scanerr(240)
        ELSE
          scanerr(10)
        FI
      FI
      tokval := v + d
    OD
    chkdelim
  END decimal

  ! The value of a hexadecimal digit. !
  digit PROCEDURE RETURNS (v BYTE, bad BYTE)
  ENTRY
    empty3
    bad := 0
    IF cclass[ch] = 8 THEN
      v := ch - '0'
    ELSE
      IF cclass[ch] = 6 THEN
        v := ch AND %4F - %37
      ELSE
        bad := 1
      FI
    FI
  END digit

  hexnum PROCEDURE
  LOCAL
    d BYTE
    bad BYTE
  ENTRY
    empty3
    tok := NUMBER
    nextch
    d, bad := digit
    IF bad = 1 THEN
      scanerr(13)
    ELSE
      tokval := WORD d
      DO
        nextch
        d, bad := digit
        IF bad = 1 THEN EXIT FI
        IF tokval > %0FFF THEN
          IF noext = 0 THEN
            scanerr(240)
          ELSE
            scanerr(16)
          FI
          tokval := 0
        FI
        tokval := tokval * %10 + WORD d
      OD
    FI
    chkdelim
  END hexnum

  ! Whether a + or - has a blank before and none behind it. !
  signalone PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF cclass[prevch] = 4 ANDIF cclass[ch] <> 4 THEN
      r := 1
    ELSE
      r := 0
    FI
  END signalone

END scanz

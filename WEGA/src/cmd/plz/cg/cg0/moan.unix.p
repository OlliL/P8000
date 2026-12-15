! moan.unix.p: /usr/bin/plzcg 0x126a..0x156c (PLZ/SYS), its data 0x0ec8..0x0fb0: the messages; the texts of the
  numbers come from the file plzcg.errs: numbers, then the text in quotes !

moan MODULE

CONSTANT
  LUTTY := 2
  LUOBJ := 5
  LUERR := 7
  RCOK := %80
  RCNFILE := %C7
  RCEOF := %C9

TYPE
  PB ^BYTE

EXTERNAL
  closeall PROCEDURE
  tryopen PROCEDURE (BYTE PB) RETURNS (BYTE)
  closelu PROCEDURE (BYTE)
  getsome PROCEDURE (BYTE PB WORD) RETURNS (WORD)
  rewind PROCEDURE (BYTE)
  truncate PROCEDURE (BYTE)
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE WORD)
  puthex PROCEDURE (BYTE WORD)
  putstr PROCEDURE (BYTE PB)
  endmem PROCEDURE
  stop PROCEDURE
  errname ARRAY [49 BYTE]
  closing BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]moan.unix.p%T1.1 11/05/81 11:44:03 - 87wega3.2c.%00'
  tabort ARRAY [* BYTE] := 'error abort %00'
  tprog1 ARRAY [* BYTE] := 'plzcg: %00'
  tblank ARRAY [2 BYTE] := [%20 0]
  tprog2 ARRAY [* BYTE] := 'plzcg: %00'
  topen ARRAY [* BYTE] := 'can%Qt open %00'
  teof ARRAY [* BYTE] := 'eof encountered on %00'
  tioerr ARRAY [* BYTE] := 'io error (rio # %%%00'
  ton ARRAY [* BYTE] := ') on %00'
  ttemp ARRAY [* BYTE] := 'temp file%00%00'

INTERNAL

  abortmsg PROCEDURE (code BYTE)
  ENTRY
    putstr(LUTTY, #tabort[0])
    putdec(LUTTY, WORD code)
  END abortmsg

  copymsg PROCEDURE
  LOCAL
    n WORD
    c BYTE
  ENTRY
    DO
      n := getsome(LUERR, #c, 1)
      IF n = 0 THEN RETURN FI
      IF c = %27 THEN EXIT FI
    OD
    DO
      n := getsome(LUERR, #c, 1)
      IF n = 0 ORIF c = %27 THEN EXIT FI
      putch(LUTTY, c)
    OD
  END copymsg

  ! The next number outside of quotes, %FFFF at the end. !
  nextnum PROCEDURE RETURNS (num WORD)
  LOCAL
    c BYTE
    quoted BYTE
    n WORD
  ENTRY
    quoted := 0
    num := 0
    DO
      n := getsome(LUERR, #c, 1)
      IF n = 0 THEN
        num := %FFFF
        RETURN
      FI
      IF quoted = 1 THEN
        IF c = %27 THEN quoted := 0 FI
      ELSE
        IF c
        CASE '0' '1' '2' '3' '4' '5' '6' '7' '8' '9' THEN
          EXIT
        CASE %27 THEN
          quoted := 1
        FI
      FI
    OD
    DO
      IF c
      CASE '0' '1' '2' '3' '4' '5' '6' '7' '8' '9' THEN
        num := num * %0A + WORD (c - '0')
      ELSE
        RETURN
      FI
      n := getsome(LUERR, #c, 1)
      IF n = 0 THEN EXIT FI
    OD
    num := %FFFF
  END nextnum

  ! 255 in the file fits every code. !
  findmsg PROCEDURE (code BYTE)
  LOCAL
    num WORD
  ENTRY
    DO
      num := nextnum
      IF num = %FFFF THEN RETURN FI
      IF WORD code = num ORIF num = %FF THEN EXIT FI
    OD
    copymsg
  END findmsg

GLOBAL

  ! The message of the error, the object file cut to nothing, the end. !
  fatal PROCEDURE (code BYTE)
  ENTRY
    closing := 1
    rewind(LUOBJ)
    truncate(LUOBJ)
    closeall
    IF code <> 0 THEN
      putstr(LUTTY, #tprog1[0])
      abortmsg(code)
    FI
    IF tryopen(LUERR, #errname[0]) = RCOK THEN
      IF code <> 0 THEN putstr(LUTTY, #tblank[0]) FI
      findmsg(code)
      closelu(LUERR)
    FI
    putch(LUTTY, %0D)
    closing := 0
    endmem
    stop
  END fatal

  ioabort PROCEDURE (rc WORD, name PB)
  ENTRY
    closing := 1
    putstr(LUTTY, #tprog2[0])
    IF rc
    CASE RCNFILE THEN
      putstr(LUTTY, #topen[0])
    CASE RCEOF THEN
      putstr(LUTTY, #teof[0])
    ELSE
      putstr(LUTTY, #tioerr[0])
      puthex(LUTTY, rc)
      putstr(LUTTY, #ton[0])
    FI
    IF name = NIL THEN
      putstr(LUTTY, #ttemp[0])
    ELSE
      DO
        IF name^ = 0 ORIF name^ = %20 THEN EXIT FI
        putch(LUTTY, name^)
        name := INC name
      OD
    FI
    putch(LUTTY, %0D)
    closeall
    endmem
    closing := 0
    stop
  END ioabort

END moan

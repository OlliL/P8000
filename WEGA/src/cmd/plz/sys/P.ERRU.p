! P.ERRU.p: /usr/bin/plzsys 0x4930..0x4c86 (PLZ/SYS), its data 0x063e..0x071e: the errors: of the current line and the
  line before they are kept in lists sorted by their position and printed below the line (puterrs) !

erru MODULE

TYPE
  PB ^BYTE
  BA ARRAY [256 BYTE]
  PBA ^BA
  ERRS ARRAY [31 BYTE]
  LINE ARRAY [137 BYTE]
  PERRS ^ERRS
  PLINE ^LINE

EXTERNAL
  numtext PROCEDURE (WORD PB BYTE BYTE) RETURNS (PB BYTE)
  put PROCEDURE (BYTE PB WORD)
  compile PROCEDURE (PB)
  trace PROCEDURE (BYTE)
  line PLINE
  prevpos BYTE
  tokpos BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.ERRU.p%T1.1 11/05/81 10:36:30 - 87wega3.2c.%00'
  iserr BYTE  ! the current line has errors, warnings !
  iswarn BYTE

GLOBAL
  iserrp BYTE  ! the line before !
  iswarnp BYTE
  nerrors WORD
  nwarnings WORD
  newline BYTE  ! the scanner has passed the end of the line before the current token !

INTERNAL
  errbufs ARRAY [4 ERRS]  ! the number of entries, then the entries from 1 !
  poscur PERRS := #errbufs[0]  ! the positions and numbers of the errors of the current line !
  posprev PERRS := #errbufs[1]  ! of the line before !
  numcur PERRS := #errbufs[2]
  numprev PERRS := #errbufs[3]
  blank BYTE := ' '
  tabchar BYTE := 9
  caret BYTE := '^'
  crchar BYTE := %0D
  txerror ARRAY [* BYTE] := '***error(S)  '
  txwarn ARRAY [* BYTE] := '***warning(S)  '

GLOBAL

  ! The errors of the current line become those of the line before. !
  nexterrs PROCEDURE
  LOCAL
    p PERRS
    q PERRS
  ENTRY
    iserrp := iserr
    iswarnp := iswarn
    iserr := 0
    iswarn := 0
    p := posprev
    posprev := poscur
    poscur := p
    q := numprev
    numprev := numcur
    numcur := q
    poscur^[0] := 0
  END nexterrs

INTERNAL

  ! Error err at the position pos into the sorted lists poss, nums (one at a position, 30 a line); warnings are the
    numbers to 9. Numbers from 241 (errors of the compiler itself) only when there is no other error. !
  adderr PROCEDURE (err BYTE, nums PBA, flags PBA, pos BYTE, poss PERRS)
  LOCAL
    tmp BYTE
    n BYTE
    i BYTE
  ENTRY
    trace(0)
    IF (err < 241 ORIF nerrors <= 0) ANDIF poss^[0] < %1E THEN
      n := poss^[0]
      i := 1
      DO
        IF i > n THEN EXIT FI
        IF poss^[i] = pos THEN RETURN FI
        IF poss^[i] > pos THEN
          tmp := poss^[i]
          poss^[i] := pos
          pos := tmp
          tmp := nums^[i]
          nums^[i] := err
          err := tmp
        FI
        i += 1
      OD
      poss^[0] += 1
      poss^[i] := pos
      nums^[i] := err
      IF err > 9 THEN
        nerrors += 1
        flags^[0] := 1
      ELSE
        nwarnings += 1
        flags^[1] := 1
      FI
    FI
  END adderr

GLOBAL

  ! An error at the current token. !
  error PROCEDURE (err BYTE)
  ENTRY
    adderr(err, PBA numcur, PBA #iserr, tokpos, poscur)
  END error

  ! An error at the token before (on the line before when a line end lies between). !
  errorp PROCEDURE (err BYTE)
  ENTRY
    IF newline = 0 THEN
      adderr(err, PBA numcur, PBA #iserr, prevpos, poscur)
    ELSE
      adderr(err, PBA numprev, PBA #iserrp, prevpos, posprev)
    FI
  END errorp

INTERNAL

  ! As errorp; not used. !
  error2 PROCEDURE (err BYTE)
  ENTRY
    errorp(err)
  END error2

GLOBAL

  ! The line of the carets, the line with the numbers. !
  puterrs PROCEDURE (lu BYTE)
  LOCAL
    i BYTE
    col BYTE
    n BYTE
    p PB
    len BYTE
    buf ARRAY [4 BYTE]
  ENTRY
    n := posprev^[0]
    i := 1
    col := 0
    DO
      IF i > n THEN EXIT FI
      DO
        IF posprev^[i] <= col THEN EXIT FI
        IF line^[col] = 9 THEN
          put(lu, #tabchar, 1)
        ELSE
          put(lu, #blank, 1)
        FI
        col += 1
      OD
      put(lu, #caret, 1)
      col += 1
      i += 1
    OD
    put(lu, #crchar, 1)
    IF iserrp = 1 THEN put(lu, #txerror[0], %0D) FI
    IF iswarnp = 1 THEN put(lu, #txwarn[0], %0F) FI
    i := 1
    DO
      IF i > n THEN EXIT FI
      p, len := numtext(WORD numprev^[i], #buf[0], %0A, 4)
      put(lu, #buf[0], 4)
      i += 1
    OD
    put(lu, #crchar, 1)
  END puterrs

  ! Calls compile. !
  start PROCEDURE (args PB)
  ENTRY
    compile(args)
  END start

END erru

! P.inoutu.p: /usr/bin/plzsys 0x5230..0x589c (PLZ/SYS), its data 0x6e00..0x7150: the files: source, listing, Z code,
  temporary file, errors; the lines of the listing !

inoutu MODULE

TYPE
  PB ^BYTE
  LINE ARRAY [137 BYTE]
  PLINE ^LINE

EXTERNAL
  nexterrs PROCEDURE
  errorp PROCEDURE (BYTE)
  puterrs PROCEDURE (BYTE)
  empty1 PROCEDURE
  empty3 PROCEDURE
  stars PROCEDURE (PB BYTE) RETURNS (PB)
  giveup PROCEDURE
  GETSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  OPEN PROCEDURE (BYTE PB BYTE) RETURNS (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  DELETE PROCEDURE (BYTE PB) RETURNS (BYTE)
  CLOSE PROCEDURE (BYTE) RETURNS (BYTE)
  BGETSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  BPUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  getpid PROCEDURE RETURNS (WORD)
  iserrp BYTE
  iswarnp BYTE
  nerrors WORD
  newline BYTE
  tracing BYTE
  dumping BYTE
  codebuf ARRAY [1000 BYTE]
  iorc BYTE
  iocnt WORD
  ch BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.inoutu.p%T1.1 11/05/81 10:41:44 - 87wega3.2c.%00'

GLOBAL
  lumsg BYTE := 2  ! the logical units: messages, the standard output !

INTERNAL
  lustd BYTE := 3  ! standard error; not opened !

GLOBAL
  lusrc BYTE := 4  ! source !
  lulst BYTE := 5  ! listing !
  luz BYTE := 6  ! Z code !
  lutmp BYTE := 7  ! temporary file !
  luerr BYTE := 8  ! error file !
  stmtnext WORD := %FFFF  ! the first statement of the line being read, %FFFF none !
  stmtline WORD := %FFFF  ! of the line before !

INTERNAL
  line1 LINE := [%70 %6C %7A %73 %79 %73 %20 %30 %2E %30 %30 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20
      %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %20 %0D 0 ...]

GLOBAL
  line PLINE := #line1  ! the line to be printed; the line number and the statement in the first 12 characters !

INTERNAL
  linevers PB := #line1[%14]  ! in the head line: the version !

GLOBAL
  linetarg PB := #line1[%0C]  ! the target machine !
  linename PB := #line1[7]  ! the place of the version !

INTERNAL
  tostd BYTE  ! 1: errors also on lustd; never set !

GLOBAL
  linelen WORD := %2A
  erropt BYTE  ! 1 with -e: errors into a file !
  lineno WORD := 1
  nextlen WORD := %0C  ! the length of the line being read: the position of the current character !

INTERNAL
  line2 LINE := [%20 ...]
  gotcr BYTE  ! the last character was the end of a line !
  gateof BYTE  ! the end of the file was read !
  nextline PLINE := #line2  ! the line being read !
  txioerr ARRAY [* BYTE] := 'i/o error '
  fnone0 ARRAY [* BYTE] := '                   %R'  ! the names of the files in the order of the logical units !
  fnone1 ARRAY [* BYTE] := '                   %R'
  fnstdout ARRAY [* BYTE] := 'standard output    %R'
  fnstderr ARRAY [* BYTE] := 'standard error     %R'
  fnsource ARRAY [* BYTE] := 'source file        %R'
  fnlist ARRAY [* BYTE] := 'listing file       %R'
  fnz ARRAY [* BYTE] := 'zcode file         %R'
  fntmp ARRAY [* BYTE] := 'temporary file     %R'
  fnerr ARRAY [* BYTE] := 'error file         %R'
  filenames ARRAY [9 PB] := [#fnone0[0] #fnone1[0] #fnstdout[0] #fnstderr[0] #fnsource[0] #fnlist[0] #fnz[0]
      #fntmp[0] #fnerr[0]]
  nextptr PB := #line2[%0C]
  inbuf ARRAY [256 BYTE]
  incnt WORD
  inrc BYTE := %80
  inptr PB
  tmpname ARRAY [* BYTE] := '/tmp/p'
  tmpnum ARRAY [* BYTE] := '         %00'

GLOBAL

  ! The number n as text at p, at least wid characters (blanks before it), stars when it is too long; the character
    behind it and the length. !
  numtext PROCEDURE (n WORD, p PB, base BYTE, wid BYTE) RETURNS (q PB, len BYTE)
  LOCAL
    c BYTE
    b WORD
    s PB
    e PB
  ENTRY
    len := 0
    q := p
    b := WORD base
    IF b > 1 THEN
      DO
        c := BYTE (n MOD b)
        IF c >= %0A THEN
          c += %37
        ELSE
          c += %30
        FI
        q^ := c
        len += 1
        q := INC q
        n := n / b
        IF n = 0 THEN EXIT FI
        IF wid <> 0 ANDIF len >= wid THEN
          q := stars(p, wid)
          RETURN
        FI
      OD
      DO
        IF len >= wid THEN EXIT FI
        q^ := %20
        q := INC q
        len += 1
      OD
      s := p
      e := DEC q
      DO
        IF s >= e THEN EXIT FI
        c := s^
        s^ := e^
        e^ := c
        s := INC s
        e := DEC e
      OD
    FI
  END numtext

  ! Prints an input or output error (rc of the last operation) and gives up. !
  chkio PROCEDURE (lu BYTE)
  LOCAL
    rc BYTE
    u1 ARRAY [4 BYTE]
  ENTRY
    IF iorc <> %80 ANDIF iorc <> %82 THEN
      iocnt, rc := PUTSEQ(lumsg, #txioerr[0], %0A)
      iocnt, rc := PUTSEQ(lumsg, filenames[lu], %14)
      IF iorc AND %40 <> 0 THEN giveup FI
    FI
  END chkio

  ! Opens the temporary file /tmp/pPID. !
  opentmp PROCEDURE (p PB)
  LOCAL
    q PB
    n BYTE
  ENTRY
    q, n := numtext(getpid, #tmpnum[0], %0A, 0)
    q^ := %0D
    iorc := OPEN(lutmp, #tmpname[0], 1)
    chkio(lutmp)
  END opentmp

  ! Deletes it. !
  deltmp PROCEDURE
  ENTRY
    iorc := DELETE(lutmp, #tmpname[0])
  END deltmp

  ! Writes n bytes; with an error the program ends. !
  put PROCEDURE (lu BYTE, p PB, n WORD)
  ENTRY
    IF nerrors = 0 ORIF lu <> lutmp ANDIF lu <> luz ORIF tracing = 1 ORIF dumping = 1 THEN
      IF lu = lutmp ORIF lu = luz THEN
        iocnt, iorc := BPUTSEQ(lu, p, n)
      ELSE
        iocnt, iorc := PUTSEQ(lu, p, n)
      FI
      chkio(lu)
    FI
  END put

  ! Sets the position of the Z code file. !
  seekz PROCEDURE (pos WORD)
  ENTRY
    iorc := SEEK(luz, 0, pos, 0)
    chkio(luz)
  END seekz

  ! Appends the temporary file. !
  copytmp PROCEDURE (dest BYTE, src BYTE)
  ENTRY
    iorc := CLOSE(lutmp)
    chkio(lutmp)
    iorc := OPEN(lutmp, #tmpname[0], 0)
    chkio(lutmp)
    DO
      iocnt, iorc := BGETSEQ(src, #codebuf[0], %03E8)
      IF iorc = %C9 THEN
        put(dest, #codebuf[0], iocnt)
        EXIT
      FI
      chkio(src)
      put(dest, #codebuf[0], iocnt)
    OD
  END copytmp

INTERNAL

  blanks PROCEDURE (p PB, n BYTE)
  ENTRY
    DO
      IF n <= 0 THEN EXIT FI
      p^ := %20
      n -= 1
      p := INC p
    OD
  END blanks

GLOBAL

  ! The end of a line: line number and statement, the line into the listing, its errors (also on lumsg and into the
    error file); the line being read becomes the current one. !
  endline PROCEDURE
  LOCAL
    p PLINE
    q PB
    n BYTE
  ENTRY
    empty1
    IF lineno > 1 THEN
      q, n := numtext(lineno - 1, PB line, %0A, 4)
      IF stmtline = %FFFF THEN
        blanks(q, 4)
      ELSE
        q, n := numtext(stmtline, q, %0A, 4)
      FI
    FI
    put(lulst, PB line, linelen)
    IF tostd = 1 THEN put(lustd, PB line, linelen) FI
    IF iserrp = 1 ORIF iswarnp = 1 THEN
      puterrs(lulst)
      IF tostd = 1 THEN
        puterrs(lustd)
      ELSE
        put(lumsg, PB line, linelen)
        puterrs(lumsg)
      FI
      IF erropt = 1 THEN
        put(luerr, PB line, linelen)
        puterrs(luerr)
      FI
    FI
    IF lineno = 1 THEN blanks(#line^[8], 4) FI
    lineno += 1
    p := line
    line := nextline
    nextline := p
    nexterrs
    linelen := nextlen
    nextlen := %0C
    nextptr := #nextline^[%0C]
    nextptr^ := %0D
    stmtline := stmtnext
    stmtnext := %FFFF
  END endline

INTERNAL

  ! The current character into the line being read (at most 120). !
  linechar PROCEDURE
  ENTRY
    empty3
    IF ch = %0D THEN gotcr := 1 FI
    IF nextlen >= %85 THEN
      nextlen -= 1
      nextptr := DEC nextptr
    FI
    nextptr^ := ch
    nextlen += 1
    nextptr := INC nextptr
  END linechar

  ! The next character of the source. !
  getch PROCEDURE RETURNS (n WORD, rc BYTE, c BYTE)
  ENTRY
    IF incnt = 0 THEN
      DO
        IF inrc = %80 THEN
          incnt, inrc := GETSEQ(lusrc, #inbuf[0], %0100)
          IF incnt > 0 THEN EXIT FI
        FI
        n := 0
        rc := inrc
        RETURN
      OD
      inptr := #inbuf[0]
    FI
    c := inptr^
    inptr := INC inptr
    incnt -= 1
    rc := %80
    n := 1
  END getch

GLOBAL

  ! The next character into ch; %0D at the end of the file, then 0. !
  nextch PROCEDURE
  ENTRY
    empty3
    IF gateof = 1 THEN
      errorp(199)
      ch := %0D
      linechar
      endline
      endline
      giveup
    FI
    iocnt, iorc, ch := getch
    IF iorc = %C9 THEN
      IF gotcr <> 1 THEN
        ch := %0D
      ELSE
        ch := 0
        gateof := 1
      FI
    ELSE
      chkio(lusrc)
    FI
    IF gotcr = 1 THEN
      gotcr := 0
      newline := 1
      endline
    FI
    ch := ch AND %7F
    linechar
  END nextch

END inoutu

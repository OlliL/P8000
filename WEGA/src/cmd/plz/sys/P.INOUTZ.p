! P.INOUTZ.p: /usr/bin/plzsys 0x589c..0x59a2 (PLZ/SYS), its data 0x7150..0x7184: the statement numbers of the listing
  !

inoutz MODULE

TYPE
  PB ^BYTE

EXTERNAL
  stmtnext WORD
  stmtline WORD
  lineno WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.INOUTZ.p%T1.1 11/05/81 10:37:51 - 87wega3.2c.%00'

GLOBAL

  ! n stars. !
  stars PROCEDURE (p PB, n BYTE) RETURNS (q PB)
  LOCAL
    i BYTE
  ENTRY
    q := p
    i := 1
    DO
      IF i > n THEN EXIT FI
      q^ := %2A
      q := INC q
      i += 1
    OD
  END stars

  ! Statement n starts in line ln. !
  addstmt PROCEDURE (n WORD, ln WORD)
  ENTRY
    n := n AND %7FFF
    IF ln = lineno THEN
      IF stmtnext > n THEN stmtnext := n FI
    ELSE
      IF lineno - 1 = ln ANDIF stmtline > n THEN stmtline := n FI
    FI
  END addstmt

  ! It does not. !
  delstmt PROCEDURE (n WORD, ln WORD)
  ENTRY
    n := n AND %7FFF
    IF ln = lineno THEN
      IF n = stmtnext THEN stmtnext := %FFFF FI
    ELSE
      IF lineno - 1 = ln ANDIF n = stmtline THEN stmtline := %FFFF FI
    FI
  END delstmt

END inoutz

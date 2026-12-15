! StmtFixups.p: /usr/lib/plzcg3 0x7d7a..0x7e44 (PLZ/SYS), its data 0x73c6..0x7400: the addresses of the statements !

stmtfixups MODULE

CONSTANT
  ISTMT := %2D

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instlen PROCEDURE (PINST) RETURNS (BYTE)
  nextinst PROCEDURE (PINST) RETURNS (PINST)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]StmtFixups.p%T1.1 11/05/81 12:44:49 - 87wega3.2c.%00'

GLOBAL
  curtab PLTAB
  curline BYTE

INTERNAL

  addstmt PROCEDURE (adr WORD)
  ENTRY
    IF curtab <> NIL THEN
      IF curtab^.n <= curline THEN
        curtab := curtab^.next
        curline := 0
        IF curtab = NIL THEN RETURN FI
      FI
      adr := WORD (BYTE adr) * %0100 + adr / %0100
      curtab^.tab[curline].val := adr
      curline += 1
    FI
  END addstmt

GLOBAL

  stmtadrs PROCEDURE (i PINST, adr WORD)
  ENTRY
    DO
      IF i = NIL THEN EXIT FI
      IF instop(i) = ISTMT THEN addstmt(adr) FI
      adr += WORD instlen(i)
      i := nextinst(i)
    OD
  END stmtadrs

END stmtfixups

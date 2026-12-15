! StackDepth.p: /usr/lib/plzcg2 0xf2ae..0xf356 (PLZ/SYS), its data 0xa1a2..0xa202: the statement numbers !

stackdepth MODULE

CONSTANT
  SNONE := 0
  ISTMT := %2D

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]

EXTERNAL
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  setval PROCEDURE (PDESC WORD)
  linetabs PLTAB
  dconst DESC
  stmttab PLTAB
  stmtno BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]StackDepth.p%T1.1 11/05/81 12:32:45 - 87wega3.2c.%00'

GLOBAL
  depths ARRAY [20 WORD]  ! the bytes on the stack behind the frame, by the nesting of the calls !
  ndepth BYTE

GLOBAL

  putstmt PROCEDURE (pos WORD)
  ENTRY
    IF stmttab <> NIL THEN
      IF stmttab^.n <= stmtno THEN
        stmttab := stmttab^.next
        stmtno := 0
        IF stmttab = NIL THEN RETURN FI
      FI
      IF stmttab^.tab[stmtno].val = pos THEN
        setval(#dconst, pos)
        gen2(ISTMT, SNONE, #dconst, NIL)
        stmtno += 1
      FI
    FI
  END putstmt

  initstmt PROCEDURE
  ENTRY
    stmttab := linetabs
    stmtno := 0
  END initstmt

END stackdepth

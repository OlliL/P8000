! StmtMatch.p: /usr/lib/plzcg2 0xf356..0xf356 (PLZ/SYS), its data 0xa202..0xa23a. !

stmtmatch MODULE

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]StmtMatch.p%T1.1 11/05/81 14:35:51 - 87wega3.2c.%00'

GLOBAL
  stmttab PLTAB
  stmtno BYTE

END stmtmatch

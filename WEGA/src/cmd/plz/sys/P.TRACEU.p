! P.TRACEU.p: /usr/bin/plzsys 0x7404..0x7422 (PLZ/SYS), its data 0x7dae..0x7de2: the trace, taken out !

traceu MODULE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.TRACEU.p%T1.1 11/05/81 10:41:21 - 87wega3.2c.%00'

GLOBAL
  lutrace BYTE := 2

GLOBAL

  ! Empty; the procedures of the parser call it with their number. !
  trace PROCEDURE (n BYTE)
  ENTRY
  END trace

INTERNAL

  ! Empty, not used. !
  trace2 PROCEDURE (a WORD, b WORD)
  ENTRY
  END trace2

END traceu

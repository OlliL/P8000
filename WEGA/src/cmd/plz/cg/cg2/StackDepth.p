! StackDepth.p: /usr/lib/plzcg2 0xf2ae..0xf356 (PLZ/SYS), its data 0xa1a2..0xa202. !

stackdepth MODULE

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]

EXTERNAL
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p5F8E PROCEDURE (PDESC WORD)
  x03D8 PLTAB
  d66B2 DESC
  xA236 PLTAB
  xA238 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]StackDepth.p%T1.1 11/05/81 12:32:45 - 87wega3.2c.%00'

GLOBAL
  xA1D8 ARRAY [20 WORD]
  xA200 BYTE

GLOBAL

  pF2AE PROCEDURE (a1 WORD)
  ENTRY
    IF xA236 <> NIL THEN
      IF xA236^.n <= xA238 THEN
        xA236 := xA236^.next
        xA238 := 0
        IF xA236 = NIL THEN RETURN FI
      FI
      IF xA236^.tab[xA238].val = a1 THEN
        p5F8E(#d66B2, a1)
        p2D52(%2D, 0, #d66B2, NIL)
        xA238 += 1
      FI
    FI
  END pF2AE

  pF330 PROCEDURE
  ENTRY
    xA236 := x03D8
    xA238 := 0
  END pF330

END stackdepth

! StmtFixups.p: /usr/lib/plzcg3 0x7d7a..0x7e44 (PLZ/SYS), its data 0x73c6..0x7400. !

stmtfixups MODULE

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p4358 PROCEDURE (PINST) RETURNS (BYTE)
  p4384 PROCEDURE (PINST) RETURNS (PINST)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]StmtFixups.p%T1.1 11/05/81 12:44:49 - 87wega3.2c.%00'

GLOBAL
  x73FC PLTAB
  x73FE BYTE

INTERNAL

  p7D7A PROCEDURE (a1 WORD)
  ENTRY
    IF x73FC <> NIL THEN
      IF x73FC^.n <= x73FE THEN
        x73FC := x73FC^.next
        x73FE := 0
        IF x73FC = NIL THEN RETURN FI
      FI
      a1 := WORD (BYTE a1) * %0100 + a1 / %0100
      x73FC^.tab[x73FE].val := a1
      x73FE += 1
    FI
  END p7D7A

GLOBAL

  p7DF2 PROCEDURE (a1 PINST, a2 WORD)
  ENTRY
    DO
      IF a1 = NIL THEN EXIT FI
      IF p4302(a1) = %2D THEN p7D7A(a2) FI
      a2 += WORD p4358(a1)
      a1 := p4384(a1)
    OD
  END p7DF2

END stmtfixups

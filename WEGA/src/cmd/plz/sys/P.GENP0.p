! P.GENP0.p: /usr/bin/plzsys 0x1452..0x1604 (PLZ/SYS), its data 0x019e..0x0228: store_opc, through which every Z code
  goes; the last three codes are remembered for the changes of P.GENP2.p to P.GENP4.p (backup takes the last one
  back). The names pc, file, uflpos, prev_jp, pjqp, lin, stmt0 and stmt_num are those of the trace texts !

genp0 MODULE

TYPE
  PB ^BYTE

EXTERNAL
  addline PROCEDURE (WORD WORD)
  putz PROCEDURE (BYTE)
  tracegen PROCEDURE (PB)
  fillufl PROCEDURE
  fillchain PROCEDURE (WORD WORD)
  empty3 PROCEDURE
  delstmt PROCEDURE (WORD WORD)
  trace PROCEDURE (BYTE)
  trace6 PROCEDURE (PB WORD WORD WORD PB WORD)
  stmt_num WORD
  leftptr PB
  leftcnt WORD
  debug BYTE
  codeptr PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP0.p%T1.1 11/05/81 10:14:34 - 87wega3.2c.%00'

GLOBAL
  opc1 BYTE  ! the last code, the one before, the third last !
  opc2 BYTE
  opc3 BYTE
  rand1 WORD  ! their operands !
  rand2 WORD
  rand3 WORD
  pc1 WORD  ! their positions in the code !
  pc2 WORD
  pc3 WORD
  ptr1 PB  ! their places in the buffer !
  ptr2 PB
  ptr3 PB
  stmt0 WORD  ! the number of the statement whose first code comes (%FFFF none) !
  lin0 WORD  ! its line !
  pc WORD
  leftpc WORD  ! as pc in lhsbuf !
  file BYTE := 1  ! 1: code goes into codebuf, 0: into lhsbuf !
  stmt1 WORD  ! the statements that start with the last three codes !
  stmt2 WORD
  stmt3 WORD
  lin1 WORD
  lin2 WORD
  lin3 WORD
  uflpos BYTE  ! the last label has a chain of jumps not yet filled in and is the code 1, 2 or 3 (0: none) !
  prev_jp BYTE  ! 1 behind a jump: no code is stored !
  warned BYTE  ! 1: code behind a jump not yet reported !

INTERNAL
  txstore ARRAY [* BYTE] := 'STORE_OPC: OPC, RAND:/'
  txenter ARRAY [* BYTE] := 'Entering STORE_OPC/'

GLOBAL

  ! Stores a code with its operand for the memory of the last codes; the operand bytes are put by the caller. A label
    (%37) with a chain of jumps waits (uflpos) until three codes follow. !
  store_opc PROCEDURE (opc BYTE, rand WORD)
  ENTRY
    trace(%F8)
    empty3
    trace6(#txstore[0], WORD opc, rand, 0, NIL, 0)
    tracegen(#txenter[0])
    IF prev_jp = 1 ANDIF opc <> %37 THEN
      IF stmt0 <> %FFFF THEN
        delstmt(stmt0, lin0)
        stmt_num := stmt0
        stmt0 := %FFFF
      FI
    ELSE
      IF uflpos = 3 THEN
        fillchain(rand3, pc3)
        uflpos := 0
      ELSE
        IF uflpos > 0 THEN uflpos += 1 FI
      FI
      IF stmt3 <> %FFFF THEN addline(stmt3, pc3) FI
      ptr3 := ptr2
      ptr2 := ptr1
      pc3 := pc2
      pc2 := pc1
      IF file = 1 THEN
        ptr1 := codeptr
        pc1 := pc
      ELSE
        ptr1 := leftptr
        pc1 := leftpc
        leftcnt += 1
      FI
      opc3 := opc2
      opc2 := opc1
      opc1 := opc
      rand3 := rand2
      rand2 := rand1
      rand1 := rand
      IF debug = 1 THEN
        stmt3 := stmt2
        stmt2 := stmt1
        lin3 := lin2
        lin2 := lin1
        IF file = 0 ORIF opc1 = %37 THEN
          stmt1 := %FFFF
        ELSE
          stmt1 := stmt0
          stmt0 := %FFFF
          lin1 := lin0
        FI
      FI
      putz(opc)
      IF opc = %37 ANDIF rand <> 0 THEN
        fillufl
        uflpos := 1
      FI
    FI
  END store_opc

END genp0

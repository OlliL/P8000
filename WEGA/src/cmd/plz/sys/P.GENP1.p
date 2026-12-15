! P.GENP1.p: /usr/bin/plzsys 0x1604..0x1dc0 (PLZ/SYS), its data 0x0228..0x02ec: the buffer of the code, backup, the
  code of the left side of an assignment !

genp1 MODULE

CONSTANT
  U80 := 0

TYPE
  PB ^BYTE
  PW ^WORD

EXTERNAL
  msbfirst PROCEDURE (WORD) RETURNS (WORD)
  addline PROCEDURE (WORD WORD)
  putz PROCEDURE (BYTE)
  putzw PROCEDURE (WORD)
  store_opc PROCEDURE (BYTE WORD)
  fillchain PROCEDURE (WORD WORD)
  writecode PROCEDURE
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  put PROCEDURE (BYTE PB WORD)
  delstmt PROCEDURE (WORD WORD)
  puttext PROCEDURE (BYTE PB)
  putdec PROCEDURE (BYTE PB)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  trace PROCEDURE (BYTE)
  trace6 PROCEDURE (PB WORD WORD WORD PB WORD)
  stmt_num WORD
  opc1 BYTE
  opc2 BYTE
  opc3 BYTE
  rand1 WORD
  rand2 WORD
  rand3 WORD
  pc1 WORD
  pc2 WORD
  pc3 WORD
  ptr1 PB
  ptr2 PB
  ptr3 PB
  stmt0 WORD
  lin0 WORD
  pc WORD
  leftpc WORD
  file BYTE
  stmt1 WORD
  stmt2 WORD
  stmt3 WORD
  lin1 WORD
  lin2 WORD
  lin3 WORD
  uflpos BYTE
  prev_jp BYTE
  warned BYTE
  pjqp PW
  machine BYTE
  debug BYTE
  tracing BYTE
  codeptr PB
  casestk PB
  lhsbuf ARRAY [99 BYTE]
  codebuf ARRAY [1000 BYTE]
  codeend BYTE
  numwid BYTE
  lutrace BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP1.p%T1.1 11/05/81 10:17:02 - 87wega3.2c.%00'
  saveopc BYTE  ! the last code of the left side (endleft) !
  saverand WORD
  saveptr PB
  savepc WORD

GLOBAL
  leftptr PB  ! the next place in lhsbuf !
  leftcnt WORD  ! the number of codes in lhsbuf !

INTERNAL
  txnl1 ARRAY [2 BYTE] := [%0D %2F]
  txnl2 ARRAY [2 BYTE] := [%0D %2F]
  tx3 ARRAY [* BYTE] := '3:/'
  tx2 ARRAY [* BYTE] := '2:/'
  tx1 ARRAY [* BYTE] := '1:/'
  txstate ARRAY [* BYTE] := 'PC,FILE,UFLPOS,PREV_JP,PJQP^/'
  txlines ARRAY [* BYTE] := 'LIN2, LIN1, LIN0, STMT0, STMT_NUM/'
  txnl3 ARRAY [2 BYTE] := [%0D %2F]
  txbackup ARRAY [* BYTE] := 'Entering BACKUP/'

INTERNAL

  ! Trace: the 8 bytes before p. !
  dumplast PROCEDURE (p PB)
  LOCAL
    i BYTE
    wid BYTE
  ENTRY
    p := PB (WORD p - 8)
    i := 1
    DO
      IF i > 8 THEN EXIT FI
      putdec(lutrace, PB (WORD p^))
      p := INC p
      i += 1
    OD
    wid := numwid
    numwid := 7
    putdec(lutrace, p)
    numwid := wid
    puttext(lutrace, #txnl1[0])
  END dumplast

GLOBAL

  ! Trace: the state of the code generation. !
  tracegen PROCEDURE (p PB)
  ENTRY
    IF tracing = 1 THEN
      puttext(lutrace, p)
      puttext(lutrace, #txnl2[0])
      trace6(#tx3[0], WORD opc3, rand3, pc3, ptr3, stmt3)
      trace6(#tx2[0], WORD opc2, rand2, pc2, ptr2, stmt2)
      trace6(#tx1[0], WORD opc1, rand1, pc1, ptr1, stmt1)
      trace6(#txstate[0], pc, WORD file, WORD uflpos, PB (WORD prev_jp), pjqp^)
      trace6(#txlines[0], lin2, lin1, lin0, PB stmt0, stmt_num)
      dumplast(codeptr)
      puttext(lutrace, #txnl3[0])
    FI
  END tracegen

  ! w at p, the high byte first. !
  storew PROCEDURE (w WORD, p PB)
  ENTRY
    p^ := BYTE (w / %0100)
    p := INC p
    p^ := BYTE w
  END storew

  ! Fills in the jumps to the last label (uflpos). !
  fillufl PROCEDURE
  ENTRY
    IF uflpos
    CASE 0 THEN
    CASE 1 THEN
      fillchain(rand1, pc1)
    CASE 2 THEN
      fillchain(rand2, pc2)
    CASE 3 THEN
      fillchain(rand3, pc3)
    FI
    uflpos := 0
  END fillufl

  ! A code with a prefix (pre 0: none); kept is remembered as the last code. !
  store_ext PROCEDURE (pre BYTE, opc BYTE, kept BYTE, rand WORD)
  ENTRY
    IF pre <> 0 THEN
      store_opc(pre, rand)
      putz(opc)
    ELSE
      store_opc(opc, rand)
    FI
    IF prev_jp <> 1 ORIF opc = %37 THEN opc1 := kept FI
  END store_ext

  ! Takes the last code back. !
  backup PROCEDURE
  ENTRY
    trace(%FE)
    empty3
    tracegen(#txbackup[0])
    IF prev_jp <> 1 ANDIF opc1 <> %4A THEN
      IF #codebuf[1] <= ptr1 ANDIF ptr1 < #codeend THEN
        pc := pc1
        codeptr := ptr1
      ELSE
        leftpc := pc1
        leftptr := ptr1
        leftcnt -= 1
      FI
      IF debug = 1 THEN
        IF file = 1 ANDIF opc1 <> %37 THEN
          IF stmt0 <> %FFFF THEN
            delstmt(stmt0, lin0)
            stmt_num := stmt0
            stmt0 := stmt_num AND %8000 OR stmt1
          ELSE
            stmt0 := stmt1
            lin0 := lin1
          FI
        FI
        stmt1 := stmt2
        stmt2 := stmt3
        stmt3 := %FFFF
        lin1 := lin2
        lin2 := lin3
      FI
      pc1 := pc2
      pc2 := pc3
      ptr1 := ptr2
      ptr2 := ptr3
      opc1 := opc2
      opc2 := opc3
      opc3 := %4A
      rand1 := rand2
      rand2 := rand3
      IF uflpos > 0 THEN uflpos -= 1 FI
      IF ptr1^ AND %F8 = %F8 THEN
        prev_jp := 1
        opc1 := %F8
      FI
    FI
  END backup

  ! The code goes into lhsbuf. !
  beginleft PROCEDURE
  ENTRY
    trace(%FD)
    empty3
    file := 0
    opc1 := %4A
  END beginleft

  ! The code goes into codebuf again; the state of the left side is kept. !
  endleft PROCEDURE
  ENTRY
    trace(%FC)
    empty3
    IF file = 0 THEN
      saveopc := opc1
      saverand := rand1
      saveptr := ptr1
      savepc := pc1
    FI
    file := 1
    opc1 := %4A
  END endleft

  ! The start of a procedure. !
  initgen PROCEDURE
  ENTRY
    trace(%FB)
    empty3
    pc := 0
    codeptr := #codebuf[1]
    casestk := #codebuf[%03E6]
    leftptr := #lhsbuf[0]
    leftpc := 0
    leftcnt := 0
    opc1 := %4A
    prev_jp := 0
    warned := 1
    pjqp := NIL
    uflpos := 0
    stmt0 := %FFFF
    stmt1 := %FFFF
    stmt2 := %FFFF
    stmt3 := %FFFF
  END initgen

  ! The end of a procedure: the last jumps and lines, the code to the file. !
  endgen PROCEDURE
  ENTRY
    trace(%FA)
    empty3
    fillufl
    IF stmt3 <> %FFFF THEN addline(stmt3, pc3) FI
    IF stmt2 <> %FFFF THEN addline(stmt2, pc2) FI
    IF stmt1 <> %FFFF THEN addline(stmt1, pc1) FI
    IF machine = U80 THEN
      put(7, #codebuf[1], subptr(codeptr, #codebuf[1]))
    ELSE
      writecode
    FI
  END endgen

INTERNAL

  ! Copies code into codebuf. !
  copycode PROCEDURE (p PB, stop PB)
  ENTRY
    DO
      IF p >= stop THEN EXIT FI
      codeptr^ := p^
      codeptr := INC codeptr
      p := INC p
      IF codeptr >= casestk THEN
        errorp(232)
        codeptr := #codebuf[1]
      FI
    OD
  END copycode

GLOBAL

  ! The code of the left side (lhsbuf) behind that of the right side. !
  copyleft PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    trace(%F9)
    empty3
    IF prev_jp <> 1 THEN
      IF leftcnt > 0 THEN
        IF file = 0 THEN
          saveopc := opc1
          saverand := rand1
          saveptr := ptr1
          savepc := pc1
        FI
        copycode(#lhsbuf[0], saveptr)
        pc += savepc
        f := file
        file := 1
        store_opc(saveptr^, saverand)
        file := f
        opc1 := saveopc
        IF leftcnt > 1 THEN opc2 := %4A FI
        copycode(INC saveptr, leftptr)
        pc += leftpc - savepc - 1
      FI
      leftptr := #lhsbuf[0]
      leftpc := 0
      leftcnt := 0
    FI
  END copyleft

  ! What is no code for the pc: %0B the head of a CASE table, %35 no code, %37 a label, 2 the link of a chain, 3 the
    end of a call for the U8000, 4 a byte argument, 5 the size of the results. !
  store_pseudo PROCEDURE (kind BYTE, n WORD)
  LOCAL
    len WORD
  ENTRY
    IF prev_jp <> 1 THEN
      IF kind
      CASE %0B THEN
        store_ext(%3A, BYTE n + %0B, %4A, 0)
        len := 2
      CASE %35 THEN
        store_opc(%4A, 0)
        putz(0)
        len := 2
      CASE %37 THEN
        store_opc(%37, n)
        len := 1
      CASE 2 THEN
        putzw(msbfirst(n))
        len := 2
      CASE 3 THEN
        putz(%4A)
        putz(1)
        len := 2
      CASE 4 THEN
        IF machine = U80 THEN RETURN FI
        putz(%4A)
        putz(2)
        len := 2
      CASE 5 THEN
        IF machine = U80 THEN RETURN FI
        putz(%4A)
        putz(4)
        putzw(n)
        len := 4
      ELSE
        errorp(241)
      FI
      IF file = 1 THEN
        pc -= len
      ELSE
        leftpc -= len
      FI
    FI
  END store_pseudo

END genp1

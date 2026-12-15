! P.GEND2.p: /usr/bin/plzsys 0x0838..0x1452 (PLZ/SYS), its data 0x00dc..0x019e: the end of the Z code file, the
  records for the debugger (types, names, line numbers) and the emission of code bytes into codebuf !

gend2 MODULE

CONSTANT
  OGLOBAL := 0
  U80 := 0
  BBYTE := 1
  OINTERN := 1
  U8000S := 1
  OEXTERN := 2
  OPARM := 4
  BINT := 5
  OLOCAL := 6
  BPTR := 7
  ORESULT := 7
  BARRAY := 8
  OCONST := 8
  BRECORD := 9
  BPROC := %0A

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  recinit PROCEDURE
  putb PROCEDURE (BYTE)
  putw PROCEDURE (WORD)
  putrec PROCEDURE
  flushrun PROCEDURE
  dataspace PROCEDURE (WORD)
  errorp PROCEDURE (BYTE)
  empty1 PROCEDURE
  empty3 PROCEDURE
  put PROCEDURE (BYTE PB WORD)
  seekz PROCEDURE (WORD)
  copytmp PROCEDURE (BYTE BYTE)
  addstmt PROCEDURE (WORD WORD)
  delstmt PROCEDURE (WORD WORD)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  roottype PROCEDURE (POBJ) RETURNS (POBJ)
  putdec PROCEDURE (BYTE PB)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  trace PROCEDURE (BYTE)
  putproctab PROCEDURE
  rcglobal BYTE
  rcextern BYTE
  rcintern BYTE
  rcdebug BYTE
  lenpos WORD
  tabpos WORD
  datlpos WORD
  codlpos WORD
  stmt0 WORD
  lin0 WORD
  pc WORD
  leftpc WORD
  file BYTE
  prev_jp BYTE
  warned BYTE
  leftptr PB
  nerrors WORD
  machine BYTE
  debug BYTE
  debugcon BYTE
  tracing BYTE
  objfirst POBJ
  lumsg BYTE
  luz BYTE
  lutmp BYTE
  lineno WORD
  codeptr PB
  casestk PB
  lhsbuf ARRAY [99 BYTE]
  codebuf ARRAY [1000 BYTE]
  codesize WORD
  datasize WORD
  proctabsize WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GEND2.p%T1.1 11/05/81 10:12:52 - 87wega3.2c.%00'

GLOBAL
  stmt_num WORD := 1  ! the number of the next statement !

INTERNAL
  basecode ARRAY [7 WORD] := [0 2 6 %0A 4 8 %0C]  ! the debugger codes of the types BBYTE .. BLINT !
  tyrec BYTE  ! the record of a type (puttype): its code !
  tylen BYTE  ! its length !
  tynum WORD  ! the number of the type !
  tyval WORD
  tyclass ARRAY [2 BYTE]
  tytype WORD
  lnrec BYTE  ! the record of line numbers (putline) !
  lnlen BYTE := 7
  lnone WORD
  lnzero WORD
  lntag ARRAY [2 BYTE] := [%52 0]
  lines ARRAY [10 ARRAY [2 WORD]]  ! from 1: position and statement !
  nlines BYTE
  y0159 ARRAY [1 BYTE]
  nmrec BYTE  ! the record of a name (putsym): its code !
  nmlen BYTE  ! its length !
  nmsect WORD  ! its section !
  nmval WORD  ! its value !
  nmclass ARRAY [2 BYTE]
  nmtype WORD  ! the code of its type !
  nmsectp PB := PB #nmsect  ! the first byte of nmsect !
  exrec BYTE  ! the record of an EXTERNAL name !
  exlen BYTE
  extype WORD
  underex BYTE := '_'  ! the _ before an external name !
  undersy BYTE := '_'  ! the _ before a name of a section !

GLOBAL

  ! The end record, the code on an even address before it. !
  endmodule PROCEDURE
  ENTRY
    empty3
    IF machine = U80 THEN
      flushrun
      putb(%FF)
    ELSE
      IF datasize AND 1 <> 0 THEN
        dataspace(1)
        datasize += 1
      FI
      flushrun
      putb(%0F)
      putb(1)
    FI
    putrec
  END endmodule

INTERNAL

  ! The end of the data: rounds codesize up to an even number. !
  enddata PROCEDURE
  ENTRY
    empty3
    flushrun
    IF machine = U80 THEN
      putw(%3BFF)
    ELSE
      IF codesize AND 1 <> 0 THEN
        putb(%20)
        putb(%39)
        codesize += 1
      FI
      putb(3)
    FI
    putrec
  END enddata

  ! Writes w at the position pos of the file. !
  patch PROCEDURE (pos WORD, w WORD)
  ENTRY
    seekz(pos)
    recinit
    putw(w)
    putrec
  END patch

GLOBAL

  ! Whether a + b exceeds a word. !
  overflow PROCEDURE (a WORD, b WORD) RETURNS (r BYTE)
  ENTRY
    IF a + b < a THEN
      r := 1
    ELSE
      r := 0
    FI
  END overflow

  ! The procedure table, the code from the temporary file, then the sizes in the head. !
  finish PROCEDURE
  ENTRY
    empty3
    empty1
    putproctab
    copytmp(luz, lutmp)
    enddata
    codesize += proctabsize
    IF machine = U80 THEN
      seekz(3)
      putw(datasize)
      putw(codesize)
      putw(proctabsize)
      putrec
    ELSE
      IF machine = U8000S THEN
        seekz(lenpos - 2)
        IF overflow(datasize, codesize) = 1 THEN
          putw(1)
        ELSE
          putw(0)
        FI
      ELSE
        seekz(lenpos)
      FI
      putw(datasize + codesize)
      putrec
      patch(tabpos, proctabsize)
      patch(datlpos, datasize)
      patch(codlpos, codesize)
    FI
  END finish

INTERNAL

  ! The head of a line number record. !
  putlines PROCEDURE
  ENTRY
    put(luz, #lnrec, 1)
    put(luz, #lnlen, 1)
    put(luz, PB #lnone, 2)
    put(luz, PB #lnzero, 2)
    put(luz, #lntag[0], 1)
  END putlines

  ! The record of a type. !
  puttype PROCEDURE
  ENTRY
    put(luz, #tyrec, 1)
    put(luz, #tylen, 1)
    put(luz, PB #tynum, 2)
    put(luz, PB #tyval, 2)
    put(luz, #tyclass[0], 1)
    put(luz, PB #tytype, 2)
  END puttype

  ! The lines of a line number record. !
  putlntab PROCEDURE
  ENTRY
    put(luz, PB #lines[1][0], 4 * WORD nlines)
  END putlntab

  ! The record of a name. !
  putsym PROCEDURE
  ENTRY
    put(luz, #nmrec, 1)
    put(luz, #nmlen, 1)
    put(luz, PB #nmsect, 2)
    put(luz, PB #nmval, 2)
    put(luz, #nmclass[0], 1)
    put(luz, PB #nmtype, 2)
  END putsym

  ! The record of an external name. !
  putext PROCEDURE
  ENTRY
    put(luz, #exrec, 1)
    put(luz, #exlen, 1)
    put(luz, PB #extype, 2)
  END putext

GLOBAL

  ! w with its high byte at the lower address (on the U8000 w itself). !
  msbfirst PROCEDURE (w WORD) RETURNS (r WORD)
  LOCAL
    p PB
  ENTRY
    p := PB #r
    p^ := BYTE (w / %0100)
    p := INC p
    p^ := BYTE w
  END msbfirst

  ! The record codes of the U80 and those of the records. !
  setcodes PROCEDURE
  ENTRY
    IF machine = U80 THEN
      rcdebug := %0D
      rcintern := %0E
      rcglobal := %0F
      rcextern := %10
    FI
    tyrec := rcdebug
    lnrec := rcintern
    exrec := rcextern
  END setcodes

  ! Statement n starts at pc; a full table or the last statement (%8000) writes the record. !
  addline PROCEDURE (n WORD, pc WORD)
  ENTRY
    nlines += 1
    lines[nlines][0] := msbfirst(pc + codesize)
    IF nlines >= 9 ORIF n AND %8000 <> 0 THEN
      lnone := msbfirst(1)
      lnlen := 7 - 2 + 4 * nlines
      lntag[0] := BYTE (n AND %8000 / %0800) + %52
      putlines
      putlntab
      nlines := 0
    FI
  END addline

  ! A new statement gets its number; f %8000: the last one of a procedure. !
  newstmt PROCEDURE (f WORD)
  ENTRY
    IF debug = 1 THEN
      IF stmt0 = %FFFF THEN
        stmt0 := stmt_num
        stmt_num += 1
      ELSE
        delstmt(stmt0, lin0)
      FI
      lin0 := lineno
      addstmt(stmt0, lin0)
      stmt0 := stmt0 OR f
    FI
  END newstmt

INTERNAL

  ! The number of a type: its place in objtab + 100. !
  typenum PROCEDURE (t PB) RETURNS (r WORD)
  ENTRY
    r := subptr(t, PB objfirst) / %0A + %64
  END typenum

  ! The code of a type for the debugger: a basic type (pointers to them one more) or typenum. !
  typecode PROCEDURE (t POBJ) RETURNS (r WORD)
  LOCAL
    b BYTE
    o POBJ
  ENTRY
    IF t^.kind = OCONST THEN
      r := 0
    ELSE
      o := roottype(t)
      r := typenum(PB o)
      b := basetype(o)
      IF b
      CASE BPTR THEN
        b := basetype(o^.link)
        IF b >= BBYTE ANDIF b <= BINT THEN r := basecode[b] + 1 FI
      CASE BPROC THEN
        r := %2C
      ELSE
        IF b < BPTR THEN r := basecode[b] FI
      FI
    FI
  END typecode

  ! The type of a procedure name: the sizes of its parameters and results. !
  proctype PROCEDURE (p POBJ) RETURNS (r WORD)
  LOCAL
    nin WORD
    nout WORD
    o POBJ
  ENTRY
    IF basetype(p) = BPROC THEN
      o := p^.link
      nin := 0
      nout := 0
      DO
        IF o = NIL THEN EXIT FI
        IF o^.kind = OPARM THEN
          nin += o^.typ^.val
        ELSE
          IF o^.kind = ORESULT THEN nout += o^.typ^.val FI
        FI
        o := o^.link
      OD
      IF nin > %7F THEN nin := %7F FI
      IF nout > %7F THEN nout := %7F FI
      r := nin * %80 + %C000 + nout
    ELSE
      r := typecode(p)
      IF r > %37 THEN
        r := p^.typ^.val
        IF r > %3FFF THEN r := %3FFF FI
        r += %4000
      FI
    FI
  END proctype

GLOBAL

  ! The records of a type: pointer, record with its fields, array with its dimensions. !
  dbgtype PROCEDURE (t POBJ, class BYTE)
  LOCAL
    dim POBJ
    w WORD
  ENTRY
    IF debug <> 0 THEN
      tynum := msbfirst(typenum(PB t))
      tyclass[0] := class
      IF basetype(t)
      CASE BPTR THEN
        tytype := typecode(t^.link)
        IF tytype > %0C ORIF tytype AND 1 <> 0 THEN
          tytype := msbfirst(tytype)
          tylen := 7
          tyclass[0] += %41
          puttype
        FI
      CASE BRECORD THEN
        tyclass[0] += %21
        DO
          t := t^.link
          IF t = NIL THEN EXIT FI
          tylen := t^.id^ + 7
          tyval := msbfirst(t^.val)
          tytype := msbfirst(typecode(t^.typ))
          puttype
          put(luz, INC t^.id, WORD t^.id^)
        OD
      CASE BARRAY THEN
        t := t^.link
        dim := t
        tyclass[0] += %31
        tyval := msbfirst(dim^.typ^.val)
        tytype := msbfirst(typecode(dim^.typ))
        tylen := 7
        DO
          IF dim = NIL THEN EXIT FI
          tylen += 2
          dim := dim^.link
        OD
        puttype
        dim := t
        DO
          IF dim = NIL THEN EXIT FI
          w := msbfirst(dim^.val)
          put(luz, PB #w, 2)
          dim := dim^.link
        OD
      FI
    FI
  END dbgtype

  ! The record of a name, also the EXTERNAL and GLOBAL names the loader needs. !
  dbgsym PROCEDURE (o POBJ)
  LOCAL
    id PB
    under BYTE
  ENTRY
    trace(%F7)
    under := 0
    id := o^.id
    nmsect := 0
    nmval := o^.val
    nmtype := typecode(o)
    nmlen := id^ + 7
    IF o^.kind
    CASE OGLOBAL THEN
      nmrec := rcglobal
      nmclass[0] := 0
      IF nmtype = %2C THEN nmsect := msbfirst(1) FI
      IF machine <> U80 THEN nmtype := proctype(o) FI
      IF machine <> U80 THEN
        under := 1
        nmlen += 1
      FI
    CASE OEXTERN THEN
      IF machine <> U80 THEN nmtype := proctype(o) FI
      extype := msbfirst(nmtype)
      exlen := id^ + 2 + 1
      putext
      put(luz, #underex, 1)
      put(luz, INC id, WORD id^)
      RETURN
    CASE OCONST THEN
      IF debugcon = 0 THEN RETURN FI
      nmrec := rcdebug
      nmclass[0] := 1
    ELSE
      IF debug = 0 ANDIF nmtype <> %2C THEN RETURN FI
      nmrec := rcdebug
      nmclass[0] := 2
      IF o^.kind
      CASE OINTERN THEN
        nmrec := rcintern
        nmclass[0] := 1
        IF nmtype = %2C THEN nmsect := msbfirst(1) FI
      CASE OLOCAL THEN
        nmsectp^ := 2
      CASE ORESULT THEN
        nmsectp^ := 1
      CASE OPARM THEN
      ELSE
        errorp(249)
      FI
    FI
    nmtype := msbfirst(nmtype)
    nmval := msbfirst(nmval)
    putsym
    IF under = 1 THEN put(luz, #undersy, 1) FI
    put(luz, INC id, WORD id^)
  END dbgsym

  ! A byte of Z code: into codebuf, or into lhsbuf while the left side of an assignment is read (file 0); code behind
    a jump is dropped (warning 8 once). !
  putz PROCEDURE (b BYTE)
  ENTRY
    empty3
    IF tracing = 1 THEN putdec(lumsg, PB (WORD b)) FI
    IF prev_jp <> 1 THEN
      warned := 1
      IF file = 0 THEN
        leftptr^ := b
        leftptr := INC leftptr
        IF #lhsbuf[%64] = leftptr THEN
          errorp(233)
          leftptr := #lhsbuf[0]
        FI
        leftpc += 1
      ELSE
        codeptr^ := b
        codeptr := INC codeptr
        IF codeptr >= casestk THEN
          errorp(232)
          codeptr := #codebuf[1]
        FI
        pc += 1
      FI
    ELSE
      IF warned = 1 THEN
        IF nerrors = 0 THEN errorp(8) FI
        warned := 0
      FI
    FI
  END putz

  ! A word of Z code. !
  putzw PROCEDURE (w WORD)
  LOCAL
    hi BYTE
    lo BYTE
  ENTRY
    empty3
    hi := BYTE (w / %0100)
    lo := BYTE w
    putz(hi)
    putz(lo)
  END putzw

  ! A number: below %80 one byte, else two with bit 15. !
  putzn PROCEDURE (n WORD)
  ENTRY
    IF n < %80 THEN
      putz(BYTE n)
    ELSE
      putzw(n OR %8000)
    FI
  END putzn

END gend2

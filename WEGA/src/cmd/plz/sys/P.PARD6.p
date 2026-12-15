! P.PARD6.p: /usr/bin/plzsys 0x9d6a..0xa52e (PLZ/SYS), its data 0x834a..0x83dc: the list of tokens of the initial
  values: written and read !

pard6 MODULE

CONSTANT
  IDENT := 1
  NUMBER := 2
  OTYPE := 3
  OCONST := 8
  LBRACK := %0B
  RBRACK := %0C
  NUMSGN := %0E
  QUEST := %13
  DOTS3 := %26
  KDEC := %39
  KINC := %3B
  KNIL := %3F
  KBYTE := %4B
  KTYPE := %51
  KWORD := %52
  KLONG := %54
  KINTEGER := %79
  KLINT := %8E
  KSINT := %91

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  getw PROCEDURE (PB) RETURNS (WORD)
  putwat PROCEDURE (PB WORD)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  lookup PROCEDURE RETURNS (POBJ)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  roottype PROCEDURE (POBJ) RETURNS (POBJ)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  wrptr PROCEDURE (POBJ) RETURNS (BYTE)
  getptr PROCEDURE RETURNS (WORD)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  constexpr PROCEDURE RETURNS (BYTE WORD)
  addrconst PROCEDURE (BYTE) RETURNS (POBJ WORD WORD BYTE)
  initvalue PROCEDURE (POBJ) RETURNS (BYTE)
  initlist PROCEDURE (BYTE POBJ) RETURNS (BYTE)
  rdbyte PROCEDURE RETURNS (BYTE)
  rdword PROCEDURE RETURNS (WORD)
  initconv PROCEDURE RETURNS (BYTE POBJ WORD WORD BYTE BYTE)
  codeptr PB
  codebuf ARRAY [1000 BYTE]
  codeend BYTE
  tpointer POBJ
  taddr POBJ
  tstring POBJ
  tok BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD6.p%T1.1 11/05/81 11:26:36 - 87wega3.2c.%00'

GLOBAL
  itok BYTE  ! the current token of the list !

INTERNAL
  iwide WORD  ! %8000: the numbers of the run are words, 0: bytes, 1: no run is open !
  runpos PB  ! the place of the length of a run !
  runleft WORD

GLOBAL

  ! The next token of the list. !
  rdtok PROCEDURE
  ENTRY
    trace(%72)
    iwide := 1
    IF codeptr < #codeend THEN
      codeptr := INC codeptr
      itok := codeptr^
    ELSE
      errorp(243)
    FI
  END rdtok

  ! The address behind a #. !
  rdaddr PROCEDURE RETURNS (t POBJ, a POBJ, off WORD, kind BYTE)
  ENTRY
    iwide := 1
    codeptr := INC codeptr
    t := POBJ getptr
    a := POBJ getptr
    off := rdword
    kind := rdbyte
    itok := codeptr^
  END rdaddr

  ! The next number of a run. !
  rdnum PROCEDURE RETURNS (v WORD)
  LOCAL
    w WORD
  ENTRY
    IF iwide = 1 THEN
      IF codeptr^ <> 2 THEN errorp(254) FI
      codeptr := INC codeptr
      w := rdword
      runleft := w AND %7FFF
      iwide := w AND %8000
    FI
    IF iwide = %8000 THEN
      v := rdword
    ELSE
      v := WORD rdbyte
    FI
    runleft -= 1
    IF runleft = 0 THEN
      itok := codeptr^
      iwide := 1
    ELSE
      IF runleft < 0 THEN errorp(241) FI
    FI
  END rdnum

  ! The place in the list, !
  markinit PROCEDURE RETURNS (p PB, wide WORD, t BYTE, left WORD)
  ENTRY
    p := codeptr
    wide := iwide
    t := itok
    left := runleft
  END markinit

  ! back to it. !
  resetinit PROCEDURE (p PB, wide WORD, t BYTE, left WORD)
  ENTRY
    codeptr := p
    iwide := wide
    itok := t
    runleft := left
  END resetinit

INTERNAL

  ! A byte into the list (error 234: full). !
  wrbyte PROCEDURE (b BYTE) RETURNS (bad BYTE)
  ENTRY
    trace(%6F)
    bad := 0
    IF codeptr < #codeend THEN
      codeptr^ := b
      codeptr := INC codeptr
    ELSE
      errorp(234)
      bad := 1
    FI
  END wrbyte

GLOBAL

  wrword PROCEDURE (w WORD) RETURNS (bad BYTE)
  LOCAL
    p PB
  ENTRY
    p := PB #w
    bad := wrbyte(p^)
    p := INC p
    bad := wrbyte(p^)
  END wrword

INTERNAL

  ! A constant expression. !
  initconst PROCEDURE RETURNS (op BYTE, v WORD, off WORD, kind BYTE, bad BYTE)
  LOCAL
    w WORD
  ENTRY
    bad := 0
    op, w := constexpr
    v := w
    kind := OCONST
    off := 0
    IF op <> NUMBER THEN
      error(80)
      bad := 1
      next
    FI
  END initconst

GLOBAL

  ! One value: constant, #variable, #'text', INC and DEC of it, ?, NIL; %92 and %93 stand for an external variable. !
  initprim PROCEDURE RETURNS (op BYTE, t POBJ, v WORD, off WORD, kind BYTE, bad BYTE)
  LOCAL
    w WORD
    base POBJ
    o POBJ
    u1 WORD
    op2 BYTE
  ENTRY
    trace(%75)
    empty3
    bad := 0
    IF tok
    CASE NUMSGN THEN
      next
      IF tok = IDENT THEN o := lookup FI
      t, w, off, kind := addrconst(0)
      v := w
      IF t = NIL THEN
        bad := 1
        errorp(80)
      ELSE
        IF t = taddr THEN
          t := t^.link
          IF v = %FFFF THEN
            v := WORD o
            op := %92
          ELSE
            op := NUMSGN
          FI
        ELSE
          IF t = tstring THEN
            op := KTYPE
          ELSE
            errorp(253)
          FI
        FI
      FI
    CASE KINC KDEC THEN
      op2 := tok
      next
      op, t, v, off, kind, bad := initprim
      IF bad <> 1 THEN
        base := roottype(t)
        IF (op = KTYPE ORIF op = %93) ANDIF base <> NIL ANDIF base^.typ = tpointer THEN
          base := base^.link
        ELSE
          IF op
          CASE NUMSGN %92 THEN
          ELSE
            errorp(151)
            bad := 1
            RETURN
          FI
        FI
        IF op2 = KINC THEN
          off += base^.val
        ELSE
          off -= base^.val
        FI
      FI
    CASE IDENT THEN
      o := lookup
      IF o <> NIL ANDIF o^.kind = OTYPE THEN
        op, t, v, off, kind, bad := initconv
      ELSE
        op, v, off, kind, bad := initconst
      FI
    CASE KNIL QUEST THEN
      op := tok
      next
      IF op = KNIL THEN
        t := tpointer
      ELSE
        t := NIL
      FI
      v := 0
      off := 0
      kind := OCONST
    CASE KBYTE KSINT KWORD KINTEGER KLONG KLINT THEN
      op, t, v, off, kind, bad := initconv
    CASE NUMBER THEN
      op, v, off, kind, bad := initconst
    ELSE
      op, v, off, kind, bad := initconst
    FI
  END initprim

INTERNAL

  ! A number: runs of bytes or words with their length. !
  wrnum PROCEDURE (n WORD) RETURNS (bad BYTE)
  LOCAL
    w WORD
  ENTRY
    IF n > %FF THEN
      w := %8000
    ELSE
      w := 0
    FI
    IF w <> iwide THEN
      bad := wrbyte(NUMBER)
      runpos := codeptr
      bad := wrword(w)
      iwide := w
    FI
    IF iwide = %8000 THEN
      bad := wrword(n)
    ELSE
      bad := wrbyte(BYTE n)
    FI
    putwat(runpos, getw(runpos) + 1)
  END wrnum

GLOBAL

  ! The whole initial value into the list. !
  readinit PROCEDURE RETURNS (bad BYTE)
  LOCAL
    v WORD
    depth WORD
    off WORD
    op BYTE
    kind BYTE
    u1 WORD
    t POBJ
    p PB
  ENTRY
    trace(%6E)
    bad := 0
    codeptr := #codebuf[0]
    depth := 0
    iwide := 1
    DO
      IF tok
      CASE LBRACK THEN
        depth += 1
        bad := wrbyte(tok)
        iwide := 1
        next
      CASE RBRACK THEN
        depth -= 1
        bad := wrbyte(tok)
        iwide := 1
        next
      CASE QUEST DOTS3 KNIL THEN
        bad := wrbyte(tok)
        iwide := 1
        next
      ELSE
        op, t, v, off, kind, bad := initprim
        IF bad = 0 THEN
          IF op
          CASE NUMSGN KTYPE %92 %93 THEN
            iwide := 1
            bad := wrbyte(op)
            bad := wrptr(t)
            bad := wrptr(POBJ v)
            bad := wrword(off)
            bad := wrbyte(kind)
          CASE NUMBER THEN
            bad := wrnum(v)
          ELSE
            errorp(251)
          FI
        FI
      FI
      IF bad = 1 ORIF depth = 0 THEN EXIT FI
    OD
    p := DEC codeptr
    codeptr := DEC #codebuf[0]
    rdtok
  END readinit

  ! The value of a variable or element of the type t. !
  inittype PROCEDURE (t POBJ) RETURNS (bad BYTE)
  ENTRY
    IF typesize(t) <> 0 THEN
      bad := initvalue(t)
    ELSE
      bad := initlist(basetype(t), t)
    FI
  END inittype

END pard6

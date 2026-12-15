! P.PARP3.p: /usr/bin/plzsys 0xb434..0xb848 (PLZ/SYS), its data 0x856a..0x85b8: one statement; expressions: sum, term,
  conditions. An expression returns its type (POBJ 1: a condition) and chains of jumps: jtrue, jfalse, last the jump
  of the last relation !

parp3 MODULE

CONSTANT
  IDENT := 1
  KIF := %28
  KFI := %29
  KDO := %2A
  KOD := %2B
  KEXIT := %4E
  KORIF := %53
  KANDIF := %62
  KREPEAT := %71
  KRETURN := %72
  NONE := %FF

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  newstmt PROCEDURE (WORD)
  binary PROCEDURE (BYTE POBJ POBJ POBJ) RETURNS (POBJ)
  joinchain PROCEDURE (WORD WORD) RETURNS (WORD)
  negjump PROCEDURE (WORD)
  setlabel PROCEDURE (WORD)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  same PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipstmt PROCEDURE
  addop PROCEDURE RETURNS (BYTE)
  mulop PROCEDURE RETURNS (BYTE)
  exitstmt PROCEDURE
  returnstmt PROCEDURE
  repeatstmt PROCEDURE
  dostmt PROCEDURE
  idstmt PROCEDURE
  ifstmt PROCEDURE
  factor PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  relation PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  nerrors WORD
  tconst POBJ
  tok BYTE
  ident PB
  loopstart WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP3.p%T1.1 11/05/81 11:31:33 - 87wega3.2c.%00'

GLOBAL

  statement PROCEDURE
  ENTRY
    trace(%47)
    empty3
    newstmt(0)
    IF tok
    CASE IDENT THEN
      idstmt
    CASE KIF THEN
      next
      ifstmt
    CASE KDO THEN
      next
      dostmt
    CASE KRETURN THEN
      next
      returnstmt
    CASE KEXIT THEN
      next
      IF loopstart = %FFFF THEN
        errorp(23)
      ELSE
        exitstmt
      FI
    CASE KREPEAT THEN
      next
      IF loopstart = %FFFF THEN
        errorp(22)
      ELSE
        repeatstmt
      FI
    CASE KFI THEN
      error(30)
      next
    CASE KOD THEN
      error(20)
      next
    ELSE
      error(90)
      skipstmt
    FI
  END statement

  ! The field of the current identifier. !
  findfield PROCEDURE (o POBJ) RETURNS (f POBJ)
  ENTRY
    trace(%48)
    empty3
    DO
      IF o = NIL ORIF same(ident, o^.id, 0) = 1 THEN EXIT FI
      o := o^.link
    OD
    f := o
  END findfield

INTERNAL

  ! factor { * / AND MOD factor }; want the type that a constant gets. !
  term PROCEDURE (want POBJ) RETURNS (t POBJ, jtrue WORD, jfalse WORD, last WORD)
  LOCAL
    op BYTE
    t2 POBJ
    nerr WORD
  ENTRY
    trace(%49)
    empty3
    t, jtrue, jfalse, last := factor(want)
    IF t <> NIL THEN
      DO
        op := mulop
        IF op = NONE THEN EXIT FI
        nerr := nerrors
        IF t <> tconst THEN want := t FI
        t2, jtrue, jfalse, last := factor(want)
        IF nerr = nerrors THEN
          IF t2 = NIL THEN
            errorp(110)
          ELSE
            t := binary(op, t, t2, want)
          FI
        FI
      OD
    FI
  END term

GLOBAL

  ! term { + - OR XOR term } !
  expr PROCEDURE (want POBJ) RETURNS (t POBJ, jtrue WORD, jfalse WORD, last WORD)
  LOCAL
    op BYTE
    t2 POBJ
    nerr WORD
  ENTRY
    trace(%4A)
    empty3
    t, jtrue, jfalse, last := term(want)
    IF t <> NIL THEN
      DO
        op := addop
        IF op = NONE THEN EXIT FI
        nerr := nerrors
        IF t <> tconst THEN want := t FI
        t2, jtrue, jfalse, last := term(want)
        IF nerr = nerrors THEN
          IF t2 = NIL THEN
            errorp(110)
          ELSE
            t := binary(op, t, t2, want)
          FI
        FI
      OD
    FI
  END expr

INTERNAL

  ! relation { ANDIF relation } !
  andcond PROCEDURE (want POBJ) RETURNS (t POBJ, jtrue WORD, jfalse WORD, last WORD)
  LOCAL
    j WORD
  ENTRY
    trace(%4B)
    empty3
    jfalse := 0
    t, jtrue, j, last := relation(want)
    IF t = POBJ 1 THEN
      DO
        jfalse := joinchain(jfalse, j)
        IF tok <> KANDIF THEN EXIT FI
        jfalse := joinchain(jfalse, last)
        next
        setlabel(jtrue)
        t, jtrue, j, last := relation(want)
        IF t <> POBJ 1 THEN errorp(111) FI
      OD
      negjump(last)
    FI
  END andcond

GLOBAL

  ! andcond { ORIF andcond } !
  orcond PROCEDURE (want POBJ) RETURNS (t POBJ, jtrue WORD, jfalse WORD, last WORD)
  LOCAL
    j WORD
  ENTRY
    trace(%4C)
    empty3
    jtrue := 0
    t, j, jfalse, last := andcond(want)
    IF t = POBJ 1 THEN
      DO
        jtrue := joinchain(jtrue, j)
        IF tok <> KORIF THEN EXIT FI
        jtrue := joinchain(jtrue, last)
        next
        setlabel(jfalse)
        t, j, jfalse, last := andcond(want)
        IF t <> POBJ 1 THEN errorp(111) FI
      OD
      negjump(last)
    FI
  END orcond

END parp3

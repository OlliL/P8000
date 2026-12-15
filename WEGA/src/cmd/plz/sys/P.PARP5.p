! P.PARP5.p: /usr/bin/plzsys 0xbe18..0xc830 (PLZ/SYS), its data 0x8620..0x86ee: variables with their selectors, the
  factors and relations of expressions !

parp5 MODULE

CONSTANT
  OGLOBAL := 0
  BBYTE := 1
  IDENT := 1
  OINTERN := 1
  U8000S := 1
  BWORD := 2
  OEXTERN := 2
  OTYPE := 3
  STRTOK := 3
  BSHORT := 4
  OPARM := 4
  BINT := 5
  BLINT := 6
  OLOCAL := 6
  BPTR := 7
  ORESULT := 7
  BARRAY := 8
  BRECORD := 9
  LPAR := 9
  RPAR := %0A
  BCONST := %0B
  LBRACK := %0B
  RBRACK := %0C
  DOT := %0D
  NUMSGN := %0E
  CARET := %0F
  EQ := %10
  NE := %20
  KNIL := %3F
  KBYTE := %4B
  KWORD := %52
  KLONG := %54
  KINTEGER := %79
  KLINT := %8E
  KSINT := %91
  NONE := %FF

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  load PROCEDURE (BYTE)
  loadstruct PROCEDURE (WORD)
  isstruct PROCEDURE RETURNS (BYTE PB PB)
  dropcode PROCEDURE (PB PB)
  unary PROCEDURE (BYTE POBJ POBJ) RETURNS (POBJ)
  reljump PROCEDURE (BYTE BYTE BYTE) RETURNS (WORD)
  structjump PROCEDURE (BYTE BYTE WORD) RETURNS (WORD)
  fixlongs PROCEDURE (POBJ)
  putconst PROCEDURE (WORD WORD POBJ)
  dataadr PROCEDURE (WORD)
  varaddr PROCEDURE (POBJ)
  segcmp PROCEDURE
  addoffset PROCEDURE (WORD)
  mulindex PROCEDURE (WORD)
  extshort PROCEDURE
  convert PROCEDURE (POBJ POBJ)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  lookup PROCEDURE RETURNS (POBJ)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  compatible PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipto PROCEDURE (BYTE)
  relop PROCEDURE RETURNS (BYTE)
  unaryop PROCEDURE RETURNS (BYTE)
  constexpr PROCEDURE RETURNS (BYTE WORD)
  constprim PROCEDURE RETURNS (BYTE WORD)
  useextern PROCEDURE (POBJ)
  simpletype PROCEDURE RETURNS (POBJ)
  putstring PROCEDURE
  findfield PROCEDURE (POBJ) RETURNS (POBJ)
  expr PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  orcond PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  call PROCEDURE (POBJ BYTE) RETURNS (POBJ)
  machine BYTE
  noext BYTE
  tbyte POBJ
  tshort POBJ
  tword POBJ
  tint POBJ
  tpointer POBJ
  tproc POBJ
  tconst POBJ
  taddr POBJ
  tstring POBJ
  tnil POBJ
  tok BYTE
  datasize WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP5.p%T1.1 11/05/81 11:32:33 - 87wega3.2c.%00'

GLOBAL

  ! [...], .field, ^ behind a variable: mode 0 SIZEOF, 1 an address in an initial value (the offset is computed), 2
    code. !
  selectors PROCEDURE (t POBJ, mode BYTE) RETURNS (off WORD, t2 POBJ)
  LOCAL
    dimen POBJ
    d POBJ
    ti POBJ
    n WORD
    k BYTE
    v WORD
    b BYTE
    w WORD
    var BYTE
  ENTRY
    trace(%50)
    empty3
    t2 := t
    off := 0
    DO
      b := basetype(t2)
      IF tok
      CASE LBRACK THEN
        IF b <> BARRAY THEN
          error(103)
          skipto(RBRACK)
          next
        ELSE
          next
          dimen := t2^.link
          t2 := dimen^.typ
          n := t2^.val
          d := dimen
          DO
            d := d^.link
            IF d = NIL THEN EXIT FI
            n := d^.val * n
          OD
          DO
            IF mode
            CASE 0 1 THEN
              k, v := constexpr
              IF k = NONE THEN
                error(114)
                IF tok <> RBRACK THEN next FI
              ELSE
                IF dimen^.val < v THEN errorp(122) FI
                off += v * n
              FI
            ELSE
              ti, w, w, w := expr(tword)
              IF ti = NIL ORIF ti = POBJ 1 THEN
                error(114)
                IF tok <> RBRACK THEN next FI
              ELSE
                IF basetype(ti)
                CASE BWORD BINT BCONST THEN
                CASE BBYTE THEN
                  convert(tbyte, tword)
                CASE BSHORT THEN
                  convert(tshort, tint)
                ELSE
                  errorp(154)
                FI
              FI
              mulindex(n)
            FI
            dimen := dimen^.link
            IF dimen = NIL THEN EXIT FI
            n := n / dimen^.val
          OD
          IF tok <> RBRACK THEN
            error(42)
          ELSE
            next
          FI
        FI
      CASE DOT THEN
        next
        IF b <> BRECORD THEN
          errorp(104)
          next
        ELSE
          t2 := findfield(t2)
          IF t2 = NIL THEN
            error(102)
            IF tok = IDENT THEN next FI
          ELSE
            IF mode
            CASE 0 1 THEN
              off += t2^.val
            ELSE
              addoffset(t2^.val)
            FI
            t2 := t2^.typ
            next
          FI
        FI
      CASE CARET THEN
        next
        IF b <> BPTR THEN
          errorp(105)
        ELSE
          t2 := t2^.link
          IF t2 = NIL ORIF t2^.kind <> OTYPE THEN
            var := 1
          ELSE
            var := 0
          FI
          IF mode
          CASE 0 THEN
            IF var = 1 THEN errorp(101) FI
          CASE 2 THEN
            IF var = 1 THEN errorp(100) FI
            load(BYTE tpointer^.val)
          ELSE
            errorp(101)
          FI
        FI
      ELSE
        EXIT
      FI
    OD
  END selectors

INTERNAL

  ! A variable: its address as code. !
  variable PROCEDURE (o POBJ) RETURNS (t POBJ)
  LOCAL
    w WORD
    b BYTE
  ENTRY
    trace(%51)
    empty3
    next
    IF o^.kind
    CASE OEXTERN OINTERN OGLOBAL OPARM ORESULT OLOCAL THEN
    ELSE
      errorp(100)
      RETURN
    FI
    useextern(o)
    varaddr(o)
    b := basetype(o)
    IF b >= BBYTE ANDIF b <= BRECORD THEN
      w, t := selectors(o^.typ, 2)
    ELSE
      errorp(100)
    FI
    IF basetype(t) = BPTR ANDIF t^.link^.kind <> OTYPE THEN errorp(100) FI
  END variable

GLOBAL

  ! What may stand before :=: a variable, or f()^ . !
  leftside PROCEDURE (o POBJ) RETURNS (t POBJ)
  LOCAL
    w WORD
  ENTRY
    trace(%52)
    empty3
    IF o^.typ = tproc THEN
      t := call(o, 1)
      IF basetype(t) = BPTR THEN
        t := t^.link
        IF tok <> CARET THEN
          errorp(45)
        ELSE
          next
        FI
      ELSE
        errorp(159)
      FI
      w, t := selectors(t, 2)
    ELSE
      t := variable(o)
    FI
  END leftside

  ! A constant, variable, call, #v, NIL, type converter, ( ... ), unary operator. !
  factor PROCEDURE (want POBJ) RETURNS (t POBJ, jtrue WORD, jfalse WORD, last WORD)
  LOCAL
    op BYTE
    k BYTE
    v WORD
    w WORD
    o POBJ
    t2 POBJ
    size BYTE
  ENTRY
    trace(%55)
    empty3
    t := NIL
    jtrue := 0
    jfalse := 0
    last := 0
    op := unaryop
    IF op <> NONE THEN
      t, jtrue, jfalse, last := factor(want)
      t := unary(op, t, want)
    ELSE
      k, v := constprim
      IF k <> NONE THEN
        t := tconst
        putconst(0, v, want)
      ELSE
        IF tok
        CASE KNIL THEN
          next
          putconst(0, 0, tpointer)
          t := tnil
        CASE NUMSGN THEN
          next
          IF tok
          CASE IDENT THEN
            o := lookup
            IF o <> NIL THEN
              t := leftside(o)
              IF t = NIL THEN
                error(101)
              ELSE
                taddr^.link := t
                t := taddr
              FI
            ELSE
              error(50)
              next
            FI
          CASE STRTOK THEN
            dataadr(datasize)
            putstring
            t := tstring
          ELSE
            error(101)
            next
          FI
        CASE LPAR THEN
          next
          t, jtrue, jfalse, last := orcond(want)
          IF tok <> RPAR THEN
            errorp(40)
          ELSE
            next
          FI
        CASE KWORD KBYTE KSINT KINTEGER KLONG KLINT THEN
          t := simpletype
          fixlongs(t)
          t2, jtrue, jfalse, last := factor(tconst)
          fixlongs(t2)
          convert(t2, t)
        CASE IDENT THEN
          o := lookup
          IF o <> NIL THEN
            IF o^.kind = OTYPE THEN
              next
              t := o
              fixlongs(t)
              t2, jtrue, jfalse, last := factor(tconst)
              fixlongs(t2)
              convert(t2, t)
            ELSE
              IF o^.typ = tproc THEN
                t := call(o, 1)
                IF tok = CARET THEN
                  next
                  IF basetype(t) = BPTR THEN
                    w, t := selectors(t^.link, 2)
                  ELSE
                    errorp(105)
                    w, t := selectors(t, 2)
                  FI
                ELSE
                  IF basetype(t) <> BSHORT THEN RETURN FI
                  extshort
                  RETURN
                FI
              ELSE
                t := variable(o)
              FI
              size := typesize(t)
              IF size <> 0 THEN
                load(size)
              ELSE
                IF noext = 0 THEN
                  loadstruct(t^.val)
                ELSE
                  errorp(100)
                FI
              FI
              IF basetype(t) = BSHORT THEN extshort FI
            FI
          ELSE
            t := NIL
            errorp(50)
            next
          FI
        ELSE
          t := NIL
        FI
      FI
    FI
  END factor

  ! expr [ relop expr ]: numbers and pointers, = and <> of structures. !
  relation PROCEDURE (want POBJ) RETURNS (t POBJ, jtrue WORD, jfalse WORD, last WORD)
  LOCAL
    op BYTE
    signed BYTE
    size BYTE
    t2 POBJ
    a1 PB
    a2 PB
    b1 PB
    b2 PB
    s1 BYTE
    s2 BYTE
    w WORD
  ENTRY
    trace(%53)
    empty3
    t, jtrue, jfalse, last := expr(want)
    IF t <> NIL ANDIF t <> POBJ 1 THEN
      op := relop
      IF op <> NONE THEN
        IF machine = U8000S ANDIF basetype(t) = BPTR THEN segcmp FI
        s1, a1, a2 := isstruct
        t2, w, w, w := expr(t)
        IF compatible(t, t2) = 0 THEN errorp(162) FI
        IF t = tconst THEN t := t2 FI
        IF basetype(t)
        CASE BINT BSHORT BLINT THEN
          signed := 1
        CASE BPTR THEN
          IF machine = U8000S THEN segcmp FI
          signed := 0
        ELSE
          signed := 0
        FI
        size := typesize(t)
        IF size = 0 THEN
          IF noext = 0 THEN
            IF op
            CASE EQ NE THEN
              s2, b1, b2 := isstruct
              IF s1 = 1 ANDIF s2 = 1 THEN
                dropcode(a1, a2)
                dropcode(b1, b2)
              ELSE
                s1 := %FE
              FI
              last := structjump(op, s1, t^.val)
            ELSE
              errorp(164)
            FI
          ELSE
            errorp(161)
          FI
        ELSE
          last := reljump(op, signed, size)
        FI
        fixlongs(t)
        t := POBJ 1
      FI
    FI
  END relation

END parp5

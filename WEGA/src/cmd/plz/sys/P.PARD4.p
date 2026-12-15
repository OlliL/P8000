! P.PARD4.p: /usr/bin/plzsys 0x8c02..0x94d4 (PLZ/SYS), its data 0x824e..0x82e2: the list of the names being declared,
  the structured types !

pard4 MODULE

CONSTANT
  OGLOBAL := 0
  IDENT := 1
  OINTERN := 1
  OTYPE := 3
  OPARM := 4
  OFIELD := 5
  OLOCAL := 6
  BPTR := 7
  ORESULT := 7
  STAR := 7
  BARRAY := 8
  BRECORD := 9
  LBRACK := %0B
  ODIM := %0B
  OFWDTYP := %0C
  RBRACK := %0C
  CARET := %0F
  KARRAY := %5F
  KRECORD := %70
  NONE := %FF

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  dbgtype PROCEDURE (POBJ BYTE)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  newobj PROCEDURE (PB BYTE) RETURNS (POBJ)
  lookup PROCEDURE RETURNS (POBJ)
  declare PROCEDURE RETURNS (POBJ BYTE)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  same PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipdecl PROCEDURE
  skipto PROCEDURE (BYTE)
  constexpr PROCEDURE RETURNS (BYTE WORD)
  padding PROCEDURE (WORD BYTE) RETURNS (WORD)
  typepad PROCEDURE (POBJ WORD) RETURNS (WORD)
  gettype PROCEDURE (BYTE) RETURNS (POBJ)
  addid PROCEDURE (POBJ)
  tbyte POBJ
  tpointer POBJ
  tarray POBJ
  trecord POBJ
  tok BYTE
  ident PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD4.p%T1.1 11/05/81 11:24:22 - 87wega3.2c.%00'
  dim POBJ

GLOBAL
  idlast POBJ
  idfirst POBJ  ! the list of the names being declared !
  idcount BYTE

GLOBAL

  ! Takes the first name of the list. !
  takeid PROCEDURE RETURNS (o POBJ)
  ENTRY
    empty3
    o := idfirst
    IF o <> NIL THEN
      idfirst := idfirst^.link
      o^.link := NIL
    FI
  END takeid

  firstid PROCEDURE RETURNS (o POBJ)
  ENTRY
    empty3
    o := idfirst
  END firstid

  nextid PROCEDURE (o POBJ) RETURNS (r POBJ)
  ENTRY
    empty3
    IF o = NIL THEN
      r := NIL
    ELSE
      r := o^.link
    FI
  END nextid

  clearids PROCEDURE
  ENTRY
    empty3
    idcount := 0
    idlast := NIL
    idfirst := NIL
  END clearids

  ! The declarations of a TYPE class. !
  typedecls PROCEDURE
  LOCAL
    t POBJ
    o POBJ
    err BYTE
  ENTRY
    trace(%29)
    empty3
    DO
      IF tok <> IDENT THEN EXIT FI
      clearids
      o, err := declare
      IF err <> 255 ANDIF o^.kind <> OFWDTYP THEN error(err) FI
      addid(o)
      next
      t := gettype(OTYPE)
      IF t = NIL THEN
        error(60)
        skipdecl
      ELSE
        IF t <> o THEN
          o := takeid
          o^.typ := t
          o^.val := t^.val
          o^.kind := OTYPE
          o^.link := t^.link
        FI
      FI
    OD
  END typedecls

  ! ^TYPE, also of a type declared later, or the name of a pointer type. !
  pointertype PROCEDURE (kind BYTE) RETURNS (t POBJ)
  LOCAL
    t2 POBJ
    err BYTE
    named BYTE
  ENTRY
    trace(%2B)
    empty3
    IF tok
    CASE CARET THEN
      named := 0
      IF kind
      CASE OTYPE THEN
        t := takeid
      CASE OLOCAL OPARM ORESULT THEN
        named := 1
        t := newobj(NIL, 1)
      ELSE
        t := newobj(NIL, 1)
      FI
      t^.typ := tpointer
      t^.val := tpointer^.val
      t^.kind := OTYPE
      next
      t2 := gettype(9)
      IF t2 <> NIL THEN
        IF t2^.kind
        CASE OTYPE OFWDTYP %FF THEN
        ELSE
          errorp(68)
          t2 := NIL
        FI
      ELSE
        IF tok = IDENT THEN
          t2, err := declare
          next
          IF err = 255 THEN
            t2^.kind := OFWDTYP
          ELSE
            IF t2^.kind <> OFWDTYP THEN
              errorp(68)
              t2 := NIL
            FI
          FI
        ELSE
          errorp(68)
          t2 := NIL
        FI
      FI
      t^.link := t2
      dbgtype(t, named)
    CASE IDENT THEN
      t := lookup
      IF t <> NIL THEN
        IF basetype(t) <> BPTR THEN
          t := NIL
        ELSE
          next
        FI
      FI
    ELSE
      t := NIL
    FI
  END pointertype

INTERNAL

  ! Error 97 when the record has a field of the name. !
  chkfield PROCEDURE (rec POBJ)
  ENTRY
    DO
      rec := rec^.link
      IF rec = NIL THEN RETURN FI
      IF same(ident, rec^.id, 0) = 1 THEN EXIT FI
    OD
    error(97)
  END chkfield

  ! The fields of a record. !
  fields PROCEDURE (rec POBJ) RETURNS (size WORD)
  LOCAL
    t POBJ
    o POBJ
    first POBJ
    last POBJ
    pad WORD
    max BYTE
    a BYTE
  ENTRY
    trace(%2C)
    empty3
    first := rec
    last := first
    size := 0
    max := 1
    DO
      IF tok <> IDENT THEN EXIT FI
      DO
        IF tok <> IDENT THEN EXIT FI
        o := lookup
        IF o <> NIL ANDIF o^.kind = OTYPE THEN EXIT FI
        chkfield(rec)
        o := newobj(ident, 1)
        first^.link := o
        first := o
        first^.link := NIL
        next
      OD
      t := gettype(OFIELD)
      IF t = NIL ORIF t = rec THEN
        error(67)
        t := tbyte
      FI
      DO
        IF last^.link = NIL THEN EXIT FI
        last := last^.link
        last^.typ := t
        a := BYTE typepad(t, 1) + 1
        IF a > max THEN max := a FI
        pad := padding(size, a)
        last^.val := size + pad
        size += t^.val + pad
        last^.kind := OFIELD
      OD
    OD
    size += padding(size, max)
  END fields

GLOBAL

  recordtype PROCEDURE (kind BYTE) RETURNS (t POBJ)
  LOCAL
    n WORD
    named BYTE
  ENTRY
    trace(%2D)
    empty3
    IF tok
    CASE KRECORD THEN
      named := 0
      IF kind
      CASE OTYPE THEN
        t := takeid
      CASE OPARM ORESULT OLOCAL THEN
        t := newobj(NIL, 1)
        named := 1
      ELSE
        t := newobj(NIL, 1)
      FI
      t^.typ := trecord
      t^.kind := OTYPE
      next
      IF tok <> LBRACK THEN
        errorp(43)
      ELSE
        next
      FI
      n := fields(t)
      IF n = 0 THEN error(3) FI
      t^.val := n
      IF tok <> RBRACK THEN
        errorp(42)
      ELSE
        next
      FI
      dbgtype(t, named)
    CASE IDENT THEN
      t := lookup
      IF t <> NIL THEN
        IF basetype(t) <> BRECORD THEN
          t := NIL
        ELSE
          next
        FI
      FI
    ELSE
      t := NIL
    FI
  END recordtype

  ! ARRAY [n .. TYPE]; [* TYPE] takes its size from the initial values. !
  arraytype PROCEDURE (kind BYTE) RETURNS (t POBJ)
  LOCAL
    ndim BYTE
    k BYTE
    n WORD
    dimval WORD
    elem POBJ
    prev POBJ
    named BYTE
  ENTRY
    trace(%2E)
    empty3
    IF tok
    CASE KARRAY THEN
      named := 0
      IF kind
      CASE OTYPE THEN
        t := takeid
      CASE OPARM ORESULT OLOCAL THEN
        t := newobj(NIL, 1)
        named := 1
      ELSE
        t := newobj(NIL, 1)
      FI
      t^.typ := tarray
      t^.kind := OTYPE
      next
      IF tok <> LBRACK THEN
        errorp(43)
      ELSE
        next
      FI
      IF tok = STAR THEN
        IF idcount <> 1 ORIF kind <> OINTERN ANDIF kind <> OGLOBAL THEN error(63) FI
        ndim := 1
        n := %FFFF
        t^.link := newobj(NIL, 1)
        dim := t^.link
        dim^.kind := ODIM
        dim^.id := PB 1
        dim^.link := NIL
        dim^.val := %FFFF
        next
      ELSE
        ndim := 0
        n := 1
        prev := t
        DO
          k, dimval := constexpr
          IF k = NONE THEN EXIT FI
          IF dimval = 0 THEN error(2) FI
          ndim += 1
          dim := newobj(NIL, 1)
          prev^.link := dim
          dim^.val := dimval
          dim^.kind := ODIM
          dim^.id := NIL
          prev := dim
          n := n * dimval
        OD
        prev^.link := NIL
        IF ndim = 0 THEN
          error(65)
          t^.typ := tbyte
          t^.val := 1
          skipto(RBRACK)
          next
          RETURN
        FI
      FI
      elem := gettype(9)
      IF elem = NIL ORIF elem = t THEN
        error(66)
        skipto(RBRACK)
        elem := tbyte
      FI
      dim := t^.link
      dim^.typ := elem
      IF n <> %FFFF THEN t^.val := elem^.val * n FI
      IF tok <> RBRACK THEN
        errorp(42)
      ELSE
        next
      FI
      dbgtype(t, named)
    CASE IDENT THEN
      t := lookup
      IF t <> NIL THEN
        IF basetype(t) <> BARRAY THEN
          t := NIL
        ELSE
          next
        FI
      FI
    ELSE
      t := NIL
    FI
  END arraytype

END pard4

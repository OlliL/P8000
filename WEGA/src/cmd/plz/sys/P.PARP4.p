! P.PARP4.p: /usr/bin/plzsys 0xb848..0xbe18 (PLZ/SYS), its data 0x85b8..0x8620: calls and assignments !

parp4 MODULE

CONSTANT
  U80 := 0
  BBYTE := 1
  IDENT := 1
  BSHORT := 4
  OPARM := 4
  BPTR := 7
  LPAR := 9
  RPAR := %0A
  EQ := %10
  ASSIGN := %21
  ADDTO := %22
  SUBFROM := %23

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]
  PPOBJ ^POBJ

EXTERNAL
  beginleft PROCEDURE
  endleft PROCEDURE
  copyleft PROCEDURE
  store_pseudo PROCEDURE (BYTE WORD)
  store PROCEDURE (BYTE)
  storestruct PROCEDURE (WORD)
  copystruct PROCEDURE (WORD)
  isstruct PROCEDURE RETURNS (BYTE PB PB)
  dropcode PROCEDURE (PB PB)
  gencall PROCEDURE (POBJ BYTE)
  assign PROCEDURE (BYTE POBJ)
  reserve PROCEDURE (WORD)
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
  skipstmt PROCEDURE
  useextern PROCEDURE (POBJ)
  expr PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  leftside PROCEDURE (POBJ) RETURNS (POBJ)
  nerrors WORD
  machine BYTE
  noext BYTE
  tproc POBJ
  tconst POBJ
  tok BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP4.p%T1.2 04/21/82 11:39:16 - 87wega3.2c.%00'
  targets ARRAY [32 BYTE]  ! the types of the variables before the := (a, b := f) !
  targget PPOBJ
  targput PPOBJ
  targcnt BYTE

INTERNAL

  notargets PROCEDURE
  ENTRY
    empty3
    targcnt := 0
    targget := PPOBJ #targets[0]
    targput := PPOBJ #targets[0]
  END notargets

  ! Error 233 at 16. !
  addtarget PROCEDURE (t POBJ)
  ENTRY
    empty3
    IF targcnt = %10 THEN
      error(233)
    ELSE
      targput^ := t
      targput := INC targput
      targcnt += 1
    FI
  END addtarget

  nexttarget PROCEDURE RETURNS (t POBJ)
  ENTRY
    empty3
    IF targget = targput THEN
      t := NIL
    ELSE
      t := targget^
      targget := INC targget
    FI
  END nexttarget

GLOBAL

  ! A call; use 0: as a statement, 1: in an expression (one result), 2: behind :=. !
  call PROCEDURE (p POBJ, use BYTE) RETURNS (t POBJ)
  LOCAL
    o POBJ
    nparm WORD
    nres WORD
    size WORD
    rsize WORD
    parm POBJ
    res POBJ
    t2 POBJ
    psize BYTE
    w WORD
    n WORD
    u1 ARRAY [3 BYTE]
    b BYTE
  ENTRY
    trace(%56)
    empty3
    next
    nparm := 0
    nres := 0
    size := 0
    rsize := 0
    o := p^.link
    parm := o
    DO
      IF o = NIL ORIF o^.kind <> OPARM THEN EXIT FI
      nparm += 1
      o := o^.link
    OD
    res := o
    DO
      IF o = NIL THEN EXIT FI
      nres += 1
      n := o^.typ^.val
      size += n AND 1 + n
      IF machine <> U80 THEN rsize += n FI
      o := o^.link
    OD
    psize := 5
    IF use = 1 THEN
      IF nres <> 1 THEN
        errorp(130)
        skipstmt
        t := NIL
        RETURN
      FI
      psize := typesize(res)
    FI
    IF use = 0 ANDIF nres <> 0 THEN
      errorp(131)
      skipstmt
      t := NIL
    ELSE
      reserve(size)
      IF size <> 0 THEN store_pseudo(5, rsize) FI
      IF tok = LPAR THEN
        next
        DO
          IF tok = RPAR THEN EXIT FI
          IF nparm = 0 THEN
            error(136)
            skipto(RPAR)
          ELSE
            nparm -= 1
            t2, w, w, w := expr(parm^.typ)
            IF t2 = tconst THEN
              b := basetype(parm^.typ)
              IF b = BBYTE ORIF b = BSHORT THEN store_pseudo(4, 0) FI
            FI
            IF t2 <> NIL THEN
              IF compatible(t2, parm^.typ) = 0 THEN errorp(156) FI
            ELSE
              error(157)
              IF tok <> RPAR THEN next FI
            FI
          FI
          parm := parm^.link
        OD
        next
      FI
      IF nparm > 0 THEN errorp(135) FI
      useextern(p)
      gencall(p, psize)
      IF use = 1 THEN
        t := res^.typ
      ELSE
        t := NIL
        IF use <> 0 THEN
          DO
            o := nexttarget
            IF o = NIL THEN EXIT FI
            IF nres = 0 THEN
              errorp(134)
              EXIT
            FI
            IF compatible(res^.typ, o) = 0 THEN errorp(158) FI
            nres -= 1
            res := res^.link
          OD
          IF nres > 0 THEN errorp(133) FI
        FI
      FI
    FI
  END call

  ! v := e, v += e, v -= e; a, b := f(...). !
  assignment PROCEDURE (o POBJ)
  LOCAL
    t POBJ
    t2 POBJ
    w WORD
    op BYTE
    nerr WORD
    size BYTE
    struct BYTE
    p1 PB
    p2 PB
  ENTRY
    trace(%54)
    empty3
    notargets
    beginleft
    t := leftside(o)
    size := typesize(t)
    IF tok = EQ THEN
      error(44)
      tok := ASSIGN
    FI
    IF tok
    CASE ASSIGN ADDTO SUBFROM THEN
      IF tok <> ASSIGN ANDIF (basetype(t) = BPTR ORIF size = 0) THEN error(44) FI
      op := tok
      next
      endleft
      nerr := nerrors
      t2, w, w, w := expr(t)
      IF nerrors = nerr THEN
        IF t2 <> NIL THEN
          IF t2 <> POBJ 1 THEN
            IF compatible(t2, t) = 1 THEN
              struct, p1, p2 := isstruct
              IF struct = 1 THEN dropcode(p1, p2) FI
              copyleft
              IF noext <> 0 ANDIF size = 0 THEN errorp(153) FI
              IF struct = 1 THEN
                copystruct(t^.val)
              ELSE
                assign(op, t)
              FI
            ELSE
              errorp(160)
            FI
          ELSE
            errorp(115)
          FI
        ELSE
          error(115)
        FI
      FI
    CASE IDENT THEN
      addtarget(t)
      DO
        IF size <> 0 THEN
          store(size)
        ELSE
          storestruct(t^.val)
        FI
        IF tok <> IDENT THEN EXIT FI
        o := lookup
        IF o = NIL THEN
          error(50)
          next
        ELSE
          t := leftside(o)
          addtarget(t)
          size := typesize(t)
        FI
      OD
      IF tok = ASSIGN THEN
        endleft
        next
        o := lookup
        IF o = NIL THEN
          error(51)
          skipstmt
        ELSE
          IF o^.typ = tproc THEN
            o := call(o, 2)
            copyleft
          ELSE
            error(132)
            skipstmt
          FI
        FI
      ELSE
        error(44)
      FI
    ELSE
      error(44)
    FI
  END assignment

END parp4

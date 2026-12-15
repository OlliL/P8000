! P.PARP2.p: /usr/bin/plzsys 0xad3a..0xb434 (PLZ/SYS), its data 0x84dc..0x856a: the statements: DO, EXIT, REPEAT,
  RETURN, IF, CASE, labels !

parp2 MODULE

CONSTANT
  BBYTE := 1
  BLONG := 3
  BSHORT := 4
  BLINT := 6
  BPTR := 7
  ORESULT := 7
  BPROC := %0A
  OLABEL := %0A
  KFI := %29
  KDO := %2A
  KOD := %2B
  KEND := %3A
  KCASE := %4C
  KELSE := %4D
  KFROM := %4F
  KTHEN := %50
  NONE := %FF

TYPE
  PB ^BYTE
  PW ^WORD
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]
  PPOBJ ^POBJ

EXTERNAL
  storew PROCEDURE (WORD PB)
  casepush PROCEDURE (WORD)
  casetable PROCEDURE (WORD WORD)
  casejump PROCEDURE (WORD) RETURNS (WORD WORD)
  jumpback PROCEDURE (BYTE BYTE WORD WORD)
  joinchain PROCEDURE (WORD WORD) RETURNS (WORD)
  jumpfwd PROCEDURE (BYTE BYTE PW WORD)
  label PROCEDURE (WORD)
  setlabel PROCEDURE (WORD)
  fixlongs PROCEDURE (POBJ)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  newobj PROCEDURE (PB BYTE) RETURNS (POBJ)
  lookup PROCEDURE RETURNS (POBJ)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipstmt PROCEDURE
  constexpr PROCEDURE RETURNS (BYTE WORD)
  statement PROCEDURE
  orcond PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  call PROCEDURE (POBJ BYTE) RETURNS (POBJ)
  assignment PROCEDURE (POBJ)
  pc WORD
  nerrors WORD
  codebuf ARRAY [1000 BYTE]
  tconst POBJ
  tlabel POBJ
  tok BYTE
  ident PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP2.p%T1.1 11/05/81 11:30:54 - 87wega3.2c.%00'

GLOBAL
  retjumps WORD  ! the jumps of the RETURN !
  loopstart WORD := %FFFF  ! the start of the innermost loop, %FFFF none !

INTERNAL
  loopexits WORD  ! the jumps of its EXIT !

GLOBAL

  ! EXIT [FROM label] !
  exitstmt PROCEDURE
  LOCAL
    o POBJ
  ENTRY
    trace(%3D)
    empty3
    IF tok <> KFROM THEN
      jumpfwd(%F8, 2, #loopexits, 0)
    ELSE
      next
      o := lookup
      IF o <> NIL ANDIF o^.kind = OLABEL THEN
        next
        jumpfwd(%F8, 2, PW #o^.link, 0)
      ELSE
        errorp(24)
        next
      FI
    FI
  END exitstmt

  returnstmt PROCEDURE
  ENTRY
    trace(%3E)
    empty3
    jumpfwd(%F8, 2, #retjumps, 0)
  END returnstmt

  ! REPEAT [FROM label] !
  repeatstmt PROCEDURE
  LOCAL
    o POBJ
  ENTRY
    trace(%45)
    empty3
    IF tok = KFROM THEN
      next
      o := lookup
      IF o <> NIL ANDIF o^.kind = OLABEL THEN
        next
        jumpback(%F8, 2, o^.val, 0)
      ELSE
        errorp(24)
        next
      FI
    ELSE
      jumpback(%F8, 2, loopstart, 0)
    FI
  END repeatstmt

  ! DO ... OD !
  dostmt PROCEDURE
  LOCAL
    exits WORD
    start WORD
  ENTRY
    trace(%3F)
    empty3
    exits := loopexits
    start := loopstart
    label(0)
    loopstart := pc
    loopexits := 0
    DO
      IF tok = KOD THEN
        jumpback(%F8, 2, loopstart, 0)
        next
        EXIT
      FI
      IF tok = KEND THEN
        errorp(21)
        EXIT
      FI
      statement
    OD
    setlabel(loopexits)
    loopexits := exits
    loopstart := start
  END dostmt

INTERNAL

  ! label: DO ... OD; the label has the start in val, the jumps of EXIT in link. !
  labelstmt PROCEDURE (o POBJ)
  LOCAL
    exits PPOBJ
  ENTRY
    trace(%40)
    empty3
    next
    IF tok <> KDO THEN
      errorp(50)
      skipstmt
    ELSE
      next
      o^.val := pc
      o^.kind := OLABEL
      o^.typ := tlabel
      exits := #o^.link
      exits^ := NIL
      dostmt
      setlabel(WORD exits^)
    FI
    o^.id := NIL
  END labelstmt

GLOBAL

  ! A statement that begins with a name: a label (not declared), a call, or an assignment. !
  idstmt PROCEDURE
  LOCAL
    o POBJ
    p POBJ
  ENTRY
    trace(%41)
    empty3
    o := lookup
    IF o <> NIL THEN
      IF basetype(o) = BPROC THEN
        p := o^.link
        DO
          IF p = NIL THEN
            p := call(o, 0)
            RETURN
          FI
          IF p^.kind = ORESULT THEN
            assignment(o)
            RETURN
          FI
          p := p^.link
        OD
      FI
      assignment(o)
    ELSE
      o := newobj(ident, 1)
      labelstmt(o)
    FI
  END idstmt

INTERNAL

  ! IF expression CASE ... : the values with their jumps on the stack of P.GENP2.p, the table behind the statements. !
  selectstmt PROCEDURE (t POBJ)
  LOCAL
    n WORD
    total WORD
    swref WORD
    swpc WORD
    size WORD
    k BYTE
    v WORD
    jumps WORD
  ENTRY
    trace(%42)
    empty3
    jumps := 0
    casepush(0)
    size := WORD typesize(t)
    swref, swpc := casejump(size)
    total := 0
    DO
      n := 0
      next
      DO
        IF tok = KTHEN THEN
          next
        ELSE
          k, v := constexpr
          casepush(v)
          n += 1
          IF k <> NONE THEN
            IF basetype(t)
            CASE BLONG THEN
              casepush(0)
              REPEAT
            CASE BLINT THEN
              IF v < %8000 THEN
                casepush(0)
                REPEAT
              FI
              casepush(%FFFF)
              REPEAT
            CASE BBYTE THEN
              IF v <= %FF THEN REPEAT FI
              errorp(120)
              REPEAT
            CASE BSHORT THEN
              IF v <= %7F ORIF v >= %FF80 THEN REPEAT FI
              errorp(120)
              REPEAT
            FI
            REPEAT
          FI
          error(113)
          skipstmt
          IF tok <> KTHEN THEN
            errorp(32)
          ELSE
            next
          FI
        FI
        EXIT
      OD
      label(0)
      IF n = 0 THEN errorp(113) FI
      casepush(pc)
      casepush(n)
      DO
        IF tok
        CASE KELSE KFI KCASE KEND THEN
          EXIT
        FI
        statement
      OD
      jumpfwd(%F8, 2, #jumps, 0)
      total += n
      IF tok
      CASE KELSE KFI KEND THEN
        EXIT
      FI
    OD
    label(0)
    IF swref <> 0 THEN storew(pc - swpc OR %8000, #codebuf[swref]) FI
    casetable(size, total)
    IF tok = KELSE THEN
      next
      DO
        IF tok = KFI THEN
          next
          EXIT
        FI
        IF tok = KEND THEN
          errorp(31)
          EXIT
        FI
        statement
      OD
    ELSE
      IF tok = KFI THEN
        next
      ELSE
        errorp(31)
      FI
    FI
    setlabel(jumps)
  END selectstmt

GLOBAL

  ! IF condition THEN ... ELSE ... FI, or a CASE. !
  ifstmt PROCEDURE
  LOCAL
    t POBJ
    w WORD
    jfalse WORD
    last WORD
    jumps WORD
    isif BYTE
    err BYTE
    nerr WORD
  ENTRY
    trace(%44)
    empty3
    jumps := 0
    nerr := nerrors
    t, jfalse, w, last := orcond(tconst)
    fixlongs(t)
    w := joinchain(last, w)
    IF tok
    CASE KTHEN KCASE THEN
      err := 0
    ELSE
      err := 1
      skipstmt
    FI
    IF tok
    CASE KTHEN THEN
      IF t <> POBJ 1 ORIF err = 1 THEN
        isif := 1
        IF nerr = nerrors THEN errorp(111) FI
      ELSE
        setlabel(jfalse)
        isif := 0
      FI
      next
      DO
        IF tok
        CASE KELSE THEN
          jumpfwd(%F8, 2, #jumps, 0)
          EXIT
        CASE KFI KEND THEN
          EXIT
        FI
        statement
      OD
      IF isif = 0 THEN setlabel(w) FI
      IF tok
      CASE KELSE THEN
        next
        DO
          IF tok = KFI THEN
            next
            EXIT
          FI
          IF tok = KEND THEN
            errorp(31)
            EXIT
          FI
          statement
        OD
        setlabel(jumps)
      CASE KFI THEN
        next
      ELSE
        errorp(31)
      FI
    CASE KCASE THEN
      IF (t = NIL ORIF t = POBJ 1 ORIF basetype(t) = BPTR ORIF err = 1) ANDIF nerr = nerrors THEN
        errorp(110)
      FI
      selectstmt(t)
    ELSE
      errorp(32)
    FI
  END ifstmt

END parp2

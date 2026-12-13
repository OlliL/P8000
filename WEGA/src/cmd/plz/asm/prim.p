! prim.p: /bin/as 0x7d62..0x83c6 (PLZ/SYS), the tenth module of the overlay of pass 1, with its selects
  0x60f6..0x6168: the primaries of an expression (primary: constants, names, fields, unary operators, SIZEOF,
  parentheses, the address of a label) written in postfix into the buffer of the instruction. Names are guesses;
  names of variables of other modules are placeholders (xADDR). !

prim MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  advance PROCEDURE
  putb PROCEDURE (BYTE)
  putw PROCEDURE (WORD)
  offset PROCEDURE (WORD) RETURNS (WORD)
  relation PROCEDURE RETURNS (BYTE)
  evalkeep PROCEDURE (PLW) RETURNS (BYTE)
  newlab PROCEDURE RETURNS (WORD)
  setlbl PROCEDURE (WORD)
  segmode BYTE
  symp PSYM
  tcls BYTE
  tkind BYTE
  tvalhi WORD
  tval WORD
  nkind BYTE
  tsym WORD
  exprrec BYTE

GLOBAL

  ! Parses .field (or [index]) behind a record name: the offset of the field (and of the fields and elements
    behind it); error %66 when no field name follows. !
  field PROCEDURE RETURNS (r WORD)
  LOCAL
    t WORD
  ENTRY
    advance
    IF tkind <> %69 ANDIF tkind <> %6A THEN
      error(%66)
      RETURN
    FI
    symp := symaddr(tsym)
    symp := symaddr(symp^.vhi)
    r := symp^.vlo
    t := symp^.vhi
    advance
    IF tkind = %8D THEN
      r += field
    ELSE
      IF tkind = %8B THEN r += offset(t) FI
    FI
  END field

  ! The size of the type of the name t with the selectors behind it (.field, [index]), for SIZEOF. !
  typeof PROCEDURE (t WORD) RETURNS (r WORD)
  LOCAL
    p PSYM
    f BYTE
    ind BYTE
  ENTRY
    f := 0
    ind := 0
    p := symaddr(t)
    IF p^.kind = %78 THEN ind := TRUE FI
    DO
      IF nkind = %8D THEN
        f := 0
        ind := 0
        advance
        advance
        DO
          IF nkind <> %8D THEN EXIT FI
          advance
          advance
        OD
        p := symaddr(tsym)
        t := p^.vhi
      ELSE
        IF nkind <> %8B THEN EXIT FI
        DO
          advance
          IF tkind = %8C THEN EXIT FI
        OD
        IF f = %FF THEN
          p := symaddr(t)
          IF ind <> 0 THEN
            t := p^.vlo
            ind := 0
          ELSE
            IF p^.kind = %78 THEN p := symaddr(p^.vlo) FI
            t := p^.vhi
          FI
        FI
        f := TRUE
      FI
    OD
    p := symaddr(t)
    IF ind <> 0 THEN
      r := tsize(p^.vlo, f)
    ELSE
      IF p^.kind = %78 THEN p := symaddr(p^.vlo) FI
      r := tsize(p^.vhi, f)
    FI
  END typeof

  ! SIZEOF: the size of a type, a variable, BYTE (1), WORD (2), LONG (4) as a long constant; of a label the
    postfix of the size of its procedure (%CA). Warning %65 when the operand has no size. !
  sizeop PROCEDURE RETURNS (r BYTE)
  LOCAL
    n WORD
    p PSYM
  ENTRY
    r := 1
    advance
    n := 0
    IF tcls
    CASE %52 %53 THEN
      IF tkind
      CASE %6F %71 %70 %72 THEN n := typeof(tsym)
      CASE %78 THEN
        IF nkind = %8D ORIF nkind = %8B THEN
          n := typeof(tsym)
        ELSE
          p := symaddr(tsym)
          n := p^.vhi
        FI
      ELSE
        warn(%65)
      FI
    CASE %50 THEN
      IF tkind
      CASE %AC THEN n := 1
      CASE %B3 THEN n := 2
      CASE %D5 THEN n := 4
      ELSE
        warn(%65)
      FI
    CASE %54 THEN
      putb(%22)
      putw(0)
      putw(tsym)
      putb(%CA)
      advance
      exprrec := TRUE
      IF tkind = %8D ORIF tkind = %8B THEN warn(%65) FI
      RETURN
    ELSE
      warn(%65)
    FI
    advance
    putb(%22)
    putw(0)
    putw(n)
  END sizeop

  ! Parses a primary into ibuf: + - NOT (%CB %AA), SIZEOF, $ (a new label here), ( relation ), <<segment>>offset
    (%25, segmented), a number or string (%20 %21 %22), a name (%23; an array or record selector adds %45 and the
    offset; the name is marked used, attr %20). Returns 0 when the token cannot start a primary. !
  primary PROCEDURE RETURNS (r BYTE)
  LOCAL
    n WORD
    off WORD
    q WORD
    unused LW
    v LW
    t WORD
  ENTRY
    r := 1
    n := tsym
    IF tcls
    CASE %50 THEN
      IF tkind
      CASE %85 THEN
        advance
        r := primary
      CASE %86 THEN
        advance
        r := primary
        putb(%CB)
        exprrec := TRUE
      CASE %AA THEN
        advance
        r := primary
        putb(%AA)
        exprrec := TRUE
      CASE %CA THEN r := sizeop
      CASE %94 THEN
        advance
        q := newlab
        setlbl(q)
        putb(%23)
        putw(q)
      CASE %89 THEN
        advance
        r := relation
        IF tkind <> %8A THEN error(%28) ELSE advance FI
      CASE %9B THEN
        IF segmode = 0 THEN warn(%AA) FI
        putb(%25)
        advance
        r := evalkeep(#v)
        IF r = %FF THEN
          warn(%70)
          putb(%FF)
        ELSE
          IF v[0] <> 0 ORIF v[1] > %7F THEN warn(%78) FI
          putb(BYTE v[1])
        FI
        IF tkind <> %9C THEN warn(%AC) ELSE advance FI
        r := evalkeep(#v)
        IF r = %FF THEN
          warn(%70)
          putw(%FF)
        ELSE
          IF v[0] <> 0 THEN warn(%79) FI
          putw(v[1])
        FI
      ELSE
        r := 0
      FI
    CASE %51 THEN
      IF tkind
      CASE %67 %68 THEN
        IF tvalhi <> 0 THEN
          putb(%22)
          putw(tvalhi)
          putw(tval)
        ELSE
          IF tval > %FF THEN
            putb(%21)
            putw(tval)
          ELSE
            putb(%20)
            putb(BYTE tval)
          FI
        FI
      CASE %69 %6A %66 THEN
        putb(%23)
        putw(n)
      FI
      advance
    CASE %52 %54 THEN
      IF nkind = %91 THEN
        r := 0
      ELSE
        symp := symaddr(tsym)
        t := symp^.vhi
        IF tcls = %54 THEN symp^.kind := %6B FI
        IF symp^.kind
        CASE %6F %71 THEN symp := symaddr(symp^.vlo)
        FI
        symp^.attr := symp^.attr OR %20
        advance
        IF tkind = %8D ORIF tkind = %8B THEN
          IF tkind = %8B THEN off := offset(t) ELSE off := field FI
          putb(%45)
          putw(off)
        FI
        putb(%23)
        putw(n)
      FI
    ELSE
      r := 0
    FI
  END primary
END prim

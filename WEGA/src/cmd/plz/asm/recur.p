! recur.p: /bin/as 0x7c3a..0x83c6 (PLZ/SYS), module recur of the overlay of pass 1 (u8as: e.recur. (guess:
  recursive)): local blocks (localdelete, locals), the primaries of an expression: fields, types, SIZEOF (primary) !

recur MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  getsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  copy PROCEDURE (PB PB WORD)
  find PROCEDURE (PB) RETURNS (WORD WORD)
  error PROCEDURE (BYTE)
  advance PROCEDURE
  speconstexpr PROCEDURE (PLW) RETURNS (BYTE)
  datasect PROCEDURE (WORD)
  decls PROCEDURE
  dostmt PROCEDURE
  hashtab ARRAY [2039 WORD]
  symptr PSYM
  tok BYTE
  lastlocal WORD
  localdecl BYTE
  sameflag BYTE
  tokstr PB
  eolerror PROCEDURE (BYTE)
  putb PROCEDURE (BYTE)
  putw PROCEDURE (WORD)
  offset PROCEDURE (WORD) RETURNS (WORD)
  relation PROCEDURE RETURNS (BYTE)
  makelabel PROCEDURE RETURNS (WORD)
  locate PROCEDURE (WORD)
  segmode BYTE
  typ BYTE
  tvalhi WORD
  slocation WORD
  nexttok BYTE
  curid WORD
  oprexprflag BYTE

GLOBAL
  ! At the end of a local block: every local name (the list lastlocal, linked by vhi) is taken out of the hashtab (its
    slot freed) and the outer symbol of that name, hidden while the block was open, is visible again. !
  localdelete PROCEDURE
  LOCAL
    found WORD
    h WORD
    len BYTE
  ENTRY
    DO
      IF lastlocal = 0 THEN EXIT FI
      symptr := symaddr(lastlocal)
      lastlocal := symptr^.vhi
#ifdef SHIPPED
      ! a nameless symbol (a name declared twice, mchecksame) is in no slot of the hashtab (the original: error %FF) !
      IF symptr^.len AND %7F = 0 THEN REPEAT FI
#endif
      len := (symptr^.len AND %7F) + 1
      copy(#symptr^.len, tokstr, WORD len)
      found, h := find(tokstr)
      IF found = 0 THEN error(%FF) FI
      hashtab[h] := 1
      sameflag := 0
      found, h := find(tokstr)
      sameflag := TRUE
      IF found <> 0 THEN
        symptr := symaddr(hashtab[h])
        symptr^.attr := symptr^.attr AND %BF
      FI
    OD
  END localdelete

  ! The LOCAL declarations of a procedure (in the data section; localdecl set while they are read). !
  locals PROCEDURE
  ENTRY
    IF tok = %B7 THEN
      datasect(1)
      lastlocal := 0
      localdecl := TRUE
      DO
        advance
        decls
        IF tok <> %B7 THEN EXIT FI
      OD
      localdecl := 0
    FI
  END locals

  ! Calls dostmt (a procedure of its own in the original). !
  dob3f8 PROCEDURE
  ENTRY
    dostmt
  END dob3f8

  ! Parses .field (or [index]) behind a record name: the offset of the field (and of the fields and elements
    behind it); error %66 when no field name follows. !
  field PROCEDURE RETURNS (r WORD)
  LOCAL
    t WORD
  ENTRY
    advance
    IF tok <> %69 ANDIF tok <> %6A THEN
      error(%66)
#ifdef SHIPPED
      ! the original returns an unset frame word here !
      r := 0
#endif
      RETURN
    FI
    symptr := symaddr(curid)
    symptr := symaddr(symptr^.vhi)
    r := symptr^.vlo
    t := symptr^.vhi
    advance
    IF tok = %8D THEN
      r += field
    ELSE
      IF tok = %8B THEN r += offset(t) FI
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
      IF nexttok = %8D THEN
        f := 0
        ind := 0
        advance
        advance
        DO
          IF nexttok <> %8D THEN EXIT FI
          advance
          advance
        OD
        p := symaddr(curid)
        t := p^.vhi
      ELSE
        IF nexttok <> %8B THEN EXIT FI
        DO
          advance
          IF tok = %8C THEN EXIT FI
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
      r := getsize(p^.vlo, f)
    ELSE
      IF p^.kind = %78 THEN p := symaddr(p^.vlo) FI
      r := getsize(p^.vhi, f)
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
    IF typ
    CASE %52 %53 THEN
      IF tok
      CASE %6F %71 %70 %72 THEN n := typeof(curid)
      CASE %78 THEN
        IF nexttok = %8D ORIF nexttok = %8B THEN
          n := typeof(curid)
        ELSE
          p := symaddr(curid)
          n := p^.vhi
        FI
      ELSE
        eolerror(%65)
      FI
    CASE %50 THEN
      IF tok
      CASE %AC THEN n := 1
      CASE %B3 THEN n := 2
      CASE %D5 THEN n := 4
      ELSE
        eolerror(%65)
      FI
    CASE %54 THEN
      putb(%22)
      putw(0)
      putw(curid)
      putb(%CA)
      advance
      oprexprflag := TRUE
      IF tok = %8D ORIF tok = %8B THEN eolerror(%65) FI
      RETURN
    ELSE
      eolerror(%65)
    FI
    advance
    putb(%22)
    putw(0)
    putw(n)
  END sizeop

  ! Parses a primary into opbuffer: + - NOT (%CB %AA), SIZEOF, $ (a new label here), ( relation ), <<segment>>offset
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
    n := curid
    IF typ
    CASE %50 THEN
      IF tok
      CASE %85 THEN
        advance
        r := primary
      CASE %86 THEN
        advance
        r := primary
        putb(%CB)
        oprexprflag := TRUE
      CASE %AA THEN
        advance
        r := primary
        putb(%AA)
        oprexprflag := TRUE
      CASE %CA THEN r := sizeop
      CASE %94 THEN
        advance
        q := makelabel
        locate(q)
        putb(%23)
        putw(q)
      CASE %89 THEN
        advance
        r := relation
        IF tok <> %8A THEN error(%28) ELSE advance FI
      CASE %9B THEN
        IF segmode = 0 THEN eolerror(%AA) FI
        putb(%25)
        advance
        r := speconstexpr(#v)
        IF r = %FF THEN
          eolerror(%70)
          putb(%FF)
        ELSE
          IF v[0] <> 0 ORIF v[1] > %7F THEN eolerror(%78) FI
          putb(BYTE v[1])
        FI
        IF tok <> %9C THEN eolerror(%AC) ELSE advance FI
        r := speconstexpr(#v)
        IF r = %FF THEN
          eolerror(%70)
          putw(%FF)
        ELSE
          IF v[0] <> 0 THEN eolerror(%79) FI
          putw(v[1])
        FI
      ELSE
        r := 0
      FI
    CASE %51 THEN
      IF tok
      CASE %67 %68 THEN
        IF tvalhi <> 0 THEN
          putb(%22)
          putw(tvalhi)
          putw(slocation)
        ELSE
          IF slocation > %FF THEN
            putb(%21)
            putw(slocation)
          ELSE
            putb(%20)
            putb(BYTE slocation)
          FI
        FI
      CASE %69 %6A %66 THEN
        putb(%23)
        putw(n)
      FI
      advance
    CASE %52 %54 THEN
      IF nexttok = %91 THEN
        r := 0
      ELSE
        symptr := symaddr(curid)
        t := symptr^.vhi
        IF typ = %54 THEN symptr^.kind := %6B FI
        IF symptr^.kind
        CASE %6F %71 THEN symptr := symaddr(symptr^.vlo)
        FI
        symptr^.attr := symptr^.attr OR %20
        advance
        IF tok = %8D ORIF tok = %8B THEN
          IF tok = %8B THEN off := offset(t) ELSE off := field FI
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
END recur

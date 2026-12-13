! offs.p: /bin/as 0x7ae2..0x7d62 (PLZ/SYS), the ninth module of the overlay of pass 1 (no data): the offset of an
  element of an array or a record (offset), the names of a local block made visible again (localdelete), the local
  declarations (locals). Its end is a guess (offset calls field, defined after it, so prim.p is another module).
  Names are ours (3.1b), the data: DATA.md. !

offs MODULE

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
  field PROCEDURE RETURNS (WORD)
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

GLOBAL

  ! The offset of [index, ...] behind a name of the array type t (index times size per dimension; error %67 when t
    is not an array, %72 when an index is not a constant), and of the selectors behind it. !
  offset PROCEDURE (t WORD) RETURNS (r WORD)
  LOCAL
    v LW
    ok BYTE
    p PSYM
    size WORD
  ENTRY
    r := 0
    IF t < %F2 THEN
      error(%67)
      RETURN
    FI
    p := symaddr(t)
    DO
      IF p^.kind <> %78 THEN EXIT FI
      p := symaddr(p^.vlo)
    OD
    IF p^.kind <> %76 THEN
      error(%67)
      RETURN
    FI
    size := getsize(p^.vhi, 0)
    p := symaddr(p^.vlo)
    advance
    DO
      ok := speconstexpr(#v)
      IF ok = %FF THEN
        error(%72)
        EXIT
      FI
      IF p^.vlo = 0 THEN
        IF tok <> %8C THEN
          error(%72)
          EXIT
        FI
        r += v[1] * size
        EXIT
      FI
      p := symaddr(p^.vlo)
      r += p^.vhi * v[1] * size
    OD
    advance
    IF tok = %8D THEN
      r += field
    ELSE
      IF tok = %8B THEN
        p := symaddr(t)
        r += offset(p^.vhi)
      FI
    FI
  END offset

  ! At the end of a local block: every local name (the list lastlocal, linked by vhi) is taken out of the hashtab (its
    slot freed) and the outer symbol of that name, addlocal while the block was open, is visible again. !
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
END offs

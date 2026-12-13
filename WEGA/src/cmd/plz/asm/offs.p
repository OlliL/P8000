! offs.p: /bin/as 0x7ae2..0x7d62 (PLZ/SYS), the ninth module of the overlay of pass 1 (no data): the offset of an
  element of an array or a record (offset), the names of a local block made visible again (unhide), the local
  declarations (locals). Its end is a guess (offset calls field, defined after it, so prim.p is another module).
  Names are guesses; names of variables of other modules are placeholders (xADDR). !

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
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  copy PROCEDURE (PB PB WORD)
  find PROCEDURE (PB) RETURNS (WORD WORD)
  error PROCEDURE (BYTE)
  advance PROCEDURE
  evalkeep PROCEDURE (PLW) RETURNS (BYTE)
  field PROCEDURE RETURNS (WORD)
  datasect PROCEDURE (WORD)
  decls PROCEDURE
  dostmt PROCEDURE
  hash ARRAY [2039 WORD]
  symp PSYM
  tkind BYTE
  loclist WORD
  inlocal BYTE
  hidskip BYTE
  tokbuf PB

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
    size := tsize(p^.vhi, 0)
    p := symaddr(p^.vlo)
    advance
    DO
      ok := evalkeep(#v)
      IF ok = %FF THEN
        error(%72)
        EXIT
      FI
      IF p^.vlo = 0 THEN
        IF tkind <> %8C THEN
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
    IF tkind = %8D THEN
      r += field
    ELSE
      IF tkind = %8B THEN
        p := symaddr(t)
        r += offset(p^.vhi)
      FI
    FI
  END offset

  ! At the end of a local block: every local name (the list loclist, linked by vhi) is taken out of the hash (its
    slot freed) and the outer symbol of that name, hidden while the block was open, is visible again. !
  unhide PROCEDURE
  LOCAL
    found WORD
    h WORD
    len BYTE
  ENTRY
    DO
      IF loclist = 0 THEN EXIT FI
      symp := symaddr(loclist)
      loclist := symp^.vhi
      len := (symp^.len AND %7F) + 1
      copy(#symp^.len, tokbuf, WORD len)
      found, h := find(tokbuf)
      IF found = 0 THEN error(%FF) FI
      hash[h] := 1
      hidskip := 0
      found, h := find(tokbuf)
      hidskip := TRUE
      IF found <> 0 THEN
        symp := symaddr(hash[h])
        symp^.attr := symp^.attr AND %BF
      FI
    OD
  END unhide

  ! The LOCAL declarations of a procedure (in the data section; inlocal set while they are read). !
  locals PROCEDURE
  ENTRY
    IF tkind = %B7 THEN
      datasect(1)
      loclist := 0
      inlocal := TRUE
      DO
        advance
        decls
        IF tkind <> %B7 THEN EXIT FI
      OD
      inlocal := 0
    FI
  END locals

  ! Calls dostmt (a procedure of its own in the original). !
  dob3f8 PROCEDURE
  ENTRY
    dostmt
  END dob3f8
END offs

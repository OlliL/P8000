! offs.p: /bin/as 0x7ae2..0x7d62 (PLZ/SYS), the ninth module of the overlay of pass 1 (no data): the offset of an
  element of an array or a record (offset), the names of a local block made visible again (unhide), the local
  declarations (locals). Its end is a guess (offset calls field, defined after it, so prim.p is another module).
  Names are guesses; names of variables of other modules are placeholders (xADDR), so are the procedures (pADDR). !

offs MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  copy PROCEDURE (PB PB WORD)
  find PROCEDURE (PB) RETURNS (WORD WORD)
  error PROCEDURE (BYTE)
  advance PROCEDURE
  evalkeep PROCEDURE (PLW) RETURNS (BYTE)
  p7d62 PROCEDURE RETURNS (WORD)
  p9cc0 PROCEDURE (WORD)
  p9764 PROCEDURE
  pb3f8 PROCEDURE
  hash ARRAY [2039 WORD]
  x58f4 PSYM
  x5a08 BYTE
  x5a44 WORD
  x5a4f BYTE
  x5a72 BYTE
  x5b9a PB

GLOBAL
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
      p := symaddr(p^.f4)
    OD
    IF p^.kind <> %76 THEN
      error(%67)
      RETURN
    FI
    size := tsize(p^.f2, 0)
    p := symaddr(p^.f4)
    advance
    DO
      ok := evalkeep(#v)
      IF ok = %FF THEN
        error(%72)
        EXIT
      FI
      IF p^.f4 = 0 THEN
        IF x5a08 <> %8C THEN
          error(%72)
          EXIT
        FI
        r += v[1] * size
        EXIT
      FI
      p := symaddr(p^.f4)
      r += p^.f2 * v[1] * size
    OD
    advance
    IF x5a08 = %8D THEN
      r += p7d62
    ELSE
      IF x5a08 = %8B THEN
        p := symaddr(t)
        r += offset(p^.f2)
      FI
    FI
  END offset

  unhide PROCEDURE
  LOCAL
    found WORD
    h WORD
    len BYTE
  ENTRY
    DO
      IF x5a44 = 0 THEN EXIT FI
      x58f4 := symaddr(x5a44)
      x5a44 := x58f4^.f2
      len := (x58f4^.len AND %7F) + 1
      copy(#x58f4^.len, x5b9a, WORD len)
      found, h := find(x5b9a)
      IF found = 0 THEN error(%FF) FI
      hash[h] := 1
      x5a72 := 0
      found, h := find(x5b9a)
      x5a72 := TRUE
      IF found <> 0 THEN
        x58f4 := symaddr(hash[h])
        x58f4^.f1 := x58f4^.f1 AND %BF
      FI
    OD
  END unhide

  locals PROCEDURE
  ENTRY
    IF x5a08 = %B7 THEN
      p9cc0(1)
      x5a44 := 0
      x5a4f := TRUE
      DO
        advance
        p9764
        IF x5a08 <> %B7 THEN EXIT FI
      OD
      x5a4f := 0
    FI
  END locals

  dob3f8 PROCEDURE
  ENTRY
    pb3f8
  END dob3f8
END offs

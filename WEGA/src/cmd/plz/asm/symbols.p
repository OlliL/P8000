! symbols.p: /bin/as 0x51a8..0x5834 (PLZ/SYS), the fourth module of the overlay of pass 1 (no data of its own but the
  select of find, 0x5e28..0x5e34): the symbol table. The names hash into hash (2039 words, open addressing, hashnum
  steps on, 0 ends a search, 1 marks a freed slot); a record is 8 bytes and the name, in words from x57ea up to
  x5a7e, then in the blocks the memory of getblk gives (newblk, grow, alloc). Names are guesses; names of variables of other modules
  are placeholders (xADDR), so are the procedures (pADDR). !

symbols MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  HILO := 1

TYPE
  PB ^BYTE
  WARR ARRAY [1 WORD]
  PWA ^WARR
  BLK RECORD [lim WORD tab PWA x WORD]
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  p2a56 PROCEDURE RETURNS (PWA WORD)
  copy PROCEDURE (PB PB WORD)
  p6744 PROCEDURE (BYTE)
  symovf PROCEDURE
  hash ARRAY [2039 WORD]
  x58f4 PSYM
  x5a4a WORD
  x5a72 BYTE
  x5a26 PSYM
  x57ea WORD
  count WORD
  blocks ARRAY [6 BLK]
  x5a7e WORD

GLOBAL
  newblk PROCEDURE RETURNS (n BYTE)
  ENTRY
    n := 0
    DO
      IF blocks[n].lim = %FFFF THEN EXIT FI
      n += 1
    OD
    IF n <> 5 ANDIF blocks[n].x = 0 THEN blocks[n].tab, blocks[n].x := p2a56 FI
  END newblk

  grow PROCEDURE RETURNS (ok BYTE)
  LOCAL
    n BYTE
  ENTRY
    ok := 0
    n := newblk
    IF n <> 5 ANDIF blocks[n].x <> 0 THEN
      blocks[n].lim := %7FFF
      IF n = 0 THEN
        count := x57ea
      ELSE
        blocks[n - 1].lim := x57ea
      FI
      x5a7e := (blocks[n].x - 3 * 8) / 2 + x57ea
      ok := TRUE
    FI
  END grow

  alloc PROCEDURE (size WORD) RETURNS (p PSYM, len WORD)
  LOCAL
    n BYTE
  ENTRY
    len := (x5a7e - x57ea) * 2
    IF len > size THEN
      p := symaddr(x57ea)
    ELSE
      n := newblk
      p := PSYM (blocks[n].tab)
      len := blocks[n].x
      IF len < size THEN len := 0 FI
    FI
  END alloc

  hashname PROCEDURE (s PB) RETURNS (h WORD)
  LOCAL
    n BYTE
    sum WORD
    c BYTE
    w WORD
    p PB
  ENTRY
    n := (s^ AND %7F) + 1
    sum := 0
    IF HILO = 1 THEN p := PB (#w) ELSE p := NIL FI
    w := 0
    DO
      c := (s^ AND %5F) - %DA
      IF p <> PB (#w) THEN p := PB (#w) ELSE p := INC p FI
      p^ := c
      sum := sum + w
      n -= 1
      IF n = 0 THEN EXIT FI
      s := INC s
    OD
    h := sum MOD %07F7
  END hashname

  hashnum PROCEDURE (a WORD, b WORD) RETURNS (h WORD)
  ENTRY
    h := (a + %2F) MOD %07F7
  END hashnum

  nohash PROCEDURE (x WORD) RETURNS (r WORD)
  ENTRY
    r := 0
  END nohash
  enter PROCEDURE (s PB, h WORD) RETURNS (r WORD)
  LOCAL
    len BYTE
    nx WORD
    p PSYM
  ENTRY
    r := x57ea
    len := s^ AND %7F
    nx := (WORD len + 8 + 1) / 2 + x57ea
    IF nx >= x5a7e ANDIF grow = 0 THEN
      p6744(%E7)
      symovf
    ELSE
      hash[h] := x57ea
      p := symaddr(x57ea)
      x57ea := nx
      copy(s, #p^.len, WORD (len + 1))
    FI
  END enter

  same PROCEDURE (s PB, n WORD) RETURNS (r WORD)
  LOCAL
    i BYTE
    len BYTE
    c BYTE
    q PB
    unused WORD
  ENTRY
    r := 0
    x58f4 := symaddr(n)
    IF x5a72 = %FF ANDIF x58f4^.f1 AND %40 <> 0 THEN RETURN FI
    q := #x58f4^.len
    len := s^ AND %7F
    IF q^ AND %7F <> len THEN RETURN FI
    s := INC s
    q := INC q
    i := 1
    c := s^
    IF c = %24 ANDIF q^ = c THEN
      s := INC s
      q := INC q
      c := s^
      i += 1
    FI
    IF n < x5a4a ANDIF c >= %61 ANDIF c <= %7A THEN
      DO
        c := s^
        IF c >= %41 ANDIF c <= %5A THEN RETURN FI
        IF c >= %61 ANDIF c <= %7A THEN c := c AND %DF FI
        IF q^ <> c THEN RETURN FI
        IF len <= i THEN
          r := 1
          RETURN
        FI
        i += 1
        s := INC s
        q := INC q
      OD
    ELSE
      DO
        IF s^ <> q^ THEN RETURN FI
        IF len <= i THEN
          r := 1
          RETURN
        FI
        i += 1
        s := INC s
        q := INC q
      OD
    FI
  END same
  find PROCEDURE (s PB) RETURNS (found WORD, h WORD)
  LOCAL
    h0 WORD
    free WORD
  ENTRY
    found := 0
    free := %FFFF
    h := hashname(s)
    h0 := h
    DO
      IF hash[h]
      CASE 0 THEN
        IF free <> %FFFF THEN h := free FI
        RETURN
      CASE 1 THEN
        IF free = %FFFF THEN free := h FI
      ELSE
        IF same(s, hash[h]) = 1 THEN
          found := 1
          RETURN
        FI
      FI
      h := hashnum(h, WORD s)
      IF h = h0 THEN EXIT FI
    OD
    IF free <> %FFFF THEN
      h := free
    ELSE
      p6744(%F1)
      p6744(%E7)
      symovf
    FI
  END find

  lookup PROCEDURE (s PB) RETURNS (r WORD)
  LOCAL
    found WORD
    h WORD
  ENTRY
    found, h := find(s)
    IF found <> 1 THEN
      r := enter(s, h)
      x5a26 := symaddr(r)
      x5a26^.kind := %79
      x5a26^.f1 := 0
      x5a26^.f2 := 0
      x5a26^.f4 := 0
      x5a26^.f6 := 0
    ELSE
      r := hash[h]
    FI
  END lookup

  newsym PROCEDURE RETURNS (r WORD)
  LOCAL
    nx WORD
  ENTRY
    r := x57ea
    nx := (8 + 1) / 2 + x57ea
    IF nx >= x5a7e ANDIF grow = 0 THEN
      p6744(%E7)
      symovf
    ELSE
      x57ea := nx
      x58f4 := symaddr(r)
      x58f4^.len := 0
      x58f4^.f6 := 0
    FI
  END newsym
END symbols

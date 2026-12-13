! symbols.p: /bin/as 0x51a8..0x5834 (PLZ/SYS), the fourth module of the overlay of pass 1 (no data of its own but the
  select of find, 0x5e28..0x5e34): the symbol table. The names hash into hash (2039 words, open addressing, hashnum
  steps on, 0 ends a search, 1 marks a freed slot); a record is 8 bytes and the name, in words from symtop up to
  symlim, then in the blocks the memory of getblk gives (newblk, grow, alloc). Names are guesses; names of variables of other modules
  are placeholders (xADDR). !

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
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  getblk PROCEDURE RETURNS (PWA WORD)
  copy PROCEDURE (PB PB WORD)
  error PROCEDURE (BYTE)
  symovf PROCEDURE
  hash ARRAY [2039 WORD]
  symp PSYM
  permend WORD
  hidskip BYTE
  symq PSYM
  symtop WORD
  count WORD
  blocks ARRAY [6 BLK]
  symlim WORD

GLOBAL

  ! The first block of blocks not in use (lim = %FFFF); gets its memory (getblk) when it has none. 5 when all are
    used. !
  newblk PROCEDURE RETURNS (n BYTE)
  ENTRY
    n := 0
    DO
      IF blocks[n].lim = %FFFF THEN EXIT FI
      n += 1
    OD
    IF n <> 5 ANDIF blocks[n].x = 0 THEN blocks[n].tab, blocks[n].x := getblk FI
  END newblk

  ! Moves the symbol space into the next block: the old one ends at symtop, symlim becomes the end of the new one.
    FALSE when there is no more memory. !
  grow PROCEDURE RETURNS (ok BYTE)
  LOCAL
    n BYTE
  ENTRY
    ok := 0
    n := newblk
    IF n <> 5 ANDIF blocks[n].x <> 0 THEN
      blocks[n].lim := %7FFF
      IF n = 0 THEN
        count := symtop
      ELSE
        blocks[n - 1].lim := symtop
      FI
      symlim := (blocks[n].x - 3 * 8) / 2 + symtop
      ok := TRUE
    FI
  END grow

  ! Room for size bytes: the rest of the symbol space when it is large enough, else a new block. Returns the
    address and its length (0: too small). !
  alloc PROCEDURE (size WORD) RETURNS (p PSYM, len WORD)
  LOCAL
    n BYTE
  ENTRY
    len := (symlim - symtop) * 2
    IF len > size THEN
      p := symaddr(symtop)
    ELSE
      n := newblk
      p := PSYM (blocks[n].tab)
      len := blocks[n].x
      IF len < size THEN len := 0 FI
    FI
  END alloc

  ! The hash of a counted name: its characters (upper case, minus %DA) summed as words, modulo 2039. !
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

  ! The next slot of an open-addressing search: (h + 47) modulo 2039. !
  hashnum PROCEDURE (a WORD, b WORD) RETURNS (h WORD)
  ENTRY
    h := (a + %2F) MOD %07F7
  END hashnum

  ! Returns 0 (not called in pass 1). !
  nohash PROCEDURE (x WORD) RETURNS (r WORD)
  ENTRY
    r := 0
  END nohash

  ! Enters the counted name s into the symbol space at symtop with the hash slot h; error %E7 and symovf when the
    space is full. Returns its index. !
  enter PROCEDURE (s PB, h WORD) RETURNS (r WORD)
  LOCAL
    len BYTE
    nx WORD
    p PSYM
  ENTRY
    r := symtop
    len := s^ AND %7F
    nx := (WORD len + 8 + 1) / 2 + symtop
    IF nx >= symlim ANDIF grow = 0 THEN
      error(%E7)
      symovf
    ELSE
      hash[h] := symtop
      p := symaddr(symtop)
      symtop := nx
      copy(s, #p^.len, WORD (len + 1))
    FI
  END enter

  ! Whether the symbol n has the counted name s: a hidden symbol (attr %40) does not match while hidskip is set; a
    permanent symbol (below permend) matches a name in lower case too. !
  same PROCEDURE (s PB, n WORD) RETURNS (r WORD)
  LOCAL
    i BYTE
    len BYTE
    c BYTE
    q PB
    unused WORD
  ENTRY
    r := 0
    symp := symaddr(n)
    IF hidskip = %FF ANDIF symp^.attr AND %40 <> 0 THEN RETURN FI
    q := #symp^.len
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
    IF n < permend ANDIF c >= %61 ANDIF c <= %7A THEN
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

  ! Searches the counted name s in hash: found and the slot; else the slot to enter it (a freed one first); errors
    %F1, %E7 when the hash is full. !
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
      error(%F1)
      error(%E7)
      symovf
    FI
  END find

  ! The index of the symbol named s; a new one is entered as undefined (kind %79). !
  lookup PROCEDURE (s PB) RETURNS (r WORD)
  LOCAL
    found WORD
    h WORD
  ENTRY
    found, h := find(s)
    IF found <> 1 THEN
      r := enter(s, h)
      symq := symaddr(r)
      symq^.kind := %79
      symq^.attr := 0
      symq^.vhi := 0
      symq^.vlo := 0
      symq^.grp := 0
    ELSE
      r := hash[h]
    FI
  END lookup

  ! A symbol without name at symtop (a label of the assembler; len 0); returns its index. !
  newsym PROCEDURE RETURNS (r WORD)
  LOCAL
    nx WORD
  ENTRY
    r := symtop
    nx := (8 + 1) / 2 + symtop
    IF nx >= symlim ANDIF grow = 0 THEN
      error(%E7)
      symovf
    ELSE
      symtop := nx
      symp := symaddr(r)
      symp^.len := 0
      symp^.grp := 0
    FI
  END newsym
END symbols

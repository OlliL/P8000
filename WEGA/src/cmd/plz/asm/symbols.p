! symbols.p: /bin/as 0x51a8..0x5834 (PLZ/SYS), the fourth module of the overlay of pass 1 (no data of its own but the
  select of find, 0x5e28..0x5e34): the symbol table. The names hashtab into hashtab (2039 words, open addressing, rehash
  steps on, 0 ends a search, 1 marks a freed slot); a record is 8 bytes and the name, in words from nextpos up to
  symtab_top, then in the symchunk the memory of achunk gives (newblk, grow, borrowsym). Names are ours (3.1b), the data: DATA.md. !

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
  achunk PROCEDURE RETURNS (PWA WORD)
  copy PROCEDURE (PB PB WORD)
  error PROCEDURE (BYTE)
  symovf PROCEDURE
  hashtab ARRAY [2039 WORD]
  symptr PSYM
  lastpsym WORD
  sameflag BYTE
  cursym PSYM
  nextpos WORD
  stb0index WORD
  symchunk ARRAY [6 BLK]
  symtab_top WORD

GLOBAL

  ! The first block of symchunk not in use (lim = %FFFF); gets its memory (achunk) when it has none. 5 when all are
    used. !
  newblk PROCEDURE RETURNS (n BYTE)
  ENTRY
    n := 0
    DO
      IF symchunk[n].lim = %FFFF THEN EXIT FI
      n += 1
    OD
    IF n <> 5 ANDIF symchunk[n].x = 0 THEN symchunk[n].tab, symchunk[n].x := achunk FI
  END newblk

  ! Moves the symbol space into the next block: the old one ends at nextpos, symtab_top becomes the end of the new one.
    FALSE when there is no more memory. !
  grow PROCEDURE RETURNS (ok BYTE)
  LOCAL
    n BYTE
  ENTRY
    ok := 0
    n := newblk
    IF n <> 5 ANDIF symchunk[n].x <> 0 THEN
      symchunk[n].lim := %7FFF
      IF n = 0 THEN
        stb0index := nextpos
      ELSE
        symchunk[n - 1].lim := nextpos
      FI
      symtab_top := (symchunk[n].x - 3 * 8) / 2 + nextpos
      ok := TRUE
    FI
  END grow

  ! Room for size bytes: the rest of the symbol space when it is large enough, else a new block. Returns the
    address and its length (0: too small). !
  borrowsym PROCEDURE (size WORD) RETURNS (p PSYM, len WORD)
  LOCAL
    n BYTE
  ENTRY
    len := (symtab_top - nextpos) * 2
    IF len > size THEN
      p := symaddr(nextpos)
    ELSE
      n := newblk
      p := PSYM (symchunk[n].tab)
      len := symchunk[n].x
      IF len < size THEN len := 0 FI
    FI
  END borrowsym

  ! The hashtab of a counted name: its characters (upper case, minus %DA) summed as words, modulo 2039. !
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
  rehash PROCEDURE (a WORD, b WORD) RETURNS (h WORD)
  ENTRY
    h := (a + %2F) MOD %07F7
  END rehash

  ! Returns 0 (not called in pass 1). !
  nohash PROCEDURE (x WORD) RETURNS (r WORD)
  ENTRY
    r := 0
  END nohash

  ! Enters the counted name s into the symbol space at nextpos with the hashtab slot h; error %E7 and symovf when the
    space is full. Returns its index. !
  insert PROCEDURE (s PB, h WORD) RETURNS (r WORD)
  LOCAL
    len BYTE
    nx WORD
    p PSYM
  ENTRY
    r := nextpos
    len := s^ AND %7F
    nx := (WORD len + 8 + 1) / 2 + nextpos
    IF nx >= symtab_top ANDIF grow = 0 THEN
      error(%E7)
      symovf
    ELSE
      hashtab[h] := nextpos
      p := symaddr(nextpos)
      nextpos := nx
      copy(s, #p^.len, WORD (len + 1))
    FI
  END insert

  ! Whether the symbol n has the counted name s: a addlocal symbol (attr %40) does not match while sameflag is set; a
    permanent symbol (below lastpsym) matches a name in lower case too. !
  same PROCEDURE (s PB, n WORD) RETURNS (r WORD)
  LOCAL
    i BYTE
    len BYTE
    c BYTE
    q PB
    unused WORD
  ENTRY
    r := 0
    symptr := symaddr(n)
    IF sameflag = %FF ANDIF symptr^.attr AND %40 <> 0 THEN RETURN FI
    q := #symptr^.len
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
    IF n < lastpsym ANDIF c >= %61 ANDIF c <= %7A THEN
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

  ! Searches the counted name s in hashtab: found and the slot; else the slot to insert it (a freed one first); errors
    %F1, %E7 when the hashtab is full. !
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
      IF hashtab[h]
      CASE 0 THEN
        IF free <> %FFFF THEN h := free FI
        RETURN
      CASE 1 THEN
        IF free = %FFFF THEN free := h FI
      ELSE
        IF same(s, hashtab[h]) = 1 THEN
          found := 1
          RETURN
        FI
      FI
      h := rehash(h, WORD s)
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
  addsymbol PROCEDURE (s PB) RETURNS (r WORD)
  LOCAL
    found WORD
    h WORD
  ENTRY
    found, h := find(s)
    IF found <> 1 THEN
      r := insert(s, h)
      cursym := symaddr(r)
      cursym^.kind := %79
      cursym^.attr := 0
      cursym^.vhi := 0
      cursym^.vlo := 0
      cursym^.grp := 0
    ELSE
      r := hashtab[h]
    FI
  END addsymbol

  ! A symbol without name at nextpos (a label of the assembler; len 0); returns its index. !
  newsymbol PROCEDURE RETURNS (r WORD)
  LOCAL
    nx WORD
  ENTRY
    r := nextpos
    nx := (8 + 1) / 2 + nextpos
    IF nx >= symtab_top ANDIF grow = 0 THEN
      error(%E7)
      symovf
    ELSE
      nextpos := nx
      symptr := symaddr(r)
      symptr^.len := 0
      symptr^.grp := 0
    FI
  END newsymbol
END symbols

! scan.p: /bin/as 0x47b0..0x51a8 (PLZ/SYS), the third module of the overlay of pass 1, with its data 0x5c8a..0x5e28:
  the scanner. nextch reads a character (and echoes it with -t), cls is the class of a character, gettok reads a
  token (names, numbers in the radix 10 or %, %(r)..., strings with the escapes of %, the operators of ops1 and ops2,
  comments); advance moves the token into the variables of the parser. Names are guesses; names of variables of
  other modules are placeholders (xADDR). !

scan MODULE

CONSTANT
  TRUE := %FF
  HILO := 1
  FALSE := 0

TYPE
  PW ^WORD
  LW ARRAY [2 WORD]
  PB ^BYTE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM

EXTERNAL
  getc PROCEDURE RETURNS (BYTE)
  putch PROCEDURE (BYTE BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  ladd PROCEDURE (PW PW PW)
  lmul PROCEDURE (PW PW PW)
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  dummy1 PROCEDURE
  extdecl PROCEDURE (WORD)
  lookup PROCEDURE (PB) RETURNS (WORD)
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  symp PSYM
  tcls BYTE
  tkind BYTE
  tattr BYTE
  nlflags BYTE
  tvalhi WORD
  tval WORD
  ncls BYTE
  nkind BYTE
  nattr BYTE
  tsym WORD
  x5a24 WORD
  nlpend WORD
  inlocal BYTE
  nsym WORD
  tflag BYTE
  nvalhi WORD
  nval WORD
  nlseen WORD
  pnval PW
  ch BYTE
  tokbuf PB

GLOBAL
  tokend PB
  tokwarn BYTE

INTERNAL
  msgovf ARRAY [* BYTE] := 'Symbol Table Overflow%R'

GLOBAL
  ovfdone BYTE
  cls ARRAY [128 BYTE] := [0 0 0 0 0 0 0 0 0 4 4 0 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    4 4 0 5 5 3 0 2 5 5 5 5 4 5 5 5 8 8 8 8 8 8 8 8 8 8 5 4 5 5 5 5
    5 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 5 0 5 5 7
    0 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 4 5 4 0 1]
  ops1 ARRAY [38 BYTE] := [%85 18 1 %2B 1 %2D 1 %2A 1 %2F 1 %28 1 %29 1 %5B 1 %5D 1 %2E 1 %23 1 %40 1 %3D 1 %3A
    1 %3C 1 %3E 1 %24 1 %7C 1 %3F]
  ops2 ARRAY [24 BYTE] := [%97 7 2 %3A %3D 2 %3C %3E 2 %3C %3D 2 %3E %3D 2 %3C %3C 2 %3E %3E 2 %2F %2F 0]
  x5d62 WORD
  pops1 PB := #ops1[0]
  pops2 PB := #ops2[0]
  kcls ARRAY [30 BYTE] := [%50 %51 %51 %51 %51 %51 %52 %52 %52 %52 %52 %52 %52 %52 %53 %53 %53 %53 %53 %53 %54 %55
    %55 %55 %56 %53 %55 %55 %55 %55]

GLOBAL

  ! Reads the next source character into ch; with -t (tflag) echoes it to unit 2. !
  nextch PROCEDURE
  ENTRY
    ch := getc
    IF tflag = TRUE THEN putch(2, ch) FI
  END nextch

  ! The symbol table is full: says so once (ovfdone) and skips the rest of the source to the end (%7F), counting
    its lines. !
  symovf PROCEDURE
  LOCAL
    rc BYTE
    n WORD
  ENTRY
    IF ovfdone = 0 THEN
      n, rc := PUTSEQ(2, #msgovf[0], 22)
      DO
        nextch
        IF ch
        CASE %0D THEN nlseen += 1
        CASE %7F THEN EXIT
        FI
      OD
      IF tflag = TRUE THEN n, rc := PUTSEQ(2, #msgovf[0], 22) FI
      ovfdone := TRUE
    FI
  END symovf

  ! A token runs into a letter, digit, % or quote right behind it: error 1. !
  badch PROCEDURE
  ENTRY
    IF cls[ch]
    CASE 6 7 8 3 2 THEN error(1)
    FI
  END badch

  ! The value of ch as a digit of radix (0..9, A..F in either case); %FF when ch is no digit of that radix. !
  digit PROCEDURE (radix BYTE) RETURNS (v BYTE)
  ENTRY
    IF cls[ch] = 8 THEN
      v := ch - %30
    ELSE
      IF cls[ch] = 6 THEN
        v := (ch AND %4F) - %37
      ELSE
        v := %FF
        RETURN
      FI
    FI
    IF radix <= v THEN v := %FF FI
  END digit

  ! Reads a number of the given radix from ch on into the long nvalhi:nval (through pnval); error %0D when it does
    not start with a digit. !
  number PROCEDURE (radix BYTE)
  LOCAL
    base LW
    d LW
    t LW
  ENTRY
    d[0] := 0
    base[0] := 0
    base[1] := WORD radix
    nvalhi := 0
    nval := WORD digit(radix)
    IF BYTE nval = %FF THEN
      error(%0D)
    ELSE
      DO
        nextch
        lmul(pnval, #base[0], #t[0])
        d[1] := WORD digit(radix)
        IF BYTE d[1] = %FF THEN EXIT FI
        ladd(#t[0], #d[0], pnval)
      OD
    FI
  END number

  ! Whether the counted string s (length byte, then the characters, each XORed with x) equals the token in tokbuf.
    !
  match PROCEDURE (s PB, x BYTE) RETURNS (r BYTE)
  LOCAL
    q PB
    n BYTE
  ENTRY
    n := s^
    q := tokbuf
    IF s^ <> q^ THEN
      r := 0
      RETURN
    FI
    DO
      IF n = 0 THEN
        r := TRUE
        RETURN
      FI
      s := INC s
      q := INC q
      IF s^ XOR x <> q^ THEN
        r := 0
        RETURN
      FI
      n -= 1
    OD
  END match

  ! The escape behind % in a string: %R %L %P %T %Q %% or two hex digits; the character goes to ch. Returns TRUE
    after an error (%0C). !
  escape PROCEDURE RETURNS (err BYTE)
  LOCAL
    hi BYTE
    lo BYTE
  ENTRY
    err := 0
    nextch
    IF ch
    CASE %52 %72 THEN ch := %0D
    CASE %4C %6C THEN ch := %0A
    CASE %50 %70 THEN ch := %0C
    CASE %54 %74 THEN ch := %09
    CASE %51 %71 THEN ch := %27
    CASE %25 THEN ch := %25
    CASE %27 THEN
      error(%0C)
      err := TRUE
    ELSE
      hi := digit(16)
      IF hi <> %FF THEN
        nextch
        lo := digit(16)
        IF lo <> %FF THEN
          ch := hi * 16 + lo
          RETURN
        FI
      FI
      error(%0C)
      err := TRUE
    FI
  END escape

  ! Appends ch to the token in tokbuf (length byte, then the characters); error %E6 when it is longer than 127. !
  addch PROCEDURE
  ENTRY
    IF tokbuf^ = 128 - 1 THEN
      error(%E6)
      tokbuf^ := 0
      tokend := PB (WORD tokbuf + 1)
    ELSE
      tokend^ := ch
      tokbuf^ += 1
      tokend := INC tokend
    FI
  END addch

  ! Searches the token in an operator table (start code, count, length per entry, then the entries): the code of
    the entry found, %FF when none. !
  oplookup PROCEDURE (t PB, x BYTE) RETURNS (k BYTE)
  LOCAL
    step WORD
    n BYTE
  ENTRY
    k := t^
    t := INC t
    n := t^
    t := INC t
    step := WORD t^ + 1
    DO
      IF n = 0 THEN
        k := TRUE
        RETURN
      FI
      IF match(t, x) <> 0 THEN RETURN FI
      k += 1
      t := PB (WORD t + step)
      n -= 1
    OD
  END oplookup

  ! Whether a name behind $ is taken as a declaration here (guess: inside a declaration, nattr x5a24 set, not
    during an implicit declaration unless the current token is %B6). !
  isxx PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF x5a24 <> 0 ANDIF (inlocal = 0 ORIF tkind = %B6) THEN r := TRUE FI
  END isxx

  ! Loads the next token from its symbol nsym: nkind, its class ncls (kcls for the keywords %66..%82, else %50),
    nattr and the value nvalhi:nval. !
  tokinfo PROCEDURE
  ENTRY
    symp := symaddr(nsym)
    nkind := symp^.kind
    IF nkind > %65 ANDIF nkind <= %82 THEN
      ncls := kcls[nkind - %65]
    ELSE
      ncls := %50
    FI
    nattr := symp^.attr
    nvalhi := symp^.vhi
    nval := symp^.vlo
  END tokinfo

  ! The name in tokbuf as the next token: looked up (entered when new), tokinfo; a register name (kind %50) takes
    its number as nkind; an alias (kinds %6C %70 %72 %6A) is followed to the symbol it names. !
  ident PROCEDURE
  ENTRY
    badch
    nsym := lookup(tokbuf)
    tokinfo
    IF nkind
    CASE %50 THEN nkind := BYTE nval
    CASE %6C %70 %72 %6A THEN
      symp := symaddr(nsym)
      nsym := symp^.vlo
      symp := symaddr(nsym)
    FI
  END ident

  ! Reads letters, digits and _ into tokbuf; returns the number of non-digits. !
  alnum PROCEDURE RETURNS (n BYTE)
  ENTRY
    n := 0
    DO
      IF cls[ch]
      CASE 6 7 9 THEN n += 1
      CASE 8 THEN
      ELSE EXIT
      FI
      addch
      nextch
    OD
  END alnum

  ! Skips the source up to the character c (counting lines); warning %C7 at the end of the source. !
  skipto PROCEDURE (c BYTE)
  ENTRY
    DO
      nextch
      IF ch = %0D THEN nlseen += 1 FI
      IF ch = %7F THEN
        warn(%C7)
        EXIT
      FI
      IF ch = c THEN EXIT FI
    OD
  END skipto

  ! Reads the next token: blanks and comments (between two exclamation marks, // to the end of the line) skipped, names, $names, numbers
    (radix 10, %hex, %(r)digits), strings (up to 4 characters as the value), operators of one or two characters
    (ops1, ops2), the end of the source (%7D); sets nkind and ncls. !
  gettok PROCEDURE
  LOCAL
    c BYTE
    n BYTE
    p PB
    q PB
    len WORD
  ENTRY
    dummy1
    tokbuf^ := 0
    tokend := PB (WORD tokbuf + 1)
    DO
      IF cls[ch]
      CASE 4 THEN
        IF ch = %21 THEN
          skipto(%21)
        ELSE
          IF ch = %0D THEN nlseen += 1 FI
        FI
        nextch
      CASE 7 6 THEN
        n := alnum
        ident
        EXIT
      CASE 5 THEN
        c := ch
        addch
        nextch
        IF c = %24 ANDIF cls[ch] >= 6 THEN
          c := ch
          n := alnum
          IF cls[c]
          CASE 6 7 9 THEN
            ident
            IF ncls <> %50 ORIF nkind <> %53 THEN tokwarn := %64 FI
            EXIT
          CASE 8 THEN
            IF n <> 0 ORIF isxx = 0 THEN tokwarn := %64 FI
            ident
            IF ncls <> %54 THEN EXIT FI
            symp := symaddr(nsym)
            symp^.vlo := 0
            inlocal := TRUE
            extdecl(nsym)
            inlocal := 0
            symp := symaddr(nsym)
            nsym := symp^.vlo
            tokinfo
            EXIT
          FI
        FI
        IF cls[ch] = 5 THEN
          addch
          nkind := oplookup(pops2, 0)
          IF nkind <> %FF THEN
            IF nkind = %9D THEN
              tokbuf^ := 0
              tokend := PB (WORD tokbuf + 1)
              skipto(%0D)
              nextch
              REPEAT
            ELSE
              nextch
              EXIT
            FI
          ELSE
            tokend := DEC tokend
            tokbuf^ -= 1
          FI
        FI
        nkind := oplookup(pops1, 0)
        nval := WORD nkind
        IF nkind <> %FF THEN EXIT FI
        error(%0B)
        nextch
      CASE 8 THEN
        nkind := %67
        number(10)
        EXIT
      CASE 3 THEN
        nkind := %67
        nextch
        IF ch <> %28 THEN
          number(16)
          EXIT
        FI
        nextch
        number(16)
        IF ch <> %29 THEN error(%28) FI
        IF nval > 16 THEN error(%0A) FI
        nextch
        number(BYTE nval)
        EXIT
      CASE 2 THEN
        n := 0
        DO
          IF n = 0 THEN nextch FI
          IF ch
          CASE %27 THEN EXIT
          CASE %25 THEN n := escape
          CASE %0D THEN nlseen += 1
          CASE %7F THEN
            warn(%C7)
            EXIT
          ELSE
            n := 0
          FI
          addch
        OD
        nkind := %68
        nextch
        badch
        nvalhi := 0
        nval := 0
        len := WORD tokbuf^
        IF len = 0 THEN
          error(%0E)
          EXIT
        FI
        IF len > 4 THEN len := 4 FI
        p := PB (4 - len + WORD #nvalhi)
        q := tokbuf
        DO
          q := INC q
          p^ := q^
          len -= 1
          IF len = 0 THEN EXIT FI
          p := INC p
        OD
        IF HILO <> 1 THEN
          nvalhi := nvalhi / 256 + nvalhi * 256
          nval := nval / 256 + nval * 256
        FI
        EXIT
      CASE 1 THEN
        nkind := %7D
        EXIT
      ELSE
        warn(%0F)
        nextch
      FI
    OD
    IF nkind > %65 ANDIF nkind <= %82 THEN
      ncls := kcls[nkind - %65]
    ELSE
      ncls := %50
    FI
  END gettok

  ! Makes the next token the current one (tsym, tcls, tkind, tattr, tvalhi, tval; nlflags bit 0: a new line before
    it), counts its lines into nlpend, gives a pending warning (tokwarn) and reads the next token. !
  advance PROCEDURE
  ENTRY
    tsym := nsym
    tcls := ncls
    tkind := nkind
    tattr := nattr
    IF nlflags AND 2 <> 0 THEN nlflags := 1 ELSE nlflags := 0 FI
    tvalhi := nvalhi
    tval := nval
    nlpend := nlpend + nlseen
    nlseen := 0
    nsym := 0
    IF tokwarn <> 0 THEN
      warn(tokwarn)
      tokwarn := 0
    FI
    gettok
    IF nlseen <> 0 THEN nlflags := nlflags OR 2 FI
  END advance

  ! advance twice, keeping the new-line flag of the first token. !
  advance2 PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    f := nlflags AND 1
    advance
    advance
    nlflags := nlflags OR f
  END advance2
END scan

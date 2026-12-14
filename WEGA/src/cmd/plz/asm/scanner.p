! scanner.p: /bin/as 0x47b0..0x51a8 (PLZ/SYS), the third module of the overlay of pass 1, with its data 0x5c8a..0x5e28:
  the scanner. nextch reads a character (and echoes it with -t), cls is the class of a character, gettok reads a
  token (names, numbers in the radix 10 or %, %(r)..., strings with the escapes of %, the operators of ops1 and ops2,
  comments); advance moves the token into the variables of the parser. Names are ours (3.1b), the data: DATA.md. !

scanner MODULE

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
  eolerror PROCEDURE (BYTE)
  dummy1 PROCEDURE
  labeldec PROCEDURE (WORD)
  addsymbol PROCEDURE (PB) RETURNS (WORD)
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  symptr PSYM
  typ BYTE
  tok BYTE
  sflags BYTE
  lflags BYTE
  tvalhi WORD
  slocation WORD
  nexttyp BYTE
  nexttok BYTE
  nextsflags BYTE
  curid WORD
  curprocid WORD
  eols WORD
  localdecl BYTE
  nextid WORD
  trace BYTE
  nextsection WORD
  nextslocation WORD
  nexteols WORD
  pnval PW
  nxt_ch BYTE
  tokstr PB

GLOBAL
  tokend PB
  tokwarn BYTE

INTERNAL
  msgovf ARRAY [* BYTE] := 'Symbol Table Overflow%R'

GLOBAL
  ovfdone BYTE
#ifdef SHIPPED
  ! the classes of the bytes %80..%FF: 0, an invalid character (the original reads them from the data behind cls) !
  cls ARRAY [256 BYTE] := [0 0 0 0 0 0 0 0 0 4 4 0 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    4 4 0 5 5 3 0 2 5 5 5 5 4 5 5 5 8 8 8 8 8 8 8 8 8 8 5 4 5 5 5 5
    5 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 5 0 5 5 7
    0 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 4 5 4 0 1
    0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0]
#else
  cls ARRAY [128 BYTE] := [0 0 0 0 0 0 0 0 0 4 4 0 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    4 4 0 5 5 3 0 2 5 5 5 5 4 5 5 5 8 8 8 8 8 8 8 8 8 8 5 4 5 5 5 5
    5 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 5 0 5 5 7
    0 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 4 5 4 0 1]
#endif
  ops1 ARRAY [38 BYTE] := [%85 18 1 %2B 1 %2D 1 %2A 1 %2F 1 %28 1 %29 1 %5B 1 %5D 1 %2E 1 %23 1 %40 1 %3D 1 %3A
    1 %3C 1 %3E 1 %24 1 %7C 1 %3F]
  ops2 ARRAY [24 BYTE] := [%97 7 2 %3A %3D 2 %3C %3E 2 %3C %3D 2 %3E %3D 2 %3C %3C 2 %3E %3E 2 %2F %2F 0]
  x5d62 WORD
  pops1 PB := #ops1[0]
  pops2 PB := #ops2[0]
  symclass ARRAY [30 BYTE] := [%50 %51 %51 %51 %51 %51 %52 %52 %52 %52 %52 %52 %52 %52 %53 %53 %53 %53 %53 %53 %54 %55
    %55 %55 %56 %53 %55 %55 %55 %55]

GLOBAL

  ! Reads the next source character into nxt_ch; with -t (trace) echoes it to unit 2. !
  nextch PROCEDURE
  ENTRY
    nxt_ch := getc
    IF trace = TRUE THEN putch(2, nxt_ch) FI
  END nextch

  ! The symbol table is full: says so once (ovfdone) and skips the rest of the source to the end (%7F), counting
    its lines. !
  symovf PROCEDURE
  LOCAL
    RCODE BYTE
    n WORD
  ENTRY
    IF ovfdone = 0 THEN
      n, RCODE := PUTSEQ(2, #msgovf[0], 22)
      DO
        nextch
        IF nxt_ch
        CASE %0D THEN nexteols += 1
        CASE %7F THEN EXIT
        FI
      OD
      IF trace = TRUE THEN n, RCODE := PUTSEQ(2, #msgovf[0], 22) FI
      ovfdone := TRUE
    FI
  END symovf

  ! A token runs into a letter, digit, % or quote right behind it: error 1. !
  badch PROCEDURE
  ENTRY
    IF cls[nxt_ch]
    CASE 6 7 8 3 2 THEN error(1)
    FI
  END badch

  ! The value of nxt_ch as a digit of radix (0..9, A..F in either case); %FF when nxt_ch is no digit of that radix. !
  digit PROCEDURE (radix BYTE) RETURNS (v BYTE)
  ENTRY
    IF cls[nxt_ch] = 8 THEN
      v := nxt_ch - %30
    ELSE
      IF cls[nxt_ch] = 6 THEN
        v := (nxt_ch AND %4F) - %37
      ELSE
        v := %FF
        RETURN
      FI
    FI
    IF radix <= v THEN v := %FF FI
  END digit

  ! Reads a number of the given radix from nxt_ch on into the long nextsection:nextslocation (through pnval); error %0D when it does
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
    nextsection := 0
    nextslocation := WORD digit(radix)
    IF BYTE nextslocation = %FF THEN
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

  ! Whether the counted string s (length byte, then the characters, each XORed with x) equals the token in tokstr.
    !
  match PROCEDURE (s PB, x BYTE) RETURNS (r BYTE)
  LOCAL
    q PB
    n BYTE
  ENTRY
    n := s^
    q := tokstr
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

  ! The escape behind % in a string: %R %L %P %T %Q %% or two hex digits; the character goes to nxt_ch. Returns TRUE
    after an error (%0C). !
  escape PROCEDURE RETURNS (err BYTE)
  LOCAL
    hi BYTE
    lo BYTE
  ENTRY
    err := 0
    nextch
    IF nxt_ch
    CASE %52 %72 THEN nxt_ch := %0D
    CASE %4C %6C THEN nxt_ch := %0A
    CASE %50 %70 THEN nxt_ch := %0C
    CASE %54 %74 THEN nxt_ch := %09
    CASE %51 %71 THEN nxt_ch := %27
    CASE %25 THEN nxt_ch := %25
    CASE %27 THEN
      error(%0C)
      err := TRUE
    ELSE
      hi := digit(16)
      IF hi <> %FF THEN
        nextch
        lo := digit(16)
        IF lo <> %FF THEN
          nxt_ch := hi * 16 + lo
          RETURN
        FI
      FI
      error(%0C)
      err := TRUE
    FI
  END escape

  ! Appends nxt_ch to the token in tokstr (length byte, then the characters); error %E6 when it is longer than 127. !
  addch PROCEDURE
  ENTRY
    IF tokstr^ = 128 - 1 THEN
      error(%E6)
      tokstr^ := 0
      tokend := PB (WORD tokstr + 1)
    ELSE
      tokend^ := nxt_ch
      tokstr^ += 1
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

  ! Whether a name behind $ is taken as a declaration here (guess: inside a declaration, nextsflags curprocid set, not
    during an implicit declaration unless the current token is %B6). !
  isxx PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF curprocid <> 0 ANDIF (localdecl = 0 ORIF tok = %B6) THEN r := TRUE FI
  END isxx

  ! Loads the next token from its symbol nextid: nexttok, its class nexttyp (symclass for the keywords %66..%82, else %50),
    nextsflags and the value nextsection:nextslocation. !
  tokinfo PROCEDURE
  ENTRY
    symptr := symaddr(nextid)
    nexttok := symptr^.kind
    IF nexttok > %65 ANDIF nexttok <= %82 THEN
      nexttyp := symclass[nexttok - %65]
    ELSE
      nexttyp := %50
    FI
    nextsflags := symptr^.attr
    nextsection := symptr^.vhi
    nextslocation := symptr^.vlo
  END tokinfo

  ! The name in tokstr as the next token: looked up (entered when new), tokinfo; a register name (kind %50) takes
    its number as nexttok; an alias (kinds %6C %70 %72 %6A) is followed to the symbol it names. !
  ident PROCEDURE
  ENTRY
    badch
    nextid := addsymbol(tokstr)
    tokinfo
    IF nexttok
    CASE %50 THEN nexttok := BYTE nextslocation
    CASE %6C %70 %72 %6A THEN
      symptr := symaddr(nextid)
      nextid := symptr^.vlo
      symptr := symaddr(nextid)
    FI
  END ident

  ! Reads letters, digits and _ into tokstr; returns the number of non-digits. !
  alnum PROCEDURE RETURNS (n BYTE)
  ENTRY
    n := 0
    DO
      IF cls[nxt_ch]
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
      IF nxt_ch = %0D THEN nexteols += 1 FI
      IF nxt_ch = %7F THEN
        eolerror(%C7)
        EXIT
      FI
      IF nxt_ch = c THEN EXIT FI
    OD
  END skipto

  ! Reads the next token: blanks and comments (between two exclamation marks, // to the end of the line) skipped, names, $names, numbers
    (radix 10, %hex, %(r)digits), strings (up to 4 characters as the value), operators of one or two characters
    (ops1, ops2), the end of the source (%7D); sets nexttok and nexttyp. !
  gettok PROCEDURE
  LOCAL
    c BYTE
    n BYTE
    p PB
    q PB
    len WORD
  ENTRY
    dummy1
    tokstr^ := 0
    tokend := PB (WORD tokstr + 1)
    DO
      IF cls[nxt_ch]
      CASE 4 THEN
        IF nxt_ch = %21 THEN
          skipto(%21)
        ELSE
          IF nxt_ch = %0D THEN nexteols += 1 FI
        FI
        nextch
      CASE 7 6 THEN
        n := alnum
        ident
        EXIT
      CASE 5 THEN
        c := nxt_ch
        addch
        nextch
        IF c = %24 ANDIF cls[nxt_ch] >= 6 THEN
          c := nxt_ch
          n := alnum
          IF cls[c]
          CASE 6 7 9 THEN
            ident
            IF nexttyp <> %50 ORIF nexttok <> %53 THEN tokwarn := %64 FI
            EXIT
          CASE 8 THEN
            IF n <> 0 ORIF isxx = 0 THEN tokwarn := %64 FI
            ident
            IF nexttyp <> %54 THEN EXIT FI
            symptr := symaddr(nextid)
            symptr^.vlo := 0
            localdecl := TRUE
            labeldec(nextid)
            localdecl := 0
            symptr := symaddr(nextid)
            nextid := symptr^.vlo
            tokinfo
            EXIT
          FI
        FI
        IF cls[nxt_ch] = 5 THEN
          addch
          nexttok := oplookup(pops2, 0)
          IF nexttok <> %FF THEN
            IF nexttok = %9D THEN
              tokstr^ := 0
              tokend := PB (WORD tokstr + 1)
              skipto(%0D)
              nextch
              REPEAT
            ELSE
              nextch
              EXIT
            FI
          ELSE
            tokend := DEC tokend
            tokstr^ -= 1
          FI
        FI
        nexttok := oplookup(pops1, 0)
        nextslocation := WORD nexttok
        IF nexttok <> %FF THEN EXIT FI
        error(%0B)
        nextch
      CASE 8 THEN
        nexttok := %67
        number(10)
        EXIT
      CASE 3 THEN
        nexttok := %67
        nextch
        IF nxt_ch <> %28 THEN
          number(16)
          EXIT
        FI
        nextch
        number(16)
        IF nxt_ch <> %29 THEN error(%28) FI
        IF nextslocation > 16 THEN error(%0A) FI
        nextch
        number(BYTE nextslocation)
        EXIT
      CASE 2 THEN
        n := 0
        DO
          IF n = 0 THEN nextch FI
          IF nxt_ch
          CASE %27 THEN EXIT
          CASE %25 THEN n := escape
          CASE %0D THEN
            nexteols += 1
#ifdef SHIPPED
            ! after a wrong escape at the line end: read on (else the line end is taken again without end) !
            n := 0
#endif
          CASE %7F THEN
            eolerror(%C7)
            EXIT
          ELSE
            n := 0
          FI
          addch
        OD
        nexttok := %68
        nextch
        badch
        nextsection := 0
        nextslocation := 0
        len := WORD tokstr^
        IF len = 0 THEN
          error(%0E)
          EXIT
        FI
        IF len > 4 THEN len := 4 FI
        p := PB (4 - len + WORD #nextsection)
        q := tokstr
        DO
          q := INC q
          p^ := q^
          len -= 1
          IF len = 0 THEN EXIT FI
          p := INC p
        OD
        IF HILO <> 1 THEN
          nextsection := nextsection / 256 + nextsection * 256
          nextslocation := nextslocation / 256 + nextslocation * 256
        FI
        EXIT
      CASE 1 THEN
        nexttok := %7D
        EXIT
      ELSE
        eolerror(%0F)
        nextch
      FI
    OD
    IF nexttok > %65 ANDIF nexttok <= %82 THEN
      nexttyp := symclass[nexttok - %65]
    ELSE
      nexttyp := %50
    FI
  END gettok

  ! Makes the next token the current one (curid, typ, tok, sflags, tvalhi, slocation; lflags bit 0: a new line before
    it), counts its lines into eols, gives a pending warning (tokwarn) and reads the next token. !
  advance PROCEDURE
  ENTRY
    curid := nextid
    typ := nexttyp
    tok := nexttok
    sflags := nextsflags
    IF lflags AND 2 <> 0 THEN lflags := 1 ELSE lflags := 0 FI
    tvalhi := nextsection
    slocation := nextslocation
    eols := eols + nexteols
    nexteols := 0
    nextid := 0
    IF tokwarn <> 0 THEN
      eolerror(tokwarn)
      tokwarn := 0
    FI
    gettok
    IF nexteols <> 0 THEN lflags := lflags OR 2 FI
  END advance

  ! advance twice, keeping the new-line flag of the first token. !
  labelscan PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    f := lflags AND 1
    advance
    advance
    lflags := lflags OR f
  END labelscan
END scanner

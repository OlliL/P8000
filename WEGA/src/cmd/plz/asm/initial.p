! initial.p: /bin/as 0x9b56..0xa38c (PLZ/SYS), module initial of the overlay of pass 1 (u8as: e.initia (the end of the
  name guessed)): sections and the location counter, initial values of scalars, strings and arrays !

initial MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  getsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  eolerror PROCEDURE (BYTE)
  advance PROCEDURE
  initvar PROCEDURE (WORD)
  haslabels PROCEDURE
  iputbyte PROCEDURE (BYTE)
  iputbyteval PROCEDURE (BYTE BYTE)
  advpc PROCEDURE (WORD)
  outpc PROCEDURE
  flushb PROCEDURE
  iputopr PROCEDURE
  initexpr PROCEDURE RETURNS (BYTE)
  sectab ARRAY [15 SECT]
  tok BYTE
  nexttok BYTE
  emptybrks BYTE
  endopbufptr WORD
  lc WORD
  locflag BYTE
  locmode BYTE
  initmode BYTE
  savesc BYTE
  sc BYTE
  sectdefault BYTE
  stararray BYTE
  opbuffer ARRAY [128 BYTE]
  tokbuf BYTE
  toktext ARRAY [127 BYTE]
  opbufptr PB
  findtype PROCEDURE (WORD) RETURNS (BYTE)

GLOBAL
  ! Empties opbuffer. !
  resetopbuffer PROCEDURE
  ENTRY
    opbufptr := #opbuffer[0]
  END resetopbuffer

  ! lc += n, nothing written. !
  addtolc PROCEDURE (n WORD)
  ENTRY
    lc := lc + n
  END addtolc

  ! Keeps lc in the section (b in absolute, c in relocatable mode). !
  updatemode PROCEDURE
  ENTRY
    IF locmode = 1 THEN
      sectab[sc].b := lc
    ELSE
      sectab[sc].c := lc
    FI
  END updatemode

  ! Leaves the current section (its size, lc, mode kept) and enters section s. !
  intupdatelc PROCEDURE (s BYTE)
  ENTRY
    IF sc <> %FF THEN
      IF locmode = 0 ANDIF sectab[sc].f < lc THEN sectab[sc].f := lc FI
      updatemode
      sectab[sc].d := locmode
    FI
    sc := s
    locmode := sectab[sc].d
    IF locmode = 0 THEN
      lc := sectab[sc].c
    ELSE
      lc := sectab[sc].b
    FI
    locflag := 0
    haslabels
  END intupdatelc

  ! intupdatelc and record %0F with the section, when it changes. !
  updatelc PROCEDURE (s BYTE)
  ENTRY
    IF s <> sc THEN
      intupdatelc(s)
      iputbyteval(%0F, s)
    FI
  END updatelc

  ! The default section of declarations: data (f 1) or code (0); switched to at once under $SDEFAULT. !
  datasect PROCEDURE (f BYTE)
  ENTRY
    IF sectdefault = %FF THEN
      IF f <> 0 THEN updatelc(1) ELSE updatelc(0) FI
    FI
    savesc := f
  END datasect

  ! Makes lc even when the type t needs it: a fill byte (%1D, %20 %FF), or only the counter without
    initialisation. !
  alignto PROCEDURE (t WORD)
  ENTRY
    IF alignpc(lc, t) <> lc THEN
      IF initmode = 1 THEN
        lc += 1
      ELSE
        advpc(1)
        iputbyte(%1D)
        iputbyteval(%20, %FF)
      FI
    FI
  END alignto

  ! One initial value of size bytes (record code %1D byte, %1E word, %1F long and the expression from opbuffer); ? or
    an early ] leave the place uninitialised. !
  initval PROCEDURE (t WORD, size WORD, code BYTE)
  LOCAL
    ok BYTE
  ENTRY
    ok := 1
    IF tok = %96 ORIF emptybrks <> 0 THEN
      alignto(t)
      addtolc(size)
      outpc
      IF emptybrks = 0 THEN advance FI
    ELSE
      IF initmode = 2 THEN ok := initexpr FI
      IF ok = 0 THEN initmode := 1 FI
      IF initmode <> 1 THEN
        alignto(t)
        advpc(size)
        iputbyte(code)
        iputopr
        opbufptr := PB (endopbufptr)
      FI
    FI
  END initval

  ! A BYTE initial value (or only the place). !
  initb PROCEDURE
  ENTRY
    IF initmode <> 1 THEN
      initval(%73, 1, %1D)
      IF initmode <> 1 THEN RETURN FI
    FI
    lc += 1
  END initb

  ! A WORD initial value (or only the place, made even). !
  allocword PROCEDURE
  ENTRY
    IF initmode <> 1 THEN
      initval(%74, 2, %1E)
      IF initmode <> 1 THEN RETURN FI
    FI
    lc := alignpc(lc, %74) + 2
  END allocword

  ! A LONG initial value (or only the place, made even). !
  alloclong PROCEDURE
  ENTRY
    IF initmode <> 1 THEN
      initval(%75, 4, %1F)
      IF initmode <> 1 THEN RETURN FI
    FI
    lc := alignpc(lc, %75) + 4
  END alloclong

  ! The initial values of a record: its fields in order, the end made even. !
  recordinit PROCEDURE (t WORD)
  LOCAL
    m WORD
    p PSYM
    stop WORD
  ENTRY
    p := symaddr(t)
    IF initmode = 1 THEN
      addtolc(p^.vhi)
    ELSE
      m := p^.vlo
      stop := p^.vhi + lc
      DO
        IF m = 0 THEN EXIT FI
        p := symaddr(m)
        m := p^.vlo
        p := symaddr(p^.vhi)
        alignto(p^.vhi)
        initvar(p^.vhi)
      OD
      IF stop <> lc THEN alignto(%74) FI
    FI
  END recordinit

  ! A string initial value (record %41 and the bytes), strings that follow appended; returns the length so far,
    warning %51 when it is longer than max. !
  string PROCEDURE (max WORD, n WORD) RETURNS (r WORD)
  LOCAL
    p PB
    len BYTE
  ENTRY
    r := n
    len := tokbuf
    r += WORD len
    tokbuf := 0
    IF r > max THEN
      r := max
      eolerror(%51)
    FI
    advpc(WORD len)
    iputbyteval(%41, len)
    iputbyte(%20)
    p := #toktext[0]
    DO
      IF len <= 0 THEN EXIT FI
      iputbyte(p^)
      len -= 1
      p := INC p
    OD
    advance
    IF nexttok = %68 THEN r := string(max, r) FI
  END string

  ! One element of a list of an open array: TRUE when it was an initial value. !
  initscalar PROCEDURE (t WORD) RETURNS (ok BYTE)
  LOCAL
    p PSYM
  ENTRY
    ok := TRUE
    IF t
    CASE %73 THEN initval(%73, 1, %1D)
    CASE %74 THEN initval(%74, 2, %1E)
    CASE %75 THEN initval(%75, 4, %1F)
    ELSE
      p := symaddr(t)
      IF p^.kind = %78 THEN
        ok := initscalar(p^.vlo)
      ELSE
        eolerror(%42)
        ok := 0
      FI
    FI
    IF initmode = 1 THEN ok := 0 FI
  END initscalar

  ! A repeated value: record %40 with a count (255 at most), the code and the expression; returns the count left.
    !
  putrep PROCEDURE (n WORD, code BYTE, size WORD) RETURNS (r WORD)
  LOCAL
    RET_BYTE WORD
    tot WORD
  ENTRY
    RET_BYTE := %FF
    IF n < RET_BYTE THEN RET_BYTE := n FI
    tot := RET_BYTE * size
    advpc(size)
    iputbyte(%40)
    iputbyte(BYTE RET_BYTE)
    iputbyte(code)
    flushb
    addtolc(tot - size)
    r := n - RET_BYTE
  END putrep

  ! The initial values of an array: an open array takes its length from them (a string, a list); else no init, a
    string, a list, or one value for all (%40 repeats, between %13 and %12 when more than 255). !
  initarr PROCEDURE (t WORD)
  LOCAL
    n WORD
    esz WORD
    tot WORD
    d WORD
    code BYTE
    p PSYM
  ENTRY
    p := symaddr(t)
    t := p^.vhi
    d := p^.vlo
    p := symaddr(d)
    IF stararray = %FF THEN
      n := 0
      IF initmode
      CASE 4 THEN
        IF findtype(t) <> %73 THEN
          eolerror(%8D)
        ELSE
          n := string(%FFFF, 0)
        FI
        p := symaddr(d)
        p^.vhi := n
        advance
      CASE 3 THEN eolerror(%3F)
      CASE 2 THEN
        n := 0
        DO
          IF initscalar(t) = 0 THEN EXIT FI
          n += 1
        OD
        p := symaddr(d)
        p^.vhi := n
      ELSE
      FI
    ELSE
      n := p^.vhi
      esz := getsize(t, 0)
      tot := esz * n
      IF initmode
      CASE 1 THEN addtolc(tot)
      CASE 4 THEN
        IF tot <> n THEN
          eolerror(%8D)
        ELSE
          addtolc(n - string(n, 0))
        FI
        advance
      CASE 2 THEN
        DO
          IF n <= 0 THEN EXIT FI
          initvar(t)
          n -= 1
        OD
      CASE 3 THEN
        IF t
        CASE %73 THEN code := %1D
        CASE %74 THEN code := %1E
        CASE %75 THEN code := %1F
        ELSE
          code := 0
        FI
        IF code = 0 ORIF n < 3 THEN
          DO
            IF n <= 0 THEN EXIT FI
            initvar(t)
            n -= 1
          OD
        ELSE
          alignto(t)
          n := putrep(n, code, esz)
          IF n <> 0 THEN
            iputbyte(%13)
            DO
              n := putrep(n, code, esz)
              IF n = 0 THEN EXIT FI
            OD
            iputbyte(%12)
          FI
          opbufptr := PB (endopbufptr)
        FI
      FI
    FI
  END initarr
END initial

! inits.p: /bin/as 0x98b4..0x9f5a (PLZ/SYS), the thirteenth module of the overlay of pass 1, with its selects
  0x62b4..0x6306: types (typespec, typedecls, findtype), the location counter and the sections (addtolc, updatemode,
  intupdatelc, updatelc, datasect, alignto) and the initial values of scalars and records (initval, initb, allocword, alloclong,
  recordinit). Its end is where the calls of eolerror and error change from WORD to BYTE arguments. Names are ours (3.1b), the data: DATA.md. !

inits MODULE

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
  newsymbol PROCEDURE RETURNS (WORD)
  getsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (WORD)
  eolerror PROCEDURE (WORD)
  advance PROCEDURE
  arraytype PROCEDURE (WORD)
  recordec PROCEDURE (WORD)
  initvar PROCEDURE (WORD)
  setlab PROCEDURE
  haslabels PROCEDURE
  iscond PROCEDURE RETURNS (BYTE)
  directive PROCEDURE
  iputbyte PROCEDURE (BYTE)
  iputbyteval PROCEDURE (BYTE BYTE)
  advpc PROCEDURE (WORD)
  outpc PROCEDURE
  flushb PROCEDURE
  iputopr PROCEDURE
  iputeols PROCEDURE
  initexpr PROCEDURE RETURNS (BYTE)
  sectab ARRAY [15 SECT]
  symptr PSYM
  typ BYTE
  tok BYTE
  slocation WORD
  nexttok BYTE
  curid WORD
  emptybrks BYTE
  endopbufptr WORD
  lc WORD
  locflag BYTE
  locmode BYTE
  initmode BYTE
  nostars BYTE
  savesc BYTE
  sc BYTE
  sectdefault BYTE
  stararray BYTE
  opbuffer ARRAY [128 BYTE]
  tokbuf BYTE
  toktext ARRAY [127 BYTE]
  opbufptr PB

GLOBAL

  ! The kind of the type t (%73 BYTE, %74 WORD, %75 LONG; type names followed). !
  findtype PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind <> %78 THEN k := p^.kind ELSE k := findtype(p^.vlo) FI
    FI
  END findtype

  ! The scalar kind under the type t: an array its element type, a record %73, %77 kept; error %FF for anything
    else. !
  findbasetype PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind
      CASE %78 THEN k := findbasetype(p^.vlo)
      CASE %77 THEN k := %77
      CASE %7E THEN k := %73
      CASE %76 THEN k := findbasetype(p^.vhi)
      ELSE
        error(%FF)
      FI
    FI
  END findbasetype

  ! A type: BYTE (%73), WORD (%74), LONG (%75), ARRAY, RECORD, a type name; warning %3C for anything else. !
  typespec PROCEDURE RETURNS (t WORD)
  LOCAL
    n WORD
  ENTRY
    t := %73
    IF typ
    CASE %50 THEN
      IF tok
      CASE %AC THEN t := %73
      CASE %B3 THEN t := %74
      CASE %D5 THEN t := %75
      CASE %B4 THEN
        n := newsymbol
        t := n
        arraytype(n)
      CASE %BA THEN
        n := newsymbol
        t := n
        recordec(n)
      ELSE
        eolerror(%3C)
      FI
    CASE %53 THEN
      IF tok
      CASE %78 THEN t := curid
      ELSE
      FI
    ELSE
      eolerror(%3C)
    FI
  END typespec

  ! TYPE: name type .. (kind %78: vhi the size, vlo the type). !
  typedecls PROCEDURE
  LOCAL
    et WORD
    sz WORD
    n WORD
  ENTRY
    nostars := TRUE
    DO
      IF typ <> %54 THEN
        IF tok = %53 ANDIF iscond = 0 THEN
          directive
          REPEAT
        FI
        IF tok = %97 THEN
          eolerror(%52)
          advance
        FI
        nostars := 0
        EXIT
      FI
      n := curid
      advance
      et := typespec
      sz := getsize(et, 0)
      symptr := symaddr(n)
      symptr^.kind := %78
      symptr^.attr := 4
      symptr^.vhi := sz
      symptr^.vlo := et
      advance
    OD
  END typedecls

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
END inits

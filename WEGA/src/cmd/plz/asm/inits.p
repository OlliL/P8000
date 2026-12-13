! inits.p: /bin/as 0x98b4..0x9f5a (PLZ/SYS), the thirteenth module of the overlay of pass 1, with its selects
  0x62b4..0x6306: types (typespec, typedecls, basekind), the location counter and the sections (addpc, savepc,
  setsect, switchto, datasect, alignto) and the initial values of scalars and records (initval, initb, initw, initl,
  initrec). Its end is where the calls of warn and error change from WORD to BYTE arguments. Names are guesses;
  names of variables of other modules are placeholders (xADDR). !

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
  newsym PROCEDURE RETURNS (WORD)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (WORD)
  warn PROCEDURE (WORD)
  advance PROCEDURE
  arraytype PROCEDURE (WORD)
  rectype PROCEDURE (WORD)
  initvar PROCEDURE (WORD)
  setlab PROCEDURE
  haslabels PROCEDURE
  iscond PROCEDURE RETURNS (BYTE)
  directive PROCEDURE
  outb PROCEDURE (BYTE)
  out2 PROCEDURE (BYTE BYTE)
  advpc PROCEDURE (WORD)
  outpc PROCEDURE
  flushb PROCEDURE
  flush PROCEDURE
  lines PROCEDURE
  expr0 PROCEDURE RETURNS (BYTE)
  sects ARRAY [15 SECT]
  symp PSYM
  tcls BYTE
  tkind BYTE
  tval WORD
  nkind BYTE
  tsym WORD
  x5a2e BYTE
  exprend WORD
  curpc WORD
  pcsent BYTE
  absmode BYTE
  x5a58 BYTE
  x5a65 BYTE
  x5a73 BYTE
  cursect BYTE
  x5a78 BYTE
  x5a7b BYTE
  ibuf ARRAY [128 BYTE]
  toklen BYTE
  toktext ARRAY [127 BYTE]
  ibufp PB

GLOBAL
  basekind PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind <> %78 THEN k := p^.kind ELSE k := basekind(p^.vlo) FI
    FI
  END basekind

  basetype2 PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind
      CASE %78 THEN k := basetype2(p^.vlo)
      CASE %77 THEN k := %77
      CASE %7E THEN k := %73
      CASE %76 THEN k := basetype2(p^.vhi)
      ELSE
        error(%FF)
      FI
    FI
  END basetype2

  typespec PROCEDURE RETURNS (t WORD)
  LOCAL
    n WORD
  ENTRY
    t := %73
    IF tcls
    CASE %50 THEN
      IF tkind
      CASE %AC THEN t := %73
      CASE %B3 THEN t := %74
      CASE %D5 THEN t := %75
      CASE %B4 THEN
        n := newsym
        t := n
        arraytype(n)
      CASE %BA THEN
        n := newsym
        t := n
        rectype(n)
      ELSE
        warn(%3C)
      FI
    CASE %53 THEN
      IF tkind
      CASE %78 THEN t := tsym
      ELSE
      FI
    ELSE
      warn(%3C)
    FI
  END typespec

  typedecls PROCEDURE
  LOCAL
    et WORD
    sz WORD
    n WORD
  ENTRY
    x5a65 := TRUE
    DO
      IF tcls <> %54 THEN
        IF tkind = %53 ANDIF iscond = 0 THEN
          directive
          REPEAT
        FI
        IF tkind = %97 THEN
          warn(%52)
          advance
        FI
        x5a65 := 0
        EXIT
      FI
      n := tsym
      advance
      et := typespec
      sz := tsize(et, 0)
      symp := symaddr(n)
      symp^.kind := %78
      symp^.attr := 4
      symp^.vhi := sz
      symp^.vlo := et
      advance
    OD
  END typedecls

  resetbuf PROCEDURE
  ENTRY
    ibufp := #ibuf[0]
  END resetbuf

  addpc PROCEDURE (n WORD)
  ENTRY
    curpc := curpc + n
  END addpc

  savepc PROCEDURE
  ENTRY
    IF absmode = 1 THEN
      sects[cursect].b := curpc
    ELSE
      sects[cursect].c := curpc
    FI
  END savepc

  setsect PROCEDURE (s BYTE)
  ENTRY
    IF cursect <> %FF THEN
      IF absmode = 0 ANDIF sects[cursect].f < curpc THEN sects[cursect].f := curpc FI
      savepc
      sects[cursect].d := absmode
    FI
    cursect := s
    absmode := sects[cursect].d
    IF absmode = 0 THEN
      curpc := sects[cursect].c
    ELSE
      curpc := sects[cursect].b
    FI
    pcsent := 0
    haslabels
  END setsect

  switchto PROCEDURE (s BYTE)
  ENTRY
    IF s <> cursect THEN
      setsect(s)
      out2(%0F, s)
    FI
  END switchto

  datasect PROCEDURE (f BYTE)
  ENTRY
    IF x5a78 = %FF THEN
      IF f <> 0 THEN switchto(1) ELSE switchto(0) FI
    FI
    x5a73 := f
  END datasect

  alignto PROCEDURE (t WORD)
  ENTRY
    IF alignpc(curpc, t) <> curpc THEN
      IF x5a58 = 1 THEN
        curpc += 1
      ELSE
        advpc(1)
        outb(%1D)
        out2(%20, %FF)
      FI
    FI
  END alignto

  initval PROCEDURE (t WORD, size WORD, code BYTE)
  LOCAL
    ok BYTE
  ENTRY
    ok := 1
    IF tkind = %96 ORIF x5a2e <> 0 THEN
      alignto(t)
      addpc(size)
      outpc
      IF x5a2e = 0 THEN advance FI
    ELSE
      IF x5a58 = 2 THEN ok := expr0 FI
      IF ok = 0 THEN x5a58 := 1 FI
      IF x5a58 <> 1 THEN
        alignto(t)
        advpc(size)
        outb(code)
        flush
        ibufp := PB (exprend)
      FI
    FI
  END initval

  initb PROCEDURE
  ENTRY
    IF x5a58 <> 1 THEN
      initval(%73, 1, %1D)
      IF x5a58 <> 1 THEN RETURN FI
    FI
    curpc += 1
  END initb

  initw PROCEDURE
  ENTRY
    IF x5a58 <> 1 THEN
      initval(%74, 2, %1E)
      IF x5a58 <> 1 THEN RETURN FI
    FI
    curpc := alignpc(curpc, %74) + 2
  END initw

  initl PROCEDURE
  ENTRY
    IF x5a58 <> 1 THEN
      initval(%75, 4, %1F)
      IF x5a58 <> 1 THEN RETURN FI
    FI
    curpc := alignpc(curpc, %75) + 4
  END initl

  initrec PROCEDURE (t WORD)
  LOCAL
    m WORD
    p PSYM
    stop WORD
  ENTRY
    p := symaddr(t)
    IF x5a58 = 1 THEN
      addpc(p^.vhi)
    ELSE
      m := p^.vlo
      stop := p^.vhi + curpc
      DO
        IF m = 0 THEN EXIT FI
        p := symaddr(m)
        m := p^.vlo
        p := symaddr(p^.vhi)
        alignto(p^.vhi)
        initvar(p^.vhi)
      OD
      IF stop <> curpc THEN alignto(%74) FI
    FI
  END initrec
END inits

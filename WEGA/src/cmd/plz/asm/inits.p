! inits.p: /bin/as 0x98b4..0x9f5a (PLZ/SYS), the thirteenth module of the overlay of pass 1, with its selects
  0x62b4..0x6306: types (typespec, typedecls, basekind), the location counter and the sections (addpc, savepc,
  setsect, switchto, datasect, alignto) and the initial values of scalars and records (initval, initb, initw, initl,
  initrec). Its end is where the calls of warn and error change from WORD to BYTE arguments. Names are ours (3.1b), the data: DATA.md. !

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
  initend BYTE
  exprend WORD
  curpc WORD
  pcsent BYTE
  absmode BYTE
  initmode BYTE
  nostar BYTE
  sdefsect BYTE
  cursect BYTE
  insdef BYTE
  openarr BYTE
  ibuf ARRAY [128 BYTE]
  toklen BYTE
  toktext ARRAY [127 BYTE]
  ibufp PB

GLOBAL

  ! The kind of the type t (%73 BYTE, %74 WORD, %75 LONG; type names followed). !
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

  ! The scalar kind under the type t: an array its element type, a record %73, %77 kept; error %FF for anything
    else. !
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

  ! A type: BYTE (%73), WORD (%74), LONG (%75), ARRAY, RECORD, a type name; warning %3C for anything else. !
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

  ! TYPE: name type .. (kind %78: vhi the size, vlo the type). !
  typedecls PROCEDURE
  LOCAL
    et WORD
    sz WORD
    n WORD
  ENTRY
    nostar := TRUE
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
        nostar := 0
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

  ! Empties ibuf. !
  resetbuf PROCEDURE
  ENTRY
    ibufp := #ibuf[0]
  END resetbuf

  ! curpc += n, nothing written. !
  addpc PROCEDURE (n WORD)
  ENTRY
    curpc := curpc + n
  END addpc

  ! Keeps curpc in the section (b in absolute, c in relocatable mode). !
  savepc PROCEDURE
  ENTRY
    IF absmode = 1 THEN
      sects[cursect].b := curpc
    ELSE
      sects[cursect].c := curpc
    FI
  END savepc

  ! Leaves the current section (its size, curpc, mode kept) and enters section s. !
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

  ! setsect and record %0F with the section, when it changes. !
  switchto PROCEDURE (s BYTE)
  ENTRY
    IF s <> cursect THEN
      setsect(s)
      out2(%0F, s)
    FI
  END switchto

  ! The default section of declarations: data (f 1) or code (0); switched to at once under $SDEFAULT. !
  datasect PROCEDURE (f BYTE)
  ENTRY
    IF insdef = %FF THEN
      IF f <> 0 THEN switchto(1) ELSE switchto(0) FI
    FI
    sdefsect := f
  END datasect

  ! Makes curpc even when the type t needs it: a fill byte (%1D, %20 %FF), or only the counter without
    initialisation. !
  alignto PROCEDURE (t WORD)
  ENTRY
    IF alignpc(curpc, t) <> curpc THEN
      IF initmode = 1 THEN
        curpc += 1
      ELSE
        advpc(1)
        outb(%1D)
        out2(%20, %FF)
      FI
    FI
  END alignto

  ! One initial value of size bytes (record code %1D byte, %1E word, %1F long and the expression from ibuf); ? or
    an early ] leave the place uninitialised. !
  initval PROCEDURE (t WORD, size WORD, code BYTE)
  LOCAL
    ok BYTE
  ENTRY
    ok := 1
    IF tkind = %96 ORIF initend <> 0 THEN
      alignto(t)
      addpc(size)
      outpc
      IF initend = 0 THEN advance FI
    ELSE
      IF initmode = 2 THEN ok := expr0 FI
      IF ok = 0 THEN initmode := 1 FI
      IF initmode <> 1 THEN
        alignto(t)
        advpc(size)
        outb(code)
        flush
        ibufp := PB (exprend)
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
    curpc += 1
  END initb

  ! A WORD initial value (or only the place, made even). !
  initw PROCEDURE
  ENTRY
    IF initmode <> 1 THEN
      initval(%74, 2, %1E)
      IF initmode <> 1 THEN RETURN FI
    FI
    curpc := alignpc(curpc, %74) + 2
  END initw

  ! A LONG initial value (or only the place, made even). !
  initl PROCEDURE
  ENTRY
    IF initmode <> 1 THEN
      initval(%75, 4, %1F)
      IF initmode <> 1 THEN RETURN FI
    FI
    curpc := alignpc(curpc, %75) + 4
  END initl

  ! The initial values of a record: its fields in order, the end made even. !
  initrec PROCEDURE (t WORD)
  LOCAL
    m WORD
    p PSYM
    stop WORD
  ENTRY
    p := symaddr(t)
    IF initmode = 1 THEN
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

! inits.p: /bin/as 0x98b4..0x9f5a (PLZ/SYS), the thirteenth module of the overlay of pass 1, with its selects
  0x62b4..0x6306: types (typespec, typedecls, basekind), the location counter and the sections (addpc, savepc,
  setsect, switchto, datasect, align) and the initial values of scalars and records (initval, initb, initw, initl,
  initrec). Its end is where the calls of warn and error change from WORD to BYTE arguments. Names are guesses;
  names of variables of other modules are placeholders (xADDR), so are the procedures (pADDR). !

inits MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  newsym PROCEDURE RETURNS (WORD)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  p312a PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (WORD)
  warn PROCEDURE (WORD)
  advance PROCEDURE
  arraytype PROCEDURE (WORD)
  rectype PROCEDURE (WORD)
  init PROCEDURE (WORD)
  setlab PROCEDURE
  haslabels PROCEDURE
  pa44a PROCEDURE RETURNS (BYTE)
  pab86 PROCEDURE
  outb PROCEDURE (BYTE)
  out2 PROCEDURE (BYTE BYTE)
  advpc PROCEDURE (WORD)
  outpc PROCEDURE
  flushb PROCEDURE
  flush PROCEDURE
  lines PROCEDURE
  expr0 PROCEDURE RETURNS (BYTE)
  sects ARRAY [15 SECT]
  x58f4 PSYM
  x5a07 BYTE
  x5a08 BYTE
  x5a0e WORD
  x5a11 BYTE
  x5a22 WORD
  x5a2e BYTE
  x5a34 WORD
  x5a4c WORD
  x5a51 BYTE
  x5a52 BYTE
  x5a58 BYTE
  x5a65 BYTE
  x5a73 BYTE
  x5a74 BYTE
  x5a78 BYTE
  x5a7b BYTE
  buf1 ARRAY [128 BYTE]
  x5b12 BYTE
  buf3 ARRAY [127 BYTE]
  x5b96 PB

GLOBAL
  basekind PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind <> %78 THEN k := p^.kind ELSE k := basekind(p^.f4) FI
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
      CASE %78 THEN k := basetype2(p^.f4)
      CASE %77 THEN k := %77
      CASE %7E THEN k := %73
      CASE %76 THEN k := basetype2(p^.f2)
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
    IF x5a07
    CASE %50 THEN
      IF x5a08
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
      IF x5a08
      CASE %78 THEN t := x5a22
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
      IF x5a07 <> %54 THEN
        IF x5a08 = %53 ANDIF pa44a = 0 THEN
          pab86
          REPEAT
        FI
        IF x5a08 = %97 THEN
          warn(%52)
          advance
        FI
        x5a65 := 0
        EXIT
      FI
      n := x5a22
      advance
      et := typespec
      sz := tsize(et, 0)
      x58f4 := symaddr(n)
      x58f4^.kind := %78
      x58f4^.f1 := 4
      x58f4^.f2 := sz
      x58f4^.f4 := et
      advance
    OD
  END typedecls

  resetbuf PROCEDURE
  ENTRY
    x5b96 := #buf1[0]
  END resetbuf

  addpc PROCEDURE (n WORD)
  ENTRY
    x5a4c := x5a4c + n
  END addpc

  savepc PROCEDURE
  ENTRY
    IF x5a52 = 1 THEN
      sects[x5a74].b := x5a4c
    ELSE
      sects[x5a74].c := x5a4c
    FI
  END savepc

  setsect PROCEDURE (s BYTE)
  ENTRY
    IF x5a74 <> %FF THEN
      IF x5a52 = 0 ANDIF sects[x5a74].f < x5a4c THEN sects[x5a74].f := x5a4c FI
      savepc
      sects[x5a74].d := x5a52
    FI
    x5a74 := s
    x5a52 := sects[x5a74].d
    IF x5a52 = 0 THEN
      x5a4c := sects[x5a74].c
    ELSE
      x5a4c := sects[x5a74].b
    FI
    x5a51 := 0
    haslabels
  END setsect

  switchto PROCEDURE (s BYTE)
  ENTRY
    IF s <> x5a74 THEN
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

  align PROCEDURE (t WORD)
  ENTRY
    IF p312a(x5a4c, t) <> x5a4c THEN
      IF x5a58 = 1 THEN
        x5a4c += 1
      ELSE
        advpc(1)
        outb(%1D)
        out2(%20, %FF)
      FI
    FI
  END align

  initval PROCEDURE (t WORD, size WORD, code BYTE)
  LOCAL
    ok BYTE
  ENTRY
    ok := 1
    IF x5a08 = %96 ORIF x5a2e <> 0 THEN
      align(t)
      addpc(size)
      outpc
      IF x5a2e = 0 THEN advance FI
    ELSE
      IF x5a58 = 2 THEN ok := expr0 FI
      IF ok = 0 THEN x5a58 := 1 FI
      IF x5a58 <> 1 THEN
        align(t)
        advpc(size)
        outb(code)
        flush
        x5b96 := PB (x5a34)
      FI
    FI
  END initval

  initb PROCEDURE
  ENTRY
    IF x5a58 <> 1 THEN
      initval(%73, 1, %1D)
      IF x5a58 <> 1 THEN RETURN FI
    FI
    x5a4c += 1
  END initb

  initw PROCEDURE
  ENTRY
    IF x5a58 <> 1 THEN
      initval(%74, 2, %1E)
      IF x5a58 <> 1 THEN RETURN FI
    FI
    x5a4c := p312a(x5a4c, %74) + 2
  END initw

  initl PROCEDURE
  ENTRY
    IF x5a58 <> 1 THEN
      initval(%75, 4, %1F)
      IF x5a58 <> 1 THEN RETURN FI
    FI
    x5a4c := p312a(x5a4c, %75) + 4
  END initl

  initrec PROCEDURE (t WORD)
  LOCAL
    m WORD
    p PSYM
    stop WORD
  ENTRY
    p := symaddr(t)
    IF x5a58 = 1 THEN
      addpc(p^.f2)
    ELSE
      m := p^.f4
      stop := p^.f2 + x5a4c
      DO
        IF m = 0 THEN EXIT FI
        p := symaddr(m)
        m := p^.f4
        p := symaddr(p^.f2)
        align(p^.f2)
        init(p^.f2)
      OD
      IF stop <> x5a4c THEN align(%74) FI
    FI
  END initrec
END inits

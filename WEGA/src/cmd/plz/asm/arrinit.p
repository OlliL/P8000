! arrinit.p: /bin/as 0x9f5a..0xa44a (PLZ/SYS), the fourteenth module of the overlay of pass 1, with its selects
  0x6306..0x6352: the initial values of strings and arrays (string, initscalar, fillrep: repeated values, initarr) and
  the data statements (datastmt). Names are ours (3.1b), the data: DATA.md. !

arrinit MODULE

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
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  basekind PROCEDURE (WORD) RETURNS (BYTE)
  initval PROCEDURE (WORD WORD BYTE)
  alignto PROCEDURE (WORD)
  addpc PROCEDURE (WORD)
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

  ! A string initial value (record %41 and the bytes), strings that follow appended; returns the length so far,
    warning %51 when it is longer than max. !
  string PROCEDURE (max WORD, n WORD) RETURNS (r WORD)
  LOCAL
    p PB
    len BYTE
  ENTRY
    r := n
    len := toklen
    r += WORD len
    toklen := 0
    IF r > max THEN
      r := max
      warn(%51)
    FI
    advpc(WORD len)
    out2(%41, len)
    outb(%20)
    p := #toktext[0]
    DO
      IF len <= 0 THEN EXIT FI
      outb(p^)
      len -= 1
      p := INC p
    OD
    advance
    IF nkind = %68 THEN r := string(max, r) FI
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
        warn(%42)
        ok := 0
      FI
    FI
    IF initmode = 1 THEN ok := 0 FI
  END initscalar

  ! A repeated value: record %40 with a count (255 at most), the code and the expression; returns the count left.
    !
  fillrep PROCEDURE (n WORD, code BYTE, size WORD) RETURNS (r WORD)
  LOCAL
    cnt WORD
    tot WORD
  ENTRY
    cnt := %FF
    IF n < cnt THEN cnt := n FI
    tot := cnt * size
    advpc(size)
    outb(%40)
    outb(BYTE cnt)
    outb(code)
    flushb
    addpc(tot - size)
    r := n - cnt
  END fillrep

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
    IF openarr = %FF THEN
      n := 0
      IF initmode
      CASE 4 THEN
        IF basekind(t) <> %73 THEN
          warn(%8D)
        ELSE
          n := string(%FFFF, 0)
        FI
        p := symaddr(d)
        p^.vhi := n
        advance
      CASE 3 THEN warn(%3F)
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
      esz := tsize(t, 0)
      tot := esz * n
      IF initmode
      CASE 1 THEN addpc(tot)
      CASE 4 THEN
        IF tot <> n THEN
          warn(%8D)
        ELSE
          addpc(n - string(n, 0))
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
          n := fillrep(n, code, esz)
          IF n <> 0 THEN
            outb(%13)
            DO
              n := fillrep(n, code, esz)
              IF n = 0 THEN EXIT FI
            OD
            outb(%12)
          FI
          ibufp := PB (exprend)
        FI
      FI
    FI
  END initarr

  ! A data line: BVAL, WVAL, LVAL (%CC %D6 %D7) and an expression, at the even address for words and longs. !
  datastmt PROCEDURE
  ENTRY
    lines
    IF tval
    CASE %CC THEN
      outpc
      advpc(1)
      outb(%1D)
    CASE %D6 THEN
      curpc := alignpc(curpc, %74)
      setlab
      outpc
      advpc(2)
      outb(%1E)
    CASE %D7 THEN
      curpc := alignpc(curpc, %75)
      setlab
      outpc
      advpc(4)
      outb(%1F)
    ELSE
      warn(%E5)
      RETURN
    FI
    advance
    IF expr0 <> 1 THEN error(%70) ELSE flush FI
  END datastmt
END arrinit

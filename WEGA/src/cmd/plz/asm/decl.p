! decl.p: /bin/as 0x83c6..0x89cc (PLZ/SYS), the eleventh module of the overlay of pass 1, with its data
  0x6168..0x6240: the declarations: lists of names (names), the names a local block hides (hidden, deref and the
  records recs of the names to restore), the free symbols (getsym, freesym), the constants (consts). Its end is a
  guess. Names are ours (3.1b), the data: DATA.md. !

decl MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  PREC ^REC
  REC RECORD [a WORD b WORD c PREC]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  newsym PROCEDURE RETURNS (WORD)
  lookup PROCEDURE (PB) RETURNS (WORD)
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  advance PROCEDURE
  lines PROCEDURE
  skip1 PROCEDURE
  evalbuf PROCEDURE (PLW) RETURNS (BYTE)
  iscond PROCEDURE RETURNS (BYTE)
  directive PROCEDURE
  symp PSYM
  tcls BYTE
  tkind BYTE
  tattr BYTE
  tvalhi WORD
  tval WORD
  tsym WORD
  inlocal BYTE

GLOBAL
  newnames BYTE
  nrecs BYTE
  recs ARRAY [20 REC]
  lastrec PREC := #recs[0]
  freesyms WORD

GLOBAL

  ! A record of recs for an external name declared again (20 at most); NIL when they are used up. !
  newrec PROCEDURE RETURNS (p PREC)
  ENTRY
    p := NIL
    IF nrecs <= %13 THEN
      p := #recs[nrecs]
      nrecs += 1
    FI
  END newrec

  ! Makes the symbol n undefined (kind %79). !
  clrsym PROCEDURE (n WORD)
  ENTRY
    symp := symaddr(n)
    symp^.kind := %79
    symp^.vlo := 0
    symp^.attr := 0
    symp^.vhi := 0
  END clrsym

  ! A symbol without name: from the free list (freesyms) or new. !
  getsym PROCEDURE RETURNS (n WORD)
  ENTRY
    IF freesyms <> 0 THEN
      n := freesyms
      freesyms := symaddr(n)^.vlo
    ELSE
      n := newsym
    FI
    clrsym(n)
  END getsym

  ! Puts the symbol n on the free list. !
  freesym PROCEDURE (n WORD)
  ENTRY
    symaddr(n)^.vlo := freesyms
    freesyms := n
  END freesym

  ! The attr of n when it is defined (a label, an alias, a constant, an undefined name only with attr 4), else 0.
    !
  flagsof PROCEDURE (n WORD) RETURNS (f BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(n)
    f := 0
    IF p^.kind
    CASE %6C %6B %79 %66 THEN
      IF p^.attr AND 4 <> 0 THEN
      ELSE
        RETURN
      FI
    FI
    f := p^.attr
  END flagsof

  ! Whether n is defined already (warning %63). !
  isdef PROCEDURE (n WORD) RETURNS (r BYTE)
  ENTRY
    IF flagsof(n) <> 0 THEN
      warn(%63)
      r := TRUE
    ELSE
      r := 0
    FI
  END isdef

  ! The symbol a declaration of n in the scope m (%10 GLOBAL, 8 EXTERNAL, %80 INTERNAL) takes: aliases followed; a
    name defined before gets a fresh symbol (warning %63), except an external declared again, whose old size is
    kept in recs. !
  deref PROCEDURE (n WORD, m BYTE) RETURNS (r WORD)
  LOCAL
    f BYTE
  ENTRY
    r := n
    symp := symaddr(n)
    DO
      IF symp^.kind
      CASE %71 %6F %6E THEN
        n := symp^.vlo
        symp := symaddr(n)
      ELSE
        EXIT
      FI
    OD
    f := flagsof(n)
    IF f <> 0 THEN
      IF m = 8 ANDIF f AND 8 = 0 THEN
        r := getsym
        RETURN
      FI
      IF m
      CASE %10 %80 %08 THEN
        symp := symaddr(n)
        IF symp^.attr AND 8 <> 0 THEN
          lastrec^.c := newrec
          IF lastrec^.c = NIL THEN
            error(%F2)
          ELSE
            lastrec := lastrec^.c
            lastrec^.a := r
            lastrec^.b := symp^.vlo
            lastrec^.c := NIL
          FI
          clrsym(r)
          RETURN
        FI
      FI
      warn(%63)
      r := getsym
    FI
  END deref

  ! Inside LOCAL: a name declared outside is hidden (attr %40) and the token becomes a new symbol of that name. !
  hidden PROCEDURE
  ENTRY
    IF inlocal <> 0 THEN
      symp := symaddr(tsym)
      IF symp^.kind
      CASE %6B %6F %71 %6E THEN
        symp^.attr := symp^.attr OR %40
        tsym := lookup(#symp^.len)
        symp := symaddr(tsym)
        tkind := %79
        tcls := %54
        tattr := symp^.attr
        tvalhi := symp^.vhi
        tval := symp^.vlo
      FI
    FI
  END hidden

  ! A list of names to declare (scope m): each is dereferenced and marked; returns the list, linked by vlo in the
    source order (newnames set). Error %64 for a number or string. !
  names PROCEDURE (m BYTE) RETURNS (r WORD)
  LOCAL
    list WORD
    t WORD
  ENTRY
    list := 0
    DO
      IF inlocal <> 0 THEN hidden FI
      IF tcls
      CASE %54 %52 %51 THEN
        IF tkind = %67 ORIF tkind = %68 THEN
          error(%64)
          EXIT
        FI
        tsym := deref(tsym, m)
      ELSE
        EXIT
      FI
      symp := symaddr(tsym)
      IF symp = NIL THEN
        error(%64)
        EXIT
      FI
      symp^.vlo := list
      symp^.attr := symp^.attr OR 4
      list := tsym
      advance
    OD
    r := 0
    newnames := TRUE
    DO
      IF list = 0 THEN EXIT FI
      symp := symaddr(list)
      t := list
      list := symp^.vlo
      symp^.vlo := r
      symp^.attr := symp^.attr XOR 4
      r := t
    OD
  END names

  ! CONSTANT: name := expression (or a keyword, a register: the name takes its kind and value); error %2C without
    :=, %70 when the value is no constant. !
  consts PROCEDURE
  LOCAL
    n WORD
    ok BYTE
    v LW
  ENTRY
    DO
      lines
      IF tcls = %50 THEN
        IF tkind <> %53 ORIF iscond <> 0 THEN EXIT FI
        directive
      ELSE
        IF isdef(tsym) <> 0 THEN
          skip1
          EXIT
        FI
        n := tsym
        advance
        IF tkind <> %97 THEN
          error(%2C)
          EXIT
        FI
        advance
        IF tcls = %50 THEN
          IF tkind
          CASE %89 %85 %86 %AA %CA %94 THEN
          ELSE
            symp := symaddr(n)
            symp^.kind := tkind
            symp^.attr := tattr
            symp^.vhi := tvalhi
            symp^.vlo := tval
            advance
            REPEAT
          FI
        FI
        symp := symaddr(n)
        symp^.kind := %66
        symp^.attr := 4
        ok := evalbuf(#v)
        symp := symaddr(n)
        IF ok = 1 THEN
          symp^.vhi := v[0]
          symp^.vlo := v[1]
        ELSE
          symp^.attr := 0
          error(%70)
        FI
      FI
    OD
  END consts
END decl

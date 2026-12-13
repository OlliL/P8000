! decl.p: /bin/as 0x83c6..0x89cc (PLZ/SYS), the eleventh module of the overlay of pass 1, with its data
  0x6168..0x6240: the declarations: lists of names (names), the names a local block hides (addlocal, mchecksame and the
  records recs of the names to restore), the free symbols (getsym, freesym), the constants (constdec). Its end is a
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
  newsymbol PROCEDURE RETURNS (WORD)
  addsymbol PROCEDURE (PB) RETURNS (WORD)
  error PROCEDURE (BYTE)
  eolerror PROCEDURE (BYTE)
  advance PROCEDURE
  iputeols PROCEDURE
  skip1 PROCEDURE
  constexpr PROCEDURE (PLW) RETURNS (BYTE)
  iscond PROCEDURE RETURNS (BYTE)
  directive PROCEDURE
  symptr PSYM
  typ BYTE
  tok BYTE
  sflags BYTE
  tvalhi WORD
  slocation WORD
  curid WORD
  localdecl BYTE

GLOBAL
  newnames BYTE
  nrecs BYTE
  recs ARRAY [20 REC]
  lastrec PREC := #recs[0]
  freesyms WORD

GLOBAL

  ! A record of recs for an external name declared again (20 at most); NIL when they are used up. !
  nextcomrec PROCEDURE RETURNS (p PREC)
  ENTRY
    p := NIL
    IF nrecs <= %13 THEN
      p := #recs[nrecs]
      nrecs += 1
    FI
  END nextcomrec

  ! Makes the symbol n undefined (kind %79). !
  clrsym PROCEDURE (n WORD)
  ENTRY
    symptr := symaddr(n)
    symptr^.kind := %79
    symptr^.vlo := 0
    symptr^.attr := 0
    symptr^.vhi := 0
  END clrsym

  ! A symbol without name: from the free list (freesyms) or new. !
  getsym PROCEDURE RETURNS (n WORD)
  ENTRY
    IF freesyms <> 0 THEN
      n := freesyms
      freesyms := symaddr(n)^.vlo
    ELSE
      n := newsymbol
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
      eolerror(%63)
      r := TRUE
    ELSE
      r := 0
    FI
  END isdef

  ! The symbol a declaration of n in the sflag m (%10 GLOBAL, 8 EXTERNAL, %80 INTERNAL) takes: aliases followed; a
    name defined before gets a fresh symbol (warning %63), except an external declared again, whose old size is
    kept in recs. !
  mchecksame PROCEDURE (n WORD, m BYTE) RETURNS (r WORD)
  LOCAL
    f BYTE
  ENTRY
    r := n
    symptr := symaddr(n)
    DO
      IF symptr^.kind
      CASE %71 %6F %6E THEN
        n := symptr^.vlo
        symptr := symaddr(n)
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
        symptr := symaddr(n)
        IF symptr^.attr AND 8 <> 0 THEN
          lastrec^.c := nextcomrec
          IF lastrec^.c = NIL THEN
            error(%F2)
          ELSE
            lastrec := lastrec^.c
            lastrec^.a := r
            lastrec^.b := symptr^.vlo
            lastrec^.c := NIL
          FI
          clrsym(r)
          RETURN
        FI
      FI
      eolerror(%63)
      r := getsym
    FI
  END mchecksame

  ! Inside LOCAL: a name declared outside is addlocal (attr %40) and the token becomes a new symbol of that name. !
  addlocal PROCEDURE
  ENTRY
    IF localdecl <> 0 THEN
      symptr := symaddr(curid)
      IF symptr^.kind
      CASE %6B %6F %71 %6E THEN
        symptr^.attr := symptr^.attr OR %40
        curid := addsymbol(#symptr^.len)
        symptr := symaddr(curid)
        tok := %79
        typ := %54
        sflags := symptr^.attr
        tvalhi := symptr^.vhi
        slocation := symptr^.vlo
      FI
    FI
  END addlocal

  ! A list of names to idalloc (sflag m): each is dereferenced and marked; returns the list, linked by vlo in the
    source order (newnames set). Error %64 for a number or string. !
  names PROCEDURE (m BYTE) RETURNS (r WORD)
  LOCAL
    list WORD
    t WORD
  ENTRY
    list := 0
    DO
      IF localdecl <> 0 THEN addlocal FI
      IF typ
      CASE %54 %52 %51 THEN
        IF tok = %67 ORIF tok = %68 THEN
          error(%64)
          EXIT
        FI
        curid := mchecksame(curid, m)
      ELSE
        EXIT
      FI
      symptr := symaddr(curid)
      IF symptr = NIL THEN
        error(%64)
        EXIT
      FI
      symptr^.vlo := list
      symptr^.attr := symptr^.attr OR 4
      list := curid
      advance
    OD
    r := 0
    newnames := TRUE
    DO
      IF list = 0 THEN EXIT FI
      symptr := symaddr(list)
      t := list
      list := symptr^.vlo
      symptr^.vlo := r
      symptr^.attr := symptr^.attr XOR 4
      r := t
    OD
  END names

  ! CONSTANT: name := expression (or a keyword, a register: the name takes its kind and value); error %2C without
    :=, %70 when the value is no constant. !
  constdec PROCEDURE
  LOCAL
    n WORD
    ok BYTE
    v LW
  ENTRY
    DO
      iputeols
      IF typ = %50 THEN
        IF tok <> %53 ORIF iscond <> 0 THEN EXIT FI
        directive
      ELSE
        IF isdef(curid) <> 0 THEN
          skip1
          EXIT
        FI
        n := curid
        advance
        IF tok <> %97 THEN
          error(%2C)
          EXIT
        FI
        advance
        IF typ = %50 THEN
          IF tok
          CASE %89 %85 %86 %AA %CA %94 THEN
          ELSE
            symptr := symaddr(n)
            symptr^.kind := tok
            symptr^.attr := sflags
            symptr^.vhi := tvalhi
            symptr^.vlo := slocation
            advance
            REPEAT
          FI
        FI
        symptr := symaddr(n)
        symptr^.kind := %66
        symptr^.attr := 4
        ok := constexpr(#v)
        symptr := symaddr(n)
        IF ok = 1 THEN
          symptr^.vhi := v[0]
          symptr^.vlo := v[1]
        ELSE
          symptr^.attr := 0
          error(%70)
        FI
      FI
    OD
  END constdec
END decl

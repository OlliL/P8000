! decl.p: /bin/as 0x83c6..0x89cc (PLZ/SYS), the eleventh module of the overlay of pass 1, with its data
  0x6168..0x6240: the declarations: lists of names (names), the names a local block hides (hidden, deref and the
  records recs of the names to restore), the free symbols (getsym, freesym), the constants (consts). Its end is a
  guess. Names are guesses; names of variables of other modules are placeholders (xADDR), so are the procedures
  (pADDR). !

decl MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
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
  pa44a PROCEDURE RETURNS (BYTE)
  pab86 PROCEDURE
  x58f4 PSYM
  x5a07 BYTE
  x5a08 BYTE
  x5a09 BYTE
  x5a0c WORD
  x5a0e WORD
  x5a22 WORD
  x5a4f BYTE

GLOBAL
  x6168 BYTE
  x6169 BYTE
  recs ARRAY [20 REC]
  x61e2 PREC := #recs[0]
  x61e4 WORD

GLOBAL
  newrec PROCEDURE RETURNS (p PREC)
  ENTRY
    p := NIL
    IF x6169 <= %13 THEN
      p := #recs[x6169]
      x6169 += 1
    FI
  END newrec

  clrsym PROCEDURE (n WORD)
  ENTRY
    x58f4 := symaddr(n)
    x58f4^.kind := %79
    x58f4^.f4 := 0
    x58f4^.f1 := 0
    x58f4^.f2 := 0
  END clrsym

  getsym PROCEDURE RETURNS (n WORD)
  ENTRY
    IF x61e4 <> 0 THEN
      n := x61e4
      x61e4 := symaddr(n)^.f4
    ELSE
      n := newsym
    FI
    clrsym(n)
  END getsym

  freesym PROCEDURE (n WORD)
  ENTRY
    symaddr(n)^.f4 := x61e4
    x61e4 := n
  END freesym

  flagsof PROCEDURE (n WORD) RETURNS (f BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(n)
    f := 0
    IF p^.kind
    CASE %6C %6B %79 %66 THEN
      IF p^.f1 AND 4 <> 0 THEN
      ELSE
        RETURN
      FI
    FI
    f := p^.f1
  END flagsof

  isdef PROCEDURE (n WORD) RETURNS (r BYTE)
  ENTRY
    IF flagsof(n) <> 0 THEN
      warn(%63)
      r := TRUE
    ELSE
      r := 0
    FI
  END isdef

  deref PROCEDURE (n WORD, m BYTE) RETURNS (r WORD)
  LOCAL
    f BYTE
  ENTRY
    r := n
    x58f4 := symaddr(n)
    DO
      IF x58f4^.kind
      CASE %71 %6F %6E THEN
        n := x58f4^.f4
        x58f4 := symaddr(n)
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
        x58f4 := symaddr(n)
        IF x58f4^.f1 AND 8 <> 0 THEN
          x61e2^.c := newrec
          IF x61e2^.c = NIL THEN
            error(%F2)
          ELSE
            x61e2 := x61e2^.c
            x61e2^.a := r
            x61e2^.b := x58f4^.f4
            x61e2^.c := NIL
          FI
          clrsym(r)
          RETURN
        FI
      FI
      warn(%63)
      r := getsym
    FI
  END deref

  hidden PROCEDURE
  ENTRY
    IF x5a4f <> 0 THEN
      x58f4 := symaddr(x5a22)
      IF x58f4^.kind
      CASE %6B %6F %71 %6E THEN
        x58f4^.f1 := x58f4^.f1 OR %40
        x5a22 := lookup(#x58f4^.len)
        x58f4 := symaddr(x5a22)
        x5a08 := %79
        x5a07 := %54
        x5a09 := x58f4^.f1
        x5a0c := x58f4^.f2
        x5a0e := x58f4^.f4
      FI
    FI
  END hidden
  names PROCEDURE (m BYTE) RETURNS (r WORD)
  LOCAL
    list WORD
    t WORD
  ENTRY
    list := 0
    DO
      IF x5a4f <> 0 THEN hidden FI
      IF x5a07
      CASE %54 %52 %51 THEN
        IF x5a08 = %67 ORIF x5a08 = %68 THEN
          error(%64)
          EXIT
        FI
        x5a22 := deref(x5a22, m)
      ELSE
        EXIT
      FI
      x58f4 := symaddr(x5a22)
      IF x58f4 = NIL THEN
        error(%64)
        EXIT
      FI
      x58f4^.f4 := list
      x58f4^.f1 := x58f4^.f1 OR 4
      list := x5a22
      advance
    OD
    r := 0
    x6168 := TRUE
    DO
      IF list = 0 THEN EXIT FI
      x58f4 := symaddr(list)
      t := list
      list := x58f4^.f4
      x58f4^.f4 := r
      x58f4^.f1 := x58f4^.f1 XOR 4
      r := t
    OD
  END names

  consts PROCEDURE
  LOCAL
    n WORD
    ok BYTE
    v LW
  ENTRY
    DO
      lines
      IF x5a07 = %50 THEN
        IF x5a08 <> %53 ORIF pa44a <> 0 THEN EXIT FI
        pab86
      ELSE
        IF isdef(x5a22) <> 0 THEN
          skip1
          EXIT
        FI
        n := x5a22
        advance
        IF x5a08 <> %97 THEN
          error(%2C)
          EXIT
        FI
        advance
        IF x5a07 = %50 THEN
          IF x5a08
          CASE %89 %85 %86 %AA %CA %94 THEN
          ELSE
            x58f4 := symaddr(n)
            x58f4^.kind := x5a08
            x58f4^.f1 := x5a09
            x58f4^.f2 := x5a0c
            x58f4^.f4 := x5a0e
            advance
            REPEAT
          FI
        FI
        x58f4 := symaddr(n)
        x58f4^.kind := %66
        x58f4^.f1 := 4
        ok := evalbuf(#v)
        x58f4 := symaddr(n)
        IF ok = 1 THEN
          x58f4^.f2 := v[0]
          x58f4^.f4 := v[1]
        ELSE
          x58f4^.f1 := 0
          error(%70)
        FI
      FI
    OD
  END consts
END decl

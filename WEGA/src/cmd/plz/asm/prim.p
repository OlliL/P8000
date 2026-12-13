! prim.p: /bin/as 0x7d62..0x83c6 (PLZ/SYS), the tenth module of the overlay of pass 1, with its selects
  0x60f6..0x6168: the primaries of an expression (primary: constants, names, fields, unary operators, SIZEOF,
  parentheses, the address of a label) written in postfix into the buffer of the instruction. Names are guesses;
  names of variables of other modules are placeholders (xADDR), so are the procedures (pADDR). !

prim MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  advance PROCEDURE
  putb PROCEDURE (BYTE)
  putw PROCEDURE (WORD)
  offset PROCEDURE (WORD) RETURNS (WORD)
  relation PROCEDURE RETURNS (BYTE)
  evalkeep PROCEDURE (PLW) RETURNS (BYTE)
  pae0e PROCEDURE RETURNS (WORD)
  pae70 PROCEDURE (WORD)
  x58c9 BYTE
  x58f4 PSYM
  x5a07 BYTE
  x5a08 BYTE
  x5a0c WORD
  x5a0e WORD
  x5a11 BYTE
  x5a22 WORD
  x5a6a BYTE

GLOBAL
  field PROCEDURE RETURNS (r WORD)
  LOCAL
    t WORD
  ENTRY
    advance
    IF x5a08 <> %69 ANDIF x5a08 <> %6A THEN
      error(%66)
      RETURN
    FI
    x58f4 := symaddr(x5a22)
    x58f4 := symaddr(x58f4^.f2)
    r := x58f4^.f4
    t := x58f4^.f2
    advance
    IF x5a08 = %8D THEN
      r += field
    ELSE
      IF x5a08 = %8B THEN r += offset(t) FI
    FI
  END field

  typeof PROCEDURE (t WORD) RETURNS (r WORD)
  LOCAL
    p PSYM
    f BYTE
    ind BYTE
  ENTRY
    f := 0
    ind := 0
    p := symaddr(t)
    IF p^.kind = %78 THEN ind := TRUE FI
    DO
      IF x5a11 = %8D THEN
        f := 0
        ind := 0
        advance
        advance
        DO
          IF x5a11 <> %8D THEN EXIT FI
          advance
          advance
        OD
        p := symaddr(x5a22)
        t := p^.f2
      ELSE
        IF x5a11 <> %8B THEN EXIT FI
        DO
          advance
          IF x5a08 = %8C THEN EXIT FI
        OD
        IF f = %FF THEN
          p := symaddr(t)
          IF ind <> 0 THEN
            t := p^.f4
            ind := 0
          ELSE
            IF p^.kind = %78 THEN p := symaddr(p^.f4) FI
            t := p^.f2
          FI
        FI
        f := TRUE
      FI
    OD
    p := symaddr(t)
    IF ind <> 0 THEN
      r := tsize(p^.f4, f)
    ELSE
      IF p^.kind = %78 THEN p := symaddr(p^.f4) FI
      r := tsize(p^.f2, f)
    FI
  END typeof

  sizeop PROCEDURE RETURNS (r BYTE)
  LOCAL
    n WORD
    p PSYM
  ENTRY
    r := 1
    advance
    n := 0
    IF x5a07
    CASE %52 %53 THEN
      IF x5a08
      CASE %6F %71 %70 %72 THEN n := typeof(x5a22)
      CASE %78 THEN
        IF x5a11 = %8D ORIF x5a11 = %8B THEN
          n := typeof(x5a22)
        ELSE
          p := symaddr(x5a22)
          n := p^.f2
        FI
      ELSE
        warn(%65)
      FI
    CASE %50 THEN
      IF x5a08
      CASE %AC THEN n := 1
      CASE %B3 THEN n := 2
      CASE %D5 THEN n := 4
      ELSE
        warn(%65)
      FI
    CASE %54 THEN
      putb(%22)
      putw(0)
      putw(x5a22)
      putb(%CA)
      advance
      x5a6a := TRUE
      IF x5a08 = %8D ORIF x5a08 = %8B THEN warn(%65) FI
      RETURN
    ELSE
      warn(%65)
    FI
    advance
    putb(%22)
    putw(0)
    putw(n)
  END sizeop

  primary PROCEDURE RETURNS (r BYTE)
  LOCAL
    n WORD
    off WORD
    q WORD
    unused LW
    v LW
    t WORD
  ENTRY
    r := 1
    n := x5a22
    IF x5a07
    CASE %50 THEN
      IF x5a08
      CASE %85 THEN
        advance
        r := primary
      CASE %86 THEN
        advance
        r := primary
        putb(%CB)
        x5a6a := TRUE
      CASE %AA THEN
        advance
        r := primary
        putb(%AA)
        x5a6a := TRUE
      CASE %CA THEN r := sizeop
      CASE %94 THEN
        advance
        q := pae0e
        pae70(q)
        putb(%23)
        putw(q)
      CASE %89 THEN
        advance
        r := relation
        IF x5a08 <> %8A THEN error(%28) ELSE advance FI
      CASE %9B THEN
        IF x58c9 = 0 THEN warn(%AA) FI
        putb(%25)
        advance
        r := evalkeep(#v)
        IF r = %FF THEN
          warn(%70)
          putb(%FF)
        ELSE
          IF v[0] <> 0 ORIF v[1] > %7F THEN warn(%78) FI
          putb(BYTE v[1])
        FI
        IF x5a08 <> %9C THEN warn(%AC) ELSE advance FI
        r := evalkeep(#v)
        IF r = %FF THEN
          warn(%70)
          putw(%FF)
        ELSE
          IF v[0] <> 0 THEN warn(%79) FI
          putw(v[1])
        FI
      ELSE
        r := 0
      FI
    CASE %51 THEN
      IF x5a08
      CASE %67 %68 THEN
        IF x5a0c <> 0 THEN
          putb(%22)
          putw(x5a0c)
          putw(x5a0e)
        ELSE
          IF x5a0e > %FF THEN
            putb(%21)
            putw(x5a0e)
          ELSE
            putb(%20)
            putb(BYTE x5a0e)
          FI
        FI
      CASE %69 %6A %66 THEN
        putb(%23)
        putw(n)
      FI
      advance
    CASE %52 %54 THEN
      IF x5a11 = %91 THEN
        r := 0
      ELSE
        x58f4 := symaddr(x5a22)
        t := x58f4^.f2
        IF x5a07 = %54 THEN x58f4^.kind := %6B FI
        IF x58f4^.kind
        CASE %6F %71 THEN x58f4 := symaddr(x58f4^.f4)
        FI
        x58f4^.f1 := x58f4^.f1 OR %20
        advance
        IF x5a08 = %8D ORIF x5a08 = %8B THEN
          IF x5a08 = %8B THEN off := offset(t) ELSE off := field FI
          putb(%45)
          putw(off)
        FI
        putb(%23)
        putw(n)
      FI
    ELSE
      r := 0
    FI
  END primary
END prim

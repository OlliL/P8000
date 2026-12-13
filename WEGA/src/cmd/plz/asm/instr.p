! instr.p: /bin/as 0x5af2..0x6468 (PLZ/SYS), the sixth module of the overlay of pass 1, with its data 0x5ea2..0x5f28:
  a line of the source (line: a label, a directive, an instruction) and an instruction with its operands (oper,
  operand, address, flags), its form looked up in optab by the classes of the operands (matchop, findop, emitop).
  Names are guesses; names of variables of other modules are placeholders (xADDR), so are the procedures (pADDR). !

instr MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  ALIGN := 1

TYPE
  PB ^BYTE
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM
  OPE RECORD [a WORD form cl BYTE]
  PAIR ARRAY [2 BYTE]
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  p312a PROCEDURE (WORD WORD) RETURNS (WORD)
  p6744 PROCEDURE (BYTE)
  p658e PROCEDURE (WORD)
  p651e PROCEDURE (BYTE WORD)
  p668c PROCEDURE
  p678c PROCEDURE (BYTE)
  p66b0 PROCEDURE
  p6766 PROCEDURE (BYTE)
  p6864 PROCEDURE (BYTE)
  p78a0 PROCEDURE RETURNS (BYTE)
  p8576 PROCEDURE (WORD BYTE) RETURNS (WORD)
  advance PROCEDURE
  pname PROCEDURE (BYTE)
  advance2 PROCEDURE
  jmpop PROCEDURE (BYTE)
  p7d52 PROCEDURE
  pb32e PROCEDURE
  paefe PROCEDURE
  paf9e PROCEDURE
  pab86 PROCEDURE
  pa38c PROCEDURE
  x5a79 BYTE
  p681a PROCEDURE
  x5a11 BYTE
  x5a09 BYTE
  x5a18 BYTE
  x5a6a BYTE
  sects ARRAY [15 SECT]
  x5a08 BYTE
  x5a0e WORD
  x5a22 WORD
  x5a42 WORD
  x5a46 WORD
  x5a52 BYTE
  x5a74 BYTE
  optab ARRAY [1 OPE]
  opcls ARRAY [1 PAIR]
  clsnm ARRAY [1 PAIR]
  clslen ARRAY [1 BYTE]
  x58c9 BYTE
  x5a4c WORD
  buf1 ARRAY [128 BYTE]
  buf2 ARRAY [6 BYTE]
  x5b94 PB
  x5b96 PB
  x5b98 PB

GLOBAL
  x5ea2 BYTE
  x5ea3 BYTE
  x5ea4 BYTE
  x5ea5 BYTE
  x5ea6 BYTE

GLOBAL
  matchop PROCEDURE (i BYTE) RETURNS (r BYTE)
  LOCAL
    j BYTE
    k BYTE
    n BYTE
    c BYTE
  ENTRY
    r := 0
    j := 0
    n := 0
    x5ea2 := 0
    outer: DO
      IF j >= 2 THEN EXIT FI
      k := 0
      DO
        c := opcls[i][j]
        IF c = %FF THEN
          i += 1
          j := 0
          REPEAT FROM outer
        FI
        IF c = 5 ORIF c = 6 THEN x5ea2 := TRUE FI
        IF buf2[n] = clsnm[c][k] THEN
          j += 1
          n += 1
          REPEAT FROM outer
        FI
        k += 1
        IF k >= 2 THEN RETURN FI
      OD
    OD
    IF buf2[n] = 0 THEN r := 1 FI
  END matchop

  findop PROCEDURE (t WORD) RETURNS (r WORD)
  LOCAL
    i WORD
    base WORD
    cnt WORD
    m BYTE
    p PSYM
  ENTRY
    p := symaddr(t)
    DO
      IF x5b98 > x5b94 THEN EXIT FI
      x5b98^ := 0
      x5b98 := INC x5b98
    OD
    base := p^.f4
    cnt := p^.f2
    i := 0
    DO
      IF i >= cnt THEN
        r := 0
        EXIT
      FI
      r := base + i
      m := matchop(optab[r].form)
      IF m = 1 THEN EXIT FI
      i += 1
    OD
  END findop

  emitop PROCEDURE (t WORD)
  LOCAL
    ix WORD
    len WORD
    cl BYTE
  ENTRY
    ix := findop(t)
    x5a4c := p312a(x5a4c, %74)
    cl := optab[ix].cl
    len := WORD clslen[cl]
    IF x58c9 = %FF ANDIF x5ea2 = %FF ANDIF x5ea3 = 0 ANDIF cl <> %51 ANDIF cl <> %52 THEN len += 2 FI
    IF ix = 0 THEN
      p6744(%5B)
      x5b96 := #buf1[0]
      p658e(4)
      p651e(%16, ix)
    ELSE
      IF x5ea5 = %FF THEN
        p678c(%20)
        p678c(x5ea4)
        x5ea5 := 0
      FI
      p658e(len)
      p651e(%16, ix)
      p668c
    FI
  END emitop
  deflabel PROCEDURE
  LOCAL
    p PSYM
    n WORD
    m BYTE
  ENTRY
    n := x5a22
    p := symaddr(n)
    DO
      IF p^.kind
      CASE %6D %6E THEN
        p66b0
        p6744(%63)
        RETURN
      CASE %6C THEN
        n := p^.f4
        p := symaddr(n)
      CASE %79 THEN
        p^.kind := %6B
        EXIT
      ELSE
        n := p8576(n, %80)
        p := symaddr(n)
        IF p^.kind = %79 THEN p^.kind := %6B FI
        EXIT
      FI
    OD
    IF x5a42 <> 0 THEN
      p := symaddr(x5a42)
      p^.kind := %6E
      p^.f4 := n
    FI
    p := symaddr(n)
    p^.f2 := WORD x5a74
    p^.f4 := x5a4c
    p^.f6 := sects[x5a74].g
    p^.f1 := p^.f1 OR 4 OR x5a52
    m := %10 OR 8
    IF p^.f1 AND m = 0 THEN p^.f1 := p^.f1 OR %80 FI
    x5a42 := n
  END deflabel

  flags PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    f := 0
    DO
      IF BYTE x5a0e AND FALSE AND f <> 0 THEN p6744(%5C) FI
      f := BYTE x5a0e OR f
      advance
      IF x5a08 <> %65 THEN EXIT FI
    OD
    p678c(%20)
    p678c(f)
  END flags

  operand PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 1
    advance
    IF x5a08
    CASE %95 THEN
      IF x58c9 <> %FF THEN p6766(%AA) FI
      p678c(%48)
      x5ea3 := TRUE
      advance
      r := p78a0
      IF x5a08 <> %95 THEN
        p6766(%AB)
      ELSE
        advance
      FI
    CASE %D3 %D4 THEN
      x5b96 := PB (x5a46)
      p678c(x5a08)
      x5a46 := WORD x5b96
      p678c(%17)
      advance
      r := p78a0
    ELSE
      r := p78a0
    FI
    IF r <> 0 THEN p6864(%44) FI
  END operand
  address PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 1
    pname(0)
    advance
    IF x5a08 = %89 ANDIF (x5a11 = %54 ORIF x5a11 = %8E) THEN
      IF x58c9 = %FF ANDIF x5ea6 <> %55 THEN p6766(%5C) FI
      p681a
      x5a46 := WORD x5b96
      p678c(%17)
      advance
      IF x5a08 = %54 THEN
        pname(%FF)
        advance
        p6864(%46)
      ELSE
        advance
        r := p78a0
        IF r <> 0 THEN p6864(%45) FI
      FI
      IF x5a08 <> %8A THEN
        p6744(%28)
      ELSE
        advance
      FI
    ELSE
      IF x58c9 = %FF THEN
        IF x5ea6 = %54 THEN p6864(%48) ELSE p6864(%49) FI
      ELSE
        IF x5ea6 = %54 THEN p6864(%54) ELSE p6864(%55) FI
      FI
    FI
  END address
  oper PROCEDURE RETURNS (r BYTE)
  LOCAL
    f BYTE
  ENTRY
    x5a46 := WORD x5b96
    p678c(%17)
    x5a6a := 0
    r := 1
    x5ea6 := x5a08
    DO
      IF x5a08
      CASE %8E THEN r := operand
      CASE %64 THEN
        p6864(x5ea6)
        f := BYTE x5a0e
        DO
          advance
          IF x5a08 <> %64 THEN EXIT FI
          f := BYTE x5a0e OR f
        OD
        p678c(%20)
        p678c(f)
      CASE %65 THEN
        p6864(x5ea6)
        flags
      CASE %8F THEN
        advance
        IF x58c9 = %FF THEN
          IF x5a08 = %54 THEN
            p6864(%47)
          ELSE
            IF x5a08 = %55 THEN p6864(%41) ELSE p6744(%5C) FI
          FI
          pname(%FF)
          advance
        ELSE
          IF x5a08 = %54 THEN
            p6864(%41)
            pname(%FF)
            advance
          ELSE
            IF ALIGN = 0 THEN
              IF x5a08 = %55 THEN
                p6864(%42)
                pname(%FF)
                advance
              ELSE
                r := p78a0
                IF r <> 0 THEN p6864(%40) FI
              FI
            ELSE
              p6744(%5C)
            FI
          FI
        FI
      CASE %58 %5D %59 %5B %61 %62 %63 %5F %60 THEN
        x5a18 := x5a09
        p6864(x5ea6)
        pname(0)
        advance
      CASE %54 %55 THEN r := address
      CASE %56 %57 THEN
        p6864(x5ea6)
        pname(0)
        advance
      CASE %51 %52 %53 THEN r := 0
      ELSE
        IF x5a08 = %95 THEN
          IF x58c9 = 0 THEN p6766(%AA) FI
          x5ea3 := TRUE
          p678c(%48)
          advance
        FI
        r := p78a0
        IF r <> 0 THEN
          IF x5ea3 = %FF THEN
            IF x5a08 <> %95 THEN p6744(%AB) ELSE advance FI
          FI
          IF x5a08 = %89 ANDIF x5a11 = %54 THEN
            IF x5a6a = %FF THEN
              p678c(%18)
              x5a6a := 0
            ELSE
              p681a
            FI
            advance
            pname(%FF)
            p6864(%43)
            advance
            IF x5a08 <> %8A THEN
              p6744(%28)
              r := 0
            ELSE
              advance
            FI
            RETURN
          ELSE
            p6864(%52)
          FI
        FI
      FI
      EXIT
    OD
    IF x5a6a = %FF THEN
      p678c(%18)
      x5a6a := 0
    ELSE
      p681a
    FI
  END oper
  instruction PROCEDURE
  LOCAL
    n BYTE
    t WORD
    p PSYM
  ENTRY
    x5b96 := #buf1[0]
    x5b98 := #buf2[0]
    n := x5a09
    t := x5a22
    IF x5a08 = %5E THEN
      p := symaddr(x5a22)
      x5ea4 := p^.f6
      x5ea5 := TRUE
    FI
    advance
    x5ea3 := 0
    DO
      IF n = 0 THEN EXIT FI
      n -= 1
      IF oper = 0 THEN EXIT FI
    OD
    emitop(t)
  END instruction

  line PROCEDURE
  LOCAL
    unused WORD
  ENTRY
    IF x5a11 = %91 THEN
      deflabel
      advance2
      RETURN
    FI
    IF x5a08 <> %A2 THEN
      p66b0
      x5a42 := 0
    FI
    IF x5a08
    CASE %A2 THEN p7d52
    CASE %A0 THEN pb32e
    CASE %AF THEN paefe
    CASE %BB THEN paf9e
    CASE %A8 THEN RETURN
    CASE %DA %DB THEN jmpop(x5a08)
    CASE %51 %5E THEN instruction
    CASE %53 THEN pab86
    CASE %52 THEN pa38c
    ELSE
      p6766(%5B)
      advance
    FI
    IF x5a79 = 0 THEN x5a79 := TRUE FI
  END line
END instr

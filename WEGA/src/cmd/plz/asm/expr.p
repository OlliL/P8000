! expr.p: /bin/as 0x6aee..0x7ae2 (PLZ/SYS), the eighth module of the overlay of pass 1, with its selects
  0x5f92..0x60f6: the expressions. The parser (unary, relation, sum, term and p80aa for a primary) writes the
  expression in postfix into the buffer of the instruction; eval reads it back and computes it on the stacks of
  output.p (reduce: constants, relocatable and external values; binop with the LONG operations of longops.p).
  Names are guesses; names of variables of other modules are placeholders (xADDR), so are the procedures (pADDR). !

expr MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM
  ENT RECORD [a WORD b WORD c BYTE]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  lneg PROCEDURE (PLW PLW)
  lnot PROCEDURE (PLW PLW)
  ladd PROCEDURE (PLW PLW PLW)
  lsub PROCEDURE (PLW PLW PLW)
  lmul PROCEDURE (PLW PLW PLW)
  ldiv PROCEDURE (PLW PLW PLW)
  lmod PROCEDURE (PLW PLW PLW)
  land PROCEDURE (PLW PLW PLW)
  lor PROCEDURE (PLW PLW PLW)
  lxor PROCEDURE (PLW PLW PLW)
  leq PROCEDURE (PLW PLW) RETURNS (BYTE)
  lne PROCEDURE (PLW PLW) RETURNS (BYTE)
  llt PROCEDURE (PLW PLW) RETURNS (BYTE)
  lle PROCEDURE (PLW PLW) RETURNS (BYTE)
  lgt PROCEDURE (PLW PLW) RETURNS (BYTE)
  lge PROCEDURE (PLW PLW) RETURNS (BYTE)
  lshl PROCEDURE (PLW PLW PLW)
  lshr PROCEDURE (PLW PLW PLW)
  samesect PROCEDURE RETURNS (BYTE)
  push PROCEDURE (PLW)
  pop PROCEDURE
  settype PROCEDURE (BYTE)
  pop2 PROCEDURE
  push2 PROCEDURE (WORD)
  jumpopt PROCEDURE (BYTE)
  x5f86 WORD
  p80aa PROCEDURE RETURNS (BYTE)
  advance PROCEDURE
  warn PROCEDURE (BYTE)
  putb PROCEDURE (BYTE)
  delb PROCEDURE
  x58c9 BYTE
  x5a08 BYTE
  x5a46 WORD
  x5a6a BYTE
  buf1 ARRAY [128 BYTE]
  x5f88 WORD
  x5b96 PB
  sp BYTE
  stk ARRAY [10 ENT]
  x5f6c BYTE
  x5f6e PB
  stk2 ARRAY [10 WORD]
  sp2 BYTE
  x5f8e PLW
  x5f90 PLW

GLOBAL
  binop PROCEDURE (op BYTE, x PLW, y PLW, res PLW)
  LOCAL
    t LW
    p PLW
  ENTRY
    p := #t
    p^[0] := 0
    p^[1] := 0
    IF op
    CASE %CB THEN lneg(y, p)
    CASE %AA THEN lnot(y, p)
    CASE %87 THEN lmul(x, y, p)
    CASE %88 THEN ldiv(x, y, p)
    CASE %A9 THEN lmod(x, y, p)
    CASE %CF THEN lshl(x, y, p)
    CASE %CE THEN lshr(x, y, p)
    CASE %A5 THEN land(x, y, p)
    CASE %85 THEN ladd(x, y, p)
    CASE %86 THEN lsub(x, y, p)
    CASE %A4 THEN lor(x, y, p)
    CASE %AB THEN lxor(x, y, p)
    CASE %93 THEN
      p^[1] := WORD lgt(x, y)
      p^[0] := p^[1]
    CASE %92 THEN
      p^[1] := WORD llt(x, y)
      p^[0] := p^[1]
    CASE %9A THEN
      p^[1] := WORD lge(x, y)
      p^[0] := p^[1]
    CASE %99 THEN
      p^[1] := WORD lle(x, y)
      p^[0] := p^[1]
    CASE %90 THEN
      p^[1] := WORD leq(x, y)
      p^[0] := p^[1]
    CASE %98 THEN
      p^[1] := WORD lne(x, y)
      p^[0] := p^[1]
    FI
    res^[0] := p^[0]
    res^[1] := p^[1]
  END binop

  symval PROCEDURE (res PLW, i BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(stk2[i])
    res^[0] := 0
    res^[1] := p^.f4
  END symval

  reduce1 PROCEDURE
  LOCAL
    ok BYTE
    unused WORD
  ENTRY
    IF x5f6e^ = %CB ORIF x5f6e^ = %AA THEN
      x5f6c := 3
      RETURN
    FI
    IF stk[sp - 1].c
    CASE 2 THEN
      IF x5f6e^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          x5f6c := 3
          RETURN
        FI
        symval(x5f90, sp2)
        symval(x5f8e, sp2 - 1)
        binop(x5f6e^, x5f8e, x5f90, x5f8e)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN x5f6c := 1 FI
        push(x5f8e)
        settype(0)
        x5f6e := INC x5f6e
      ELSE
        x5f6c := 3
      FI
    CASE 0 THEN
      IF x5f6e^ <> %85 THEN
        x5f6c := 3
        RETURN
      FI
      binop(x5f6e^, PLW (#stk[sp - 1]), PLW (#stk[sp]), x5f8e)
      pop
      pop
      push(x5f8e)
      settype(1)
      x5f6e := INC x5f6e
    CASE 1 THEN
      IF x5f6e^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          x5f6c := 3
          RETURN
        FI
        symval(x5f8e, sp2 - 1)
        binop(%85, x5f8e, PLW (#stk[sp - 1]), x5f8e)
        symval(x5f90, sp2)
        binop(x5f6e^, x5f8e, x5f90, x5f8e)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN x5f6c := 1 FI
        push(x5f8e)
        settype(0)
        x5f6e := INC x5f6e
      ELSE
        x5f6c := 3
      FI
    FI
  END reduce1
  reduce2 PROCEDURE
  LOCAL
    unused1 WORD
    unused2 WORD
  ENTRY
    IF x5f6e^ = %CB ORIF x5f6e^ = %AA THEN
      binop(x5f6e^, PLW (#stk[sp]), PLW (#stk[sp]), x5f8e)
      pop
      push(x5f8e)
      x5f6e := INC x5f6e
    ELSE
      IF stk[sp - 1].c
      CASE 2 THEN
        IF x5f6e^
        CASE %85 %86 %CB %AA THEN
          binop(x5f6e^, PLW (#stk[sp - 1]), PLW (#stk[sp]), x5f8e)
          pop
          pop
          push(x5f8e)
          settype(1)
          x5f6e := INC x5f6e
        ELSE
          x5f6c := 3
        FI
      CASE 0 THEN
        binop(x5f6e^, PLW (#stk[sp - 1]), PLW (#stk[sp]), x5f8e)
        pop
        pop
        push(x5f8e)
        x5f6e := INC x5f6e
      CASE 1 THEN
        IF x5f6e^
        CASE %85 %86 %CB %AA THEN
          binop(x5f6e^, PLW (#stk[sp - 1]), PLW (#stk[sp]), x5f8e)
          pop
          pop
          push(x5f8e)
          settype(1)
          x5f6e := INC x5f6e
        ELSE
          x5f6c := 3
        FI
      FI
    FI
  END reduce2

  reduce3 PROCEDURE
  LOCAL
    ok BYTE
    unused WORD
  ENTRY
    IF x5f6e^ = %CB ORIF x5f6e^ = %AA THEN
      x5f6c := 3
      RETURN
    FI
    IF stk[sp - 1].c
    CASE 2 THEN
      IF x5f6e^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          x5f6c := 3
          RETURN
        FI
        symval(x5f90, sp2)
        binop(%85, x5f90, PLW (#stk[sp]), x5f90)
        symval(x5f8e, sp2 - 1)
        binop(x5f6e^, x5f8e, x5f90, x5f8e)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN x5f6c := 1 FI
        push(x5f8e)
        settype(0)
        x5f6e := INC x5f6e
      ELSE
        x5f6c := 3
      FI
    CASE 0 THEN
      IF x5f6e^ <> %85 THEN
        x5f6c := 3
        RETURN
      FI
      binop(x5f6e^, PLW (#stk[sp - 1]), PLW (#stk[sp]), x5f8e)
      pop
      pop
      push(x5f8e)
      settype(1)
      x5f6e := INC x5f6e
    CASE 1 THEN
      IF x5f6e^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          x5f6c := 3
          RETURN
        FI
        symval(x5f8e, sp2 - 1)
        binop(%85, x5f8e, PLW (#stk[sp - 1]), x5f8e)
        symval(x5f90, sp2)
        binop(%85, x5f90, PLW (#stk[sp]), x5f90)
        binop(x5f6e^, x5f8e, x5f90, x5f8e)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN x5f6c := 1 FI
        push(x5f8e)
        settype(0)
        x5f6e := INC x5f6e
      ELSE
        x5f6c := 3
      FI
    FI
  END reduce3

  reduce PROCEDURE RETURNS (done BYTE)
  LOCAL
    unused1 WORD
    unused2 WORD
  ENTRY
    done := 0
    IF x5f6e^ = %18 ORIF x5f6e = x5b96 THEN
      done := TRUE
    ELSE
      IF stk[sp].c
      CASE 2 THEN reduce1
      CASE 0 THEN reduce2
      CASE 1 THEN reduce3
      FI
    FI
  END reduce
  eval PROCEDURE
  LOCAL
    done BYTE
    n WORD
    p PSYM
  ENTRY
    sp := %FF
    sp2 := %FF
    x5f6c := 4
    IF x5f6e^ = %17 THEN x5f6e := INC x5f6e FI
    DO
      IF x5f6e^
      CASE %45 %25 THEN
        x5f6c := %FF
        EXIT
      CASE %21 THEN
        x5f6e := INC x5f6e
        x5f86 := 0
        x5f88 := 256 * WORD x5f6e^
        x5f6e := INC x5f6e
        x5f88 += WORD x5f6e^
        push(PLW (#x5f86))
        settype(0)
        IF x5f6c = 4 THEN x5f6c := 1 FI
        x5f6e := INC x5f6e
      CASE %20 THEN
        x5f6e := INC x5f6e
        x5f86 := 0
        x5f88 := WORD x5f6e^
        push(PLW (#x5f86))
        settype(0)
        IF x5f6c = 4 THEN x5f6c := 1 FI
        x5f6e := INC x5f6e
      CASE %22 THEN
        x5f6e := INC x5f6e
        x5f86 := 256 * WORD x5f6e^
        x5f6e := INC x5f6e
        x5f86 += WORD x5f6e^
        x5f6e := INC x5f6e
        x5f88 := 256 * WORD x5f6e^
        x5f6e := INC x5f6e
        x5f88 += WORD x5f6e^
        push(PLW (#x5f86))
        settype(0)
        IF x5f6c = 4 THEN x5f6c := 1 FI
        x5f6e := INC x5f6e
      CASE %23 THEN
        x5f6e := INC x5f6e
        n := 256 * WORD x5f6e^
        x5f6e := INC x5f6e
        n += WORD x5f6e^
        p := symaddr(n)
        IF p^.f1 AND 4 = 0 THEN x5f6c := %FF FI
        DO
          IF p^.kind
          CASE %6F %71 %6C %6E %6D %70 %72 THEN
            n := p^.f4
            p := symaddr(p^.f4)
            REPEAT
          FI
          IF p^.kind
          CASE %66 THEN
            push(PLW (#p^.f2))
            settype(0)
            IF x5f6c = 4 THEN x5f6c := 1 FI
          CASE %69 %6A THEN
            p := symaddr(p^.f2)
            x5f86 := 0
            x5f88 := p^.f4
            push(PLW (#x5f86))
            settype(0)
            IF x5f6c = 4 THEN x5f6c := 1 FI
          CASE %6B THEN
            IF p^.f1 AND 1 <> 0 THEN
              jumpopt(BYTE p^.f2)
              p := symaddr(n)
              x5f86 := 0
              x5f88 := p^.f4
              push(PLW (#x5f86))
              settype(0)
              IF x5f6c = 4 THEN x5f6c := 1 FI
            ELSE
              push2(n)
              x5f86 := 0
              x5f88 := 0
              push(PLW (#x5f86))
              settype(2)
              IF x5f6c <> %FF THEN x5f6c := 2 FI
            FI
          FI
          EXIT
        OD
        x5f6e := INC x5f6e
      ELSE
        done := reduce
        IF done <> 0 ORIF x5f6c = 4 ORIF x5f6c = 3 THEN EXIT FI
      FI
      IF x5f6e = x5b96 THEN EXIT FI
    OD
  END eval
  term PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := p80aa
    IF r <> 0 THEN
      DO
        op := x5a08
        IF op
        CASE %87 %88 %A9 %A5 %CE %CF THEN
          advance
          r := p80aa
          putb(op)
          x5a6a := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END term

  sum PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := term
    IF r <> 0 THEN
      DO
        op := x5a08
        IF op
        CASE %85 %86 %A4 %AB THEN
          advance
          r := term
          putb(op)
          x5a6a := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END sum

  relation PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := sum
    IF r <> 0 THEN
      DO
        op := x5a08
        IF op
        CASE %90 %98 %93 %92 %9A %99 THEN
          advance
          r := sum
          putb(op)
          x5a6a := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END relation

  unary PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x5a08 = %D8 ORIF x5a08 = %D9 THEN
      IF x58c9 <> %FF THEN warn(%AA) FI
      x5b96 := PB (x5a46)
      putb(x5a08)
      x5a46 := WORD x5b96
      putb(%17)
      advance
    FI
    r := relation
  END unary

  evaluate PROCEDURE (res PLW) RETURNS (r BYTE)
  ENTRY
    x5f6e := x5b96
    r := unary
    IF r <> 0 THEN
      eval
      IF x5f6c = 1 THEN
        res^[0] := stk[sp].a
        res^[1] := stk[sp].b
        r := x5f6c
      ELSE
        r := %FF
      FI
    ELSE
      r := %FF
    FI
  END evaluate

  evalbuf PROCEDURE (res PLW) RETURNS (r BYTE)
  ENTRY
    x5b96 := #buf1[0]
    r := evaluate(res)
  END evalbuf

  evalkeep PROCEDURE (res PLW) RETURNS (r BYTE)
  LOCAL
    save PB
  ENTRY
    save := x5b96
    r := evaluate(res)
    x5b96 := save
  END evalkeep

  operand3 PROCEDURE RETURNS (ok BYTE, sym WORD, hi WORD, lo WORD)
  ENTRY
    x5b96 := #buf1[0]
    x5a46 := WORD x5b96
    putb(%17)
    x5f6e := x5b96
    x5a6a := 0
    ok := unary
    IF ok <> 0 THEN
      eval
      IF x5f6c <> 3 THEN
        IF sp2 = 0 THEN
          sym := stk2[sp2]
          ok := TRUE
        FI
        IF sp = 0 THEN
          hi := stk[sp].a
          lo := stk[sp].b
        ELSE
          hi := 0
          lo := 0
        FI
      ELSE
        ok := 0
      FI
    FI
    IF x5a6a = %FF THEN
      putb(%18)
      x5a6a := 0
    ELSE
      delb
    FI
  END operand3
END expr

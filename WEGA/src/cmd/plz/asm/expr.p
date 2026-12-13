! expr.p: /bin/as 0x6aee..0x7ae2 (PLZ/SYS), the eighth module of the overlay of pass 1, with its selects
  0x5f92..0x60f6: the expressions. The parser (unary, relation, sum, term and primary for a primary) writes the
  expression in postfix into the buffer of the instruction; eval reads it back and computes it on the stacks of
  output.p (reduce: constants, relocatable and external values; binop with the LONG operations of longops.p).
  Names are guesses; names of variables of other modules are placeholders (xADDR). !

expr MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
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
  kvhi WORD
  primary PROCEDURE RETURNS (BYTE)
  advance PROCEDURE
  warn PROCEDURE (BYTE)
  putb PROCEDURE (BYTE)
  delb PROCEDURE
  segmode BYTE
  tkind BYTE
  exprbeg WORD
  exprrec BYTE
  ibuf ARRAY [128 BYTE]
  kvlo WORD
  ibufp PB
  sp BYTE
  stk ARRAY [10 ENT]
  exprst BYTE
  evalp PB
  stk2 ARRAY [10 WORD]
  sp2 BYTE
  pkv PLW
  pltmp PLW

GLOBAL

  ! res := x op y for the operator codes of the postfix (%85 + %86 - %87 * %88 / %A9 MOD %A4 OR %A5 AND %AB XOR
    %CE %CF shifts, %CB negation and %AA NOT of y, %90 %98 %92 %93 %99 %9A the comparisons as -1 or 0), all on
    longs (longops.p). !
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

  ! The address (vlo) of the symbol stk2[i] as a long into res. !
  symval PROCEDURE (res PLW, i BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(stk2[i])
    res^[0] := 0
    res^[1] := p^.vlo
  END symval

  ! Applies the operator at evalp when the right operand is a symbol (type 2): a difference or comparison of two
    symbols of the same section gives a constant; anything else makes the expression invalid (exprst 3). !
  reduce1 PROCEDURE
  LOCAL
    ok BYTE
    unused WORD
  ENTRY
    IF evalp^ = %CB ORIF evalp^ = %AA THEN
      exprst := 3
      RETURN
    FI
    IF stk[sp - 1].c
    CASE 2 THEN
      IF evalp^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          exprst := 3
          RETURN
        FI
        symval(pltmp, sp2)
        symval(pkv, sp2 - 1)
        binop(evalp^, pkv, pltmp, pkv)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN exprst := 1 FI
        push(pkv)
        settype(0)
        evalp := INC evalp
      ELSE
        exprst := 3
      FI
    CASE 0 THEN
      IF evalp^ <> %85 THEN
        exprst := 3
        RETURN
      FI
      binop(evalp^, PLW (#stk[sp - 1]), PLW (#stk[sp]), pkv)
      pop
      pop
      push(pkv)
      settype(1)
      evalp := INC evalp
    CASE 1 THEN
      IF evalp^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          exprst := 3
          RETURN
        FI
        symval(pkv, sp2 - 1)
        binop(%85, pkv, PLW (#stk[sp - 1]), pkv)
        symval(pltmp, sp2)
        binop(evalp^, pkv, pltmp, pkv)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN exprst := 1 FI
        push(pkv)
        settype(0)
        evalp := INC evalp
      ELSE
        exprst := 3
      FI
    FI
  END reduce1

  ! Applies the operator at evalp when the right operand is a constant (type 0): unary operators, constant op
    constant, symbol or relocatable plus or minus a constant (type 1). !
  reduce2 PROCEDURE
  LOCAL
    unused1 WORD
    unused2 WORD
  ENTRY
    IF evalp^ = %CB ORIF evalp^ = %AA THEN
      binop(evalp^, PLW (#stk[sp]), PLW (#stk[sp]), pkv)
      pop
      push(pkv)
      evalp := INC evalp
    ELSE
      IF stk[sp - 1].c
      CASE 2 THEN
        IF evalp^
        CASE %85 %86 %CB %AA THEN
          binop(evalp^, PLW (#stk[sp - 1]), PLW (#stk[sp]), pkv)
          pop
          pop
          push(pkv)
          settype(1)
          evalp := INC evalp
        ELSE
          exprst := 3
        FI
      CASE 0 THEN
        binop(evalp^, PLW (#stk[sp - 1]), PLW (#stk[sp]), pkv)
        pop
        pop
        push(pkv)
        evalp := INC evalp
      CASE 1 THEN
        IF evalp^
        CASE %85 %86 %CB %AA THEN
          binop(evalp^, PLW (#stk[sp - 1]), PLW (#stk[sp]), pkv)
          pop
          pop
          push(pkv)
          settype(1)
          evalp := INC evalp
        ELSE
          exprst := 3
        FI
      FI
    FI
  END reduce2

  ! Applies the operator at evalp when the right operand is relocatable (type 1): only differences and comparisons
    within one section, as reduce1. !
  reduce3 PROCEDURE
  LOCAL
    ok BYTE
    unused WORD
  ENTRY
    IF evalp^ = %CB ORIF evalp^ = %AA THEN
      exprst := 3
      RETURN
    FI
    IF stk[sp - 1].c
    CASE 2 THEN
      IF evalp^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          exprst := 3
          RETURN
        FI
        symval(pltmp, sp2)
        binop(%85, pltmp, PLW (#stk[sp]), pltmp)
        symval(pkv, sp2 - 1)
        binop(evalp^, pkv, pltmp, pkv)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN exprst := 1 FI
        push(pkv)
        settype(0)
        evalp := INC evalp
      ELSE
        exprst := 3
      FI
    CASE 0 THEN
      IF evalp^ <> %85 THEN
        exprst := 3
        RETURN
      FI
      binop(evalp^, PLW (#stk[sp - 1]), PLW (#stk[sp]), pkv)
      pop
      pop
      push(pkv)
      settype(1)
      evalp := INC evalp
    CASE 1 THEN
      IF evalp^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          exprst := 3
          RETURN
        FI
        symval(pkv, sp2 - 1)
        binop(%85, pkv, PLW (#stk[sp - 1]), pkv)
        symval(pltmp, sp2)
        binop(%85, pltmp, PLW (#stk[sp]), pltmp)
        binop(evalp^, pkv, pltmp, pkv)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN exprst := 1 FI
        push(pkv)
        settype(0)
        evalp := INC evalp
      ELSE
        exprst := 3
      FI
    FI
  END reduce3

  ! One step of eval: TRUE at the end of the expression (%18 or ibufp), else the reduction by the type of the top
    of stk. !
  reduce PROCEDURE RETURNS (done BYTE)
  LOCAL
    unused1 WORD
    unused2 WORD
  ENTRY
    done := 0
    IF evalp^ = %18 ORIF evalp = ibufp THEN
      done := TRUE
    ELSE
      IF stk[sp].c
      CASE 2 THEN reduce1
      CASE 0 THEN reduce2
      CASE 1 THEN reduce3
      FI
    FI
  END reduce

  ! Computes the postfix expression from evalp on with the stacks of output.p: %20 byte, %21 word, %22 long
    constants, %23 a symbol (aliases followed; a constant, a field offset, a label: its address when placed, else
    pushed as a symbol), %25 and %45 give up (exprst %FF). exprst: 1 a constant, 2 relocatable, 3 invalid, 4
    empty, %FF not computable in pass 1. !
  eval PROCEDURE
  LOCAL
    done BYTE
    n WORD
    p PSYM
  ENTRY
    sp := %FF
    sp2 := %FF
    exprst := 4
    IF evalp^ = %17 THEN evalp := INC evalp FI
    DO
      IF evalp^
      CASE %45 %25 THEN
        exprst := %FF
        EXIT
      CASE %21 THEN
        evalp := INC evalp
        kvhi := 0
        kvlo := 256 * WORD evalp^
        evalp := INC evalp
        kvlo += WORD evalp^
        push(PLW (#kvhi))
        settype(0)
        IF exprst = 4 THEN exprst := 1 FI
        evalp := INC evalp
      CASE %20 THEN
        evalp := INC evalp
        kvhi := 0
        kvlo := WORD evalp^
        push(PLW (#kvhi))
        settype(0)
        IF exprst = 4 THEN exprst := 1 FI
        evalp := INC evalp
      CASE %22 THEN
        evalp := INC evalp
        kvhi := 256 * WORD evalp^
        evalp := INC evalp
        kvhi += WORD evalp^
        evalp := INC evalp
        kvlo := 256 * WORD evalp^
        evalp := INC evalp
        kvlo += WORD evalp^
        push(PLW (#kvhi))
        settype(0)
        IF exprst = 4 THEN exprst := 1 FI
        evalp := INC evalp
      CASE %23 THEN
        evalp := INC evalp
        n := 256 * WORD evalp^
        evalp := INC evalp
        n += WORD evalp^
        p := symaddr(n)
        IF p^.attr AND 4 = 0 THEN exprst := %FF FI
        DO
          IF p^.kind
          CASE %6F %71 %6C %6E %6D %70 %72 THEN
            n := p^.vlo
            p := symaddr(p^.vlo)
            REPEAT
          FI
          IF p^.kind
          CASE %66 THEN
            push(PLW (#p^.vhi))
            settype(0)
            IF exprst = 4 THEN exprst := 1 FI
          CASE %69 %6A THEN
            p := symaddr(p^.vhi)
            kvhi := 0
            kvlo := p^.vlo
            push(PLW (#kvhi))
            settype(0)
            IF exprst = 4 THEN exprst := 1 FI
          CASE %6B THEN
            IF p^.attr AND 1 <> 0 THEN
              jumpopt(BYTE p^.vhi)
              p := symaddr(n)
              kvhi := 0
              kvlo := p^.vlo
              push(PLW (#kvhi))
              settype(0)
              IF exprst = 4 THEN exprst := 1 FI
            ELSE
              push2(n)
              kvhi := 0
              kvlo := 0
              push(PLW (#kvhi))
              settype(2)
              IF exprst <> %FF THEN exprst := 2 FI
            FI
          FI
          EXIT
        OD
        evalp := INC evalp
      ELSE
        done := reduce
        IF done <> 0 ORIF exprst = 4 ORIF exprst = 3 THEN EXIT FI
      FI
      IF evalp = ibufp THEN EXIT FI
    OD
  END eval

  ! Parses a term: primaries joined by * / MOD AND and the shifts, the operators written behind their operands. !
  term PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := primary
    IF r <> 0 THEN
      DO
        op := tkind
        IF op
        CASE %87 %88 %A9 %A5 %CE %CF THEN
          advance
          r := primary
          putb(op)
          exprrec := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END term

  ! Parses a sum: terms joined by + - OR XOR. !
  sum PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := term
    IF r <> 0 THEN
      DO
        op := tkind
        IF op
        CASE %85 %86 %A4 %AB THEN
          advance
          r := term
          putb(op)
          exprrec := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END sum

  ! Parses a relation: sums joined by the comparisons. !
  relation PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := sum
    IF r <> 0 THEN
      DO
        op := tkind
        IF op
        CASE %90 %98 %93 %92 %9A %99 THEN
          advance
          r := sum
          putb(op)
          exprrec := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END relation

  ! Parses an expression; a leading %D8 or %D9 (segment or offset of an address, segmented only: else warning %AA)
    is written in front of its own %17. !
  unary PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF tkind = %D8 ORIF tkind = %D9 THEN
      IF segmode <> %FF THEN warn(%AA) FI
      ibufp := PB (exprbeg)
      putb(tkind)
      exprbeg := WORD ibufp
      putb(%17)
      advance
    FI
    r := relation
  END unary

  ! Parses an expression into ibuf from ibufp on and computes it: 1 and the value in res when it is a constant,
    else %FF. !
  evaluate PROCEDURE (res PLW) RETURNS (r BYTE)
  ENTRY
    evalp := ibufp
    r := unary
    IF r <> 0 THEN
      eval
      IF exprst = 1 THEN
        res^[0] := stk[sp].a
        res^[1] := stk[sp].b
        r := exprst
      ELSE
        r := %FF
      FI
    ELSE
      r := %FF
    FI
  END evaluate

  ! evaluate from the start of ibuf. !
  evalbuf PROCEDURE (res PLW) RETURNS (r BYTE)
  ENTRY
    ibufp := #ibuf[0]
    r := evaluate(res)
  END evalbuf

  ! evaluate behind the bytes already in ibuf and removes the expression again. !
  evalkeep PROCEDURE (res PLW) RETURNS (r BYTE)
  LOCAL
    save PB
  ENTRY
    save := ibufp
    r := evaluate(res)
    ibufp := save
  END evalkeep

  ! Parses an operand expression into ibuf (enclosed in %17 .. %18 when it needs a record): ok (TRUE: a symbol
    plus a constant), the symbol and the constant hi:lo. !
  operand3 PROCEDURE RETURNS (ok BYTE, sym WORD, hi WORD, lo WORD)
  ENTRY
    ibufp := #ibuf[0]
    exprbeg := WORD ibufp
    putb(%17)
    evalp := ibufp
    exprrec := 0
    ok := unary
    IF ok <> 0 THEN
      eval
      IF exprst <> 3 THEN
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
    IF exprrec = %FF THEN
      putb(%18)
      exprrec := 0
    ELSE
      delb
    FI
  END operand3
END expr

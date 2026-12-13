! expr.p: /bin/as 0x6aee..0x7ae2 (PLZ/SYS), the eighth module of the overlay of pass 1, with its selects
  0x5f92..0x60f6: the expressions. The parser (oprexpr, relation, sum, term and primary for a primary) writes the
  expression in postfix into the buffer of the asminstruction; evalexpr reads it back and computes it on the stacks of
  output.p (reduce: constants, relocatable and external values; execop with the LONG operations of longops.p).
  Names are ours (3.1b), the data: DATA.md. !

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
  lshr PROCEDURE (PLW PLW PLW)
  lshl PROCEDURE (PLW PLW PLW)
  samesect PROCEDURE RETURNS (BYTE)
  exprpush PROCEDURE (PLW)
  pop PROCEDURE
  markstack PROCEDURE (BYTE)
  pop2 PROCEDURE
  push2 PROCEDURE (WORD)
  jumpopt PROCEDURE (BYTE)
  templong1 WORD
  primary PROCEDURE RETURNS (BYTE)
  advance PROCEDURE
  eolerror PROCEDURE (BYTE)
  putb PROCEDURE (BYTE)
  deloprbyte PROCEDURE
  segmode BYTE
  tok BYTE
  lastopbufptr WORD
  oprexprflag BYTE
  opbuffer ARRAY [128 BYTE]
  kvlo WORD
  opbufptr PB
  etop BYTE
  exprstack ARRAY [10 ENT]
  extype BYTE
  inptr PB
  relstack ARRAY [10 WORD]
  sp2 BYTE
  l1ptr PLW
  l2ptr PLW

GLOBAL

  ! res := x op y for the operator codes of the postfix (%85 + %86 - %87 * %88 / %A9 MOD %A4 OR %A5 AND %AB XOR
    %CE %CF shifts, %CB negation and %AA NOT of y, %90 %98 %92 %93 %99 %9A the comparisons as -1 or 0), all on
    longs (longops.p). !
  execop PROCEDURE (op BYTE, x PLW, y PLW, res PLW)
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
    CASE %CF THEN lshr(x, y, p)
    CASE %CE THEN lshl(x, y, p)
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
  END execop

  ! The address (vlo) of the symbol relstack[i] as a long into res. !
  getsymval PROCEDURE (res PLW, i BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(relstack[i])
    res^[0] := 0
    res^[1] := p^.vlo
  END getsymval

  ! Applies the operator at inptr when the right operand is a symbol (type 2): a difference or comparison of two
    symbols of the same section gives a constant; anything else makes the expression invalid (extype 3). !
  topisrel PROCEDURE
  LOCAL
    ok BYTE
    unused WORD
  ENTRY
    IF inptr^ = %CB ORIF inptr^ = %AA THEN
      extype := 3
      RETURN
    FI
    IF exprstack[etop - 1].c
    CASE 2 THEN
      IF inptr^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          extype := 3
          RETURN
        FI
        getsymval(l2ptr, sp2)
        getsymval(l1ptr, sp2 - 1)
        execop(inptr^, l1ptr, l2ptr, l1ptr)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN extype := 1 FI
        exprpush(l1ptr)
        markstack(0)
        inptr := INC inptr
      ELSE
        extype := 3
      FI
    CASE 0 THEN
      IF inptr^ <> %85 THEN
        extype := 3
        RETURN
      FI
      execop(inptr^, PLW (#exprstack[etop - 1]), PLW (#exprstack[etop]), l1ptr)
      pop
      pop
      exprpush(l1ptr)
      markstack(1)
      inptr := INC inptr
    CASE 1 THEN
      IF inptr^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          extype := 3
          RETURN
        FI
        getsymval(l1ptr, sp2 - 1)
        execop(%85, l1ptr, PLW (#exprstack[etop - 1]), l1ptr)
        getsymval(l2ptr, sp2)
        execop(inptr^, l1ptr, l2ptr, l1ptr)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN extype := 1 FI
        exprpush(l1ptr)
        markstack(0)
        inptr := INC inptr
      ELSE
        extype := 3
      FI
    FI
  END topisrel

  ! Applies the operator at inptr when the right operand is a constant (type 0): oprexpr operators, constant op
    constant, symbol or relocatable plus or minus a constant (type 1). !
  topisnum PROCEDURE
  LOCAL
    unused1 WORD
    unused2 WORD
  ENTRY
    IF inptr^ = %CB ORIF inptr^ = %AA THEN
      execop(inptr^, PLW (#exprstack[etop]), PLW (#exprstack[etop]), l1ptr)
      pop
      exprpush(l1ptr)
      inptr := INC inptr
    ELSE
      IF exprstack[etop - 1].c
      CASE 2 THEN
        IF inptr^
        CASE %85 %86 %CB %AA THEN
          execop(inptr^, PLW (#exprstack[etop - 1]), PLW (#exprstack[etop]), l1ptr)
          pop
          pop
          exprpush(l1ptr)
          markstack(1)
          inptr := INC inptr
        ELSE
          extype := 3
        FI
      CASE 0 THEN
        execop(inptr^, PLW (#exprstack[etop - 1]), PLW (#exprstack[etop]), l1ptr)
        pop
        pop
        exprpush(l1ptr)
        inptr := INC inptr
      CASE 1 THEN
        IF inptr^
        CASE %85 %86 %CB %AA THEN
          execop(inptr^, PLW (#exprstack[etop - 1]), PLW (#exprstack[etop]), l1ptr)
          pop
          pop
          exprpush(l1ptr)
          markstack(1)
          inptr := INC inptr
        ELSE
          extype := 3
        FI
      FI
    FI
  END topisnum

  ! Applies the operator at inptr when the right operand is relocatable (type 1): only differences and comparisons
    within one section, as topisrel. !
  topisnumx PROCEDURE
  LOCAL
    ok BYTE
    unused WORD
  ENTRY
    IF inptr^ = %CB ORIF inptr^ = %AA THEN
      extype := 3
      RETURN
    FI
    IF exprstack[etop - 1].c
    CASE 2 THEN
      IF inptr^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          extype := 3
          RETURN
        FI
        getsymval(l2ptr, sp2)
        execop(%85, l2ptr, PLW (#exprstack[etop]), l2ptr)
        getsymval(l1ptr, sp2 - 1)
        execop(inptr^, l1ptr, l2ptr, l1ptr)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN extype := 1 FI
        exprpush(l1ptr)
        markstack(0)
        inptr := INC inptr
      ELSE
        extype := 3
      FI
    CASE 0 THEN
      IF inptr^ <> %85 THEN
        extype := 3
        RETURN
      FI
      execop(inptr^, PLW (#exprstack[etop - 1]), PLW (#exprstack[etop]), l1ptr)
      pop
      pop
      exprpush(l1ptr)
      markstack(1)
      inptr := INC inptr
    CASE 1 THEN
      IF inptr^
      CASE %86 %93 %92 %9A %99 %90 %98 THEN
        ok := samesect
        IF ok = 0 THEN
          extype := 3
          RETURN
        FI
        getsymval(l1ptr, sp2 - 1)
        execop(%85, l1ptr, PLW (#exprstack[etop - 1]), l1ptr)
        getsymval(l2ptr, sp2)
        execop(%85, l2ptr, PLW (#exprstack[etop]), l2ptr)
        execop(inptr^, l1ptr, l2ptr, l1ptr)
        pop2
        pop2
        pop
        pop
        IF sp2 = %FF THEN extype := 1 FI
        exprpush(l1ptr)
        markstack(0)
        inptr := INC inptr
      ELSE
        extype := 3
      FI
    FI
  END topisnumx

  ! One step of evalexpr: TRUE at the end of the expression (%18 or opbufptr), else the reduction by the type of the top
    of exprstack. !
  reduce PROCEDURE RETURNS (done BYTE)
  LOCAL
    unused1 WORD
    unused2 WORD
  ENTRY
    done := 0
    IF inptr^ = %18 ORIF inptr = opbufptr THEN
      done := TRUE
    ELSE
      IF exprstack[etop].c
      CASE 2 THEN topisrel
      CASE 0 THEN topisnum
      CASE 1 THEN topisnumx
      FI
    FI
  END reduce

  ! Computes the postfix expression from inptr on with the stacks of output.p: %20 byte, %21 word, %22 long
    constants, %23 a symbol (aliases followed; a constant, a field offset, a label: its address when placed, else
    pushed as a symbol), %25 and %45 give up (extype %FF). extype: 1 a constant, 2 relocatable, 3 invalid, 4
    empty, %FF not computable in pass 1. !
  evalexpr PROCEDURE
  LOCAL
    done BYTE
    n WORD
    p PSYM
  ENTRY
    etop := %FF
    sp2 := %FF
    extype := 4
    IF inptr^ = %17 THEN inptr := INC inptr FI
    DO
      IF inptr^
      CASE %45 %25 THEN
        extype := %FF
        EXIT
      CASE %21 THEN
        inptr := INC inptr
        templong1 := 0
        kvlo := 256 * WORD inptr^
        inptr := INC inptr
        kvlo += WORD inptr^
        exprpush(PLW (#templong1))
        markstack(0)
        IF extype = 4 THEN extype := 1 FI
        inptr := INC inptr
      CASE %20 THEN
        inptr := INC inptr
        templong1 := 0
        kvlo := WORD inptr^
        exprpush(PLW (#templong1))
        markstack(0)
        IF extype = 4 THEN extype := 1 FI
        inptr := INC inptr
      CASE %22 THEN
        inptr := INC inptr
        templong1 := 256 * WORD inptr^
        inptr := INC inptr
        templong1 += WORD inptr^
        inptr := INC inptr
        kvlo := 256 * WORD inptr^
        inptr := INC inptr
        kvlo += WORD inptr^
        exprpush(PLW (#templong1))
        markstack(0)
        IF extype = 4 THEN extype := 1 FI
        inptr := INC inptr
      CASE %23 THEN
        inptr := INC inptr
        n := 256 * WORD inptr^
        inptr := INC inptr
        n += WORD inptr^
        p := symaddr(n)
        IF p^.attr AND 4 = 0 THEN extype := %FF FI
        DO
          IF p^.kind
          CASE %6F %71 %6C %6E %6D %70 %72 THEN
            n := p^.vlo
            p := symaddr(p^.vlo)
            REPEAT
          FI
          IF p^.kind
          CASE %66 THEN
            exprpush(PLW (#p^.vhi))
            markstack(0)
            IF extype = 4 THEN extype := 1 FI
          CASE %69 %6A THEN
            p := symaddr(p^.vhi)
            templong1 := 0
            kvlo := p^.vlo
            exprpush(PLW (#templong1))
            markstack(0)
            IF extype = 4 THEN extype := 1 FI
          CASE %6B THEN
            IF p^.attr AND 1 <> 0 THEN
              jumpopt(BYTE p^.vhi)
              p := symaddr(n)
              templong1 := 0
              kvlo := p^.vlo
              exprpush(PLW (#templong1))
              markstack(0)
              IF extype = 4 THEN extype := 1 FI
            ELSE
              push2(n)
              templong1 := 0
              kvlo := 0
              exprpush(PLW (#templong1))
              markstack(2)
              IF extype <> %FF THEN extype := 2 FI
            FI
          FI
          EXIT
        OD
        inptr := INC inptr
      ELSE
        done := reduce
        IF done <> 0 ORIF extype = 4 ORIF extype = 3 THEN EXIT FI
      FI
      IF inptr = opbufptr THEN EXIT FI
    OD
  END evalexpr

  ! Parses a term: primaries joined by * / MOD AND and the shifts, the operators written behind their operands. !
  term PROCEDURE RETURNS (r BYTE)
  LOCAL
    op BYTE
  ENTRY
    r := primary
    IF r <> 0 THEN
      DO
        op := tok
        IF op
        CASE %87 %88 %A9 %A5 %CE %CF THEN
          advance
          r := primary
          putb(op)
          oprexprflag := TRUE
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
        op := tok
        IF op
        CASE %85 %86 %A4 %AB THEN
          advance
          r := term
          putb(op)
          oprexprflag := TRUE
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
        op := tok
        IF op
        CASE %90 %98 %93 %92 %9A %99 THEN
          advance
          r := sum
          putb(op)
          oprexprflag := TRUE
        ELSE
          EXIT
        FI
      OD
    FI
  END relation

  ! Parses an expression; a leading %D8 or %D9 (segment or offset of an address, segmented only: else warning %AA)
    is written in front of its own %17. !
  oprexpr PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF tok = %D8 ORIF tok = %D9 THEN
      IF segmode <> %FF THEN eolerror(%AA) FI
      opbufptr := PB (lastopbufptr)
      putb(tok)
      lastopbufptr := WORD opbufptr
      putb(%17)
      advance
    FI
    r := relation
  END oprexpr

  ! Parses an expression into opbuffer from opbufptr on and computes it: 1 and the value in res when it is a constant,
    else %FF. !
  evaluate PROCEDURE (res PLW) RETURNS (r BYTE)
  ENTRY
    inptr := opbufptr
    r := oprexpr
    IF r <> 0 THEN
      evalexpr
      IF extype = 1 THEN
        res^[0] := exprstack[etop].a
        res^[1] := exprstack[etop].b
        r := extype
      ELSE
        r := %FF
      FI
    ELSE
      r := %FF
    FI
  END evaluate

  ! evaluate from the start of opbuffer. !
  constexpr PROCEDURE (res PLW) RETURNS (r BYTE)
  ENTRY
    opbufptr := #opbuffer[0]
    r := evaluate(res)
  END constexpr

  ! evaluate behind the bytes already in opbuffer and removes the expression again. !
  speconstexpr PROCEDURE (res PLW) RETURNS (r BYTE)
  LOCAL
    save PB
  ENTRY
    save := opbufptr
    r := evaluate(res)
    opbufptr := save
  END speconstexpr

  ! Parses an operand expression into opbuffer (enclosed in %17 .. %18 when it needs a record): ok (TRUE: a symbol
    plus a constant), the symbol and the constant hi:lo. !
  operand3 PROCEDURE RETURNS (ok BYTE, sym WORD, hi WORD, lo WORD)
  ENTRY
    opbufptr := #opbuffer[0]
    lastopbufptr := WORD opbufptr
    putb(%17)
    inptr := opbufptr
    oprexprflag := 0
    ok := oprexpr
    IF ok <> 0 THEN
      evalexpr
      IF extype <> 3 THEN
        IF sp2 = 0 THEN
          sym := relstack[sp2]
          ok := TRUE
        FI
        IF etop = 0 THEN
          hi := exprstack[etop].a
          lo := exprstack[etop].b
        ELSE
          hi := 0
          lo := 0
        FI
      ELSE
        ok := 0
      FI
    FI
    IF oprexprflag = %FF THEN
      putb(%18)
      oprexprflag := 0
    ELSE
      deloprbyte
    FI
  END operand3
END expr

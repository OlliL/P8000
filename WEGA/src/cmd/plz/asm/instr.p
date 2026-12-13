! instr.p: /bin/as 0x5af2..0x6468 (PLZ/SYS), the sixth module of the overlay of pass 1, with its data 0x5ea2..0x5f28:
  a line of the source (line: a label, a directive, an instruction) and an instruction with its operands (oper,
  operand, address, flags), its form looked up in optab by the classes of the operands (matchop, findop, emitop).
  Names are ours (3.1b), the data: DATA.md. !

instr MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  ALIGN := 1

TYPE
  PB ^BYTE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  OPE RECORD [a WORD form cl BYTE]
  PAIR ARRAY [2 BYTE]
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (BYTE)
  advpc PROCEDURE (WORD)
  outcw PROCEDURE (BYTE WORD)
  flush PROCEDURE
  putb PROCEDURE (BYTE)
  lines PROCEDURE
  warn PROCEDURE (BYTE)
  putc2 PROCEDURE (BYTE)
  unary PROCEDURE RETURNS (BYTE)
  deref PROCEDURE (WORD BYTE) RETURNS (WORD)
  advance PROCEDURE
  pname PROCEDURE (BYTE)
  advance2 PROCEDURE
  jmpop PROCEDURE (BYTE)
  dob3f8 PROCEDURE
  ifstart PROCEDURE
  exitstmt PROCEDURE
  repeatstmt PROCEDURE
  directive PROCEDURE
  datastmt PROCEDURE
  seenline BYTE
  delb PROCEDURE
  nkind BYTE
  tattr BYTE
  condcode BYTE
  exprrec BYTE
  sects ARRAY [15 SECT]
  tkind BYTE
  tval WORD
  tsym WORD
  prevlab WORD
  exprbeg WORD
  absmode BYTE
  cursect BYTE
  optab ARRAY [1 OPE]
  opcls ARRAY [1 PAIR]
  clsnm ARRAY [1 PAIR]
  clslen ARRAY [1 BYTE]
  segmode BYTE
  curpc WORD
  ibuf ARRAY [128 BYTE]
  buf2 ARRAY [6 BYTE]
  oplim PB
  ibufp PB
  opp PB

GLOBAL
  opdirect BYTE
  shortseg BYTE
  xbyte BYTE
  xbflag BYTE
  opkind BYTE

GLOBAL

  ! Whether the operand classes in buf2 match the form i of optab (opcls: two classes per form, %FF continues with
    the next form; clsnm: the codes a class accepts). Sets opdirect when the form has a direct address (class 5 or
    6). !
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
    opdirect := 0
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
        IF c = 5 ORIF c = 6 THEN opdirect := TRUE FI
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

  ! The optab entry of the instruction t whose form matches the operands (its entries: vlo the first, vhi the
    count); 0 when none. !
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
      IF opp > oplim THEN EXIT FI
      opp^ := 0
      opp := INC opp
    OD
    base := p^.vlo
    cnt := p^.vhi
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

  ! Writes the instruction t: the length of its class (2 more for a direct address when segmented, not for a short
    segment address), the extra byte (xbyte) when it has one, the address record and record %16 with the optab
    index, then ibuf. Error %5B and a dummy of 4 bytes when no form matches. !
  emitop PROCEDURE (t WORD)
  LOCAL
    ix WORD
    len WORD
    cl BYTE
  ENTRY
    ix := findop(t)
    curpc := alignpc(curpc, %74)
    cl := optab[ix].cl
    len := WORD clslen[cl]
    IF segmode = %FF ANDIF opdirect = %FF ANDIF shortseg = 0 ANDIF cl <> %51 ANDIF cl <> %52 THEN len += 2 FI
    IF ix = 0 THEN
      error(%5B)
      ibufp := #ibuf[0]
      advpc(4)
      outcw(%16, ix)
    ELSE
      IF xbflag = %FF THEN
        putb(%20)
        putb(xbyte)
        xbflag := 0
      FI
      advpc(len)
      outcw(%16, ix)
      flush
    FI
  END emitop

  ! Defines the label of the line (the current token) at curpc in the current section; an alias is followed, an
    undefined name becomes a label (kind %6B). Labels on the same place are chained (prevlab: kind %6E). Error %63
    for a name that cannot be a label. !
  deflabel PROCEDURE
  LOCAL
    p PSYM
    n WORD
    m BYTE
  ENTRY
    n := tsym
    p := symaddr(n)
    DO
      IF p^.kind
      CASE %6D %6E THEN
        lines
        error(%63)
        RETURN
      CASE %6C THEN
        n := p^.vlo
        p := symaddr(n)
      CASE %79 THEN
        p^.kind := %6B
        EXIT
      ELSE
        n := deref(n, %80)
        p := symaddr(n)
        IF p^.kind = %79 THEN p^.kind := %6B FI
        EXIT
      FI
    OD
    IF prevlab <> 0 THEN
      p := symaddr(prevlab)
      p^.kind := %6E
      p^.vlo := n
    FI
    p := symaddr(n)
    p^.vhi := WORD cursect
    p^.vlo := curpc
    p^.grp := sects[cursect].g
    p^.attr := p^.attr OR 4 OR absmode
    m := %10 OR 8
    IF p^.attr AND m = 0 THEN p^.attr := p^.attr OR %80 FI
    prevlab := n
  END deflabel

  ! A list of flags (kind %65) ORed into one byte (%20 and the byte into ibuf); error %5C when one repeats. !
  flags PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    f := 0
    DO
      IF BYTE tval AND FALSE AND f <> 0 THEN error(%5C) FI
      f := BYTE tval OR f
      advance
      IF tkind <> %65 THEN EXIT FI
    OD
    putb(%20)
    putb(f)
  END flags

  ! An operand behind # (an immediate value, %44): <<seg>>value (%48, segmented only, else warning %AA), %D3 %D4
    (guess: the high or low half), else an expression. !
  operand PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 1
    advance
    IF tkind
    CASE %95 THEN
      IF segmode <> %FF THEN warn(%AA) FI
      putb(%48)
      shortseg := TRUE
      advance
      r := unary
      IF tkind <> %95 THEN
        warn(%AB)
      ELSE
        advance
      FI
    CASE %D3 %D4 THEN
      ibufp := PB (exprbeg)
      putb(tkind)
      exprbeg := WORD ibufp
      putb(%17)
      advance
      r := unary
    ELSE
      r := unary
    FI
    IF r <> 0 THEN putc2(%44) FI
  END operand

  ! An address operand behind a register name: @reg or reg(index) or reg(#disp) (%45 %46), else the register
    itself (%48 %49 segmented, %54 %55 not). !
  address PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 1
    pname(0)
    advance
    IF tkind = %89 ANDIF (nkind = %54 ORIF nkind = %8E) THEN
      IF segmode = %FF ANDIF opkind <> %55 THEN warn(%5C) FI
      delb
      exprbeg := WORD ibufp
      putb(%17)
      advance
      IF tkind = %54 THEN
        pname(%FF)
        advance
        putc2(%46)
      ELSE
        advance
        r := unary
        IF r <> 0 THEN putc2(%45) FI
      FI
      IF tkind <> %8A THEN
        error(%28)
      ELSE
        advance
      FI
    ELSE
      IF segmode = %FF THEN
        IF opkind = %54 THEN putc2(%48) ELSE putc2(%49) FI
      ELSE
        IF opkind = %54 THEN putc2(%54) ELSE putc2(%55) FI
      FI
    FI
  END address

  ! One operand into buf2 (its class) and ibuf (its value): # immediate, register pairs and flags, @ indirect,
    condition codes (condcode), registers, an expression or a direct address (%52), addr(reg) (%43). Returns 0
    when the operand is wrong. !
  oper PROCEDURE RETURNS (r BYTE)
  LOCAL
    f BYTE
  ENTRY
    exprbeg := WORD ibufp
    putb(%17)
    exprrec := 0
    r := 1
    opkind := tkind
    DO
      IF tkind
      CASE %8E THEN r := operand
      CASE %64 THEN
        putc2(opkind)
        f := BYTE tval
        DO
          advance
          IF tkind <> %64 THEN EXIT FI
          f := BYTE tval OR f
        OD
        putb(%20)
        putb(f)
      CASE %65 THEN
        putc2(opkind)
        flags
      CASE %8F THEN
        advance
        IF segmode = %FF THEN
          IF tkind = %54 THEN
            putc2(%47)
          ELSE
            IF tkind = %55 THEN putc2(%41) ELSE error(%5C) FI
          FI
          pname(%FF)
          advance
        ELSE
          IF tkind = %54 THEN
            putc2(%41)
            pname(%FF)
            advance
          ELSE
            IF ALIGN = 0 THEN
              IF tkind = %55 THEN
                putc2(%42)
                pname(%FF)
                advance
              ELSE
                r := unary
                IF r <> 0 THEN putc2(%40) FI
              FI
            ELSE
              error(%5C)
            FI
          FI
        FI
      CASE %58 %5D %59 %5B %61 %62 %63 %5F %60 THEN
        condcode := tattr
        putc2(opkind)
        pname(0)
        advance
      CASE %54 %55 THEN r := address
      CASE %56 %57 THEN
        putc2(opkind)
        pname(0)
        advance
      CASE %51 %52 %53 THEN r := 0
      ELSE
        IF tkind = %95 THEN
          IF segmode = 0 THEN warn(%AA) FI
          shortseg := TRUE
          putb(%48)
          advance
        FI
        r := unary
        IF r <> 0 THEN
          IF shortseg = %FF THEN
            IF tkind <> %95 THEN error(%AB) ELSE advance FI
          FI
          IF tkind = %89 ANDIF nkind = %54 THEN
            IF exprrec = %FF THEN
              putb(%18)
              exprrec := 0
            ELSE
              delb
            FI
            advance
            pname(%FF)
            putc2(%43)
            advance
            IF tkind <> %8A THEN
              error(%28)
              r := 0
            ELSE
              advance
            FI
            RETURN
          ELSE
            putc2(%52)
          FI
        FI
      FI
      EXIT
    OD
    IF exprrec = %FF THEN
      putb(%18)
      exprrec := 0
    ELSE
      delb
    FI
  END oper

  ! An instruction: its operands (tattr is their number; kind %5E has an extra byte in grp), then emitop. !
  instruction PROCEDURE
  LOCAL
    n BYTE
    t WORD
    p PSYM
  ENTRY
    ibufp := #ibuf[0]
    opp := #buf2[0]
    n := tattr
    t := tsym
    IF tkind = %5E THEN
      p := symaddr(tsym)
      xbyte := p^.grp
      xbflag := TRUE
    FI
    advance
    shortseg := 0
    DO
      IF n = 0 THEN EXIT FI
      n -= 1
      IF oper = 0 THEN EXIT FI
    OD
    emitop(t)
  END instruction

  ! One line of the source: a label (name:), DO, IF, EXIT, REPEAT, JPR/CALLR (jmpop), an instruction, a directive,
    a data line (BVAL, WVAL, LVAL); warning %5B for anything else. seenline after the first. !
  line PROCEDURE
  LOCAL
    unused WORD
  ENTRY
    IF nkind = %91 THEN
      deflabel
      advance2
      RETURN
    FI
    IF tkind <> %A2 THEN
      lines
      prevlab := 0
    FI
    IF tkind
    CASE %A2 THEN dob3f8
    CASE %A0 THEN ifstart
    CASE %AF THEN exitstmt
    CASE %BB THEN repeatstmt
    CASE %A8 THEN RETURN
    CASE %DA %DB THEN jmpop(tkind)
    CASE %51 %5E THEN instruction
    CASE %53 THEN directive
    CASE %52 THEN datastmt
    ELSE
      warn(%5B)
      advance
    FI
    IF seenline = 0 THEN seenline := TRUE FI
  END line
END instr

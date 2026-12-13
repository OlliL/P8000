! instr.p: /bin/as 0x5af2..0x6468 (PLZ/SYS), the sixth module of the overlay of pass 1, with its data 0x5ea2..0x5f28:
  a line of the source (line: a label, a directive, an asminstruction) and an asminstruction with its operands (oper,
  operand, address, makemode), its form looked up in optab by the classes of the operands (matchop, findop, emitop).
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
  iputopr PROCEDURE
  putb PROCEDURE (BYTE)
  iputeols PROCEDURE
  eolerror PROCEDURE (BYTE)
  putc2 PROCEDURE (BYTE)
  oprexpr PROCEDURE RETURNS (BYTE)
  mchecksame PROCEDURE (WORD BYTE) RETURNS (WORD)
  advance PROCEDURE
  pname PROCEDURE (BYTE)
  labelscan PROCEDURE
  jmpop PROCEDURE (BYTE)
  dob3f8 PROCEDURE
  ifstart PROCEDURE
  exitstmt PROCEDURE
  repeatstmt PROCEDURE
  directive PROCEDURE
  datastmt PROCEDURE
  seencode BYTE
  deloprbyte PROCEDURE
  nexttok BYTE
  sflags BYTE
  condcode BYTE
  oprexprflag BYTE
  sectab ARRAY [15 SECT]
  tok BYTE
  slocation WORD
  curid WORD
  lastlabelid WORD
  lastopbufptr WORD
  locmode BYTE
  sc BYTE
  optab ARRAY [1 OPE]
  opcls ARRAY [1 PAIR]
  clsnm ARRAY [1 PAIR]
  sizetable ARRAY [1 BYTE]
  segmode BYTE
  lc WORD
  opbuffer ARRAY [128 BYTE]
  oprbuf ARRAY [6 BYTE]
  endopr PB
  opbufptr PB
  oprptr PB

GLOBAL
  opdirect BYTE
  shortseg BYTE
  xbyte BYTE
  xbflag BYTE
  opkind BYTE

GLOBAL

  ! Whether the operand classes in oprbuf match the form i of optab (opcls: two classes per form, %FF continues with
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
        IF oprbuf[n] = clsnm[c][k] THEN
          j += 1
          n += 1
          REPEAT FROM outer
        FI
        k += 1
        IF k >= 2 THEN RETURN FI
      OD
    OD
    IF oprbuf[n] = 0 THEN r := 1 FI
  END matchop

  ! The optab entry of the asminstruction t whose form matches the operands (its entries: vlo the first, vhi the
    stb0index); 0 when none. !
  findop PROCEDURE (t WORD) RETURNS (r WORD)
  LOCAL
    i WORD
    base WORD
    RET_BYTE WORD
    m BYTE
    p PSYM
  ENTRY
    p := symaddr(t)
    DO
      IF oprptr > endopr THEN EXIT FI
      oprptr^ := 0
      oprptr := INC oprptr
    OD
    base := p^.vlo
    RET_BYTE := p^.vhi
    i := 0
    DO
      IF i >= RET_BYTE THEN
        r := 0
        EXIT
      FI
      r := base + i
      m := matchop(optab[r].form)
      IF m = 1 THEN EXIT FI
      i += 1
    OD
  END findop

  ! Writes the asminstruction t: the length of its class (2 more for a direct address when segmented, not for a short
    segment address), the extra byte (xbyte) when it has one, the address record and record %16 with the optab
    index, then opbuffer. Error %5B and a dummy of 4 bytes when no form matches. !
  emitop PROCEDURE (t WORD)
  LOCAL
    ix WORD
    len WORD
    cl BYTE
  ENTRY
    ix := findop(t)
    lc := alignpc(lc, %74)
    cl := optab[ix].cl
    len := WORD sizetable[cl]
    IF segmode = %FF ANDIF opdirect = %FF ANDIF shortseg = 0 ANDIF cl <> %51 ANDIF cl <> %52 THEN len += 2 FI
    IF ix = 0 THEN
      error(%5B)
      opbufptr := #opbuffer[0]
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
      iputopr
    FI
  END emitop

  ! Defines the label of the line (the current token) at lc in the current section; an alias is followed, an
    undefined name becomes a label (kind %6B). Labels on the same place are chained (lastlabelid: kind %6E). Error %63
    for a name that cannot be a label. !
  deflabel PROCEDURE
  LOCAL
    p PSYM
    n WORD
    m BYTE
  ENTRY
    n := curid
    p := symaddr(n)
    DO
      IF p^.kind
      CASE %6D %6E THEN
        iputeols
        error(%63)
        RETURN
      CASE %6C THEN
        n := p^.vlo
        p := symaddr(n)
      CASE %79 THEN
        p^.kind := %6B
        EXIT
      ELSE
        n := mchecksame(n, %80)
        p := symaddr(n)
        IF p^.kind = %79 THEN p^.kind := %6B FI
        EXIT
      FI
    OD
    IF lastlabelid <> 0 THEN
      p := symaddr(lastlabelid)
      p^.kind := %6E
      p^.vlo := n
    FI
    p := symaddr(n)
    p^.vhi := WORD sc
    p^.vlo := lc
    p^.grp := sectab[sc].g
    p^.attr := p^.attr OR 4 OR locmode
    m := %10 OR 8
    IF p^.attr AND m = 0 THEN p^.attr := p^.attr OR %80 FI
    lastlabelid := n
  END deflabel

  ! A list of makemode (kind %65) ORed into one byte (%20 and the byte into opbuffer); error %5C when one repeats. !
  makemode PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    f := 0
    DO
      IF BYTE slocation AND FALSE AND f <> 0 THEN error(%5C) FI
      f := BYTE slocation OR f
      advance
      IF tok <> %65 THEN EXIT FI
    OD
    putb(%20)
    putb(f)
  END makemode

  ! An operand behind # (an immediate value, %44): <<seg>>value (%48, segmented only, else warning %AA), %D3 %D4
    (guess: the high or low half), else an expression. !
  operand PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 1
    advance
    IF tok
    CASE %95 THEN
      IF segmode <> %FF THEN eolerror(%AA) FI
      putb(%48)
      shortseg := TRUE
      advance
      r := oprexpr
      IF tok <> %95 THEN
        eolerror(%AB)
      ELSE
        advance
      FI
    CASE %D3 %D4 THEN
      opbufptr := PB (lastopbufptr)
      putb(tok)
      lastopbufptr := WORD opbufptr
      putb(%17)
      advance
      r := oprexpr
    ELSE
      r := oprexpr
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
    IF tok = %89 ANDIF (nexttok = %54 ORIF nexttok = %8E) THEN
      IF segmode = %FF ANDIF opkind <> %55 THEN eolerror(%5C) FI
      deloprbyte
      lastopbufptr := WORD opbufptr
      putb(%17)
      advance
      IF tok = %54 THEN
        pname(%FF)
        advance
        putc2(%46)
      ELSE
        advance
        r := oprexpr
        IF r <> 0 THEN putc2(%45) FI
      FI
      IF tok <> %8A THEN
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

  ! One operand into oprbuf (its class) and opbuffer (its value): # immediate, register pairs and makemode, @ indirect,
    condition codes (condcode), registers, an expression or a direct address (%52), addr(reg) (%43). Returns 0
    when the operand is wrong. !
  oper PROCEDURE RETURNS (r BYTE)
  LOCAL
    f BYTE
  ENTRY
    lastopbufptr := WORD opbufptr
    putb(%17)
    oprexprflag := 0
    r := 1
    opkind := tok
    DO
      IF tok
      CASE %8E THEN r := operand
      CASE %64 THEN
        putc2(opkind)
        f := BYTE slocation
        DO
          advance
          IF tok <> %64 THEN EXIT FI
          f := BYTE slocation OR f
        OD
        putb(%20)
        putb(f)
      CASE %65 THEN
        putc2(opkind)
        makemode
      CASE %8F THEN
        advance
        IF segmode = %FF THEN
          IF tok = %54 THEN
            putc2(%47)
          ELSE
            IF tok = %55 THEN putc2(%41) ELSE error(%5C) FI
          FI
          pname(%FF)
          advance
        ELSE
          IF tok = %54 THEN
            putc2(%41)
            pname(%FF)
            advance
          ELSE
            IF ALIGN = 0 THEN
              IF tok = %55 THEN
                putc2(%42)
                pname(%FF)
                advance
              ELSE
                r := oprexpr
                IF r <> 0 THEN putc2(%40) FI
              FI
            ELSE
              error(%5C)
            FI
          FI
        FI
      CASE %58 %5D %59 %5B %61 %62 %63 %5F %60 THEN
        condcode := sflags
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
        IF tok = %95 THEN
          IF segmode = 0 THEN eolerror(%AA) FI
          shortseg := TRUE
          putb(%48)
          advance
        FI
        r := oprexpr
        IF r <> 0 THEN
          IF shortseg = %FF THEN
            IF tok <> %95 THEN error(%AB) ELSE advance FI
          FI
          IF tok = %89 ANDIF nexttok = %54 THEN
            IF oprexprflag = %FF THEN
              putb(%18)
              oprexprflag := 0
            ELSE
              deloprbyte
            FI
            advance
            pname(%FF)
            putc2(%43)
            advance
            IF tok <> %8A THEN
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
    IF oprexprflag = %FF THEN
      putb(%18)
      oprexprflag := 0
    ELSE
      deloprbyte
    FI
  END oper

  ! An asminstruction: its operands (sflags is their number; kind %5E has an extra byte in grp), then emitop. !
  asminstruction PROCEDURE
  LOCAL
    n BYTE
    t WORD
    p PSYM
  ENTRY
    opbufptr := #opbuffer[0]
    oprptr := #oprbuf[0]
    n := sflags
    t := curid
    IF tok = %5E THEN
      p := symaddr(curid)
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
  END asminstruction

  ! One line of the source: a label (name:), DO, IF, EXIT, REPEAT, JPR/CALLR (jmpop), an asminstruction, a directive,
    a data line (BVAL, WVAL, LVAL); warning %5B for anything else. seencode after the first. !
  line PROCEDURE
  LOCAL
    unused WORD
  ENTRY
    IF nexttok = %91 THEN
      deflabel
      labelscan
      RETURN
    FI
    IF tok <> %A2 THEN
      iputeols
      lastlabelid := 0
    FI
    IF tok
    CASE %A2 THEN dob3f8
    CASE %A0 THEN ifstart
    CASE %AF THEN exitstmt
    CASE %BB THEN repeatstmt
    CASE %A8 THEN RETURN
    CASE %DA %DB THEN jmpop(tok)
    CASE %51 %5E THEN asminstruction
    CASE %53 THEN directive
    CASE %52 THEN datastmt
    ELSE
      eolerror(%5B)
      advance
    FI
    IF seencode = 0 THEN seencode := TRUE FI
  END line
END instr

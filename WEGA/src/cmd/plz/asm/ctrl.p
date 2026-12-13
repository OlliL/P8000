! ctrl.p: /bin/as 0xa44a..0xb552 (PLZ/SYS), the fifteenth module of the overlay of pass 1, with its data
  0x6352..0x6472: the directives (directive: SECTION, ORG, the listing switches, conditional assembly with its
  blocks, CODE/DATA) and the structured statements of PLZ/ASM (IF/ELSE/FI with the condition codes, DO/OD, EXIT,
  REPEAT) with their generated labels (newlab, setlbl). Names are guesses; names of variables of other modules are
  placeholders (xADDR). !

ctrl MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  ALIGN := 1

TYPE
  PB ^BYTE
  BA ARRAY [1 BYTE]
  PBA ^BA
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  ladd PROCEDURE (PLW PLW PLW)
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  advance PROCEDURE
  savepc PROCEDURE
  switchto PROCEDURE (BYTE)
  operand3 PROCEDURE RETURNS (BYTE WORD WORD WORD)
  lines PROCEDURE
  outb PROCEDURE (BYTE)
  outpc PROCEDURE
  stmt PROCEDURE
  line PROCEDURE
  jumpopt PROCEDURE (BYTE)
  datasect PROCEDURE (BYTE)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  x5a24 WORD
  newsym PROCEDURE RETURNS (WORD)
  jmpdir PROCEDURE (WORD BYTE)
  copy PROCEDURE (PB PB WORD)
  oper PROCEDURE RETURNS (BYTE)
  emitop PROCEDURE (WORD)
  skip2 PROCEDURE
  resetbuf PROCEDURE
  condcode BYTE
  symcpb WORD
  symcpl WORD
  symcp WORD
  x5a2c WORD
  x5a42 WORD
  lastop BYTE
  ibuf ARRAY [128 BYTE]
  buf2 ARRAY [6 BYTE]
  ibufp PB
  opp PB
  x5a4e BYTE
  inlocal BYTE
  x5a79 BYTE
  x5a7a BYTE
  sects ARRAY [15 SECT]
  nsects BYTE
  segmode BYTE
  symp PSYM
  tcls BYTE
  tkind BYTE
  tattr BYTE
  nlflags BYTE
  tvalhi WORD
  tval WORD
  x5a1a WORD
  tsym WORD
  sechead2 WORD
  curpc WORD
  pcsent BYTE
  absmode BYTE
  x5a54 LW
  x5a5a WORD
  sechead0 WORD
  sechead1 WORD
  x5a73 BYTE
  cursect BYTE
  x5a78 BYTE

GLOBAL
  x6352 BYTE

GLOBAL
  iscond PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF x6352 <> 0 ANDIF tkind = %53 ANDIF tval = %F1 THEN r := TRUE FI
  END iscond

  orgstmt PROCEDURE (m BYTE)
  LOCAL
    ok BYTE
    sym WORD
    v LW
    p PSYM
  ENTRY
    IF x5a5a = 0 THEN error(%3D) FI
    advance
    savepc
    IF nlflags AND 1 <> 0 THEN
      ok := TRUE
    ELSE
      ok, sym, x5a54[0], x5a54[1] := operand3
      IF ok <> 0 THEN
        IF ok = %FF THEN
          ok := 1
          p := symaddr(sym)
          IF p^.attr AND 4 <> 0 THEN
            v[0] := 0
            v[1] := p^.vlo
            ladd(#x5a54, #v, #x5a54)
            IF x5a54[0] <> 0 THEN error(%6E) FI
          ELSE
            ok := %FF
          FI
        FI
      ELSE
        error(%6E)
        RETURN
      FI
    FI
    pcsent := 0
    IF absmode = 0 ANDIF cursect <> %FF ANDIF sects[cursect].f < curpc THEN sects[cursect].f := curpc FI
    absmode := m
    IF ok <> %FF THEN
      curpc := x5a54[1]
    ELSE
      IF absmode = 0 THEN
        curpc := sects[cursect].c
      ELSE
        curpc := sects[cursect].b
      FI
    FI
  END orgstmt

  skipblk PROCEDURE
  LOCAL
    t WORD
    depth WORD
  ENTRY
    depth := 0
    DO
      IF tkind
      CASE %7D THEN
        warn(%B6)
        warn(%C7)
        EXIT
      CASE %53 THEN
        t := tval
        advance
        IF t
        CASE %E3 THEN
          depth += 1
          advance
          IF tkind = %53 ANDIF tval = %EB THEN advance FI
        CASE %E1 THEN
          IF depth = 0 THEN EXIT FI
        CASE %E2 THEN
          IF depth > 0 THEN
            depth -= 1
          ELSE
            x5a1a -= 1
            EXIT
          FI
        ELSE
        FI
      ELSE
        advance
      FI
    OD
  END skipblk

  condval PROCEDURE RETURNS (r BYTE)
  LOCAL
    p PSYM
  ENTRY
    r := 0
    p := symaddr(tsym)
    IF p <> NIL THEN
      tvalhi := p^.vhi
      tval := p^.vlo
      tattr := p^.attr
    FI
    IF tcls
    CASE %51 THEN
      IF tvalhi OR tval <> 0 THEN r := 1 FI
      RETURN
    CASE %52 THEN
      IF tattr AND 4 <> 0 THEN r := 1 FI
      RETURN
    CASE %54 THEN RETURN
    CASE %50 THEN
      IF tkind = %53 THEN
        IF tval
        CASE %EA THEN
          IF segmode <> 0 THEN r := 1 FI
          RETURN
        CASE %E5 THEN
          IF segmode = 0 THEN r := 1 FI
          RETURN
        ELSE
        FI
      FI
    FI
    warn(%B7)
    r := %FF
  END condval

  secstmt PROCEDURE
  LOCAL
    kind BYTE
    c BYTE
    q PBA
    t WORD
  ENTRY
    IF x5a5a = 0 THEN error(%3D) FI
    advance
    savepc
    IF x5a78 = %FF THEN x5a73 := cursect FI
    x5a78 := 0
    IF tattr AND 4 <> 0 THEN
      IF sects[tvalhi].a <> tsym THEN
        warn(%63)
        RETURN
      FI
      switchto(BYTE tvalhi)
      IF ALIGN = 0 THEN
        IF tsym <> sechead0 ANDIF tsym <> sechead1 ANDIF tsym <> sechead2 THEN
          t := tval
          advance
          IF t <> tvalhi ORIF tattr AND 4 = 0 THEN warn(%B4) FI
        FI
      FI
    ELSE
      IF nsects >= 15 THEN
        error(%BA)
        advance
        RETURN
      FI
      symp := symaddr(tsym)
      symp^.vhi := WORD nsects
      switchto(nsects)
      symp^.attr := tattr OR 4
      sects[nsects].a := tsym
      kind := 1
      q := PBA (WORD symp + 8)
      IF q^[symp^.len - 2] = %5F THEN
        c := q^[symp^.len - 1] OR %20
        IF c = %62 THEN
          kind := 2
        ELSE
          IF c = %70 THEN kind := 0 FI
        FI
      FI
      IF ALIGN = 0 THEN
        t := tsym
        advance
        IF tsym = sechead0 ORIF tsym = sechead1 ORIF tsym = sechead2 THEN
          symp := symaddr(t)
          symp^.vlo := tvalhi
          IF tsym = sechead0 THEN
            kind := 0
          ELSE
            IF tsym = sechead1 THEN kind := 2 ELSE kind := 1 FI
          FI
        ELSE
          warn(%B5)
        FI
      FI
      sects[nsects].e := kind
      nsects += 1
    FI
    advance
  END secstmt
  ifblk PROCEDURE
  LOCAL
    sv7a BYTE
    sv78 BYTE
    sv74 BYTE
  ENTRY
    advance
    IF x5a24 <> 0 ANDIF x6352 = 0 THEN
      sv7a := x5a7a
      sv78 := x5a78
      x5a78 := 0
      sv74 := cursect
      x6352 := TRUE
      DO
        IF tkind
        CASE %7D THEN
          warn(%C7)
          EXIT
        CASE %A8 THEN EXIT
        CASE %53 THEN
          IF tval
          CASE %F1 THEN
            lines
            advance
            lines
            EXIT
          CASE %F0 THEN
            advance
            REPEAT
          ELSE
          FI
        FI
        stmt
      OD
      x5a7a := sv7a
      x6352 := 0
      savepc
      x5a78 := sv78
      switchto(sv74)
    FI
  END ifblk

  listctl PROCEDURE
  LOCAL
    neg BYTE
  ENTRY
    IF tval = %E4 THEN neg := TRUE ELSE neg := 0 FI
    IF nlflags AND 2 <> 0 THEN
      IF neg = %FF THEN
        x5a4e -= 1
        IF x5a4e = 0 THEN
          outb(%19)
          outb(%40)
        FI
      ELSE
        IF x5a4e = 0 THEN
          outb(%1A)
          outb(%19)
          outb(0)
        FI
        x5a4e += 1
      FI
      advance
    ELSE
      advance
      DO
        IF tkind <> %53 ORIF tval <= %EC THEN
          error(%B9)
          EXIT
        FI
        outb(%19)
        IF tval
        CASE %ED THEN
          IF neg = %FF THEN outb(%41) ELSE outb(1) FI
        CASE %EE THEN
          IF neg = %FF THEN outb(2) ELSE outb(%42) FI
        FI
        IF nlflags AND 2 <> 0 THEN
          advance
          EXIT
        FI
        advance
      OD
    FI
  END listctl

  directive PROCEDURE
  LOCAL
    c BYTE
    s74 BYTE
    s78 BYTE
  ENTRY
    lines
    IF nlflags AND 1 = 0 THEN error(%B9) FI
    IF tval
    CASE %E9 THEN secstmt
    CASE %E4 %EC THEN listctl
    CASE %E6 THEN
      outb(%19)
      outb(%80)
      outb(%1A)
      advance
    CASE %E0 THEN
      jumpopt(cursect)
      orgstmt(1)
    CASE %E7 THEN
      jumpopt(cursect)
      orgstmt(0)
    CASE %E8 THEN
      IF x5a5a = 0 THEN error(%3D) FI
      advance
      savepc
      IF x6352 <> 0 THEN
        switchto(0)
      ELSE
        x5a78 := TRUE
        datasect(x5a73)
      FI
    CASE %E3 THEN
      advance
      c := condval
      advance
      IF tkind = %53 ANDIF tval = %EB THEN advance FI
      IF c <> %FF THEN
        x5a1a += 1
        IF c = 0 THEN skipblk FI
      FI
    CASE %E1 THEN
      IF x5a1a <= 0 THEN
        warn(%B6)
        advance
      ELSE
        advance
        skipblk
      FI
    CASE %E2 THEN
      IF x5a1a <= 0 THEN warn(%B6) ELSE x5a1a -= 1 FI
      advance
    CASE %EB THEN
      warn(%B6)
      advance
    CASE %E5 THEN
      IF segmode = %FF THEN error(%B8) FI
      advance
    CASE %EA THEN
      IF x5a79 = %FF THEN error(%B8) FI
      segmode := TRUE
      advance
    CASE %F0 THEN ifblk
    CASE %F1 THEN
      advance
      IF x5a24 = 0 THEN
        IF x5a5a = 0 THEN
          warn(%3D)
        ELSE
          IF inlocal <> 0 THEN
            warn(%47)
          ELSE
            s74 := cursect
            s78 := x5a78
            curpc := alignpc(curpc, %74)
            outpc
            DO
              IF tkind
              CASE %A8 %7D THEN EXIT
              CASE %53 THEN
                IF tval = %F1 THEN
                  advance
                ELSE
                  IF tval = %F0 THEN
                    advance
                    EXIT
                  ELSE
                    directive
                  FI
                FI
              ELSE
                line
              FI
            OD
            lines
            savepc
            x5a78 := s78
            switchto(s74)
          FI
        FI
      FI
    CASE %F2 THEN
      IF curpc AND 1 <> 0 THEN curpc += 1 FI
      outpc
      advance
    ELSE
      warn(%FF)
      advance
    FI
  END directive
  newlab PROCEDURE RETURNS (n WORD)
  ENTRY
    n := newsym
    symp^.kind := %6B
    IF absmode = 1 THEN symp^.attr := 1 ELSE symp^.attr := 0 FI
    symp^.vhi := 0
    symp^.vlo := 0
  END newlab

  setlbl PROCEDURE (n WORD)
  ENTRY
    IF n <> 0 THEN
      symp := symaddr(n)
      symp^.attr := symp^.attr OR 4
      symp^.vhi := WORD cursect
      IF ALIGN = 1 ANDIF curpc AND 1 <> 0 THEN curpc += 1 FI
      symp^.vlo := curpc
      symp^.grp := sects[cursect].g
    FI
  END setlbl

  exitstmt PROCEDURE
  LOCAL
    n WORD
  ENTRY
    advance
    IF tkind <> %B0 THEN
      n := x5a2c
      IF n = 0 THEN
        error(%17)
        RETURN
      FI
    ELSE
      advance
      n := tsym
      advance
    FI
    symp := symaddr(n)
    DO
      IF symp^.kind <> %6E ANDIF symp^.kind <> %6C THEN EXIT FI
      symp := symaddr(symp^.vlo)
    OD
    IF symp^.kind <> %6D THEN
      error(%17)
    ELSE
      jmpdir(symp^.vhi, 0)
    FI
  END exitstmt

  repeatstmt PROCEDURE
  LOCAL
    n WORD
  ENTRY
    advance
    IF tkind <> %B0 THEN
      n := x5a2c
      IF n = 0 THEN
        error(%16)
        RETURN
      FI
    ELSE
      advance
      n := tsym
      advance
    FI
    symp := symaddr(n)
    DO
      IF symp^.kind <> %6E ANDIF symp^.kind <> %6C THEN EXIT FI
      symp := symaddr(symp^.vlo)
    OD
    IF symp^.kind <> %6D THEN
      error(%16)
    ELSE
      jmpdir(n, 0)
    FI
  END repeatstmt

  ifstmt PROCEDURE (op BYTE)
  LOCAL
    cc WORD
    lelse WORD
    lend WORD
    lfi WORD
    r BYTE
    save1 ARRAY [128 BYTE]
    save2 ARRAY [6 BYTE]
    s98 PB
    s96 PB
  ENTRY
    IF op
    CASE %57 THEN cc := symcpb
    CASE %48 %54 THEN cc := symcp
    CASE %52 %40 %41 THEN
      IF ALIGN = 0 THEN cc := symcpb ELSE error(%21) FI
    CASE %49 %55 THEN
      IF ALIGN = 0 THEN error(%21) ELSE cc := symcpl FI
    ELSE
      cc := symcp
    FI
    s96 := ibufp
    s98 := opp
    copy(#ibuf[0], #save1[0], 128)
    copy(#buf2[0], #save2[0], 5)
    lelse := 0
    lend := 0
    lfi := newlab
    outer: DO
      IF tkind
      CASE %AD %AE %A1 THEN
        IF lelse <> 0 THEN
          lines
          jmpdir(lfi, 0)
          setlbl(lend)
        FI
        IF tkind <> %AD THEN EXIT FI
        lelse := newlab
        lend := newlab
        advance
        ibufp := s96
        opp := s98
        copy(#save1[0], #ibuf[0], 128)
        copy(#save2[0], #buf2[0], 5)
      FI
      r := oper
      lines
      IF r = 0 THEN
        error(%20)
        skip2
        ibufp := #ibuf[0]
      ELSE
        emitop(cc)
        IF tkind <> %B1 THEN
          condcode := 6
          jmpdir(lelse, TRUE)
          ibufp := s96
          opp := s98
          REPEAT
        FI
        advance
      FI
      condcode := %0E
      jmpdir(lend, TRUE)
      setlbl(lelse)
      DO
        IF tkind
        CASE %A1 %A8 %7D THEN EXIT FROM outer
        CASE %AD %AE THEN REPEAT FROM outer
        ELSE
          line
        FI
      OD
    OD
    IF tkind = %AE THEN
      advance
      DO
        IF tkind
        CASE %A1 %A8 %7D THEN EXIT
        ELSE
          line
        FI
      OD
    ELSE
      setlbl(lend)
    FI
    IF tkind = %A1 THEN advance ELSE error(%1F) FI
    setlbl(lfi)
  END ifstmt

  ifelse PROCEDURE (lend WORD)
  LOCAL
    lab WORD
  ENTRY
    lab := 0
    resetbuf
    DO
      IF tkind
      CASE %AE %A1 %A8 %7D THEN EXIT
      ELSE
        line
      FI
    OD
    IF tkind = %AE THEN
      lab := newlab
      lines
      jmpdir(lab, 0)
      setlbl(lend)
      advance
      DO
        IF tkind = %A1 ORIF tkind = %A8 ORIF tkind = %7D THEN EXIT FI
        line
      OD
      lend := lab
    FI
    IF tkind = %A1 THEN advance ELSE error(%1F) FI
    setlbl(lend)
  END ifelse

  ifstart PROCEDURE
  LOCAL
    n WORD
    u1 WORD
    u2 BYTE
    r BYTE
  ENTRY
    advance
    ibufp := #ibuf[0]
    opp := #buf2[0]
    r := oper
    IF r = 0 THEN
      error(%6E)
      skip2
      RETURN
    FI
    IF lastop
    CASE %57 %48 %54 %49 %55 THEN ifstmt(lastop)
    CASE %58 THEN
      IF tkind <> %B1 THEN
        error(%20)
      ELSE
        lines
        advance
      FI
      n := newlab
      jmpdir(n, TRUE)
      ifelse(n)
    CASE %52 %41 %40 THEN
      IF ALIGN = 0 THEN ifstmt(lastop) ELSE error(%5A) FI
    ELSE
      error(%5A)
    FI
  END ifstart

  dostmt PROCEDURE
  LOCAL
    svlab WORD
    s74 BYTE
    g BYTE
    pc WORD
    lend WORD
    ltop WORD
  ENTRY
    svlab := x5a2c
    IF x5a42 = 0 THEN
      x5a2c := newlab
    ELSE
      x5a2c := x5a42
      x5a42 := 0
    FI
    ltop := newlab
    lend := newlab
    symp := symaddr(x5a2c)
    symp^.kind := %6D
    symp^.attr := symp^.attr OR 4
    symp^.vlo := ltop
    symp^.vhi := lend
    setlbl(ltop)
    pc := curpc
    s74 := cursect
    g := sects[cursect].g
    advance
    DO
      IF tkind = %A3 ORIF tkind = %A8 ORIF tkind = %7D THEN
        lines
        jmpdir(x5a2c, 0)
        IF x5a42 <> 0 THEN x5a42 := 0 FI
        IF tkind = %A3 THEN advance ELSE error(%15) FI
        setlbl(lend)
        symp := symaddr(x5a2c)
        symp^.kind := %6B
        symp^.vhi := WORD s74
        symp^.vlo := pc
        symp^.grp := g
        EXIT
      FI
      line
    OD
    x5a2c := svlab
  END dostmt
END ctrl

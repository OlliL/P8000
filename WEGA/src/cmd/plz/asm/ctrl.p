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
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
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
  p312a PROCEDURE (WORD WORD) RETURNS (WORD)
  x5a24 WORD
  newsym PROCEDURE RETURNS (WORD)
  jmpdir PROCEDURE (WORD BYTE)
  copy PROCEDURE (PB PB WORD)
  oper PROCEDURE RETURNS (BYTE)
  emitop PROCEDURE (WORD)
  skip2 PROCEDURE
  resetbuf PROCEDURE
  x5a18 BYTE
  x5a1c WORD
  x5a1e WORD
  x5a20 WORD
  x5a2c WORD
  x5a42 WORD
  x5a48 BYTE
  buf1 ARRAY [128 BYTE]
  buf2 ARRAY [6 BYTE]
  x5b96 PB
  x5b98 PB
  x5a4e BYTE
  x5a4f BYTE
  x5a79 BYTE
  x5a7a BYTE
  sects ARRAY [15 SECT]
  x57ec BYTE
  x58c9 BYTE
  x58f4 PSYM
  x5a07 BYTE
  x5a08 BYTE
  x5a09 BYTE
  x5a0a BYTE
  x5a0c WORD
  x5a0e WORD
  x5a1a WORD
  x5a22 WORD
  x5a28 WORD
  x5a4c WORD
  x5a51 BYTE
  x5a52 BYTE
  x5a54 LW
  x5a5a WORD
  x5a6c WORD
  x5a70 WORD
  x5a73 BYTE
  x5a74 BYTE
  x5a78 BYTE

GLOBAL
  x6352 BYTE

GLOBAL
  iscond PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF x6352 <> 0 ANDIF x5a08 = %53 ANDIF x5a0e = %F1 THEN r := TRUE FI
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
    IF x5a0a AND 1 <> 0 THEN
      ok := TRUE
    ELSE
      ok, sym, x5a54[0], x5a54[1] := operand3
      IF ok <> 0 THEN
        IF ok = %FF THEN
          ok := 1
          p := symaddr(sym)
          IF p^.f1 AND 4 <> 0 THEN
            v[0] := 0
            v[1] := p^.f4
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
    x5a51 := 0
    IF x5a52 = 0 ANDIF x5a74 <> %FF ANDIF sects[x5a74].f < x5a4c THEN sects[x5a74].f := x5a4c FI
    x5a52 := m
    IF ok <> %FF THEN
      x5a4c := x5a54[1]
    ELSE
      IF x5a52 = 0 THEN
        x5a4c := sects[x5a74].c
      ELSE
        x5a4c := sects[x5a74].b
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
      IF x5a08
      CASE %7D THEN
        warn(%B6)
        warn(%C7)
        EXIT
      CASE %53 THEN
        t := x5a0e
        advance
        IF t
        CASE %E3 THEN
          depth += 1
          advance
          IF x5a08 = %53 ANDIF x5a0e = %EB THEN advance FI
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
    p := symaddr(x5a22)
    IF p <> NIL THEN
      x5a0c := p^.f2
      x5a0e := p^.f4
      x5a09 := p^.f1
    FI
    IF x5a07
    CASE %51 THEN
      IF x5a0c OR x5a0e <> 0 THEN r := 1 FI
      RETURN
    CASE %52 THEN
      IF x5a09 AND 4 <> 0 THEN r := 1 FI
      RETURN
    CASE %54 THEN RETURN
    CASE %50 THEN
      IF x5a08 = %53 THEN
        IF x5a0e
        CASE %EA THEN
          IF x58c9 <> 0 THEN r := 1 FI
          RETURN
        CASE %E5 THEN
          IF x58c9 = 0 THEN r := 1 FI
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
    IF x5a78 = %FF THEN x5a73 := x5a74 FI
    x5a78 := 0
    IF x5a09 AND 4 <> 0 THEN
      IF sects[x5a0c].a <> x5a22 THEN
        warn(%63)
        RETURN
      FI
      switchto(BYTE x5a0c)
      IF ALIGN = 0 THEN
        IF x5a22 <> x5a6c ANDIF x5a22 <> x5a70 ANDIF x5a22 <> x5a28 THEN
          t := x5a0e
          advance
          IF t <> x5a0c ORIF x5a09 AND 4 = 0 THEN warn(%B4) FI
        FI
      FI
    ELSE
      IF x57ec >= 15 THEN
        error(%BA)
        advance
        RETURN
      FI
      x58f4 := symaddr(x5a22)
      x58f4^.f2 := WORD x57ec
      switchto(x57ec)
      x58f4^.f1 := x5a09 OR 4
      sects[x57ec].a := x5a22
      kind := 1
      q := PBA (WORD x58f4 + 8)
      IF q^[x58f4^.len - 2] = %5F THEN
        c := q^[x58f4^.len - 1] OR %20
        IF c = %62 THEN
          kind := 2
        ELSE
          IF c = %70 THEN kind := 0 FI
        FI
      FI
      IF ALIGN = 0 THEN
        t := x5a22
        advance
        IF x5a22 = x5a6c ORIF x5a22 = x5a70 ORIF x5a22 = x5a28 THEN
          x58f4 := symaddr(t)
          x58f4^.f4 := x5a0c
          IF x5a22 = x5a6c THEN
            kind := 0
          ELSE
            IF x5a22 = x5a70 THEN kind := 2 ELSE kind := 1 FI
          FI
        ELSE
          warn(%B5)
        FI
      FI
      sects[x57ec].e := kind
      x57ec += 1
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
      sv74 := x5a74
      x6352 := TRUE
      DO
        IF x5a08
        CASE %7D THEN
          warn(%C7)
          EXIT
        CASE %A8 THEN EXIT
        CASE %53 THEN
          IF x5a0e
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
    IF x5a0e = %E4 THEN neg := TRUE ELSE neg := 0 FI
    IF x5a0a AND 2 <> 0 THEN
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
        IF x5a08 <> %53 ORIF x5a0e <= %EC THEN
          error(%B9)
          EXIT
        FI
        outb(%19)
        IF x5a0e
        CASE %ED THEN
          IF neg = %FF THEN outb(%41) ELSE outb(1) FI
        CASE %EE THEN
          IF neg = %FF THEN outb(2) ELSE outb(%42) FI
        FI
        IF x5a0a AND 2 <> 0 THEN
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
    IF x5a0a AND 1 = 0 THEN error(%B9) FI
    IF x5a0e
    CASE %E9 THEN secstmt
    CASE %E4 %EC THEN listctl
    CASE %E6 THEN
      outb(%19)
      outb(%80)
      outb(%1A)
      advance
    CASE %E0 THEN
      jumpopt(x5a74)
      orgstmt(1)
    CASE %E7 THEN
      jumpopt(x5a74)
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
      IF x5a08 = %53 ANDIF x5a0e = %EB THEN advance FI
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
      IF x58c9 = %FF THEN error(%B8) FI
      advance
    CASE %EA THEN
      IF x5a79 = %FF THEN error(%B8) FI
      x58c9 := TRUE
      advance
    CASE %F0 THEN ifblk
    CASE %F1 THEN
      advance
      IF x5a24 = 0 THEN
        IF x5a5a = 0 THEN
          warn(%3D)
        ELSE
          IF x5a4f <> 0 THEN
            warn(%47)
          ELSE
            s74 := x5a74
            s78 := x5a78
            x5a4c := p312a(x5a4c, %74)
            outpc
            DO
              IF x5a08
              CASE %A8 %7D THEN EXIT
              CASE %53 THEN
                IF x5a0e = %F1 THEN
                  advance
                ELSE
                  IF x5a0e = %F0 THEN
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
      IF x5a4c AND 1 <> 0 THEN x5a4c += 1 FI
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
    x58f4^.kind := %6B
    IF x5a52 = 1 THEN x58f4^.f1 := 1 ELSE x58f4^.f1 := 0 FI
    x58f4^.f2 := 0
    x58f4^.f4 := 0
  END newlab

  setlbl PROCEDURE (n WORD)
  ENTRY
    IF n <> 0 THEN
      x58f4 := symaddr(n)
      x58f4^.f1 := x58f4^.f1 OR 4
      x58f4^.f2 := WORD x5a74
      IF ALIGN = 1 ANDIF x5a4c AND 1 <> 0 THEN x5a4c += 1 FI
      x58f4^.f4 := x5a4c
      x58f4^.f6 := sects[x5a74].g
    FI
  END setlbl

  exitstmt PROCEDURE
  LOCAL
    n WORD
  ENTRY
    advance
    IF x5a08 <> %B0 THEN
      n := x5a2c
      IF n = 0 THEN
        error(%17)
        RETURN
      FI
    ELSE
      advance
      n := x5a22
      advance
    FI
    x58f4 := symaddr(n)
    DO
      IF x58f4^.kind <> %6E ANDIF x58f4^.kind <> %6C THEN EXIT FI
      x58f4 := symaddr(x58f4^.f4)
    OD
    IF x58f4^.kind <> %6D THEN
      error(%17)
    ELSE
      jmpdir(x58f4^.f2, 0)
    FI
  END exitstmt

  repeatstmt PROCEDURE
  LOCAL
    n WORD
  ENTRY
    advance
    IF x5a08 <> %B0 THEN
      n := x5a2c
      IF n = 0 THEN
        error(%16)
        RETURN
      FI
    ELSE
      advance
      n := x5a22
      advance
    FI
    x58f4 := symaddr(n)
    DO
      IF x58f4^.kind <> %6E ANDIF x58f4^.kind <> %6C THEN EXIT FI
      x58f4 := symaddr(x58f4^.f4)
    OD
    IF x58f4^.kind <> %6D THEN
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
    CASE %57 THEN cc := x5a1c
    CASE %48 %54 THEN cc := x5a20
    CASE %52 %40 %41 THEN
      IF ALIGN = 0 THEN cc := x5a1c ELSE error(%21) FI
    CASE %49 %55 THEN
      IF ALIGN = 0 THEN error(%21) ELSE cc := x5a1e FI
    ELSE
      cc := x5a20
    FI
    s96 := x5b96
    s98 := x5b98
    copy(#buf1[0], #save1[0], 128)
    copy(#buf2[0], #save2[0], 5)
    lelse := 0
    lend := 0
    lfi := newlab
    outer: DO
      IF x5a08
      CASE %AD %AE %A1 THEN
        IF lelse <> 0 THEN
          lines
          jmpdir(lfi, 0)
          setlbl(lend)
        FI
        IF x5a08 <> %AD THEN EXIT FI
        lelse := newlab
        lend := newlab
        advance
        x5b96 := s96
        x5b98 := s98
        copy(#save1[0], #buf1[0], 128)
        copy(#save2[0], #buf2[0], 5)
      FI
      r := oper
      lines
      IF r = 0 THEN
        error(%20)
        skip2
        x5b96 := #buf1[0]
      ELSE
        emitop(cc)
        IF x5a08 <> %B1 THEN
          x5a18 := 6
          jmpdir(lelse, TRUE)
          x5b96 := s96
          x5b98 := s98
          REPEAT
        FI
        advance
      FI
      x5a18 := %0E
      jmpdir(lend, TRUE)
      setlbl(lelse)
      DO
        IF x5a08
        CASE %A1 %A8 %7D THEN EXIT FROM outer
        CASE %AD %AE THEN REPEAT FROM outer
        ELSE
          line
        FI
      OD
    OD
    IF x5a08 = %AE THEN
      advance
      DO
        IF x5a08
        CASE %A1 %A8 %7D THEN EXIT
        ELSE
          line
        FI
      OD
    ELSE
      setlbl(lend)
    FI
    IF x5a08 = %A1 THEN advance ELSE error(%1F) FI
    setlbl(lfi)
  END ifstmt

  ifelse PROCEDURE (lend WORD)
  LOCAL
    lab WORD
  ENTRY
    lab := 0
    resetbuf
    DO
      IF x5a08
      CASE %AE %A1 %A8 %7D THEN EXIT
      ELSE
        line
      FI
    OD
    IF x5a08 = %AE THEN
      lab := newlab
      lines
      jmpdir(lab, 0)
      setlbl(lend)
      advance
      DO
        IF x5a08 = %A1 ORIF x5a08 = %A8 ORIF x5a08 = %7D THEN EXIT FI
        line
      OD
      lend := lab
    FI
    IF x5a08 = %A1 THEN advance ELSE error(%1F) FI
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
    x5b96 := #buf1[0]
    x5b98 := #buf2[0]
    r := oper
    IF r = 0 THEN
      error(%6E)
      skip2
      RETURN
    FI
    IF x5a48
    CASE %57 %48 %54 %49 %55 THEN ifstmt(x5a48)
    CASE %58 THEN
      IF x5a08 <> %B1 THEN
        error(%20)
      ELSE
        lines
        advance
      FI
      n := newlab
      jmpdir(n, TRUE)
      ifelse(n)
    CASE %52 %41 %40 THEN
      IF ALIGN = 0 THEN ifstmt(x5a48) ELSE error(%5A) FI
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
    x58f4 := symaddr(x5a2c)
    x58f4^.kind := %6D
    x58f4^.f1 := x58f4^.f1 OR 4
    x58f4^.f4 := ltop
    x58f4^.f2 := lend
    setlbl(ltop)
    pc := x5a4c
    s74 := x5a74
    g := sects[x5a74].g
    advance
    DO
      IF x5a08 = %A3 ORIF x5a08 = %A8 ORIF x5a08 = %7D THEN
        lines
        jmpdir(x5a2c, 0)
        IF x5a42 <> 0 THEN x5a42 := 0 FI
        IF x5a08 = %A3 THEN advance ELSE error(%15) FI
        setlbl(lend)
        x58f4 := symaddr(x5a2c)
        x58f4^.kind := %6B
        x58f4^.f2 := WORD s74
        x58f4^.f4 := pc
        x58f4^.f6 := g
        EXIT
      FI
      line
    OD
    x5a2c := svlab
  END dostmt
END ctrl

! ifdo.p: /bin/as 0xae0e..0xb552 (PLZ/SYS), module ifdo of the overlay of pass 1 (u8as: e.ifdo.o): the structured
  statements: labels, EXIT, REPEAT, IF, DO !

ifdo MODULE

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
  error PROCEDURE (BYTE)
  advance PROCEDURE
  iputeols PROCEDURE
  line PROCEDURE
  newsymbol PROCEDURE RETURNS (WORD)
  jmpdir PROCEDURE (WORD BYTE)
  copy PROCEDURE (PB PB WORD)
  oper PROCEDURE RETURNS (BYTE)
  emitop PROCEDURE (WORD)
  skip2 PROCEDURE
  resetopbuffer PROCEDURE
  condcode BYTE
  cpbid WORD
  cplid WORD
  cpwid WORD
  dolabelid WORD
  lastlabelid WORD
  lastopr BYTE
  opbuffer ARRAY [128 BYTE]
  oprbuf ARRAY [6 BYTE]
  opbufptr PB
  oprptr PB
  sectab ARRAY [15 SECT]
  symptr PSYM
  tok BYTE
  curid WORD
  lc WORD
  locmode BYTE
  sc BYTE

GLOBAL
  ! A new label of the assembler (kind %6B, absolute in absolute mode), not placed yet. !
  makelabel PROCEDURE RETURNS (n WORD)
  ENTRY
    n := newsymbol
    symptr^.kind := %6B
    IF locmode = 1 THEN symptr^.attr := 1 ELSE symptr^.attr := 0 FI
    symptr^.vhi := 0
    symptr^.vlo := 0
  END makelabel

  ! Places the label n at lc (made even) in the current section. !
  locate PROCEDURE (n WORD)
  ENTRY
    IF n <> 0 THEN
      symptr := symaddr(n)
      symptr^.attr := symptr^.attr OR 4
      symptr^.vhi := WORD sc
      IF ALIGN = 1 ANDIF lc AND 1 <> 0 THEN lc += 1 FI
      symptr^.vlo := lc
      symptr^.grp := sectab[sc].g
    FI
  END locate

  ! EXIT [FROM label]: a jump to the end of the innermost DO (dolabelid) or of the named one; error %17 when there is
    none. !
  exitstmt PROCEDURE
  LOCAL
    n WORD
  ENTRY
    advance
    IF tok <> %B0 THEN
      n := dolabelid
      IF n = 0 THEN
        error(%17)
        RETURN
      FI
    ELSE
      advance
      n := curid
      advance
    FI
    symptr := symaddr(n)
    DO
      IF symptr^.kind <> %6E ANDIF symptr^.kind <> %6C THEN EXIT FI
      symptr := symaddr(symptr^.vlo)
    OD
    IF symptr^.kind <> %6D THEN
      error(%17)
    ELSE
      jmpdir(symptr^.vhi, 0)
    FI
  END exitstmt

  ! REPEAT [FROM label]: a jump to the top of the innermost or the named DO; error %16 when there is none. !
  repeatstmt PROCEDURE
  LOCAL
    n WORD
  ENTRY
    advance
    IF tok <> %B0 THEN
      n := dolabelid
      IF n = 0 THEN
        error(%16)
        RETURN
      FI
    ELSE
      advance
      n := curid
      advance
    FI
    symptr := symaddr(n)
    DO
      IF symptr^.kind <> %6E ANDIF symptr^.kind <> %6C THEN EXIT FI
      symptr := symaddr(symptr^.vlo)
    OD
    IF symptr^.kind <> %6D THEN
      error(%16)
    ELSE
      jmpdir(n, 0)
    FI
  END repeatstmt

  ! IF operand CASE v w THEN .. CASE .. ELSE .. FI: each value is compared with the operand (CPB, CP or CPL by its
    size); a further value of the same CASE jumps to its body on EQ (condcode 6), the last one to the next CASE on
    NE (%0E). Error %20 for a wrong value, %1F without FI. !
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
    CASE %57 THEN cc := cpbid
    CASE %48 %54 THEN cc := cpwid
    CASE %52 %40 %41 THEN
      IF ALIGN = 0 THEN cc := cpbid ELSE error(%21) FI
    CASE %49 %55 THEN
      IF ALIGN = 0 THEN error(%21) ELSE cc := cplid FI
    ELSE
      cc := cpwid
    FI
    s96 := opbufptr
    s98 := oprptr
    copy(#opbuffer[0], #save1[0], 128)
    copy(#oprbuf[0], #save2[0], 5)
    lelse := 0
    lend := 0
    lfi := makelabel
    outer: DO
      IF tok
      CASE %AD %AE %A1 THEN
        IF lelse <> 0 THEN
          iputeols
          jmpdir(lfi, 0)
          locate(lend)
        FI
        IF tok <> %AD THEN EXIT FI
        lelse := makelabel
        lend := makelabel
        advance
        opbufptr := s96
        oprptr := s98
        copy(#save1[0], #opbuffer[0], 128)
        copy(#save2[0], #oprbuf[0], 5)
      FI
#ifdef SHIPPED
      ! the original: without CASE in front (IF rr4, then a line) lelse and lend stay 0, the jumps go to no label and take
        their address from unset memory (host/increments/170-plz.md 3.5.14); here the labels as for a CASE !
      IF lend = 0 THEN
        lelse := makelabel
        lend := makelabel
      FI
#endif
      r := oper
      iputeols
      IF r = 0 THEN
        error(%20)
        skip2
        opbufptr := #opbuffer[0]
      ELSE
        emitop(cc)
        IF tok <> %B1 THEN
          condcode := 6
          jmpdir(lelse, TRUE)
          opbufptr := s96
          oprptr := s98
          REPEAT
        FI
        advance
      FI
      condcode := %0E
      jmpdir(lend, TRUE)
      locate(lelse)
      DO
        IF tok
        CASE %A1 %A8 %7D THEN EXIT FROM outer
        CASE %AD %AE THEN REPEAT FROM outer
        ELSE
          line
        FI
      OD
    OD
    IF tok = %AE THEN
      advance
      DO
        IF tok
        CASE %A1 %A8 %7D THEN EXIT
        ELSE
          line
        FI
      OD
    ELSE
      locate(lend)
    FI
    IF tok = %A1 THEN advance ELSE error(%1F) FI
    locate(lfi)
  END ifstmt

  ! The THEN .. ELSE .. FI of an IF on a condition code, lend the label of the false branch. !
  ifelse PROCEDURE (lend WORD)
  LOCAL
    lab WORD
  ENTRY
    lab := 0
    resetopbuffer
    DO
      IF tok
      CASE %AE %A1 %A8 %7D THEN EXIT
      ELSE
        line
      FI
    OD
    IF tok = %AE THEN
      lab := makelabel
      iputeols
      jmpdir(lab, 0)
      locate(lend)
      advance
      DO
        IF tok = %A1 ORIF tok = %A8 ORIF tok = %7D THEN EXIT FI
        line
      OD
      lend := lab
    FI
    IF tok = %A1 THEN advance ELSE error(%1F) FI
    locate(lend)
  END ifelse

  ! IF: on a condition code (IF cc THEN, error %20 without THEN) or on a register or memory operand (ifstmt);
    error %5A for anything else. !
  ifstart PROCEDURE
  LOCAL
    n WORD
    u1 WORD
    u2 BYTE
    r BYTE
  ENTRY
    advance
    opbufptr := #opbuffer[0]
    oprptr := #oprbuf[0]
    r := oper
    IF r = 0 THEN
      error(%6E)
      skip2
      RETURN
    FI
    IF lastopr
    CASE %57 %48 %54 %49 %55 THEN ifstmt(lastopr)
    CASE %58 THEN
      IF tok <> %B1 THEN
        error(%20)
      ELSE
        iputeols
        advance
      FI
      n := makelabel
      jmpdir(n, TRUE)
      ifelse(n)
    CASE %52 %41 %40 THEN
      IF ALIGN = 0 THEN ifstmt(lastopr) ELSE error(%5A) FI
    ELSE
      error(%5A)
    FI
  END ifstart

  ! DO .. OD: the DO label (dolabelid: kind %6D, vlo its top, vhi its end; a label in front of DO names it), a jump
    back at OD, error %15 without OD. !
  dostmt PROCEDURE
  LOCAL
    svlab WORD
    s74 BYTE
    g BYTE
    pc WORD
    lend WORD
    ltop WORD
  ENTRY
    svlab := dolabelid
    IF lastlabelid = 0 THEN
      dolabelid := makelabel
    ELSE
      dolabelid := lastlabelid
      lastlabelid := 0
    FI
    ltop := makelabel
    lend := makelabel
    symptr := symaddr(dolabelid)
    symptr^.kind := %6D
    symptr^.attr := symptr^.attr OR 4
    symptr^.vlo := ltop
    symptr^.vhi := lend
    locate(ltop)
    pc := lc
    s74 := sc
    g := sectab[sc].g
    advance
    DO
      IF tok = %A3 ORIF tok = %A8 ORIF tok = %7D THEN
        iputeols
        jmpdir(dolabelid, 0)
        IF lastlabelid <> 0 THEN lastlabelid := 0 FI
        IF tok = %A3 THEN advance ELSE error(%15) FI
        locate(lend)
        symptr := symaddr(dolabelid)
        symptr^.kind := %6B
        symptr^.vhi := WORD s74
        symptr^.vlo := pc
        symptr^.grp := g
        EXIT
      FI
      line
    OD
    dolabelid := svlab
  END dostmt
END ifdo

! direct.p: /bin/as 0xa44a..0xae0e (PLZ/SYS), module direct of the overlay of pass 1 (u8as: e.direct): the directives:
  conditions, ORG, sections, IF blocks, the listing !

direct MODULE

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
  eolerror PROCEDURE (BYTE)
  advance PROCEDURE
  updatemode PROCEDURE
  updatelc PROCEDURE (BYTE)
  operand3 PROCEDURE RETURNS (BYTE WORD WORD WORD)
  iputeols PROCEDURE
  iputbyte PROCEDURE (BYTE)
  outpc PROCEDURE
  stmt PROCEDURE
  line PROCEDURE
  jumpopt PROCEDURE (BYTE)
  datasect PROCEDURE (BYTE)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  curprocid WORD
  listoff BYTE
  localdecl BYTE
  seencode BYTE
  sflag BYTE
  sectab ARRAY [15 SECT]
  nextsect BYTE
  segmode BYTE
  symptr PSYM
  typ BYTE
  tok BYTE
  sflags BYTE
  lflags BYTE
  tvalhi WORD
  slocation WORD
  cndlevel WORD
  curid WORD
  datasectid WORD
  lc WORD
  locflag BYTE
  locmode BYTE
  longval LW
  modid WORD
  progsectid WORD
  regsectid WORD
  savesc BYTE
  sc BYTE
  sectdefault BYTE

GLOBAL
  indatablk BYTE

GLOBAL
  ! Whether the current token is $CODE (%F1) inside a $DATA block (indatablk). !
  iscond PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF indatablk <> 0 ANDIF tok = %53 ANDIF slocation = %F1 THEN r := TRUE FI
  END iscond

  ! $ABS (m 1) and $REL (m 0): the mode of the section and its location counter, the value given (longval; error
    %6E when it is no constant within 64K) or the counter of that mode kept in the section. Error %3D outside a
    module. !
  orgstmt PROCEDURE (m BYTE)
  LOCAL
    ok BYTE
    sym WORD
    v LW
    p PSYM
  ENTRY
    IF modid = 0 THEN error(%3D) FI
    advance
    updatemode
    IF lflags AND 1 <> 0 THEN
      ok := TRUE
    ELSE
      ok, sym, longval[0], longval[1] := operand3
      IF ok <> 0 THEN
        IF ok = %FF THEN
          ok := 1
          p := symaddr(sym)
          IF p^.attr AND 4 <> 0 THEN
            v[0] := 0
            v[1] := p^.vlo
            ladd(#longval, #v, #longval)
            IF longval[0] <> 0 THEN error(%6E) FI
          ELSE
            ok := %FF
          FI
        FI
      ELSE
        error(%6E)
        RETURN
      FI
    FI
    locflag := 0
    IF locmode = 0 ANDIF sc <> %FF ANDIF sectab[sc].f < lc THEN sectab[sc].f := lc FI
    locmode := m
    IF ok <> %FF THEN
      lc := longval[1]
    ELSE
      IF locmode = 0 THEN
        lc := sectab[sc].c
      ELSE
        lc := sectab[sc].b
      FI
    FI
  END orgstmt

  ! Skips the source of a false $IF branch up to its $ELSE or $FI (nested $IF counted); at the end of the source
    warnings %B6, %C7. !
  skipblk PROCEDURE
  LOCAL
    t WORD
    depth WORD
  ENTRY
    depth := 0
    DO
      IF tok
      CASE %7D THEN
        eolerror(%B6)
        eolerror(%C7)
        EXIT
      CASE %53 THEN
        t := slocation
        advance
        IF t
        CASE %E3 THEN
          depth += 1
          advance
          IF tok = %53 ANDIF slocation = %EB THEN advance FI
        CASE %E1 THEN
          IF depth = 0 THEN EXIT FI
        CASE %E2 THEN
          IF depth > 0 THEN
            depth -= 1
          ELSE
            cndlevel -= 1
            EXIT
          FI
        ELSE
        FI
      ELSE
        advance
      FI
    OD
  END skipblk

  ! The condition of $IF: a constant (not 0), a defined name, $SEGMENTED or $NONSEGMENTED; else warning %B7 and
    %FF. !
  condval PROCEDURE RETURNS (r BYTE)
  LOCAL
    p PSYM
  ENTRY
    r := 0
    p := symaddr(curid)
    IF p <> NIL THEN
      tvalhi := p^.vhi
      slocation := p^.vlo
      sflags := p^.attr
    FI
    IF typ
    CASE %51 THEN
      IF tvalhi OR slocation <> 0 THEN r := 1 FI
      RETURN
    CASE %52 THEN
      IF sflags AND 4 <> 0 THEN r := 1 FI
      RETURN
    CASE %54 THEN RETURN
    CASE %50 THEN
      IF tok = %53 THEN
        IF slocation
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
    eolerror(%B7)
    r := %FF
  END condval

  ! $SECTION name: switches to a known section, or makes a new one (15 at most, error %BA) whose kind comes from
    the end of its name (_P code 0, _B 2, else 1). !
  secstmt PROCEDURE
  LOCAL
    kind BYTE
    c BYTE
    q PBA
    t WORD
  ENTRY
    IF modid = 0 THEN error(%3D) FI
    advance
    updatemode
    IF sectdefault = %FF THEN savesc := sc FI
    sectdefault := 0
    IF sflags AND 4 <> 0 THEN
      IF sectab[tvalhi].a <> curid THEN
        eolerror(%63)
        RETURN
      FI
      updatelc(BYTE tvalhi)
      IF ALIGN = 0 THEN
        IF curid <> progsectid ANDIF curid <> regsectid ANDIF curid <> datasectid THEN
          t := slocation
          advance
          IF t <> tvalhi ORIF sflags AND 4 = 0 THEN eolerror(%B4) FI
        FI
      FI
    ELSE
#ifdef SHIPPED
      ! no name (a number): the original writes the new section into the symbol NIL, address 0 of the data !
      IF curid = 0 THEN
        eolerror(%63)
        RETURN
      FI
#endif
      IF nextsect >= 15 THEN
        error(%BA)
        advance
        RETURN
      FI
      symptr := symaddr(curid)
      symptr^.vhi := WORD nextsect
      updatelc(nextsect)
      symptr^.attr := sflags OR 4
      sectab[nextsect].a := curid
      kind := 1
      q := PBA (WORD symptr + 8)
      IF q^[symptr^.len - 2] = %5F THEN
        c := q^[symptr^.len - 1] OR %20
        IF c = %62 THEN
          kind := 2
        ELSE
          IF c = %70 THEN kind := 0 FI
        FI
      FI
      IF ALIGN = 0 THEN
        t := curid
        advance
        IF curid = progsectid ORIF curid = regsectid ORIF curid = datasectid THEN
          symptr := symaddr(t)
          symptr^.vlo := tvalhi
          IF curid = progsectid THEN
            kind := 0
          ELSE
            IF curid = regsectid THEN kind := 2 ELSE kind := 1 FI
          FI
        ELSE
          eolerror(%B5)
        FI
      FI
      sectab[nextsect].e := kind
      nextsect += 1
    FI
    advance
  END secstmt

  ! $DATA inside a procedure (curprocid): the statements up to $CODE go to the data section; then back to the
    section and mode before. !
  ifblk PROCEDURE
  LOCAL
    sv7a BYTE
    sv78 BYTE
    sv74 BYTE
  ENTRY
    advance
    IF curprocid <> 0 ANDIF indatablk = 0 THEN
      sv7a := sflag
      sv78 := sectdefault
      sectdefault := 0
      sv74 := sc
      indatablk := TRUE
      DO
        IF tok
        CASE %7D THEN
          eolerror(%C7)
          EXIT
        CASE %A8 THEN EXIT
        CASE %53 THEN
          IF slocation
          CASE %F1 THEN
            iputeols
            advance
            iputeols
            EXIT
          CASE %F0 THEN
            advance
            REPEAT
          ELSE
          FI
        FI
        stmt
      OD
      sflag := sv7a
      indatablk := 0
      updatemode
      sectdefault := sv78
      updatelc(sv74)
    FI
  END ifblk

  ! $LISTON, $LISTOFF (listoff counts nesting; records %19 %40, %1A %19 0) and their options $TTY, $BEX (records
    %19 with 1, 2, %41, %42); error %B9 for anything else. !
  listctl PROCEDURE
  LOCAL
    neg BYTE
  ENTRY
    IF slocation = %E4 THEN neg := TRUE ELSE neg := 0 FI
    IF lflags AND 2 <> 0 THEN
      IF neg = %FF THEN
        listoff -= 1
        IF listoff = 0 THEN
          iputbyte(%19)
          iputbyte(%40)
        FI
      ELSE
        IF listoff = 0 THEN
          iputbyte(%1A)
          iputbyte(%19)
          iputbyte(0)
        FI
        listoff += 1
      FI
      advance
    ELSE
      advance
      DO
        IF tok <> %53 ORIF slocation <= %EC THEN
          error(%B9)
          EXIT
        FI
        iputbyte(%19)
        IF slocation
        CASE %ED THEN
          IF neg = %FF THEN iputbyte(%41) ELSE iputbyte(1) FI
        CASE %EE THEN
          IF neg = %FF THEN iputbyte(2) ELSE iputbyte(%42) FI
        FI
        IF lflags AND 2 <> 0 THEN
          advance
          EXIT
        FI
        advance
      OD
    FI
  END listctl

  ! A directive (kind %53, its code in slocation): $SECTION, $LISTON/$LISTOFF, $PAGE (%19 %80 %1A), $ABS, $REL (the
    jumps of the section decided first), $SDEFAULT, $IF/$ELSE/$FI/$THEN (cndlevel), $NONSEGMENTED, $SEGMENTED
    (error %B8 after code), $DATA, $CODE (a code block outside a procedure), $EVEN. Error %B9 when it does not
    start a line. !
  directive PROCEDURE
  LOCAL
    c BYTE
    s74 BYTE
    s78 BYTE
  ENTRY
    iputeols
    IF lflags AND 1 = 0 THEN error(%B9) FI
    IF slocation
    CASE %E9 THEN secstmt
    CASE %E4 %EC THEN listctl
    CASE %E6 THEN
      iputbyte(%19)
      iputbyte(%80)
      iputbyte(%1A)
      advance
    CASE %E0 THEN
      jumpopt(sc)
      orgstmt(1)
    CASE %E7 THEN
      jumpopt(sc)
      orgstmt(0)
    CASE %E8 THEN
      IF modid = 0 THEN error(%3D) FI
      advance
      updatemode
      IF indatablk <> 0 THEN
        updatelc(0)
      ELSE
        sectdefault := TRUE
        datasect(savesc)
      FI
    CASE %E3 THEN
      advance
      c := condval
      advance
      IF tok = %53 ANDIF slocation = %EB THEN advance FI
      IF c <> %FF THEN
        cndlevel += 1
        IF c = 0 THEN skipblk FI
      FI
    CASE %E1 THEN
      IF cndlevel <= 0 THEN
        eolerror(%B6)
        advance
      ELSE
        advance
        skipblk
      FI
    CASE %E2 THEN
      IF cndlevel <= 0 THEN eolerror(%B6) ELSE cndlevel -= 1 FI
      advance
    CASE %EB THEN
      eolerror(%B6)
      advance
    CASE %E5 THEN
      IF segmode = %FF THEN error(%B8) FI
      advance
    CASE %EA THEN
      IF seencode = %FF THEN error(%B8) FI
      segmode := TRUE
      advance
    CASE %F0 THEN ifblk
    CASE %F1 THEN
      advance
      IF curprocid = 0 THEN
        IF modid = 0 THEN
          eolerror(%3D)
        ELSE
          IF localdecl <> 0 THEN
            eolerror(%47)
          ELSE
            s74 := sc
            s78 := sectdefault
            lc := alignpc(lc, %74)
            outpc
            DO
              IF tok
              CASE %A8 %7D THEN EXIT
              CASE %53 THEN
                IF slocation = %F1 THEN
                  advance
                ELSE
                  IF slocation = %F0 THEN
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
            iputeols
            updatemode
            sectdefault := s78
            updatelc(s74)
          FI
        FI
      FI
    CASE %F2 THEN
      IF lc AND 1 <> 0 THEN lc += 1 FI
      outpc
      advance
    ELSE
      eolerror(%FF)
      advance
    FI
  END directive
END direct

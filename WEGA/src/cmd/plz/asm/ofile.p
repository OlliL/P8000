! ofile.p: /lib/as2 and /lib/asz2 0x47f0..0x5efa (PLZ/SYS), module ofile of the overlay of pass 2 (u8as: e.ofile.),
  with its data 0x6176..0x63de: the encoding of an instruction: its word built from bit fields (collectbits,
  collectopcode), the operands by their kind, the forms of optab, the code of a line (translateinstr) !

ofile MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC
  OPE RECORD [a WORD form cl BYTE]
  POPE ^OPE
  PAIR ARRAY [2 BYTE]
  F5 ARRAY [5 BYTE]

EXTERNAL
  shift PROCEDURE (WORD INTEGER) RETURNS (WORD)
  shiftr PROCEDURE (WORD INTEGER) RETURNS (WORD)
  saverror PROCEDURE (BYTE)
  oputldbyte PROCEDURE (BYTE BYTE BYTE)
  putlistbyte PROCEDURE (BYTE BYTE)
  putlistword PROCEDURE (BYTE WORD)
  oputldword PROCEDURE (BYTE BYTE WORD)
  putlistlong PROCEDURE (BYTE WORD WORD)
  oputldlong PROCEDURE (BYTE BYTE WORD WORD)
  oputsaddr PROCEDURE (BYTE BYTE WORD)
  oputexref PROCEDURE (BYTE WORD WORD)
  outputcheck PROCEDURE (WORD) RETURNS (WORD)
  getnonabsolutebyte PROCEDURE (PREC)
  segmode BYTE
  instrerrflg BYTE
  bitcount BYTE
  bvalflg BYTE
  offsetpart ARRAY [10 REC]
  operandtype ARRAY [10 BYTE]
  x5b8c ARRAY [162 F5]
  locntr WORD
  addrmode BYTE
  currentsection BYTE
  optab ARRAY [1 OPE]
  opcls ARRAY [1 PAIR]
  sizetable ARRAY [1 BYTE]
  getoperand PROCEDURE (BYTE)

GLOBAL
  x6176 BYTE
  x6178 WORD
  x617a BYTE
  x617c PREC
  x617e BYTE
  opcodtabptr POPE

GLOBAL
  ofilerr PROCEDURE (c BYTE)
  ENTRY
    IF c
    CASE 8 %54 %E2 %E3 %E4 THEN saverror(c)
    ELSE
      saverror(%FD)
    FI
  END ofilerr

  formaterror PROCEDURE
  ENTRY
    instrerrflg := TRUE
    saverror(%FF)
    bitcount := %0F
  END formaterror

  ifilerror PROCEDURE
  ENTRY
    instrerrflg := TRUE
    saverror(%FE)
  END ifilerror

  operror PROCEDURE
  ENTRY
    instrerrflg := TRUE
    saverror(%5C)
  END operror

  collectbits PROCEDURE (v WORD, n BYTE)
  ENTRY
    IF n - 1 > bitcount THEN
      formaterror
    ELSE
      v := shift(v, INTEGER (bitcount - (n - 1)))
      x6178 := x6178 OR v
      bitcount := bitcount - n
    FI
    x6178 := outputcheck(x6178)
  END collectbits

  collectopcode PROCEDURE (v WORD, k BYTE)
  ENTRY
    IF k
    CASE 1 THEN
      IF bvalflg = TRUE THEN
        oputldbyte(%32, 0, BYTE v)
        putlistbyte(%32, BYTE v)
        RETURN
      FI
      v := v AND %FF
      IF bitcount = %0F THEN
        v := shift(v, 8)
      ELSE
        IF bitcount <> 7 THEN formaterror FI
      FI
      x6178 := x6178 OR v
      bitcount -= 8
    CASE 2 THEN
      v := shift(v AND %F, INTEGER (WORD bitcount - 3))
      IF bitcount
      CASE %0F %0B 7 3 THEN
      ELSE
        formaterror
      FI
      x6178 := x6178 OR v
      bitcount -= 4
    FI
    x6178 := outputcheck(x6178)
  END collectopcode

  getnibfield PROCEDURE (k BYTE)
  LOCAL
    v WORD
  ENTRY
    IF offsetpart[k].kind
    CASE %32 %34 %36 THEN
    ELSE
      operror
    FI
    v := offsetpart[k].f4
    IF v AND %FFF0 <> 0 THEN
      instrerrflg := TRUE
      saverror(%78)
      v := 0
    FI
    collectopcode(v, 2)
  END getnibfield

  rangecheck PROCEDURE (a WORD, m WORD)
  ENTRY
    IF a <> 0 ANDIF a XOR m <> 0 THEN
      instrerrflg := TRUE
      saverror(%78)
    FI
  END rangecheck

  p4aa0 PROCEDURE (q PREC)
  ENTRY
    rangecheck(shiftr(q^.f4, 8), %FF)
  END p4aa0

  p4ad2 PROCEDURE (a BYTE, b BYTE, c BYTE, d BYTE) RETURNS (ok BYTE)
  ENTRY
    ok := TRUE
    IF d
    CASE %20 THEN
      IF (a <> %3D ORIF c = TRUE) ANDIF b <> %3A THEN
        saverror(%5D)
        instrerrflg := TRUE
        oputldbyte(%32, %FF, %FF)
        putlistbyte(%32, %FF)
        ok := 0
      FI
    CASE %21 THEN
      IF a = %3C ANDIF c = TRUE ANDIF b <> %3A THEN
        saverror(%5D)
        instrerrflg := TRUE
        putlistword(%34, %FFFF)
        oputldword(%34, %FF, %FFFF)
        ok := 0
      FI
    CASE %22 THEN
      IF (a <> %3C ANDIF a <> %38) ORIF c <> TRUE THEN
        operror
        putlistlong(%36, %FFFF, %FFFF)
        oputldlong(%36, 0, %FFFF, %FFFF)
        ok := 0
      FI
    CASE %25 THEN
      IF c <> TRUE THEN
        operror
        putlistlong(%36, %FFFF, %FFFF)
        oputsaddr(1, %FF, %FFFF)
      FI
    FI
  END p4ad2

  p4c1a PROCEDURE (q PREC, m BYTE)
  ENTRY
    x6176 := m OR %23
    IF q^.bc
    CASE %4A THEN x6176 := x6176 OR %40
    CASE %49 THEN x6176 := x6176 OR %10
    FI
    oputexref(x6176, q^.f8, q^.f4)
  END p4c1a

  p4ca2 PROCEDURE (k BYTE, cl BYTE)
  LOCAL
    a WORD
    v WORD
    s BYTE
  ENTRY
    x617c := #offsetpart[k]
    IF p4ad2(operandtype[k], x617c^.kind, x617c^.bc, cl) <> 0 THEN
      v := x617c^.f4
      s := x617c^.b6
      IF operandtype[k]
      CASE %3B THEN
        IF x617c^.kind = %36 THEN
          oputldlong(%36, 0, x617c^.f2, v)
          putlistlong(%36, x617c^.f2, v)
        ELSE
          operror
        FI
      CASE %3C THEN
        a := WORD s * 256 OR %8000
        IF x617c^.kind
        CASE %23 THEN
          p4c1a(x617c, 0)
          IF cl
          CASE %20 THEN putlistbyte(%23, BYTE x617c^.f8)
          CASE %21 THEN putlistword(%23, x617c^.f8)
          CASE %22 %25 THEN
            putlistword(%34, 0)
            putlistword(%23, x617c^.f8)
          FI
        CASE %35 THEN
          IF x617c^.bc
          CASE %4A THEN
            oputsaddr(2, s, 0)
            putlistword(%24, a)
          CASE %49 THEN
            oputsaddr(4, s, v)
            putlistword(%35, v)
          ELSE
            oputsaddr(0, s, v)
            putlistword(%24, a)
            putlistword(%35, v)
          FI
        CASE %34 %38 THEN
          IF x617c^.bc
          CASE %4A THEN
            oputsaddr(3, s, 0)
            putlistword(%24, a)
          CASE %49 THEN
            oputsaddr(5, 0, v)
            putlistword(%34, v)
          CASE %FF THEN
            oputsaddr(1, s, v)
            putlistword(%24, a)
            putlistword(%34, v)
          ELSE
            ofilerr(%11)
          FI
        CASE %36 THEN
          IF x617c^.bc <> TRUE THEN
            operror
          ELSE
            oputldlong(%36, 0, a, v)
            putlistword(%34, a)
            putlistword(%34, v)
          FI
        CASE %3A THEN
          IF cl
          CASE %20 THEN
            rangecheck(shiftr(v, 7), %1FF)
            IF instrerrflg <> 0 THEN saverror(%5E) FI
            collectopcode(v, 1)
          CASE %21 THEN
            oputldword(%34, 0, v)
            putlistword(%34, v)
          ELSE
            operror
          FI
        FI
      CASE %3D THEN
        IF x617c^.kind
        CASE %23 THEN
          p4c1a(x617c, %80)
          putlistword(%23, x617c^.f8)
        CASE %35 THEN
          IF x617c^.bc
          CASE %4A THEN
            oputsaddr(8, s, 0)
            putlistbyte(%24, s)
          CASE %49 THEN
            oputsaddr(%0A, 0, v)
            putlistbyte(%33, BYTE v)
          ELSE
            oputsaddr(6, s, v)
            putlistbyte(%24, s)
            putlistbyte(%33, BYTE v)
          FI
        CASE %34 %38 THEN
#ifdef SHIPPED
          ! by the part, as the neighbours (the original selects by the kind: %4A %49 %FF never match) !
          IF x617c^.bc
#else
          IF x617c^.kind
#endif
          CASE %4A THEN
            oputsaddr(9, s, 0)
            putlistbyte(%24, s)
          CASE %49 THEN
            oputsaddr(%0B, 0, v)
            putlistbyte(%32, BYTE v)
          CASE %FF THEN
            oputsaddr(7, s, v)
            putlistbyte(%24, s)
            putlistbyte(%32, BYTE v)
          ELSE
            ofilerr(%12)
          FI
        CASE %36 %66 THEN
          IF x617c^.bc <> TRUE THEN
            operror
          ELSE
            oputsaddr(7, s, v)
            putlistbyte(%32, s)
            putlistbyte(%32, BYTE v)
          FI
        CASE %3A THEN operror
        FI
      FI
    FI
  END p4ca2

  p518c PROCEDURE (k BYTE)
  ENTRY
    IF operandtype[k] <> %3B THEN
      IF segmode = TRUE THEN p4ca2(k, %20) ELSE operror FI
    ELSE
      x617c := #offsetpart[k]
      IF x617c^.kind
      CASE %32 %34 %36 THEN
        p4aa0(x617c)
        collectopcode(x617c^.f4, 1)
      CASE %3A THEN
        rangecheck(shiftr(x617c^.f4, 7), %1FF)
        IF instrerrflg = TRUE THEN saverror(%5E) FI
        collectopcode(x617c^.f4, 1)
      ELSE
        getnonabsolutebyte(x617c)
      FI
    FI
  END p518c

  getwordfield PROCEDURE (k BYTE)
  ENTRY
    IF operandtype[k] <> %3B THEN
      IF segmode = TRUE THEN p4ca2(k, %21) ELSE operror FI
    ELSE
      x617c := #offsetpart[k]
      IF x617c^.bc <> TRUE THEN
        operror
      ELSE
        IF x617c^.kind
        CASE %3A %32 %36 THEN x617c^.kind := %34
        CASE %33 THEN x617c^.kind := %35
        FI
        IF x617c^.kind
        CASE %34 %35 THEN
          oputldword(x617c^.kind, x617c^.b6, x617c^.f4)
          putlistword(x617c^.kind, x617c^.f4)
        CASE %23 THEN
          oputexref(%23, x617c^.f8, x617c^.f4)
          putlistword(%23, x617c^.f8)
        ELSE
          operror
        FI
      FI
    FI
  END getwordfield

  p5398 PROCEDURE (k BYTE)
  LOCAL
    hi WORD
    lo WORD
    m BYTE
  ENTRY
#ifdef SHIPPED
    ! the original lists the error of p4ca2 or operror below with an unset mark !
    m := %36
#endif
    x617c := #offsetpart[k]
    IF operandtype[k] <> %3B THEN
      IF segmode = TRUE THEN p4ca2(k, %22) ELSE operror FI
    ELSE
      IF x617c^.bc <> TRUE THEN
        operror
      ELSE
        hi := 0
        lo := x617c^.f4
        m := %36
        IF x617c^.kind
        CASE %35 %33 THEN
          m := %37
          x617c^.kind := %37
        CASE %34 %32 THEN x617c^.kind := %36
        CASE %36 THEN hi := x617c^.f2
        CASE %23 THEN hi := x617c^.f8
        ELSE
          operror
          x617c^.kind := %36
          hi := %FFFF
          lo := %FFFF
          instrerrflg := 0
        FI
        oputldlong(x617c^.kind, x617c^.b6, hi, lo)
        putlistlong(m, hi, lo)
      FI
    FI
    IF instrerrflg = TRUE THEN
      instrerrflg := 0
      oputldlong(%36, 0, %FFFF, %FFFF)
      putlistlong(m, %FFFF, %FFFF)
    FI
  END p5398

  p54f8 PROCEDURE
  LOCAL
    n BYTE
  ENTRY
    n := x617a - %23
    IF segmode = 0 THEN getwordfield(n) ELSE p4ca2(n, %25) FI
  END p54f8

  p552e PROCEDURE
  LOCAL
    v WORD
    nb BYTE
  ENTRY
    IF x617a = %3A THEN
      collectbits(0, 2)
    ELSE
      IF x617a = %4B THEN
        collectbits(offsetpart[0].f4 AND 3, 2)
      ELSE
        IF x617a
        CASE %0D THEN
          v := 2
          nb := 2
        CASE %0E THEN
          v := 4
          nb := 2
        CASE %14 %15 THEN
          IF x617a = %15 THEN v := shiftr(offsetpart[0].f4, 4) AND %F ELSE v := offsetpart[0].f4 AND %F FI
          nb := 2
        CASE %43 THEN
          v := %8E
          nb := 1
        CASE %44 THEN
          v := %8F
          nb := 1
        CASE %45 THEN
          v := %0F
          nb := 1
        CASE %46 THEN
          v := %4F
          nb := 1
        CASE %47 THEN
          v := 4
          nb := 2
        CASE %48 THEN
          v := 8
          nb := 2
        CASE %49 THEN
          v := 0
          nb := 2
        CASE %4A THEN
          v := %0C
          nb := 2
        ELSE
          formaterror
          RETURN
        FI
        collectopcode(v, nb)
      FI
    FI
  END p552e

  p5664 PROCEDURE
  LOCAL
    lim WORD
    a WORD
    b WORD
  ENTRY
    IF x617a
    CASE %0F %10 %11 %12 %13 THEN getnibfield(x617a - 15)
    CASE %42 THEN
      x617a := x617a - %42 + 1
      IF offsetpart[x617a].f4 AND %FF > 7 THEN
        instrerrflg := TRUE
        saverror(%5D)
      FI
      getnibfield(x617a)
    CASE %40 %41 THEN
      x617a := x617a - %40 + 1
      IF offsetpart[x617a].f4 > 7 THEN
        instrerrflg := TRUE
        saverror(%5D)
      FI
      getnibfield(x617a)
    CASE %16 %17 %18 THEN
      x617a := x617a - (%16 - 1)
      offsetpart[x617a].f4 -= 1
      getnibfield(x617a)
    CASE %19 %1A THEN
      x617a := x617a - (%19 - 2)
      offsetpart[x617a].f4 := offsetpart[x617a].f4 * 5
      offsetpart[x617a].f4 -= 1
      getnibfield(x617a)
    CASE %0A THEN collectopcode(0, 2)
    CASE %0B THEN collectopcode(15, 2)
    CASE %0C THEN collectopcode(14, 2)
    CASE %1B THEN collectopcode(0, 1)
    CASE %1C THEN collectopcode(%FF, 1)
    CASE %1D %1E %1F THEN
      x617a := x617a - %1D
      p518c(x617a)
    CASE %20 %21 %22 THEN
      IF bitcount <> %0F THEN formaterror FI
      x617a := x617a - %20
      getwordfield(x617a)
    CASE %23 %24 %25 THEN p54f8
    CASE %27 %28 THEN
      x617a := x617a - %26
      p5398(x617a)
    CASE %38 THEN collectbits(0, 1)
    CASE %39 THEN collectbits(1, 1)
    CASE %3F THEN
      oputldword(%34, 0, 1)
      putlistword(%34, 1)
    ELSE
      a := offsetpart[0].f4
      b := offsetpart[1].f4
      IF x617a
      CASE %29 THEN
        rangecheck(shiftr(a, 11), %1F)
        IF instrerrflg = TRUE THEN saverror(%5E) FI
        collectopcode(shiftr(a, 8), 2)
        collectopcode(a, 1)
      CASE %2A THEN collectbits(NOT a AND 3, 2)
      CASE %2B THEN collectbits(a AND 7, 3)
      CASE %2C THEN collectbits(a AND %1FF, 9)
      CASE %2D THEN collectbits(b AND 7, 3)
      CASE %2E %2F %30 %35 %36 %37 THEN
        IF x617a
        CASE %2E %35 THEN lim := 8
        CASE %2F %36 THEN lim := %10
        CASE %30 %37 THEN lim := %20
        FI
        IF b < 0 ORIF b > lim THEN
          instrerrflg := TRUE
          saverror(%5D)
        FI
        IF x617a >= %35 THEN b := - b FI
        oputldword(%34, 0, b)
        putlistword(%34, b)
      CASE %34 THEN collectbits(- b AND 7, 3)
      CASE %31 THEN
        IF b AND %FF80 <> 0 THEN
          instrerrflg := TRUE
          saverror(%5E)
        FI
        collectbits(b AND %7F, 7)
      CASE %32 THEN collectbits(b AND %7FFF, %0F)
      CASE %33 THEN
        b -= 1
        IF b AND %FFFE <> 0 THEN
          instrerrflg := TRUE
          saverror(%5D)
        FI
        collectbits(b, 1)
      CASE %3B THEN collectbits(a OR b, 4)
      CASE %3C THEN collectbits(a OR b OR offsetpart[2].f4, 4)
      CASE %3D THEN collectbits(a OR b OR offsetpart[2].f4 OR offsetpart[3].f4, 4)
      CASE %3E THEN collectbits(NOT (a OR b) AND 3, 2)
      ELSE
        p552e
      FI
    FI
  END p5664

  assembleinstr PROCEDURE
  LOCAL
    opw WORD
    sh INTEGER
    f BYTE
  ENTRY
    x617e := 0
    x6178 := 0
    opw := opcodtabptr^.a
    f := opcodtabptr^.cl
    DO
      x617a := x5b8c[f][x617e]
      IF x617a
      CASE 0 THEN EXIT
      CASE %FF THEN
        f += 1
        x617e := %FF
      CASE 9 THEN
        IF bitcount <> %0F THEN formaterror FI
        bitcount := %FF
        x6178 := outputcheck(opw)
      CASE 1 THEN collectopcode(shiftr(opw, 8), 1)
      CASE 2 3 THEN
        IF x617a = 2 THEN sh := %0C ELSE sh := 4 FI
        collectopcode(shiftr(opw, sh), 2)
      CASE 4 THEN collectopcode(opw, 2)
      CASE 5 THEN collectbits(shiftr(opw, 7) AND 1, 1)
      CASE 6 THEN collectbits(shiftr(opw, 3) AND 1, 1)
      CASE 7 THEN collectbits(shiftr(opw, 6) AND 3, 2)
      CASE 8 THEN collectbits(shiftr(opw, 9) AND %7F, 7)
      ELSE
        p5664
      FI
      x617e += 1
      IF x617e = 5 THEN EXIT FI
    OD
  END assembleinstr

  translateinstr PROCEDURE (ix WORD)
  LOCAL
    v INTEGER
    base INTEGER
    j BYTE
    fm BYTE
  ENTRY
    IF ix = 0 THEN
      oputldlong(%36, 0, %FFFF, %FFFF)
      putlistword(%34, %FFFF)
      putlistword(%34, %FFFF)
      RETURN
    FI
    opcodtabptr := #optab[ix]
    x617e := 0
    j := 0
    instrerrflg := 0
    fm := opcodtabptr^.form
    DO
      IF opcls[fm][j]
      CASE %12 THEN EXIT
      CASE %1C THEN
        getoperand(x617e)
        EXIT
      CASE %FF THEN
        fm += 1
        j := %FF
        x617e -= 1
      CASE 6 %0C %0D THEN
        getoperand(x617e)
        x617e += 1
        getoperand(x617e)
      CASE 9 %0A %0B THEN
        getoperand(x617e)
        IF offsetpart[x617e].kind
        CASE %32 %34 %36 THEN
          IF addrmode = 'R' THEN
            instrerrflg := TRUE
            saverror(%5E)
          FI
        CASE %33 %35 THEN
          IF addrmode = 'A' THEN
            instrerrflg := TRUE
            saverror(%5E)
          FI
        CASE %23 THEN
          instrerrflg := TRUE
          saverror(%5E)
        FI
        IF offsetpart[x617e].b6 <> currentsection ANDIF offsetpart[x617e].b6 <> TRUE THEN
          instrerrflg := TRUE
          saverror(%5E)
        FI
        v := INTEGER offsetpart[x617e].f4
        base := INTEGER (WORD sizetable[opcodtabptr^.cl] + locntr)
        IF opcls[fm][j]
        CASE 9 THEN v := (v - base) / 2
        CASE %0B THEN v := (base - v) / 2
        CASE %0A THEN v := v - base
        FI
        offsetpart[x617e].f4 := WORD v
        offsetpart[x617e].kind := %3A
      CASE %11 THEN
        getoperand(x617e)
        offsetpart[x617e].f4 := shiftr(offsetpart[x617e].f4, 4)
        IF offsetpart[x617e].f4 = 0 THEN operror FI
      CASE 8 THEN
        getoperand(x617e)
        offsetpart[x617e].f4 := offsetpart[x617e].f4 AND %F
        IF offsetpart[x617e].f4 = 0 THEN operror FI
      ELSE
        getoperand(x617e)
      FI
      x617e += 1
      j += 1
      IF j = 2 THEN EXIT FI
      IF x617e >= 5 THEN
        instrerrflg := TRUE
        saverror(%FF)
        EXIT
      FI
    OD
    assembleinstr
  END translateinstr
END ofile

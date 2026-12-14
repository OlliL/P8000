! getops.p: /lib/as2 and /lib/asz2 0x3722..0x47f0 (PLZ/SYS), module getops of the overlay of pass 2 (u8as: e.getops),
  with its data 0x5f76..0x6176: the operands of an instruction read from the intermediate file (gettag, getoperand)
  and the expressions pass 1 left open, computed on a stack of longs (alloperators, logoperators, abop, twoopex) !

getops MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC
  LW ARRAY [2 WORD]
  PLW ^LW

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  getsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  shiftr PROCEDURE (WORD INTEGER) RETURNS (WORD)
  ladd PROCEDURE (PLW PLW PLW)
  lsub PROCEDURE (PLW PLW PLW)
  lmul PROCEDURE (PLW PLW PLW)
  ldiv PROCEDURE (PLW PLW PLW)
  lmod PROCEDURE (PLW PLW PLW)
  land PROCEDURE (PLW PLW PLW)
  lor PROCEDURE (PLW PLW PLW)
  lxor PROCEDURE (PLW PLW PLW)
  lshr PROCEDURE (PLW PLW PLW)
  lshl PROCEDURE (PLW PLW PLW)
  lneg PROCEDURE (PLW PLW)
  lnot PROCEDURE (PLW PLW)
  leq PROCEDURE (PLW PLW) RETURNS (BYTE)
  lne PROCEDURE (PLW PLW) RETURNS (BYTE)
  lgt PROCEDURE (PLW PLW) RETURNS (BYTE)
  llt PROCEDURE (PLW PLW) RETURNS (BYTE)
  lge PROCEDURE (PLW PLW) RETURNS (BYTE)
  lle PROCEDURE (PLW PLW) RETURNS (BYTE)
  saverror PROCEDURE (BYTE)
  getifilebyte PROCEDURE RETURNS (BYTE)
  getifileword PROCEDURE RETURNS (WORD)
  symptr PSYM
  segmode BYTE
  sectab ARRAY [15 SECT]
  currentsection BYTE
  instrerrflg BYTE
  endseg BYTE
  sequencecount BYTE
  offsetpart ARRAY [10 REC]
  operandtype ARRAY [10 BYTE]

GLOBAL
  x5f76 LW
  x5f7a BYTE
  x5f7c WORD
  x5f7e REC
  x5f8c PREC
  x5f8e PLW
  x5f90 PLW
  itag BYTE
  exsec ARRAY [11 BYTE]
  exstack ARRAY [10 LW]
  exindex BYTE
  extag ARRAY [11 BYTE]
  exdisp WORD

GLOBAL
  expressionerror PROCEDURE
  ENTRY
    instrerrflg := TRUE
    saverror(%6E)
  END expressionerror

  findsymbol PROCEDURE (n WORD) RETURNS (p PSYM)
  ENTRY
    p := symaddr(n)
    IF p^.kind
    CASE %6E %6D %6F %71 THEN p := findsymbol(p^.vlo)
    FI
  END findsymbol

  findsym2 PROCEDURE (n WORD) RETURNS (p PSYM)
  ENTRY
    p := symaddr(n)
    IF p^.kind
    CASE %6D THEN p := findsymbol(p^.vlo)
    FI
  END findsym2

  symbolexternal PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF symptr^.attr AND 8 <> 0 THEN r := TRUE FI
  END symbolexternal

  settag PROCEDURE (q PREC) RETURNS (k BYTE, s BYTE, m BYTE)
  ENTRY
    s := TRUE
    k := %36
    m := %3B
    q^.f4 := symptr^.vlo
    q^.f2 := 0
    IF symptr^.kind = %66 THEN
      q^.f2 := symptr^.vhi
    ELSE
      IF symptr^.kind = %69 THEN
        symptr := findsymbol(symptr^.vhi)
        q^.f4 := symptr^.vlo
      ELSE
        IF symptr^.attr AND 4 <> 0 THEN
          IF symptr^.attr AND 1 <> 0 THEN
            IF segmode = TRUE THEN k := %38 ELSE k := %34 FI
          ELSE
            k := %35
          FI
          s := BYTE symptr^.vhi
          IF segmode = TRUE THEN m := %3C FI
        ELSE
          instrerrflg := TRUE
          saverror(%32)
          k := %34
          symptr^.vlo := 0
        FI
      FI
    FI
  END settag

  scantag PROCEDURE (stop BYTE)
  LOCAL
    unused WORD
  ENTRY
    sequencecount := 0
    itag := getifilebyte
    DO
      IF itag = stop THEN EXIT FI
      IF itag
      CASE %30 %10 %21 %28 %29 %45 %23 THEN x5f7c := getifileword
      CASE %20 %40 %42 THEN x5f7a := getifilebyte
      CASE %41 THEN
        sequencecount := getifilebyte
        itag := getifilebyte
      CASE %22 THEN
        x5f7c := getifileword
        x5f7c := getifileword
      CASE %03 THEN
        endseg := TRUE
        EXIT
      CASE %0F THEN x5f7a := getifilebyte
      CASE %25 THEN
        x5f7a := getifilebyte
        x5f7c := getifileword
      FI
      IF sequencecount > 0 THEN
        sequencecount -= 1
      ELSE
        itag := getifilebyte
      FI
    OD
  END scantag

  externalsym PROCEDURE (q PREC) RETURNS (r BYTE)
  LOCAL
    n WORD
  ENTRY
    n := getifileword
    symptr := findsymbol(n)
    IF symbolexternal = TRUE THEN
      q^.kind := %23
      q^.f4 := symptr^.vlo
      IF segmode = TRUE THEN r := %3C ELSE r := %3B FI
    ELSE
      q^.kind, q^.b6, r := settag(q)
    FI
  END externalsym

  initop PROCEDURE (q PREC)
  ENTRY
    q^.f8 := 0
    q^.fa := 0
    q^.b6 := %FF
    q^.bc := %FF
    q^.f2 := 0
    q^.f4 := 0
  END initop

  longword PROCEDURE (q PREC)
  ENTRY
    q^.kind := %36
    q^.f2 := getifileword
    q^.f4 := getifileword
  END longword

  gettag PROCEDURE (code BYTE, q PREC) RETURNS (r BYTE)
  LOCAL
    b BYTE
    unused WORD
  ENTRY
    r := %3B
    q^.bc := %FF
    IF code
    CASE %20 THEN
      q^.kind := %32
      q^.f4 := WORD getifilebyte
    CASE %21 THEN
      q^.kind := %34
      q^.f4 := getifileword
    CASE %22 THEN longword(q)
    CASE %25 THEN
      q^.b6 := getifilebyte
      q^.f4 := getifileword
      q^.kind := %36
      r := %3C
    CASE %23 THEN r := externalsym(q)
    CASE %11 THEN
      q^.kind := %30
      q^.f4 := getifileword
    CASE %10 THEN
      q^.kind := %31
      q^.f4 := getifileword
    CASE %29 THEN
      q^.kind := %30
      q^.f4 := getifileword + sectab[currentsection].i
    CASE %28 THEN
      q^.kind := %31
      q^.f4 := getifileword + sectab[currentsection].i
    CASE %42 THEN
      b := getifilebyte
      code := getifilebyte
      r := gettag(code, q)
      q^.kind += 1
      q^.b6 := b
    CASE %45 THEN
      x5f76[1] := getifileword
      x5f76[0] := 0
      x5f8e := #x5f76
      code := getifilebyte
      r := gettag(code, q)
      IF q^.kind
      CASE %32 %34 %33 %35 %36 %38 THEN
        ladd(PLW (#q^.f2), x5f8e, x5f8e)
        q^.f2 := x5f76[0]
        q^.f4 := x5f76[1]
      CASE %23 THEN q^.f8 := x5f76[1]
      ELSE
        ladd(PLW (#q^.f2), x5f8e, x5f8e)
        q^.f8 := x5f76[1]
      FI
    CASE %48 THEN
      code := getifilebyte
      r := gettag(code, q)
      r := %3D
    FI
  END gettag

  falsify PROCEDURE (q PLW)
  ENTRY
    q^[0] := 0
    q^[1] := 0
  END falsify

  truthify PROCEDURE (q PLW)
  ENTRY
    q^[0] := %FF
    q^[1] := %FF
  END truthify

  logoperators PROCEDURE (i BYTE)
  LOCAL
    a PLW
    b PLW
  ENTRY
    a := #exstack[i]
    b := #exstack[exindex]
    IF itag
    CASE %A5 THEN land(a, b, a)
    CASE %A4 THEN lor(a, b, a)
    CASE %AB THEN lxor(a, b, a)
    CASE %CF THEN lshr(a, b, a)
    CASE %CE THEN lshl(a, b, a)
    CASE %90 THEN IF leq(a, b) = 0 THEN falsify(a) ELSE truthify(a) FI
    CASE %98 THEN IF lne(a, b) = 0 THEN falsify(a) ELSE truthify(a) FI
    CASE %93 THEN IF lgt(a, b) = 0 THEN falsify(a) ELSE truthify(a) FI
    CASE %92 THEN IF llt(a, b) = 0 THEN falsify(a) ELSE truthify(a) FI
    CASE %9A THEN IF lge(a, b) = 0 THEN falsify(a) ELSE truthify(a) FI
    CASE %99 THEN IF lle(a, b) = 0 THEN falsify(a) ELSE truthify(a) FI
    FI
  END logoperators

  alloperators PROCEDURE (i BYTE)
  LOCAL
    a PLW
    b PLW
  ENTRY
    a := #exstack[i]
    b := #exstack[exindex]
    IF itag
    CASE %85 THEN ladd(a, b, a)
    CASE %86 THEN lsub(a, b, a)
    CASE %87 THEN lmul(a, b, a)
    CASE %88 THEN ldiv(a, b, a)
    CASE %A9 THEN lmod(a, b, a)
    ELSE
      logoperators(i)
    FI
    extag[i] := %36
    IF exsec[i] = TRUE THEN
      IF exsec[exindex] <> TRUE THEN exsec[i] := exsec[exindex] FI
    ELSE
      IF exsec[exindex] <> TRUE THEN exsec[i] := TRUE FI
    FI
  END alloperators

  abop PROCEDURE (i BYTE)
  ENTRY
    IF extag[exindex]
    CASE %32 %34 %36 THEN alloperators(i)
    CASE %33 %35 %37 THEN
      IF itag = %85 THEN
        x5f8e := #exstack[i]
        ladd(x5f8e, #exstack[exindex], x5f8e)
        extag[i] := %35
        exsec[i] := exsec[exindex]
      ELSE
        expressionerror
      FI
    CASE %23 THEN
      IF itag = %85 THEN
        x5f76[0] := 0
        x5f76[1] := exdisp
        x5f8e := #x5f76
        x5f90 := #exstack[i]
        ladd(x5f8e, x5f90, x5f8e)
        exdisp := x5f76[1]
        extag[i] := %23
        exsec[i] := exsec[exindex]
        exstack[i][0] := exstack[exindex][0]
        exstack[i][1] := exstack[exindex][1]
      ELSE
        expressionerror
      FI
    FI
  END abop

  twoopex PROCEDURE (i BYTE, j BYTE)
  ENTRY
    IF exindex < 1 THEN
      expressionerror
      RETURN
    FI
    IF extag[i]
    CASE %32 %34 %36 THEN abop(i)
    CASE %33 %35 %37 %38 THEN
      x5f8e := #exstack[i]
      x5f90 := #exstack[exindex]
      IF extag[exindex]
      CASE %32 %34 %36 THEN
        IF itag
        CASE %85 THEN ladd(x5f8e, x5f90, x5f8e)
        CASE %86 THEN lsub(x5f8e, x5f90, x5f8e)
        ELSE
          expressionerror
        FI
      ELSE
        IF itag = %86 THEN
          IF extag[exindex]
          CASE %33 %35 %37 %38 THEN
            lsub(x5f8e, x5f90, x5f8e)
            operandtype[j] := %3B
            extag[i] := %36
            exsec[i] := TRUE
          FI
        ELSE
          expressionerror
        FI
      FI
    CASE %23 THEN
      x5f76[0] := 0
      x5f76[1] := exdisp
      x5f8e := #x5f76
      x5f90 := #exstack[exindex]
      IF extag[exindex]
      CASE %32 %34 %36 THEN
        IF itag
        CASE %85 THEN
          ladd(x5f8e, x5f90, x5f8e)
          exdisp := x5f76[1]
          extag[i] := %23
        CASE %86 THEN
          lsub(x5f8e, x5f90, x5f8e)
          exdisp := x5f76[1]
          extag[i] := %23
        ELSE
          expressionerror
        FI
      ELSE
        expressionerror
      FI
    FI
    exindex -= 1
  END twoopex

  getoperand PROCEDURE (k BYTE)
  LOCAL
    j BYTE
    op BYTE
    r BYTE
    p PSYM
  ENTRY
    operandtype[k] := %3B
    initop(#offsetpart[k])
    itag := getifilebyte
    IF itag
    CASE %17 THEN
      exindex := %FF
      exdisp := 0
      DO
        itag := getifilebyte
        j := exindex - 1
        x5f8c := #offsetpart[k]
        IF itag
        CASE %18 THEN
          IF exindex > 0 THEN
            expressionerror
            x5f8c^.f4 := 0
            x5f8c^.f2 := 0
            x5f8c^.kind := %34
          ELSE
            x5f8c^.f2 := exstack[0][0]
            x5f8c^.f4 := exstack[0][1]
            x5f8c^.kind := extag[0]
            IF extag[0] = %23 THEN x5f8c^.f8 := exdisp FI
            x5f8c^.b6 := exsec[0]
          FI
          RETURN
        CASE %85 %86 %87 %88 %A9 %A5 %A4 %AB %CE %CF %90 %98 %93 %92 %9A %99 THEN
          twoopex(j, k)
          IF instrerrflg = TRUE THEN EXIT FI
        CASE %CB THEN
          IF extag[exindex]
          CASE %32 %34 %36 THEN
            x5f8e := #exstack[exindex]
            lneg(x5f8e, x5f8e)
            extag[exindex] := %36
          ELSE
            expressionerror
            EXIT
          FI
        CASE %AA THEN
          x5f8e := #exstack[exindex]
          IF extag[exindex]
          CASE %32 %34 %36 THEN
            lnot(x5f8e, x5f8e)
            extag[exindex] := %36
          ELSE
            expressionerror
            EXIT
          FI
        CASE %CA THEN
          p := symaddr(exstack[exindex][1])
          IF p^.kind
          CASE %6F %71 THEN exstack[exindex][1] := getsize(p^.vhi, 0)
          CASE %78 THEN exstack[exindex][1] := getsize(p^.vlo, 0)
          ELSE
            instrerrflg := TRUE
            saverror(%65)
#ifdef SHIPPED
            ! the original leaves the index of the symbol as the value !
            exstack[exindex][1] := 0
#endif
          FI
        ELSE
          exindex += 1
          IF exindex < 10 THEN
            initop(#x5f7e)
            r := gettag(itag, #x5f7e)
            exstack[exindex][0] := x5f7e.f2
            exstack[exindex][1] := x5f7e.f4
            extag[exindex] := x5f7e.kind
            IF x5f7e.kind = %23 THEN exdisp := x5f7e.f8 FI
            exsec[exindex] := x5f7e.b6
            IF operandtype[k] < r THEN operandtype[k] := r FI
          ELSE
            expressionerror
            EXIT
          FI
        FI
      OD
      scantag(%18)
      x5f8c^.f2 := 0
      x5f8c^.f4 := 0
      x5f8c^.kind := %36
      x5f8c^.b6 := %FF
    CASE %D8 %D9 THEN
      op := itag
      getoperand(k)
      IF op = %D8 THEN offsetpart[k].bc := %4A ELSE offsetpart[k].bc := %49 FI
    CASE %D3 %D4 THEN
      op := itag
      getoperand(k)
      IF offsetpart[k].kind = %34 ORIF offsetpart[k].kind = %36 THEN
        IF op = %D3 THEN offsetpart[k].f4 := shiftr(offsetpart[k].f4, 8) FI
        offsetpart[k].f4 := offsetpart[k].f4 AND %FF
        offsetpart[k].kind := %32
        offsetpart[k].b6 := 1
      ELSE
        IF op = %D3 THEN offsetpart[k].bc := %47 ELSE offsetpart[k].bc := %46 FI
      FI
    ELSE
      operandtype[k] := gettag(itag, #offsetpart[k])
    FI
  END getoperand
END getops

! CaseTables.p: /usr/lib/plzcg3 0x2a3c..0x3462 (PLZ/SYS), its data 0x60f0..0x6194: the tables of CASE: the code that
  searches them (CPIR) and their data, behind the data of the module !

casetables MODULE

CONSTANT
  SNONE := 0
  SBYTE := 1
  SWORD := 3
  ICP := 6
  SLONG := 7
  IINC := %0B
  IJP := %0C
  IJR := %0D
  ILD := %0E
  ILDA := %0F
  RSW := %0F
  ILDK := %12
  ISLA := %1C
  RBYTE := %20
  RWORD := %21
  RLONG := %22
  RREL := %25
  ICPIR := %26
  IDJNZ := %2A
  RNREP := %41

TYPE
  PAIR RECORD [val WORD adr WORD]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]
  CTAB RECORD [jump PINST table PINST other WORD]
  PPAIR ^PAIR
  PTRIP ^TRIP
  TRIP RECORD [hi WORD lo WORD lab WORD]
  PBW ^BW
  BW RECORD [val BYTE lab WORD]

EXTERNAL
  putob PROCEDURE (BYTE)
  putow PROCEDURE (WORD)
  fatal PROCEDURE (BYTE)
  instri PROCEDURE (BYTE BYTE BYTE WORD) RETURNS (PINST)
  instrir PROCEDURE (BYTE BYTE BYTE BYTE) RETURNS (PINST)
  instrra PROCEDURE (BYTE BYTE BYTE WORD) RETURNS (PINST)
  instrda PROCEDURE (BYTE BYTE BYTE WORD) RETURNS (PINST)
  instcpir PROCEDURE (BYTE BYTE BYTE BYTE BYTE WORD) RETURNS (PINST)
  instrdx PROCEDURE (BYTE BYTE BYTE WORD BYTE) RETURNS (PINST)
  instjp PROCEDURE (BYTE BYTE WORD BYTE) RETURNS (PINST)
  instjr PROCEDURE (BYTE BYTE WORD WORD) RETURNS (PINST)
  labadr PROCEDURE (WORD) RETURNS (WORD)
  instsize PROCEDURE (PINST) RETURNS (BYTE)
  operand PROCEDURE (PINST BYTE) RETURNS (POPND)
  setlen PROCEDURE (PINST BYTE)
  opreg PROCEDURE (PREGO) RETURNS (BYTE)
  opabs PROCEDURE (PADRO) RETURNS (BYTE WORD)
  opabsval PROCEDURE (PADRO) RETURNS (WORD)
  tableof PROCEDURE (PBW) RETURNS (PBW)
  replace PROCEDURE (PINST PINST)
  linkinst PROCEDURE (PINST PINST)
  setlens PROCEDURE (PINST)
  segment BYTE
  adrsize BYTE
  adrlen BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]CaseTables.p%T1.1 11/05/81 12:40:29 - 87wega3.2c.%00'
  cases ARRAY [10 CTAB]  ! the open tables: the jump (ISJP), its table (ICASE), the label of ELSE !
  ncases BYTE

GLOBAL

  initcases PROCEDURE
  ENTRY
    ncases := 1
  END initcases

  ! A jump through a table (ISJP). !
  addjump PROCEDURE (i PINST)
  LOCAL
    o POPND
  ENTRY
    IF ncases > 9 THEN fatal(40) FI
    cases[ncases].jump := i
    o := operand(i, 4)
    cases[ncases].other := opabsval(PADRO o)
    ncases += 1
  END addjump

  ! Its table: the length of the search is known now. !
  addtable PROCEDURE (i PINST, lab WORD)
  LOCAL
    k BYTE
    len BYTE
    o POPND
    tag BYTE
    n WORD
  ENTRY
    k := 1
    DO
      IF k >= ncases THEN fatal(41) FI
      IF cases[k].other = lab THEN EXIT FI
      k += 1
    OD
    cases[k].table := i
    IF instsize(i)
    CASE SBYTE SWORD THEN
      len := 2 * adrlen + %10
    CASE SLONG THEN
      len := adrlen + %12
    FI
    o := operand(i, 1)
    tag, n := opabs(PADRO o)
    IF n > %0E THEN len += 2 FI
    setlen(cases[k].jump, len)
  END addtable

INTERNAL

  ! LDA values; LD count; CPIR; SLA count; LD address; JP @. !
  search PROCEDURE (size BYTE, reg BYTE, radr BYTE, rcnt BYTE, n BYTE, vals WORD, adrs WORD) RETURNS (r PINST)
  LOCAL
    i1 PINST
    i2 PINST
  ENTRY
    r := instrda(ILDA, SNONE, radr, vals)
    i1 := r
    IF n < %10 THEN
      i2 := instri(ILDK, SWORD, rcnt, WORD n)
    ELSE
      i2 := instri(ILD, SWORD, rcnt, WORD n)
    FI
    linkinst(i1, i2)
    i1 := i2
    i2 := instcpir(ICPIR, size, reg, radr, rcnt, 6)
    linkinst(i1, i2)
    i1 := i2
    IF segment = 1 THEN
      i2 := instri(ISLA, SWORD, rcnt, 2)
    ELSE
      i2 := instri(ISLA, SWORD, rcnt, 1)
    FI
    linkinst(i1, i2)
    i1 := i2
    i2 := instrdx(ILD, adrsize, radr, adrs, rcnt)
    linkinst(i1, i2)
    i1 := i2
    i2 := instjp(IJP, SNONE, 8, radr)
    linkinst(i1, i2)
  END search

  ! Long values: a loop with CPL, JR and DJNZ. !
  searchl PROCEDURE (size BYTE, reg BYTE, radr BYTE, rcnt BYTE, n BYTE, vals WORD) RETURNS (r PINST)
  LOCAL
    i1 PINST
    i2 PINST
    ra2 BYTE
    step WORD
  ENTRY
    IF segment = 1 THEN
      ra2 := radr + 1
      step := 8
    ELSE
      ra2 := radr
      step := 6
    FI
    r := instrda(ILDA, SNONE, radr, vals - step)
    i1 := r
    IF n < %10 THEN
      i2 := instri(ILDK, SWORD, rcnt, WORD n)
    ELSE
      i2 := instri(ILD, SWORD, rcnt, WORD n)
    FI
    linkinst(i1, i2)
    i1 := i2
    i2 := instri(IINC, SWORD, ra2, step)
    linkinst(i1, i2)
    i1 := i2
    i2 := instrir(ICP, SLONG, reg, radr)
    linkinst(i1, i2)
    i1 := i2
    i2 := instjr(IJR, SNONE, 6, 1)
    linkinst(i1, i2)
    i1 := i2
    i2 := instrra(IDJNZ, SNONE, rcnt, 4)
    linkinst(i1, i2)
    i1 := i2
    i2 := instri(IINC, SWORD, ra2, 4)
    linkinst(i1, i2)
    i1 := i2
    i2 := instrir(ILD, adrsize, radr, radr)
    linkinst(i1, i2)
    i1 := i2
    i2 := instjp(IJP, SNONE, 8, radr)
    linkinst(i1, i2)
  END searchl

GLOBAL

  ! data: the place of the tables; r: behind them. !
  gencases PROCEDURE (data WORD) RETURNS (r WORD)
  LOCAL
    k BYTE
    rval BYTE
    radr BYTE
    rcnt BYTE
    vals WORD
    adrs WORD
    size BYTE
    n WORD
    i PINST
    o POPND
    tag BYTE
    last WORD
  ENTRY
    r := data
    k := 1
    DO
      IF k = ncases THEN EXIT FI
      i := cases[k].table
      o := operand(i, 1)
      tag, last := opabs(PADRO o)
      n := last + 1
      i := cases[k].jump
      size := instsize(i)
      o := operand(i, 1)
      rval := opreg(PREGO o)
      o := operand(i, 2)
      radr := opreg(PREGO o)
      o := operand(i, 3)
      rcnt := opreg(PREGO o)
      vals := r
      IF size
      CASE SBYTE THEN
        IF n AND 1 = 1 THEN
          r += n + 1
        ELSE
          r += n
        FI
      CASE SWORD THEN
        r += n * 2
      CASE SLONG THEN
        r += n * 4
      FI
      adrs := r
      r += WORD adrlen * n
      IF size
      CASE SWORD SBYTE THEN
        i := search(size, rval, radr, rcnt, BYTE n, vals, adrs)
      CASE SLONG THEN
        i := searchl(size, rval, radr, rcnt, BYTE n, vals)
      FI
      setlens(i)
      replace(cases[k].jump, i)
      k += 1
    OD
  END gencases

INTERNAL

  ! The values backwards, then the addresses. !
  tableb PROCEDURE (p PBW, n WORD, lab WORD)
  LOCAL
    k BYTE
  ENTRY
    putob(RNREP)
    IF n AND 1 = 1 THEN
      putob(BYTE n + 1)
    ELSE
      putob(BYTE n + 2)
    FI
    putob(RBYTE)
    k := BYTE n
    DO
      IF k = 0 THEN EXIT FI
      putob(p^.val)
      p := INC p
      k -= 1
    OD
    putob(0)
    IF n AND 1 <> 1 THEN putob(0) FI
    putob(RREL)
    putob(1)
    putow(labadr(lab))
    k := BYTE n
    DO
      IF k = 0 THEN EXIT FI
      p := DEC p
      putob(RREL)
      putob(1)
      putow(labadr(p^.lab))
      k -= 1
    OD
  END tableb

  tablew PROCEDURE (p PPAIR, n WORD, lab WORD)
  LOCAL
    k BYTE
  ENTRY
    putob(RNREP)
    putob(BYTE n + 1)
    putob(RWORD)
    k := BYTE n
    DO
      IF k = 0 THEN EXIT FI
      putow(p^.val)
      p := INC p
      k -= 1
    OD
    putow(0)
    putob(RREL)
    putob(1)
    putow(labadr(lab))
    k := BYTE n
    DO
      IF k = 0 THEN EXIT FI
      p := DEC p
      putob(RREL)
      putob(1)
      putow(labadr(p^.adr))
      k -= 1
    OD
  END tablew

  tablel PROCEDURE (p PTRIP, n WORD, lab WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      putob(RLONG)
      putow(p^.hi)
      putow(p^.lo)
      putob(RREL)
      putob(1)
      putow(labadr(p^.lab))
      p := INC p
      n -= 1
    OD
    putob(RLONG)
    putow(0)
    putow(0)
    putob(RREL)
    putob(1)
    putow(labadr(lab))
  END tablel

GLOBAL

  puttables PROCEDURE
  LOCAL
    k BYTE
    i PINST
    o1 POPND
    o2 POPND
    tag BYTE
    n WORD
  ENTRY
    k := 1
    putob(RSW)
    putob(0)
    DO
      IF k = ncases THEN EXIT FI
      i := cases[k].table
      o1 := operand(i, 1)
      o2 := operand(i, 2)
      tag, n := opabs(PADRO o1)
      IF instsize(i)
      CASE SBYTE THEN
        tableb(tableof(PBW o2), n, cases[k].other)
      CASE SWORD THEN
        tablew(PPAIR tableof(PBW o2), n, cases[k].other)
      CASE SLONG THEN
        tablel(PTRIP tableof(PBW o2), n, cases[k].other)
      FI
      k += 1
    OD
    putob(RSW)
    putob(1)
  END puttables

END casetables

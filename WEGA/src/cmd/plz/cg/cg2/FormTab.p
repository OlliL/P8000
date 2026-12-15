! FormTab.p: /usr/lib/plzcg2 0x71d8..0x7b70 (PLZ/SYS), its data 0x6f4e..0x846a: the parameters and results of the
  procedure: registers and places in the frame !

formtab MODULE

CONSTANT
  SNONE := 0
  SBYTE := 1
  MREG := 2
  MIR := 3
  SWORD := 3
  TFRAME := 4
  MX := 5
  SLONG := 7
  MSTK := 8
  IINC := %0B
  ILD := %0E
  ILDM := %13
  IPUSH := %19

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  FORM RECORD [num BYTE size WORD pos WORD reg WORD off WORD]
  PFORM ^FORMS
  FORMS ARRAY [256 FORM]

EXTERNAL
  fatal PROCEDURE (BYTE)
  gen2raw PROCEDURE (BYTE BYTE PDESC PDESC)
  gen4raw PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  setmode PROCEDURE (PDESC BYTE)
  setsize PROCEDURE (PDESC BYTE)
  setmem PROCEDURE (PDESC BYTE)
  settag PROCEDURE (PDESC BYTE WORD)
  setreg PROCEDURE (PDESC WORD)
  setbase PROCEDURE (PDESC WORD)
  setindex PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  movesp PROCEDURE (WORD)
  initstkoff PROCEDURE
  evenstkoff PROCEDURE
  takeparm PROCEDURE (WORD BYTE) RETURNS (WORD WORD)
  initparms PROCEDURE
  regsize PROCEDURE (WORD) RETURNS (BYTE)
  bytereg PROCEDURE (WORD) RETURNS (WORD)
  ishigh PROCEDURE (WORD) RETURNS (BYTE)
  segment BYTE
  adrsize BYTE
  parmbase WORD
  regfpo WORD
  regsp WORD
  dimm3 DESC
  dimm8 DESC
  loclen WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]FormTab.p%T1.3 02/03/82 15:16:41 - 87wega3.2c.%00'
  y6F80 ARRAY [126 BYTE]
  inframe BYTE  ! always 0: the parameters in registers are saved in the frame !
  ninparms BYTE
  nresults BYTE
  ! the parameters of the procedure from 1: size, place in the Z code, register (%FFFF: on the stack), offset !
  inparms FORMS
  results FORMS  ! its results !
  inlen WORD
  reslen WORD
  savelen WORD

GLOBAL

  initforms PROCEDURE
  ENTRY
    ninparms := 0
    nresults := 0
    inlen := 0
    reslen := 0
  END initforms

  addinparm PROCEDURE (num BYTE, size WORD, pos WORD)
  ENTRY
    ninparms += 1
    inparms[ninparms].num := num
    inparms[ninparms].size := size
    inparms[ninparms].pos := pos
    size += size AND 1
    inlen += size
  END addinparm

  addresult PROCEDURE (num BYTE, size WORD, pos WORD)
  ENTRY
    nresults += 1
    results[nresults].num := num
    results[nresults].size := size
    results[nresults].pos := pos
    size += size AND 1
    reslen += size
  END addresult

  placeforms PROCEDURE
  LOCAL
    k BYTE
    size WORD
    reg WORD
    x5 WORD
    len WORD
    u1 WORD
    off WORD
    step BYTE
    n BYTE
    kind BYTE
    tab PFORM
  ENTRY
    step := 1
    x5 := 0
    len := 0
    DO
      IF step
      CASE 1 THEN
        k := 1
        initparms
        initstkoff
        savelen := 0
        tab := #inparms
        n := ninparms
        kind := 0
      CASE 2 THEN
        k := 1
        initparms
        evenstkoff
        savelen := 0
        tab := #results
        n := nresults
        kind := 1
      ELSE
        EXIT
      FI
      DO
        IF k > n THEN EXIT FI
        size := tab^[k].size
        reg, off := takeparm(size, kind)
        tab^[k].reg := reg
        IF reg = %FFFF THEN tab^[k].off := off FI
        k += 1
      OD
      k := n
      DO
        IF k < 1 THEN EXIT FI
        IF tab^[k].reg = %FFFF THEN
          k -= 1
        ELSE
          size := tab^[k].size
          len += size
          savelen += size
          tab^[k].off := -len
          IF size = 1 THEN
            len += 1
            savelen += 1
          FI
          k -= 1
        FI
      OD
      step += 1
    OD
  END placeforms

  pushparm PROCEDURE (reg WORD, size WORD)
  LOCAL
    o1 PDESC
    u1 WORD
    sp PDESC
    o3 PDESC
    o4 PDESC
    o5 PDESC
  ENTRY
    sp := newdesc(MSTK, adrsize)
    setmem(sp, 1)
    setbase(sp, regsp)
    o1 := newdesc(MREG, regsize(reg))
    setreg(o1, reg)
    IF size
    CASE 1 THEN
      IF ishigh(reg) = 1 THEN
        o3 := newdesc(MREG, SBYTE)
        setreg(o3, bytereg(5))
        setreg(o1, bytereg(reg))
        gen2raw(ILD, SBYTE, o3, o1)
        setreg(o3, 6)
        setsize(o3, SWORD)
        gen2raw(IPUSH, SWORD, sp, o3)
        freedesc(o3)
      ELSE
        reg += 1
        setreg(o1, reg)
        setsize(o1, SWORD)
        gen2raw(IPUSH, SWORD, sp, o1)
      FI
      freedesc(o1)
      freedesc(sp)
    CASE 2 THEN
      gen2raw(IPUSH, SWORD, sp, o1)
      freedesc(o1)
      freedesc(sp)
    CASE 4 THEN
      gen2raw(IPUSH, SLONG, sp, o1)
      freedesc(o1)
      freedesc(sp)
    CASE 8 THEN
      freedesc(o1)
      freedesc(sp)
      sp := newdesc(MREG, SWORD)
      setreg(sp, %0102)
      o5 := newdesc(MREG, adrsize)
      IF segment = 1 THEN
        setreg(o5, 2)
      ELSE
        setreg(o5, 4)
      FI
      o3 := newdesc(MREG, adrsize)
      setreg(o3, regsp)
      gen2raw(ILD, adrsize, o5, o3)
      o4 := #dimm8
      gen2raw(IINC, adrsize, o5, o4)
      setmode(o5, MIR)
      o4 := #dimm3
      gen4raw(ILDM, SNONE, o5, sp, o4, NIL)
      freedesc(sp)
      freedesc(o3)
      freedesc(o5)
    ELSE
      freedesc(o1)
      freedesc(sp)
    FI
  END pushparm

  pushparms PROCEDURE
  LOCAL
    k BYTE
    reg WORD
    size WORD
    u1 WORD
  ENTRY
    k := ninparms
    DO
      IF k < 1 THEN EXIT FI
      reg := inparms[k].reg
      size := inparms[k].size
      IF reg = %FFFF THEN
        k -= 1
      ELSE
        pushparm(reg, size)
        k -= 1
      FI
    OD
    movesp(savelen)
  END pushparms

INTERNAL

  loadres PROCEDURE (off WORD, reg WORD, size WORD)
  LOCAL
    sz BYTE
    o1 PDESC
    o2 PDESC
    o3 PDESC
    u1 WORD
  ENTRY
    IF reg
    CASE %0C THEN
      reg := %0A
    CASE %0104 THEN
      reg := %0102
    CASE %010C THEN
      reg := %010A
    CASE %0108 THEN
      IF size
      CASE 8 THEN
        reg := %0102
      ELSE
        fatal(255)
      FI
    FI
    IF size
    CASE 1 THEN
      sz := SBYTE
    CASE 2 THEN
      sz := SWORD
    CASE 4 THEN
      sz := SLONG
    CASE 8 THEN
      sz := SNONE
    ELSE
      fatal(255)
    FI
    o1 := newdesc(MREG, sz)
    setreg(o1, reg)
    o2 := newdesc(MX, sz)
    off := off - %0C - loclen
    settag(o2, TFRAME, off)
    setindex(o2, regfpo)
    IF size
    CASE 1 THEN
      setsize(o1, SWORD)
      setreg(o1, bytereg(reg))
      gen2raw(ILD, SBYTE, o1, o2)
    CASE 2 4 THEN
      gen2raw(ILD, sz, o1, o2)
    CASE 8 THEN
      o3 := #dimm3
      gen4raw(ILDM, SNONE, o1, o2, o3, NIL)
    ELSE
      fatal(255)
    FI
    freedesc(o1)
    freedesc(o2)
  END loadres

GLOBAL

  loadress PROCEDURE
  LOCAL
    k BYTE
    reg WORD
    off WORD
    size WORD
  ENTRY
    k := 1
    DO
      IF k > nresults THEN EXIT FI
      reg := results[k].reg
      IF reg = %FFFF THEN EXIT FI
      off := results[k].off
      size := results[k].size
      loadres(off, reg, size)
      k += 1
    OD
  END loadress

  ! From the place of a variable in the Z code to its offset in the frame. !
  varoff PROCEDURE (pos WORD) RETURNS (reg WORD, off WORD)
  LOCAL
    k BYTE
    r WORD
    o WORD
    p WORD
  ENTRY
    reg := %FFFF
    IF pos >= 0 ANDIF pos < loclen THEN
      off := %FFF4 - loclen + pos
    ELSE
      IF pos >= loclen ANDIF loclen + inlen > pos THEN
        k := 1
        DO
          IF k > ninparms THEN EXIT FI
          p := inparms[k].pos
          IF p <= pos ANDIF inparms[k].size + p > pos THEN
            o := inparms[k].off
            r := inparms[k].reg
            IF INTEGER o >= 0 THEN
              off := o + parmbase + (pos - p)
              RETURN
            FI
            off := o - %0C - loclen + (pos - p)
            IF inframe <> 0 THEN RETURN FI
            reg := r
            RETURN
          FI
          k += 1
        OD
        fatal(254)
      ELSE
        IF loclen + inlen <= pos ANDIF loclen + inlen + reslen > pos THEN
          k := 1
          DO
            IF k > nresults THEN EXIT FI
            p := results[k].pos
            IF p <= pos ANDIF results[k].size + p > pos THEN
              o := results[k].off
              IF INTEGER o >= 0 THEN
                off := o + parmbase + (pos - p)
                RETURN
              FI
              off := o - %0C - loclen + (pos - p)
              RETURN
            FI
            k += 1
          OD
          fatal(254)
        ELSE
          fatal(254)
        FI
      FI
    FI
  END varoff

END formtab

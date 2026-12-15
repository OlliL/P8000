! Coerce.p: /usr/lib/plzcg2 0x4120..0x5922 (PLZ/SYS), its data 0x63ea..0x65da: from where a value is (descriptor) to
  where it is wanted (specification) !

coerce MODULE

CONSTANT
  IADD := 0
  RHIGH := 0
  SNONE := 0
  WREG := 0
  MIMM := 1
  SBYTE := 1
  TABS := 1
  MREG := 2
  MIR := 3
  SWORD := 3
  TFRAME := 4
  MX := 5
  MBA := 6
  MBX := 7
  SLONG := 7
  MSTK := 8
  ILD := %0E
  ILDA := %0F
  SQUAD := %0F
  ILDK := %12
  ILDM := %13
  IPOP := %18
  IPUSH := %19
  IPUSHI := %1A
  IST := %20
  RWHOLE := %20
  ILDIR := %2B
  RLOHALF := %40

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]

EXTERNAL
  fatal PROCEDURE (BYTE)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  gen2raw PROCEDURE (BYTE BYTE PDESC PDESC)
  gen4raw PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  fits PROCEDURE (WORD PSPEC) RETURNS (BYTE)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dsize PROCEDURE (PDESC) RETURNS (BYTE)
  dmem PROCEDURE (PDESC) RETURNS (BYTE)
  dbase PROCEDURE (PDESC) RETURNS (WORD)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  dindex PROCEDURE (PDESC) RETURNS (WORD)
  setmode PROCEDURE (PDESC BYTE)
  setsize PROCEDURE (PDESC BYTE)
  setmem PROCEDURE (PDESC BYTE)
  settag PROCEDURE (PDESC BYTE WORD)
  setreg PROCEDURE (PDESC WORD)
  setbase PROCEDURE (PDESC WORD)
  setindex PROCEDURE (PDESC WORD)
  setatag PROCEDURE (PDESC BYTE)
  setval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  movesp PROCEDURE (WORD)
  findreg PROCEDURE (BYTE BYTE BYTE) RETURNS (WORD)
  isfreereg PROCEDURE (WORD) RETURNS (BYTE)
  usereg PROCEDURE (WORD BYTE)
  freereg PROCEDURE (WORD)
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  regsize PROCEDURE (WORD) RETURNS (BYTE)
  sharebits PROCEDURE (WORD WORD) RETURNS (BYTE)
  bytereg PROCEDURE (WORD) RETURNS (WORD)
  notedreg PROCEDURE (PDESC) RETURNS (PDESC)
  larger PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  swant PROCEDURE (PSPEC) RETURNS (BYTE)
  ssize PROCEDURE (PSPEC) RETURNS (BYTE)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)
  sreg PROCEDURE (PSPEC) RETURNS (WORD)
  soff PROCEDURE (PSPEC) RETURNS (WORD)
  slen PROCEDURE (PSPEC) RETURNS (WORD)
  adddepth PROCEDURE (INTEGER)
  segment BYTE
  adrsize BYTE
  idxsize BYTE
  regsp WORD
  regspo WORD
  dframe DESC
  dstack DESC
  dconst DESC
  dzero DESC
  dimm3 DESC
  slong SPEC
  sword SPEC
  sbyte SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/Coerce.p%T1.2 02/07/82 11:06:43 - 87wega3.2c.%00'
  ! what coerce does: by what is wanted (W...), mem and mode (M...) of the descriptor !
  actions ARRAY [10 ARRAY [2 ARRAY [9 BYTE]]] := [[[1 2 6 %0F 3 3 3 3 1] [1 1 1 2 2 2 2 2 9]] [[1 ...] ...] [[1 0 6
      %0F 3 3 3 3 1] [1 1 1 %10 %10 %10 2 2 9]] [[1 1 7 0 0 0 %0E %0E 1] [1 1 1 8 8 8 8 8 %0A]] [[1 0 6 %0F 3 3 3 3
      1] [1 1 1 %10 %10 %10 %10 %10 9]] [[1 1 7 0 0 0 0 0 1] [1 1 1 8 8 8 8 8 %0A]] [[1 4 4 4 5 5 5 5 1] [1 1 1 %0C
      %0C %0C %0D %0D 0]] [[1 0 6 %0F 3 3 3 3 1] [1 1 1 2 2 2 2 2 %0B]] [[1 %16 %16 %16 %15 %15 %15 %15 1] [1 1 1 %16
      %16 %16 %16 %16 %11]] [[1 %17 %17 %17 %18 %18 %18 %18 1] [1 1 1 %19 %19 %19 %1A %1A %12]]]

INTERNAL

  lowpart PROCEDURE (reg WORD, size BYTE) RETURNS (r WORD)
  LOCAL
    sz BYTE
  ENTRY
    sz := regsize(reg)
    r := reg
    DO
      IF sz <= size THEN EXIT FI
      r := related(r, RLOHALF)
      sz := regsize(r)
    OD
  END lowpart

  takereg PROCEDURE (s PSPEC) RETURNS (reg WORD)
  ENTRY
    reg := findreg(larger(ssize(s), smin(s)), sbyter(s), snot0(s))
    IF reg = 0 THEN fatal(56) FI
    IF smin(s) > ssize(s) THEN reg := lowpart(reg, ssize(s)) FI
    usereg(reg, 0)
  END takereg

  ! The register of the address can be used again. !
  ownreg PROCEDURE (o PDESC) RETURNS (reg WORD)
  ENTRY
    reg := dbase(o)
    IF reg = 0 ORIF isfreereg(reg) = 0 THEN reg := 0 FI
    IF reg = 0 ANDIF adrsize = idxsize THEN
      reg := dindex(o)
      IF reg = 0 ORIF isfreereg(reg) = 0 THEN reg := 0 FI
    FI
  END ownreg

  takeadrreg PROCEDURE (o PDESC, s PSPEC) RETURNS (reg WORD)
  ENTRY
    reg := ownreg(o)
    IF fits(reg, s) = 0 THEN reg := 0 FI
    IF reg = 0 THEN reg := findreg(adrsize, sbyter(s), snot0(s)) FI
    IF reg = 0 THEN fatal(56) FI
    usereg(reg, 0)
  END takeadrreg

GLOBAL

  ! A new register. !
  regdesc PROCEDURE (s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := takereg(s)
    r := newdesc(MREG, ssize(s))
    setreg(r, reg)
  END regdesc

INTERNAL

  isfree PROCEDURE (reg WORD, s PSPEC) RETURNS (yes BYTE)
  LOCAL
    min BYTE
  ENTRY
    yes := 0
    min := smin(s)
    IF min
    CASE SNONE THEN
      yes := 1
    CASE SBYTE SWORD SLONG SQUAD THEN
      DO
        IF reg = 0 THEN RETURN FI
        IF regsize(reg) = min THEN EXIT FI
        reg := related(reg, RHIGH)
        reg := related(reg, RWHOLE)
      OD
      IF isfreereg(reg) = 1 THEN yes := 1 FI
    FI
  END isfree

  toreg PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    IF fits(dreg(o), s) <> 1 ORIF isfree(dreg(o), s) <> 1 THEN
      r := regdesc(s)
      gen2(ILD, ssize(s), r, o)
      freedesc(o)
    ELSE
      r := o
    FI
  END toreg

GLOBAL

  ! From a register with an address to the place it points to. !
  toind PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    IF regsize(dreg(o)) = adrsize THEN
      r := newdesc(MIR, adrsize)
      setbase(r, dreg(o))
    ELSE
      fatal(57)
    FI
    freedesc(o)
  END toind

INTERNAL

  toadr PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    r := newdesc(MREG, adrsize)
    setreg(r, dbase(o))
    freedesc(o)
  END toadr

  topush PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
    u1 WORD
  ENTRY
    IF dmode(o) = MIR ANDIF dmem(o) = 0 THEN o := toadr(o, s) FI
    IF dmode(o) = MREG ANDIF dsize(o) = SBYTE THEN
      o := toreg(o, #sbyte)
      reg := dreg(o)
      reg := related(reg, RWHOLE)
      setreg(o, reg)
      setsize(o, SWORD)
    FI
    IF dmode(o)
    CASE MIMM THEN
      gen2(IPUSHI, SWORD, #dstack, o)
      IF dsize(o) = SLONG THEN gen2(IPUSHI, SWORD, #dstack, #dzero) FI
    ELSE
      gen2(IPUSH, dsize(o), #dstack, o)
    FI
    IF dsize(o)
    CASE SBYTE SWORD THEN
      adddepth(2)
    CASE SLONG THEN
      adddepth(4)
    FI
    r := NIL
    freedesc(o)
  END topush

GLOBAL

  ! From the notes or by LD. !
  load PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    o2 PDESC
  ENTRY
    o2 := notedreg(o)
    IF o2 = o THEN
      r := regdesc(s)
      gen2(ILD, ssize(s), r, o2)
      freedesc(o2)
    ELSE
      IF isfreereg(dreg(o2)) = 0 THEN
        r := regdesc(s)
        gen2(ILD, ssize(s), r, o2)
        freedesc(o2)
      ELSE
        r := toreg(o2, s)
      FI
    FI
  END load

INTERNAL

  ! LDA !
  loadadr PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := takeadrreg(o, s)
    r := newdesc(MREG, adrsize)
    setreg(r, reg)
    gen2(ILDA, SNONE, r, o)
    freedesc(o)
  END loadadr

  fromnote PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    r := notedreg(o)
  END fromnote

  loadind PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := takeadrreg(o, s)
    r := newdesc(MREG, adrsize)
    setreg(r, reg)
    gen2(ILD, adrsize, r, o)
    setreg(r, 0)
    setmode(r, MIR)
    setbase(r, reg)
    freedesc(o)
  END loadind

GLOBAL

  pop PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    min BYTE
    u1 BYTE
    size BYTE
    sz2 BYTE
    s2 PSPEC
    byter BYTE
  ENTRY
    size := ssize(s)
    min := smin(s)
    byter := sbyter(s)
    sz2 := size
    IF sz2 = SBYTE THEN
      sz2 := SWORD
      byter := 1
    FI
    s2 := newspec(WREG, sz2, min, byter, snot0(s))
    r := regdesc(s2)
    gen2(IPOP, sz2, r, o)
    IF size = SBYTE THEN
      setreg(r, related(dreg(r), RLOHALF))
      setsize(r, SBYTE)
    FI
    IF sz2
    CASE SWORD THEN
      adddepth(-2)
    CASE SLONG THEN
      adddepth(-4)
    FI
    freedesc(o)
    freespec(s2)
  END pop

INTERNAL

  popind PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    r := pop(o, s)
    r := toind(r, s)
  END popind

  popbyte PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    IF ssize(s) = SBYTE THEN
      r := pop(o, s)
    ELSE
      r := o
    FI
  END popbyte

GLOBAL

  overlaps PROCEDURE (o1 PDESC, o2 PDESC) RETURNS (yes BYTE)
  LOCAL
    r1 WORD
    r2 WORD
    r3 WORD
  ENTRY
    IF dmode(o1) = MSTK THEN
      r1 := dbase(o1)
    ELSE
      fatal(58)
    FI
    IF dmode(o2)
    CASE MIR MBA MBX THEN
      r2 := dbase(o2)
    ELSE
      r2 := 0
    FI
    IF dmode(o2)
    CASE MX MBX THEN
      r3 := dindex(o2)
    ELSE
      r3 := 0
    FI
    IF sharebits(r1, r2) = 1 ORIF sharebits(r1, r3) = 1 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END overlaps

INTERNAL

  storepush PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    IF dsize(o)
    CASE SBYTE THEN
      o := load(o, #sbyte)
      setsize(o, SWORD)
      setreg(o, related(dreg(o), RWHOLE))
    CASE SLONG THEN
      IF overlaps(#dframe, o) = 1 THEN o := load(o, #slong) FI
    FI
    gen2(IPUSH, dsize(o), #dstack, o)
    IF dsize(o)
    CASE SWORD THEN
      adddepth(2)
    CASE SLONG THEN
      adddepth(4)
    FI
    freedesc(o)
    r := NIL
  END storepush

  tostkparm PROCEDURE (o PDESC, s PSPEC, here WORD) RETURNS (r PDESC)
  LOCAL
    o2 PDESC
  ENTRY
    o2 := newdesc(MX, dsize(o))
    setindex(o2, regsp)
    settag(o2, TFRAME, soff(s))
    IF dsize(o)
    CASE SBYTE THEN
      o := load(o, #sbyte)
      setsize(o, SWORD)
      setreg(o, related(dreg(o), RWHOLE))
    CASE SWORD THEN
      o := load(o, #sword)
    CASE SLONG THEN
      o := load(o, #slong)
    FI
    IF here = 0 THEN
      gen2(IPUSH, dsize(o), #dstack, o)
    ELSE
      gen2(IST, dsize(o), o2, o)
    FI
    IF here = 0 THEN
      IF dsize(o)
      CASE SWORD THEN
        adddepth(2)
      CASE SLONG THEN
        adddepth(4)
      FI
    FI
    freedesc(o)
    freedesc(o2)
    r := NIL
  END tostkparm

  popparmb PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
    o2 PDESC
  ENTRY
    reg := sreg(s)
    r := newdesc(MREG, regsize(reg))
    setreg(r, reg)
    o2 := newdesc(MX, SWORD)
    settag(o2, TFRAME, 1)
    setindex(o2, regsp)
    gen2raw(ILD, SBYTE, r, o2)
    movesp(%FFFE)
    adddepth(-2)
    freedesc(o2)
    freedesc(o)
  END popparmb

  popparmw PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    r := newdesc(MREG, SWORD)
    setreg(r, sreg(s))
    gen2raw(IPOP, SWORD, r, o)
    adddepth(-2)
    freedesc(o)
  END popparmw

  popparml PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    u1 WORD
  ENTRY
    r := newdesc(MREG, SLONG)
    setreg(r, sreg(s))
    gen2raw(IPOP, SLONG, r, o)
    adddepth(-4)
    freedesc(o)
  END popparml

  popparmq PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    o2 PDESC
    o3 PDESC
  ENTRY
    r := newdesc(MREG, SWORD)
    setreg(r, %0102)
    o2 := newdesc(MIR, adrsize)
    setbase(o2, regsp)
    o3 := #dimm3
    gen4raw(ILDM, SNONE, r, o2, o3, NIL)
    movesp(%FFF8)
    adddepth(-8)
    freedesc(o2)
    freedesc(o)
  END popparmq

  popparm PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := sreg(s)
    IF regsize(reg)
    CASE SBYTE THEN
      r := popparmb(o, s)
    CASE SWORD THEN
      r := popparmw(o, s)
    CASE SLONG THEN
      r := popparml(o, s)
    CASE SQUAD THEN
      r := popparmq(o, s)
    ELSE
      fatal(59)
    FI
  END popparm

  moveparm PROCEDURE (o PDESC, s PSPEC, size BYTE) RETURNS (r PDESC)
  LOCAL
    o1 PDESC
    o2 PDESC
    o3 PDESC
    off WORD
    reg WORD
  ENTRY
    IF size = SWORD THEN
      reg := 2
    ELSE
      reg := 4
    FI
    off := soff(s)
    o1 := newdesc(MREG, size)
    setreg(o1, reg)
    o2 := newdesc(MIR, adrsize)
    setbase(o2, regsp)
    setmem(o2, 1)
    o3 := newdesc(MX, size)
    setindex(o3, regsp)
    settag(o3, TFRAME, off)
    gen2raw(IPOP, size, o1, o2)
    IF size = SWORD THEN
      adddepth(-2)
    ELSE
      adddepth(-4)
    FI
    IF off <> 0 THEN
      gen2raw(IST, size, o3, o1)
      r := o3
      freedesc(o2)
    ELSE
      gen2raw(IST, size, o2, o1)
      r := o2
      freedesc(o3)
    FI
    freedesc(o1)
    freedesc(o)
  END moveparm

  ! LDIR !
  blockparm PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    radr WORD
    rcnt WORD
    len WORD
    u1 WORD
    off WORD
    o1 PDESC
    o2 PDESC
    o3 PDESC
    s2 PSPEC
  ENTRY
    len := slen(s)
    IF len
    CASE 2 THEN
      r := moveparm(o, s, SWORD)
    CASE 4 THEN
      r := moveparm(o, s, SLONG)
    ELSE
      len += len AND 1
      s2 := newspec(WREG, SWORD, SWORD, 1, 0)
      IF segment = 1 THEN
        radr := takereg(#slong)
      ELSE
        radr := takereg(s2)
      FI
      rcnt := takereg(s2)
      freespec(s2)
      off := soff(s)
      r := newdesc(MREG, adrsize)
      setbase(r, radr)
      setreg(r, radr)
      o2 := newdesc(MREG, adrsize)
      setreg(o2, regsp)
      o1 := newdesc(MREG, SWORD)
      setreg(o1, rcnt)
      o3 := #dconst
      setatag(o3, TABS)
      setval(o3, len / 2)
      gen2raw(ILD, SWORD, o1, o3)
      gen2raw(ILD, adrsize, r, o2)
      setval(o3, len + off)
      IF segment = 1 THEN setreg(r, dreg(r) + 2) FI
      gen2raw(IADD, SWORD, r, o3)
      setmem(r, 1)
      setmode(r, MIR)
      gen4raw(ILDIR, SWORD, r, o, o1, NIL)
      freedesc(o1)
      freedesc(o2)
      freedesc(o)
      freereg(rcnt)
      freereg(radr)
    FI
  END blockparm

  regparm PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    size BYTE
    u1 ARRAY [3 BYTE]
    o3 PDESC
  ENTRY
    IF dmode(o) = MIR ANDIF dmem(o) = 0 THEN o := toadr(o, s) FI
    IF slen(s)
    CASE 1 THEN
      size := SBYTE
    CASE 2 THEN
      size := SWORD
    CASE 4 THEN
      size := SLONG
    CASE 8 THEN
      size := SQUAD
    FI
    r := newdesc(MREG, size)
    setreg(r, sreg(s))
    IF size = SQUAD THEN
      o3 := #dimm3
      gen4raw(ILDM, SNONE, r, o, o3, NIL)
    ELSE
      gen2raw(ILD, size, r, o)
    FI
    freedesc(o)
  END regparm

  adrparm PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := sreg(s)
    r := newdesc(MREG, adrsize)
    setreg(r, reg)
    gen2raw(ILDA, SNONE, r, o)
    freedesc(o)
  END adrparm

  stkparm PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    u1 ARRAY [4 BYTE]
    o1 PDESC
    o2 PDESC
    size BYTE
  ENTRY
    IF dmode(o) = MIR ANDIF dmem(o) = 0 THEN o := toadr(o, s) FI
    size := dsize(o)
    o1 := newdesc(MX, size)
    setindex(o1, regspo)
    IF dmode(o)
    CASE MIMM THEN
      IF size = SLONG THEN
        settag(o1, TFRAME, soff(s) + 2)
        gen2(ILD, SWORD, o1, o)
      ELSE
        IF size = SBYTE THEN
          o2 := newdesc(MREG, SWORD)
          setreg(o2, 2)
          gen2(ILDK, SNONE, o2, o)
          setsize(o2, SBYTE)
          setreg(o2, bytereg(1))
          settag(o1, TFRAME, soff(s))
          gen2(IST, SBYTE, o1, o2)
          freedesc(o2)
        ELSE
          settag(o1, TFRAME, soff(s))
          gen2(IST, size, o1, o)
        FI
      FI
    ELSE
      settag(o1, TFRAME, soff(s))
      gen2(IST, size, o1, o)
    FI
    freedesc(o1)
    r := NIL
    freedesc(o)
  END stkparm

  stkparmm PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  LOCAL
    o1 PDESC
    o2 PDESC
  ENTRY
    o1 := newdesc(MX, dsize(o))
    setindex(o1, regspo)
    settag(o1, TFRAME, soff(s))
    o2 := newdesc(MREG, dsize(o))
    IF dsize(o)
    CASE SBYTE THEN
      setreg(o2, bytereg(1))
    CASE SWORD THEN
      setreg(o2, 2)
    CASE SLONG THEN
      setreg(o2, 4)
    FI
    gen2(ILD, dsize(o), o2, o)
    gen2(IST, dsize(o), o1, o2)
    freedesc(o)
    freedesc(o1)
    freedesc(o2)
    r := NIL
  END stkparmm

GLOBAL

  coerce PROCEDURE (o PDESC, s PSPEC) RETURNS (r PDESC)
  ENTRY
    IF actions[swant(s)][dmem(o)][dmode(o)]
    CASE 3 THEN
      r := loadadr(o, s)
    CASE %0E THEN
      r := loadadr(o, s)
      r := toind(r, s)
    CASE 2 THEN
      r := load(o, s)
    CASE 6 THEN
      r := toreg(o, s)
    CASE 7 THEN
      r := toind(o, s)
    CASE %0F THEN
      r := toadr(o, s)
    CASE 8 THEN
      r := loadind(o, s)
    CASE 4 THEN
      r := topush(o, s)
    CASE 5 THEN
      r := loadadr(o, s)
      r := topush(r, s)
    CASE %0C THEN
      r := storepush(o, s)
    CASE %0D THEN
      r := tostkparm(o, s, 0)
    CASE 9 THEN
      r := pop(o, s)
    CASE %0A THEN
      r := popind(o, s)
    CASE %0B THEN
      r := popbyte(o, s)
    CASE %10 THEN
      r := fromnote(o, s)
    CASE 0 THEN
      r := o
    CASE %11 THEN
      r := popparm(o, s)
    CASE %12 THEN
      r := blockparm(o, s)
    CASE %13 THEN
      r := o
    CASE %15 THEN
      r := adrparm(o, s)
    CASE %16 THEN
      r := regparm(o, s)
    CASE %17 THEN
      r := stkparm(o, s)
    CASE %18 THEN
      r := loadadr(o, s)
      r := stkparm(o, s)
    CASE %19 THEN
      r := stkparmm(o, s)
    CASE %1A THEN
      r := tostkparm(o, s, 1)
    ELSE
      fatal(55)
    FI
  END coerce

END coerce

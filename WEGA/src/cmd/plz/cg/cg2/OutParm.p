! OutParm.p: /usr/lib/plzcg2 0xb604..0xbe68 (PLZ/SYS), its data 0x8ed4..0x96e0: the results of a call !

outparm MODULE

CONSTANT
  SBYTE := 1
  MREG := 2
  SWORD := 3
  ZSTI := 6
  SLONG := 7
  SQUAD := %0F
  ZBIN := %0F
  ZUOP := %10
  ZCNV := %12
  ZRTNTYP := %1E
  ZSTM := %23
  SVOID := %FF

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  OPAR RECORD [size WORD reg WORD off WORD]
  PREG RECORD [reg WORD bits WORD test WORD size WORD]

EXTERNAL
  fatal PROCEDURE (BYTE)
  setreg PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  pushparm PROCEDURE (WORD WORD)
  movesp PROCEDURE (WORD)
  resreg PROCEDURE (WORD) RETURNS (WORD WORD)
  placeparms PROCEDURE (PNODE) RETURNS (WORD)
  adddepth PROCEDURE (INTEGER)
  addouter PROCEDURE (WORD)
  pushdepth PROCEDURE
  popdepth PROCEDURE
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  nodeval2 PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  nodeflags PROCEDURE (PNODE) RETURNS (BYTE)
  parent PROCEDURE (PNODE) RETURNS (PNODE)
  addflag PROCEDURE (PNODE BYTE)
  dresult DESC
  nout WORD
  newcall BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/OutParm.p%T1.2 02/07/82 11:12:14 - 87wega3.2c.%00'
  regstaken WORD
  outregs ARRAY [22 PREG] := [[9 %10 %10 1] [%0A %30 %30 2] [%0B %30 %20 1] [%0C %F0 %F0 4] [%0D %70 %40 1] [%0E %F0
      %C0 2] [%0F %F0 %80 1] [%0101 %01F0 %0100 1] [%0102 %03F0 %0300 2] [%0103 %03F0 %0200 1] [%0104 %0FF0 %0F00 4]
      [%0105 %07F0 %0400 1] [%0106 %0FF0 %0C00 2] [%0107 %0FF0 %0800 1] [%0108 %FFF0 %FF00 8] [%0109 %1FF0 %1000 1]
      [%010A %3FF0 %3000 2] [%010B %3FF0 %2000 1] [%010C %FFF0 %F000 4] [%010D %4FF0 %4000 1] [%010E %FFF0 %C000 2]
      [%010F %FFF0 %8000 1]]  ! the registers for results: number, bits taken, bits that must be free, size !
  inregs ARRAY [22 PREG] := [[%010D %4000 %4000 1] [%010E %C000 %C000 2] [%010F %C000 %8000 1] [%010C %F000 %F000 4]
      [%0109 %D000 %1000 1] [%010A %F000 %3000 2] [%010B %F000 %2000 1] [%0105 %F400 %0400 1] [%0106 %FC00 %0C00 2]
      [%0107 %FC00 %0800 1] [%0104 %FF00 %0F00 4] [%0101 %FD00 %0100 1] [%0102 %FF00 %0300 2] [%0103 %FF00 %0200 1]
      [%0108 %FF00 %FF00 8] [%0D %FF40 %40 1] [%0E %FFC0 %C0 2] [%0F %FFC0 %80 1] [%0C %FFF0 %F0 4] [9 %FFD0 %10 1]
      [%0A %FFF0 %30 2] [%0B %FFF0 %20 1]]  ! the registers for parameters !
  outparms ARRAY [256 OPAR]  ! the results of a call in a statement !
  noutparm WORD
  curparm WORD
  stackoff WORD

GLOBAL

  callparms PROCEDURE (p PNODE, reslen WORD) RETURNS (len INTEGER)
  LOCAL
    q PNODE
    op BYTE
    q1 PNODE
    reg WORD
  ENTRY
    q := parent(p)
    op := nodeop(q)
    IF op = ZCNV ORIF op = ZBIN ORIF op = ZRTNTYP ORIF op = ZUOP THEN addflag(p, %10) FI
    IF newcall = 0 ANDIF nout > 1 THEN fatal(250) FI
    IF newcall = 1 ANDIF nout > 1 THEN
      newcall := 0
      nout := 1
      addflag(p, 1)
      movesp(reslen)
      IF INTEGER reslen > 0 THEN
        popdepth
        adddepth(INTEGER reslen)
        pushdepth
      FI
    ELSE
      q1 := son(p, 0)
      IF nodesize(q1) = SVOID THEN
        reg, reslen := resreg(nodeval2(q1))
        IF INTEGER reslen > 0 THEN
          movesp(reslen)
          popdepth
          adddepth(INTEGER reslen)
          pushdepth
        FI
        IF newcall = 1 THEN
          addflag(p, 2)
          newcall := 0
          nout := 1
        ELSE
          addflag(p, 4)
        FI
      ELSE
        IF newcall = 1 THEN
          addflag(p, 8)
          newcall := 0
          nout := 1
        ELSE
          fatal(250)
        FI
      FI
    FI
    len := INTEGER placeparms(p)
    movesp(WORD len)
    IF len > 0 THEN
      popdepth
      adddepth(len)
      pushdepth
    FI
  END callparms

INTERNAL

  findouts PROCEDURE (p PNODE)
  LOCAL
    q PNODE
    size WORD
  ENTRY
    IF nodeop(p)
    CASE ZSTI THEN
      noutparm += 1
      IF nodesize(p)
      CASE SBYTE THEN
        size := 1
      CASE SWORD THEN
        size := 2
      CASE SLONG THEN
        size := 4
      FI
      outparms[noutparm].size := size
    CASE ZSTM THEN
      noutparm += 1
      size := nodeval(p)
      outparms[noutparm].size := size
    ELSE
      RETURN
    FI
    q := son(p, 0)
    findouts(q)
    q := son(p, 1)
    findouts(q)
  END findouts

GLOBAL

  initstkoff PROCEDURE
  ENTRY
    stackoff := 0
  END initstkoff

  evenstkoff PROCEDURE
  ENTRY
    IF stackoff AND 1 = 1 THEN stackoff += 1 FI
  END evenstkoff

INTERNAL

  stkoff PROCEDURE (size WORD) RETURNS (off WORD)
  ENTRY
    IF size > 1 ANDIF stackoff AND 1 = 1 THEN stackoff += 1 FI
    off := stackoff
    stackoff += size
  END stkoff

GLOBAL

  ! A register by its size, else a place on the stack. !
  takeparm PROCEDURE (size WORD, out BYTE) RETURNS (reg WORD, off WORD)
  LOCAL
    u1 WORD
    k BYTE
    r WORD
    bits WORD
    test WORD
    u2 WORD
  ENTRY
    k := 0
    DO
      IF k >= %16 THEN
        regstaken := %FFFF
        reg := %FFFF
        off := stkoff(size)
        EXIT
      FI
      IF size
      CASE 1 THEN
      CASE 2 THEN
      CASE 4 THEN
      CASE 8 THEN
      ELSE
        regstaken := %FFFF
        reg := %FFFF
        off := stkoff(size)
        EXIT
      FI
      IF out = 1 ANDIF outregs[k].size = size THEN
        r := outregs[k].reg
        bits := outregs[k].bits
        test := outregs[k].test
        IF test AND regstaken = 0 THEN
          reg := r
          regstaken := regstaken OR bits
          off := %FFFF
          EXIT
        FI
      FI
      IF out = 0 ANDIF inregs[k].size = size THEN
        r := inregs[k].reg
        bits := inregs[k].bits
        test := inregs[k].test
        IF test AND regstaken = 0 THEN
          reg := r
          regstaken := regstaken OR bits
          off := %FFFF
          EXIT
        FI
      FI
      k += 1
    OD
  END takeparm

  initparms PROCEDURE
  ENTRY
    regstaken := %0F
  END initparms

INTERNAL

  placeouts PROCEDURE RETURNS (len WORD)
  LOCAL
    k WORD
    size WORD
    reg WORD
    off WORD
  ENTRY
    IF noutparm <> 0 THEN
      initparms
      initstkoff
      k := noutparm
      len := 0
      DO
        IF INTEGER k < 1 THEN EXIT FI
        size := outparms[k].size
        reg, off := takeparm(size, 1)
        outparms[k].reg := reg
        outparms[k].off := off
        k -= 1
      OD
      IF off = %FFFF THEN
        len := 0
      ELSE
        len := off + size
        len += len AND 1
      FI
    FI
  END placeouts

GLOBAL

  outparams PROCEDURE (p PNODE) RETURNS (len WORD, n WORD)
  ENTRY
    noutparm := 0
    findouts(p)
    IF noutparm = 0 THEN
      len := 0
      n := 0
    ELSE
      len := placeouts
      n := noutparm
      curparm := n
    FI
  END outparams

INTERNAL

  regresult PROCEDURE (reg WORD, size BYTE) RETURNS (r PDESC)
  ENTRY
    r := newdesc(MREG, size)
    IF size = SBYTE THEN
      setreg(r, reg)
    ELSE
      setreg(r, reg)
    FI
  END regresult

GLOBAL

  callresult PROCEDURE (p PNODE, o PDESC) RETURNS (r PDESC)
  LOCAL
    q PNODE
    flags BYTE
    size BYTE
    n WORD
    reg WORD
  ENTRY
    r := o
    q := son(p, 0)
    n := nodeval2(q)
    IF n
    CASE 1 THEN
      size := SBYTE
      reg := 9
    CASE 2 THEN
      size := SWORD
      reg := %0A
    CASE 4 THEN
      size := SLONG
      reg := %0C
    CASE 8 THEN
      size := SQUAD
      reg := %0108
    ELSE
      RETURN
    FI
    flags := nodeflags(p)
    IF flags AND 2 = 2 ORIF flags AND 4 = 4 THEN
      IF flags AND %10 = %10 ORIF size = SQUAD THEN
        pushparm(reg, n)
        IF n
        CASE 1 2 THEN
          addouter(2)
        CASE 4 8 THEN
          addouter(n)
        FI
      ELSE
        r := regresult(reg, size)
      FI
    FI
  END callresult

  nextout PROCEDURE (o PDESC) RETURNS (r PDESC, size WORD, off WORD)
  LOCAL
    reg WORD
    sz BYTE
  ENTRY
    IF INTEGER curparm < 1 THEN fatal(249) FI
    size := outparms[curparm].size
    reg := outparms[curparm].reg
    off := outparms[curparm].off
    IF size
    CASE 1 THEN
      sz := SBYTE
    CASE 2 THEN
      sz := SWORD
    CASE 4 THEN
      sz := SLONG
    CASE 8 THEN
      sz := SQUAD
    FI
    IF reg <> %FFFF THEN
      r := regresult(reg, sz)
    ELSE
      r := #dresult
    FI
    curparm -= 1
  END nextout

  nextsize PROCEDURE RETURNS (size WORD)
  ENTRY
    IF INTEGER curparm < 1 THEN
      size := 0
    ELSE
      size := outparms[curparm].size
    FI
  END nextsize

  resdesc PROCEDURE (p PNODE, o PDESC) RETURNS (r PDESC)
  LOCAL
    u1 ARRAY [12 BYTE]
    flags BYTE
  ENTRY
    flags := nodeflags(p)
    IF flags AND 1 = 1 THEN
      r := NIL
    ELSE
      IF flags AND 2 = 2 ORIF flags AND 4 = 4 THEN
        r := o
      ELSE
        IF flags AND 8 = 8 THEN
          r := o
        ELSE
          fatal(248)
        FI
      FI
    FI
  END resdesc

END outparm

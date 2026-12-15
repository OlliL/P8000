! Cases.p: /usr/lib/plzcg2 0x3bf6..0x3e3e (PLZ/SYS), its data 0x6362..0x639e: CASE !

cases MODULE

CONSTANT
  SNONE := 0
  WREG := 0
  SBYTE := 1
  MREG := 2
  MIR := 3
  SWORD := 3
  SLONG := 7
  ISJP := %27
  ICASE := %28

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  puttb PROCEDURE (BYTE)
  puttw PROCEDURE (WORD)
  fatal PROCEDURE (BYTE)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  gen4 PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  setreg PROCEDURE (PDESC WORD)
  setbase PROCEDURE (PDESC WORD)
  setval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pushregs PROCEDURE
  popregs PROCEDURE
  findreg PROCEDURE (BYTE BYTE BYTE) RETURNS (WORD)
  usereg PROCEDURE (WORD BYTE)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  zcbyte PROCEDURE RETURNS (BYTE)
  zcpos PROCEDURE RETURNS (WORD)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  adrsize BYTE
  dconst DESC
  dlabel DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Cases.p%T1.1 11/05/81 12:06:03 - 87wega3.2c.%00'

GLOBAL

  ! The table copied: values and addresses. !
  casetab PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    n WORD
    adr WORD
    size BYTE
  ENTRY
    size := nodesize(p)
    n := nodeval(p)
    setval(#dconst, n)
    gen2(ICASE, size, #dconst, NIL)
    DO
      IF n = 0 THEN EXIT FI
      IF size
      CASE SBYTE THEN
        puttb(zcbyte)
      CASE SWORD THEN
        puttb(zcbyte)
        puttb(zcbyte)
      CASE SLONG THEN
        puttb(zcbyte)
        puttb(zcbyte)
        puttb(zcbyte)
        puttb(zcbyte)
      FI
      adr := WORD zcbyte * %0100
      adr += WORD zcbyte
      puttw(zcpos + adr)
      n -= 1
    OD
  END casetab

  casejump PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
    s1 PSPEC
    o2 PDESC
    o3 PDESC
  ENTRY
    s1 := newspec(WREG, nodesize(p), SNONE, 0, 0)
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    r := coerce(r, s1)
    reg := findreg(adrsize, 0, 1)
    IF reg = 0 THEN fatal(43) FI
    usereg(reg, 0)
    o2 := newdesc(MIR, adrsize)
    setbase(o2, reg)
    reg := findreg(SWORD, 0, 0)
    IF reg = 0 THEN fatal(43) FI
    usereg(reg, 0)
    o3 := newdesc(MREG, SWORD)
    setreg(o3, reg)
    setval(#dlabel, nodeval(p))
    gen4(ISJP, nodesize(p), r, o2, o3, #dlabel)
    freespec(s1)
    freedesc(r)
    freedesc(o2)
    freedesc(o3)
    r := NIL
  END casejump

END cases

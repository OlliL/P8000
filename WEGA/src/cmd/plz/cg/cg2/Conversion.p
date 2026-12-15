! Conversion.p: /usr/lib/plzcg2 0xa476..0xa922 (PLZ/SYS), its data 0x8728..0x8804: from one type to another !

conversion MODULE

CONSTANT
  SNONE := 0
  WREG := 0
  SBYTE := 1
  MREG := 2
  SWORD := 3
  SLONG := 7
  IEXTS := %0A
  RWHOLE := %20
  IXOR := %25
  RHIHALF := %30
  ZS2I := %3C
  ZB2W := %3D
  ZW2B := %3E
  ZW2L := %3F
  RLOHALF := %40
  ZL2W := %40
  ZB2L := %41
  ZL2B := %42
  ZI2LI := %43
  ZS2LI := %44
  ZI2S := %45
  ZLI2S := %46
  ZLI2I := %47
  ZB2S := %48
  ZS2B := %49

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  RNG RECORD [lo BYTE hi BYTE code BYTE how BYTE]

EXTERNAL
  fatal PROCEDURE (BYTE)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  setsize PROCEDURE (PDESC BYTE)
  setreg PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pushregs PROCEDURE
  popregs PROCEDURE
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  regsize PROCEDURE (WORD) RETURNS (BYTE)
  larger PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  ranges ARRAY [40 RNG]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Conversion.p%T1.1 11/05/81 12:08:20 - 87wega3.2c.%00'

INTERNAL

  cnvspec PROCEDURE (op BYTE, s PSPEC) RETURNS (r PSPEC)
  LOCAL
    size BYTE
    min BYTE
    byter BYTE
  ENTRY
    IF op
    CASE ZB2W ZB2L ZS2I ZS2LI THEN
      size := SBYTE
    CASE ZW2B ZW2L ZI2S ZI2LI THEN
      size := SWORD
    CASE ZL2B ZL2W ZLI2S ZLI2I THEN
      size := SLONG
    ELSE
      fatal(65)
    FI
    IF op
    CASE ZB2W ZS2I THEN
      min := SWORD
      byter := sbyter(s)
    CASE ZB2L ZW2L ZS2LI ZI2LI THEN
      min := SLONG
      byter := sbyter(s)
    CASE ZL2W ZLI2I THEN
      min := SNONE
      byter := sbyter(s)
    CASE ZW2B ZL2B ZI2S ZLI2S THEN
      min := SNONE
      byter := 1
    FI
    r := newspec(WREG, size, larger(smin(s), min), byter, snot0(s))
  END cnvspec

  cnvreg PROCEDURE (op BYTE, o PDESC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := dreg(o)
    IF op
    CASE ZB2W ZW2L ZS2I ZI2LI THEN
      reg := related(reg, RWHOLE)
    CASE ZB2L ZS2LI THEN
      reg := related(reg, RWHOLE)
      reg := related(reg, RWHOLE)
    CASE ZW2B ZL2W ZI2S ZLI2I THEN
      reg := related(reg, RLOHALF)
    CASE ZL2B ZLI2S THEN
      reg := related(reg, RLOHALF)
      reg := related(reg, RLOHALF)
    ELSE
      fatal(65)
    FI
    setreg(o, reg)
    setsize(o, regsize(reg))
    r := o
  END cnvreg

  cnvcode PROCEDURE (op BYTE, o PDESC)
  LOCAL
    o2 PDESC
    reg WORD
    r WORD
    size BYTE
  ENTRY
    o2 := newdesc(MREG, SNONE)
    reg := dreg(o)
    IF op
    CASE ZB2L THEN
      r := related(reg, RLOHALF)
      r := related(r, RHIHALF)
      setreg(o2, r)
      setsize(o2, SBYTE)
      gen2(IXOR, SBYTE, o2, o2)
    FI
    IF op
    CASE ZB2W ZB2L ZW2L THEN
      r := related(reg, RHIHALF)
      setreg(o2, r)
      setsize(o2, regsize(r))
      gen2(IXOR, regsize(r), o2, o2)
    FI
    IF op
    CASE ZS2LI THEN
      r := related(reg, RLOHALF)
      size := SBYTE
      setreg(o2, r)
      setsize(o2, SWORD)
      gen2(IEXTS, size, o2, NIL)
    FI
    IF op
    CASE ZS2I ZS2LI ZI2LI THEN
      setreg(o2, reg)
      setsize(o2, regsize(reg))
      size := regsize(related(reg, RHIHALF))
      gen2(IEXTS, size, o2, NIL)
    FI
    freedesc(o2)
  END cnvcode

GLOBAL

  convert PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    op BYTE
  ENTRY
    op := nodesub(p)
    IF op
    CASE ZB2S ZS2B THEN
      r := eval(son(p, 0), s)
    ELSE
      s1 := cnvspec(op, s)
      pushregs
      r := eval(son(p, 0), s1)
      popregs
      r := coerce(r, s1)
      r := cnvreg(op, r)
      cnvcode(op, r)
      freespec(s1)
    FI
  END convert

  findrange PROCEDURE (pre BYTE, b BYTE) RETURNS (k BYTE)
  ENTRY
    IF pre = %3E THEN
      k := %17
    ELSE
      k := 0
    FI
    DO
      IF ranges[k].hi >= b THEN EXIT FI
      k += 1
    OD
    IF ranges[k].lo > b THEN k := %27 FI
  END findrange

END conversion

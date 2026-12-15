! ClearReg.p: /usr/lib/plzcg2 0x3e3e..0x4120 (PLZ/SYS), its data 0x639e..0x63ea: a register to 0, the sign into it,
  its use for a value !

clearreg MODULE

CONSTANT
  RHIGH := 0
  SBYTE := 1
  MREG := 2
  SWORD := 3
  SLONG := 7
  IEXTS := %0A
  SQUAD := %0F
  RWHOLE := %20
  IXOR := %25
  RHIHALF := %30
  RLOHALF := %40

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]

EXTERNAL
  fatal PROCEDURE (BYTE)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  setreg PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  regsize PROCEDURE (WORD) RETURNS (BYTE)
  regnum PROCEDURE (WORD) RETURNS (BYTE)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ClearReg.p%T1.1 11/05/81 12:06:21 - 87wega3.2c.%00'

GLOBAL

  clearreg PROCEDURE (reg WORD)
  LOCAL
    o PDESC
    u1 WORD
  ENTRY
    IF reg = 0 THEN fatal(46) FI
    IF regsize(reg)
    CASE SBYTE THEN
      o := newdesc(MREG, SBYTE)
      setreg(o, reg)
      gen2(IXOR, SBYTE, o, o)
    CASE SWORD THEN
      o := newdesc(MREG, SWORD)
      setreg(o, reg)
      gen2(IXOR, SWORD, o, o)
    CASE SLONG THEN
      o := newdesc(MREG, SLONG)
      setreg(o, related(reg, RHIHALF))
      gen2(IXOR, SWORD, o, o)
      setreg(o, related(reg, RLOHALF))
      gen2(IXOR, SWORD, o, o)
    FI
    freedesc(o)
  END clearreg

  signext PROCEDURE (reg WORD)
  LOCAL
    o PDESC
    u1 WORD
  ENTRY
    IF reg = 0 THEN fatal(47) FI
    IF regsize(reg)
    CASE SWORD THEN
      o := newdesc(MREG, SWORD)
      setreg(o, reg)
      gen2(IEXTS, SBYTE, o, NIL)
    CASE SLONG THEN
      o := newdesc(MREG, SLONG)
      setreg(o, reg)
      gen2(IEXTS, SWORD, o, NIL)
    CASE SQUAD THEN
      o := newdesc(MREG, SQUAD)
      setreg(o, related(reg, RHIHALF))
      gen2(IEXTS, SLONG, o, NIL)
    ELSE
      fatal(48)
    FI
    freedesc(o)
  END signext

INTERNAL

  ! R0 .. R7: their halves are registers. !
  hasbytes PROCEDURE (reg WORD) RETURNS (yes BYTE)
  LOCAL
    grp BYTE
  ENTRY
    yes := 0
    IF reg <> 0 THEN
      grp := BYTE (reg / %0100)
      IF grp < 2 THEN yes := 1 FI
    FI
  END hasbytes

GLOBAL

  ! The register or a larger one that holds it is what s asks for. !
  fits PROCEDURE (reg WORD, s PSPEC) RETURNS (yes BYTE)
  LOCAL
    size BYTE
    min BYTE
  ENTRY
    yes := 0
    IF reg <> 0 ANDIF (sbyter(s) <> 1 ORIF hasbytes(reg) <> 0) ANDIF (snot0(s) <> 1 ORIF regnum(reg) <> 0) THEN
      size := regsize(reg)
      min := smin(s)
      DO
        IF size >= min THEN EXIT FI
        reg := related(reg, RHIGH)
        reg := related(reg, RWHOLE)
        size := regsize(reg)
        IF reg = 0 THEN RETURN FI
      OD
      yes := 1
    FI
  END fits

END clearreg

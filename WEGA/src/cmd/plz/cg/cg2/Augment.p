! Augment.p: /usr/lib/plzcg2 0x2f46..0x3472 (PLZ/SYS), its data 0x61ea..0x62e6: the registers of an operand; the
  registers saved around a call !

augment MODULE

CONSTANT
  WREG := 0
  LUTTY := 2
  MREG := 2
  MIR := 3
  SWORD := 3
  MX := 5
  MBA := 6
  MBX := 7
  SLONG := 7
  IPOP := %18
  IPUSH := %19
  RHIHALF := %30
  RLOHALF := %40

TYPE
  PB ^BYTE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]

EXTERNAL
  puttb PROCEDURE (BYTE)
  putstr PROCEDURE (BYTE PB)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dbase PROCEDURE (PDESC) RETURNS (WORD)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  dindex PROCEDURE (PDESC) RETURNS (WORD)
  setreg PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  pushregs PROCEDURE
  popregs PROCEDURE
  newregs PROCEDURE
  noregs PROCEDURE RETURNS (BYTE)
  isfreereg PROCEDURE (WORD) RETURNS (BYTE)
  usereg PROCEDURE (WORD BYTE)
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  ssize PROCEDURE (PSPEC) RETURNS (BYTE)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)
  adddepth PROCEDURE (INTEGER)
  segment BYTE
  optdebug BYTE
  dstack DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Augment.p%T1.1 11/05/81 12:05:07 - 87wega3.2c.%00'
  tsave1 ARRAY [* BYTE] := 'SavePair calls DescC%R%00'
  tsave2 ARRAY [* BYTE] := 'SavePair calls DescC%R%00'
  tsave3 ARRAY [* BYTE] := 'SavePair calls DescC%R%00'
  trest1 ARRAY [* BYTE] := 'RestorePair calls DescC%R%00'
  trest2 ARRAY [* BYTE] := 'RestorePair calls DescC%R%00'
  trest3 ARRAY [* BYTE] := 'RestorePair calls DescC%R%00%00'

GLOBAL

  putend PROCEDURE
  ENTRY
    puttb(%FD)
  END putend

  putstart PROCEDURE
  ENTRY
    puttb(segment)
  END putstart

  ! The registers of o are taken. !
  usedesc PROCEDURE (o PDESC)
  ENTRY
    IF o <> NIL THEN
      IF dmode(o)
      CASE MREG THEN
        usereg(dreg(o), 0)
      FI
      IF dmode(o)
      CASE MX MBX THEN
        usereg(dindex(o), 0)
      FI
      IF dmode(o)
      CASE MIR MBA MBX THEN
        usereg(dbase(o), 0)
      FI
    FI
  END usedesc

INTERNAL

  ! PUSH of those in use. !
  savepair PROCEDURE (r WORD)
  LOCAL
    hi WORD
    lo WORD
    o PDESC
  ENTRY
    hi := related(r, RHIHALF)
    lo := related(r, RLOHALF)
    IF isfreereg(hi) + isfreereg(lo) * 2
    CASE 0 THEN
      IF optdebug = 1 THEN putstr(LUTTY, #tsave1[0]) FI
      o := newdesc(MREG, SLONG)
      setreg(o, r)
      gen2(IPUSH, SLONG, #dstack, o)
      adddepth(4)
    CASE 1 THEN
      IF optdebug = 1 THEN putstr(LUTTY, #tsave2[0]) FI
      o := newdesc(MREG, SWORD)
      setreg(o, lo)
      gen2(IPUSH, SWORD, #dstack, o)
      adddepth(2)
    CASE 2 THEN
      IF optdebug = 1 THEN putstr(LUTTY, #tsave3[0]) FI
      o := newdesc(MREG, SWORD)
      setreg(o, hi)
      gen2(IPUSH, SWORD, #dstack, o)
      adddepth(2)
    CASE 3 THEN
      o := NIL
    FI
    freedesc(o)
  END savepair

  restpair PROCEDURE (r WORD)
  LOCAL
    hi WORD
    lo WORD
    o PDESC
  ENTRY
    hi := related(r, RHIHALF)
    lo := related(r, RLOHALF)
    IF isfreereg(hi) + isfreereg(lo) * 2
    CASE 0 THEN
      IF optdebug = 1 THEN putstr(LUTTY, #trest1[0]) FI
      o := newdesc(MREG, SLONG)
      setreg(o, r)
      gen2(IPOP, SLONG, o, #dstack)
      adddepth(-4)
    CASE 1 THEN
      IF optdebug = 1 THEN putstr(LUTTY, #trest2[0]) FI
      o := newdesc(MREG, SWORD)
      setreg(o, lo)
      gen2(IPOP, SWORD, o, #dstack)
      adddepth(-2)
    CASE 2 THEN
      IF optdebug = 1 THEN putstr(LUTTY, #trest3[0]) FI
      o := newdesc(MREG, SWORD)
      setreg(o, hi)
      gen2(IPOP, SWORD, o, #dstack)
      adddepth(-2)
    CASE 3 THEN
      o := NIL
    FI
    freedesc(o)
  END restpair

GLOBAL

  ! R0 .. R11 in use onto the stack. !
  saveregs PROCEDURE
  LOCAL
    r WORD
  ENTRY
    r := 8
    DO
      IF isfreereg(r) = 0 THEN
        savepair(related(r, RHIHALF))
        savepair(related(r, RLOHALF))
      FI
      IF r = %0208 THEN EXIT FI
      r += %0100
    OD
    IF segment = 0 THEN savepair(related(%0308, RHIHALF)) FI
    newregs
  END saveregs

  ! The result o of the call out of the way, the registers back. !
  restregs PROCEDURE (s PSPEC, o PDESC) RETURNS (r PDESC)
  LOCAL
    g WORD
    s2 PSPEC
  ENTRY
    popregs
    IF noregs = 1 THEN
      r := o
    ELSE
      s2 := newspec(WREG, ssize(s), smin(s), sbyter(s), snot0(s))
      IF dmode(o) <> MREG THEN
        pushregs
        r := coerce(o, s2)
        popregs
      ELSE
        r := o
      FI
      IF segment = 0 THEN restpair(related(%0308, RHIHALF)) FI
      g := %0208
      DO
        IF isfreereg(g) = 0 THEN
          restpair(related(g, RLOHALF))
          restpair(related(g, RHIHALF))
        FI
        IF g = 8 THEN EXIT FI
        g -= %0100
      OD
      freespec(s2)
    FI
  END restregs

END augment

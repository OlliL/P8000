! MachCode2.p: /usr/lib/plzcg3 0x633a..0x6692 (PLZ/SYS), its data 0x6d04..0x6ea0: the register and the words behind
  the instruction !

machcode2 MODULE

CONSTANT
  SNONE := 0
  TNONE := 0
  MIMM := 1
  SBYTE := 1
  TABS := 1
  MREG := 2
  TDATA := 2
  MIR := 3
  SWORD := 3
  TEXT := 3
  MDA := 4
  TFRAME := 4
  MX := 5
  MBA := 6
  TPROG := 6
  MBX := 7
  SLONG := 7
  MIMMS := %0B
  MCC := %0C
  MSX := %0D

TYPE
  PB ^BYTE
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE base BYTE index BYTE]

EXTERNAL
  badform PROCEDURE (PB)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  opreg PROCEDURE (PREGO) RETURNS (BYTE)
  opbase PROCEDURE (PRXO) RETURNS (BYTE)
  oprel PROCEDURE (PADRO) RETURNS (BYTE WORD)
  opabs PROCEDURE (PADRO) RETURNS (BYTE WORD)
  putcw PROCEDURE (WORD)
  putadr PROCEDURE (WORD WORD BYTE)
  putsadr PROCEDURE (WORD WORD BYTE)
  putext PROCEDURE (WORD WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MachCode2.p%T1.1 11/05/81 12:43:15 - 87wega3.2c.%00'
  tmode ARRAY [* BYTE] := 'RegA:unknown mode%00'
  timrel ARRAY [* BYTE] := 'AddrFin:IM:invalid reltag%00'
  timabs ARRAY [* BYTE] := 'AddrFin:IM:invalid abstag%00'
  tsize ARRAY [* BYTE] := 'AddrFin:bad size%00'
  tdarel ARRAY [* BYTE] := 'AddrFin:DA:invalid reltag%00'
  txrel ARRAY [* BYTE] := 'AddrFin:X:invalid reltag%00'
  tsxrel ARRAY [* BYTE] := 'AddrFin:SX:invalid reltag%00'
  tbarel ARRAY [* BYTE] := 'AddrFin:BA:invalid reltag%00'
  tunknown ARRAY [* BYTE] := 'AddrFin:unknown mode%00%00'

GLOBAL

  regbits PROCEDURE (o PREGO) RETURNS (r WORD)
  ENTRY
    IF opkind(PADRO o)
    CASE MREG THEN
      r := WORD opreg(o)
    CASE MIR THEN
      r := WORD opreg(o)
    CASE MIMM MIMMS MCC MDA THEN
      r := 0
    CASE MX MSX THEN
      r := WORD opreg(o)
    CASE MBX MBA THEN
      r := WORD opbase(PRXO o)
    ELSE
      badform(#tmode[0])
    FI
  END regbits

  ! The address or the immediate value of an operand. !
  addrfin PROCEDURE (size BYTE, o PREGO)
  LOCAL
    n WORD
    tag BYTE
    off WORD
    atag BYTE
    val WORD
  ENTRY
    IF opkind(PADRO o)
    CASE MREG MIR THEN
    CASE MIMM MIMMS MCC THEN
      tag, off := oprel(PADRO o)
      IF tag
      CASE TNONE TFRAME THEN
      ELSE
        badform(#timrel[0])
      FI
      atag, val := opabs(PADRO o)
      IF atag
      CASE TNONE TABS THEN
      ELSE
        badform(#timabs[0])
      FI
      n := val + off
      IF size
      CASE SNONE SWORD THEN
        putcw(n)
      CASE SBYTE THEN
        putcw(n * %0100 + n)
      CASE SLONG THEN
        putcw(0)
        putcw(n)
      ELSE
        badform(#tsize[0])
      FI
    CASE MDA THEN
      tag, off := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF tag
      CASE TDATA THEN
        putadr(val, off, 0)
      CASE TEXT THEN
        putext(val, off)
      CASE TPROG THEN
        putadr(val, off, 1)
      ELSE
        badform(#tdarel[0])
      FI
    CASE MX THEN
      tag, off := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF tag
      CASE TDATA THEN
        putadr(val, off, 0)
      CASE TEXT THEN
        putext(val, off)
      CASE TFRAME THEN
        putadr(val, off, 2)
      CASE TPROG THEN
        putadr(val, off, 1)
      ELSE
        badform(#txrel[0])
      FI
    CASE MSX THEN
      tag, off := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF tag
      CASE TFRAME THEN
        putsadr(val, off, 2)
      ELSE
        badform(#tsxrel[0])
      FI
    CASE MBA THEN
      tag, off := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF tag
      CASE TNONE TFRAME THEN
        putcw(val + off)
      ELSE
        badform(#tbarel[0])
      FI
    CASE MBX THEN
      putcw(WORD opreg(o) * %0100)
    ELSE
      badform(#tunknown[0])
    FI
  END addrfin

END machcode2

! Desc.p: /usr/lib/plzcg2 0x5ab0..0x620e (PLZ/SYS), its data 0x67c2..0x69f6: the descriptor of an operand: mode
  (M...), size, base and index register, address (tag, off) and constant (atag, val); mem 1: the value is in the
  memory there, 0: the address itself is the value !

desc MODULE

CONSTANT
  TNONE := 0
  MIMM := 1
  TABS := 1
  MREG := 2
  MIR := 3
  MDA := 4
  MX := 5
  TLAB := 5
  MBA := 6
  MBX := 7
  MSTK := 8
  MLAB := 9
  MCC := %0C

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]

EXTERNAL
  fatal PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Desc.p%T1.1 11/05/81 12:09:22 - 87wega3.2c.%00'
  descs ARRAY [25 DESC]  ! the descriptors; the list of the free ones starts in element 0 !

INTERNAL

  ! next is %FFFF in a descriptor that is in use. !
  dcheck PROCEDURE (o PDESC)
  ENTRY
    IF o^.next <> %FFFF ANDIF o^.next <> 0 THEN fatal(71) FI
  END dcheck

GLOBAL

  dmode PROCEDURE (o PDESC) RETURNS (r BYTE)
  ENTRY
    dcheck(o)
    r := o^.mode
  END dmode

  dsize PROCEDURE (o PDESC) RETURNS (r BYTE)
  ENTRY
    dcheck(o)
    r := o^.size
  END dsize

  dmem PROCEDURE (o PDESC) RETURNS (r BYTE)
  ENTRY
    dcheck(o)
    r := o^.mem
  END dmem

  dtag PROCEDURE (o PDESC) RETURNS (r BYTE)
  ENTRY
    dcheck(o)
    r := o^.tag
  END dtag

  doff PROCEDURE (o PDESC) RETURNS (r WORD)
  ENTRY
    dcheck(o)
    IF o^.tag <> TNONE THEN
      r := o^.off
    ELSE
      r := 0
    FI
  END doff

  dbase PROCEDURE (o PDESC) RETURNS (r WORD)
  ENTRY
    dcheck(o)
    IF o^.mode
    CASE MIR MBA MBX MSTK THEN
      r := o^.base
    ELSE
      r := 0
    FI
  END dbase

  dreg PROCEDURE (o PDESC) RETURNS (r WORD)
  ENTRY
    dcheck(o)
    IF o^.mode
    CASE MREG THEN
      r := o^.reg
    ELSE
      r := 0
    FI
  END dreg

  dindex PROCEDURE (o PDESC) RETURNS (r WORD)
  ENTRY
    dcheck(o)
    IF o^.mode
    CASE MX MBX THEN
      r := o^.reg
    ELSE
      r := 0
    FI
  END dindex

  datag PROCEDURE (o PDESC) RETURNS (r BYTE)
  ENTRY
    dcheck(o)
    r := o^.atag
  END datag

  dval PROCEDURE (o PDESC) RETURNS (r WORD)
  ENTRY
    dcheck(o)
    IF o^.atag
    CASE TABS TLAB THEN
      r := o^.val
    ELSE
      r := 0
    FI
  END dval

  setmode PROCEDURE (o PDESC, mode BYTE)
  ENTRY
    dcheck(o)
    IF mode
    CASE MIMM MDA MCC THEN
      o^.reg := 0
      o^.base := 0
    CASE MIR THEN
      o^.reg := 0
      o^.tag := TNONE
      o^.atag := TNONE
    CASE MX THEN
      o^.base := 0
    CASE MBA THEN
      o^.reg := 0
    CASE MBX THEN
    FI
    o^.mode := mode
  END setmode

  setsize PROCEDURE (o PDESC, size BYTE)
  ENTRY
    dcheck(o)
    o^.size := size
  END setsize

  setmem PROCEDURE (o PDESC, mem BYTE)
  ENTRY
    dcheck(o)
    o^.mem := mem
  END setmem

  settag PROCEDURE (o PDESC, tag BYTE, off WORD)
  ENTRY
    dcheck(o)
    o^.tag := tag
    o^.off := off
  END settag

  setreg PROCEDURE (o PDESC, reg WORD)
  ENTRY
    dcheck(o)
    o^.reg := reg
  END setreg

  setbase PROCEDURE (o PDESC, reg WORD)
  ENTRY
    dcheck(o)
    o^.base := reg
  END setbase

  setindex PROCEDURE (o PDESC, reg WORD)
  ENTRY
    dcheck(o)
    o^.reg := reg
  END setindex

  setatag PROCEDURE (o PDESC, tag BYTE)
  ENTRY
    dcheck(o)
    o^.atag := tag
  END setatag

  setval PROCEDURE (o PDESC, val WORD)
  ENTRY
    dcheck(o)
    IF o^.mode
    CASE MIMM MBA MDA MX MCC MBX THEN
      o^.atag := TABS
      o^.val := val
    CASE MIR THEN
      o^.mode := MBA
      o^.tag := TNONE
      o^.atag := TABS
      o^.val := val
    CASE MLAB THEN
      o^.atag := TLAB
      o^.val := val
    ELSE
      fatal(72)
    FI
  END setval

  addval PROCEDURE (o PDESC, val WORD)
  ENTRY
    dcheck(o)
    IF o^.mode
    CASE MIMM MBA MDA MX MBX THEN
    CASE MIR THEN
      o^.mode := MBA
      o^.atag := TNONE
      o^.tag := TNONE
    ELSE
      fatal(73)
    FI
    IF o^.atag <> TNONE THEN
      o^.val += val
    ELSE
      IF val <> 0 THEN
        o^.atag := TABS
        o^.val := val
      FI
    FI
  END addval

  initdesc PROCEDURE
  LOCAL
    o PDESC
  ENTRY
    o := #descs[0]
    DO
      IF o = #descs[%18] THEN
        o^.next := 0
        EXIT
      FI
      o^.next := WORD INC o
      o := INC o
    OD
  END initdesc

  newdesc PROCEDURE (mode BYTE, size BYTE) RETURNS (r PDESC)
  ENTRY
    r := PDESC descs[0].next
    IF r = NIL THEN fatal(70) FI
    descs[0].next := r^.next
    r^.mem := 0
    r^.mode := mode
    r^.size := size
    r^.base := 0
    r^.reg := 0
    r^.tag := TNONE
    r^.atag := TNONE
    r^.next := %FFFF
  END newdesc

  freedesc PROCEDURE (o PDESC)
  ENTRY
    IF o <> NIL ANDIF o^.next = %FFFF THEN
      o^.next := descs[0].next
      descs[0].next := WORD o
    FI
  END freedesc

END desc

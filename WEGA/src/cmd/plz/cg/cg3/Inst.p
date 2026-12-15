! Inst.p: /usr/lib/plzcg3 0x4302..0x4dc6 (PLZ/SYS), its data 0x6586..0x6710: the records of the instructions and their
  operands; the kind (M...) says which record an operand is !

inst MODULE

CONSTANT
  TNONE := 0
  MIMM := 1
  SBYTE := 1
  MREG := 2
  MIR := 3
  SWORD := 3
  MDA := 4
  MX := 5
  MBA := 6
  MBX := 7
  SLONG := 7
  MLAB := 9
  MRA := %0A
  MIMMS := %0B
  MCC := %0C
  MSX := %0D

TYPE
  PB ^BYTE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  PIDXO ^IDXO
  IDXO RECORD [kind BYTE reg BYTE tag BYTE off WORD atag BYTE val WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE base BYTE index BYTE]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]
  PBW ^BW
  BW RECORD [val BYTE lab WORD]

EXTERNAL
  alloc PROCEDURE (WORD BYTE) RETURNS (PREGO)
  opnds PROCEDURE (BYTE) RETURNS (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Inst.p%T1.1 11/05/81 12:41:56 - 87wega3.2c.%00'
  y65B5 ARRAY [51 BYTE]
  regs ARRAY [16 REGO] := [[2 0] [2 1] [2 ...] [2 3] [2 4] [2 5] [2 6] [2 7] [2 8] [2 9] [2 %0A] [2 %0B] [2 %0C] [2
      %0D] [2 %0E] [2 %0F]]  ! the operands of the 16 registers !

GLOBAL

  instop PROCEDURE (i PINST) RETURNS (op BYTE)
  ENTRY
    op := i^.op
  END instop

  instsize PROCEDURE (i PINST) RETURNS (size BYTE)
  ENTRY
    size := i^.size
  END instsize

  instlen PROCEDURE (i PINST) RETURNS (len BYTE)
  ENTRY
    len := i^.len
  END instlen

  nextinst PROCEDURE (i PINST) RETURNS (next PINST)
  ENTRY
    next := i^.next
  END nextinst

INTERNAL

  previnst PROCEDURE (i PINST) RETURNS (prev PINST)
  ENTRY
    prev := i^.prev
  END previnst

GLOBAL

  ! From 1. !
  operand PROCEDURE (i PINST, k BYTE) RETURNS (o POPND)
  ENTRY
    IF opnds(i^.op) >= k THEN
      o := i^.opnds[k - 1]
    ELSE
      o := NIL
    FI
  END operand

INTERNAL

  setinstop PROCEDURE (i PB, op BYTE)
  ENTRY
    i^ := op
  END setinstop

  setisize PROCEDURE (i PINST, size BYTE)
  ENTRY
    i^.size := size
  END setisize

GLOBAL

  setlen PROCEDURE (i PINST, len BYTE)
  ENTRY
    i^.len := len
  END setlen

INTERNAL

  setnext PROCEDURE (i PINST, next PINST)
  ENTRY
    i^.next := next
  END setnext

  setprev PROCEDURE (i PINST, prev PINST)
  ENTRY
    i^.prev := prev
  END setprev

GLOBAL

  setopnd PROCEDURE (i PINST, k BYTE, o POPND)
  ENTRY
    IF opnds(i^.op) >= k THEN i^.opnds[k - 1] := o FI
  END setopnd

  regopnd PROCEDURE (reg BYTE) RETURNS (o PREGO)
  ENTRY
    o := #regs[reg]
  END regopnd

  newopnd PROCEDURE (kind BYTE) RETURNS (o PREGO)
  LOCAL
    pr PREGO
    pi PIDXO
    pa PADRO
    px PRXO
  ENTRY
    IF kind
    CASE MIR THEN
      pr := alloc(2, 3)
      pr^.reg := 0
      o := pr
    CASE MIMM MDA MRA MLAB MCC MIMMS THEN
      pa := PADRO alloc(8, 3)
      pa^.tag := TNONE
      pa^.atag := TNONE
      o := PREGO pa
    CASE MX MSX MBA THEN
      pi := PIDXO alloc(%0A, 3)
      pi^.reg := 0
      pi^.tag := TNONE
      pi^.atag := TNONE
      o := PREGO pi
    CASE MBX THEN
      px := PRXO alloc(3, 3)
      px^.index := 0
      px^.base := 0
      o := PREGO px
    ELSE
      o := NIL
    FI
    o^.kind := kind
  END newopnd

  opkind PROCEDURE (o PADRO) RETURNS (kind BYTE)
  ENTRY
    kind := o^.kind
  END opkind

  opreg PROCEDURE (o PREGO) RETURNS (reg BYTE)
  LOCAL
    pr PREGO
    pi PIDXO
    px PRXO
  ENTRY
    IF o^.kind
    CASE MREG MIR THEN
      pr := o
      reg := pr^.reg
    CASE MX MSX THEN
      pi := PIDXO o
      reg := pi^.reg
    CASE MBX THEN
      px := PRXO o
      reg := px^.index
    ELSE
      reg := 0
    FI
  END opreg

  opbase PROCEDURE (o PRXO) RETURNS (reg BYTE)
  LOCAL
    px PRXO
    pi PIDXO
  ENTRY
    IF o^.kind
    CASE MBX THEN
      px := o
      reg := px^.base
    CASE MBA THEN
      pi := PIDXO o
      reg := pi^.reg
    ELSE
      reg := 0
    FI
  END opbase

  ! The part that is relocated. !
  oprel PROCEDURE (o PADRO) RETURNS (tag BYTE, off WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF o^.kind
    CASE MIMM MDA MRA MLAB THEN
      pa := o
      tag := pa^.tag
      IF tag <> TNONE THEN
        off := pa^.off
      ELSE
        off := 0
      FI
    CASE MX MSX MBA THEN
      pi := PIDXO o
      tag := pi^.tag
      IF tag <> TNONE THEN
        off := pi^.off
      ELSE
        off := 0
      FI
    ELSE
      tag := TNONE
      off := 0
    FI
  END oprel

  oprelof PROCEDURE (o PADRO) RETURNS (off WORD)
  LOCAL
    pa PADRO
    pi PIDXO
    tag BYTE
  ENTRY
    IF o^.kind
    CASE MIMM MDA MRA MLAB THEN
      pa := o
      tag := pa^.tag
      IF tag <> TNONE THEN
        off := pa^.off
      ELSE
        off := 0
      FI
    CASE MX MSX MBA THEN
      pi := PIDXO o
      tag := pi^.tag
      IF tag <> TNONE THEN
        off := pi^.off
      ELSE
        off := 0
      FI
    ELSE
      off := 0
    FI
  END oprelof

  ! The constant part. !
  opabs PROCEDURE (o PADRO) RETURNS (tag BYTE, val WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF o^.kind
    CASE MIMM MDA MRA MLAB MCC MIMMS THEN
      pa := o
      tag := pa^.atag
      IF tag <> TNONE THEN
        val := pa^.val
      ELSE
        val := 0
      FI
    CASE MX MSX MBA THEN
      pi := PIDXO o
      tag := pi^.atag
      IF tag <> TNONE THEN
        val := pi^.val
      ELSE
        val := 0
      FI
    ELSE
      tag := TNONE
      val := 0
    FI
  END opabs

  opabsval PROCEDURE (o PADRO) RETURNS (val WORD)
  LOCAL
    pa PADRO
    pi PIDXO
    tag BYTE
  ENTRY
    IF o^.kind
    CASE MIMM MDA MRA MLAB MCC MIMMS THEN
      pa := o
      tag := pa^.atag
      IF tag <> TNONE THEN
        val := pa^.val
      ELSE
        val := 0
      FI
    CASE MX MSX MBA THEN
      pi := PIDXO o
      tag := pi^.atag
      IF tag <> TNONE THEN
        val := pi^.val
      ELSE
        val := 0
      FI
    ELSE
      val := 0
    FI
  END opabsval

  setkind PROCEDURE (o PREGO, kind BYTE)
  ENTRY
    o^.kind := kind
  END setkind

  setopreg PROCEDURE (o PREGO, reg BYTE)
  LOCAL
    pr PREGO
    pi PIDXO
    px PRXO
  ENTRY
    IF o^.kind
    CASE MIR THEN
      pr := o
      pr^.reg := reg
    CASE MX MSX THEN
      pi := PIDXO o
      pi^.reg := reg
    CASE MBX THEN
      px := PRXO o
      px^.index := reg
    FI
  END setopreg

  setopbas PROCEDURE (o PRXO, reg BYTE)
  LOCAL
    px PRXO
    pi PIDXO
  ENTRY
    IF o^.kind
    CASE MBX THEN
      px := o
      px^.base := reg
    CASE MBA THEN
      pi := PIDXO o
      pi^.reg := reg
    FI
  END setopbas

  setoprel PROCEDURE (o PADRO, tag BYTE, off WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF o^.kind
    CASE MIMM MDA MRA MLAB THEN
      pa := o
      pa^.tag := tag
      pa^.off := off
    CASE MX MSX MBA THEN
      pi := PIDXO o
      pi^.tag := tag
      pi^.off := off
    FI
  END setoprel

  setopabs PROCEDURE (o PADRO, tag BYTE, val WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF o^.kind
    CASE MIMM MDA MRA MLAB MCC MIMMS THEN
      pa := o
      pa^.atag := tag
      pa^.val := val
    CASE MX MSX MBA THEN
      pi := PIDXO o
      pi^.atag := tag
      pi^.val := val
    FI
  END setopabs

INTERNAL

  tabsize PROCEDURE (size BYTE, n WORD) RETURNS (len WORD)
  ENTRY
    IF size
    CASE SBYTE THEN
      len := 4 * n
    CASE SWORD THEN
      len := 4 * n
    CASE SLONG THEN
      len := n * 6
    FI
  END tabsize

GLOBAL

  newtable PROCEDURE (size BYTE, n WORD) RETURNS (p PREGO)
  LOCAL
    u1 WORD
  ENTRY
    p := alloc(tabsize(size, n), 3)
  END newtable

  tableof PROCEDURE (o PBW) RETURNS (p PBW)
  ENTRY
    p := o
  END tableof

  ! The instruction i replaced by those of list. !
  replace PROCEDURE (i PINST, list PINST)
  LOCAL
    before PINST
    after PINST
  ENTRY
    before := i^.prev
    after := i^.next
    before^.next := list
    list^.prev := before
    DO
      IF list^.next = NIL THEN EXIT FI
      list := list^.next
    OD
    list^.next := after
    after^.prev := list
  END replace

  ! r: the one before it. !
  remove PROCEDURE (i PINST) RETURNS (r PINST)
  LOCAL
    after PINST
  ENTRY
    r := i^.prev
    after := i^.next
    r^.next := after
    after^.prev := r
  END remove

  linkinst PROCEDURE (i PINST, next PINST)
  ENTRY
    i^.next := next
    next^.prev := i
  END linkinst

END inst

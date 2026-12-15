! ReadSymCod.p: /usr/lib/plzcg3 0x7898..0x7d7a (PLZ/SYS), its data 0x7330..0x73c6: the instructions from the temporary
  file (written by Apply.p) !

readsymcod MODULE

CONSTANT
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
  IDEC := 8
  MLAB := 9
  IINC := %0B
  MIMMS := %0B
  MCC := %0C
  MSX := %0D
  ILDK := %12
  ILDM := %13
  ISTM := %22

TYPE
  PAIR RECORD [val WORD adr WORD]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE base BYTE index BYTE]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]
  PPAIR ^PAIR
  PTRIP ^TRIP
  TRIP RECORD [hi WORD lo WORD lab WORD]
  PBW ^BW
  BW RECORD [val BYTE lab WORD]

EXTERNAL
  gettb PROCEDURE RETURNS (BYTE)
  gettw PROCEDURE RETURNS (WORD)
  fatal PROCEDURE (BYTE)
  newinst PROCEDURE (BYTE BYTE) RETURNS (PINST)
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instsize PROCEDURE (PINST) RETURNS (BYTE)
  setopnd PROCEDURE (PINST BYTE POPND)
  regopnd PROCEDURE (BYTE) RETURNS (PREGO)
  newopnd PROCEDURE (BYTE) RETURNS (PREGO)
  opabsval PROCEDURE (PADRO) RETURNS (WORD)
  setkind PROCEDURE (PREGO BYTE)
  setopreg PROCEDURE (PREGO BYTE)
  setopbas PROCEDURE (PRXO BYTE)
  setoprel PROCEDURE (PADRO BYTE WORD)
  setopabs PROCEDURE (PADRO BYTE WORD)
  newtable PROCEDURE (BYTE WORD) RETURNS (PREGO)
  tableof PROCEDURE (PBW) RETURNS (PBW)
  linkinst PROCEDURE (PINST PINST)
  opnds PROCEDURE (BYTE) RETURNS (BYTE)
  setlens PROCEDURE (PINST)
  segment BYTE
  regsused ARRAY [256 BYTE]
  curproc BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ReadSymCod.p%T1.1 11/05/81 12:44:34 - 87wega3.2c.%00'

INTERNAL

  readopnd PROCEDURE (op BYTE) RETURNS (o PREGO)
  LOCAL
    u1 WORD
    tag BYTE
    atag BYTE
    n WORD
    val WORD
    kind BYTE
  ENTRY
    kind := gettb
    IF kind = MREG THEN
      o := regopnd(gettb)
    ELSE
      o := newopnd(kind)
    FI
    IF kind
    CASE MBA MBX THEN
      setopbas(PRXO o, gettb)
    FI
    IF kind
    CASE MIR MX MBX THEN
      setopreg(o, gettb)
    FI
    IF kind
    CASE MIMM MCC MDA MX MBA MLAB THEN
      tag := gettb
      IF tag <> 0 THEN
        n := gettw
      ELSE
        n := 0
      FI
      atag := gettb
      IF atag <> 0 THEN
        val := gettw
      ELSE
        val := 0
      FI
      setoprel(PADRO o, tag, n)
      setopabs(PADRO o, atag, val)
    FI
    IF kind = MIMM THEN
      IF op
      CASE IINC IDEC ILDM ISTM THEN
        setkind(o, MIMMS)
      CASE ILDK THEN
        setkind(o, MIMMS)
      FI
    FI
    IF kind = MX ANDIF segment = 1 ANDIF (tag = 0 ORIF tag = 4) ANDIF n + val < %0100 THEN setkind(o, MSX) FI
  END readopnd

  readinst PROCEDURE (i PINST, size BYTE)
  LOCAL
    o PREGO
    u1 BYTE
    k BYTE
    op BYTE
  ENTRY
    op := instop(i)
    k := 1
    DO
      IF opnds(op) < k THEN EXIT FI
      o := readopnd(op)
      setopnd(i, k, POPND o)
      k += 1
    OD
    setlens(i)
  END readinst

  readtabb PROCEDURE (p PBW, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      p^.val := gettb
      p^.lab := gettw
      p := INC p
      n -= 1
    OD
  END readtabb

  readtabw PROCEDURE (p PPAIR, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      p^.val := gettw
      p^.adr := gettw
      p := INC p
      n -= 1
    OD
  END readtabw

  readtabl PROCEDURE (p PTRIP, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      p^.hi := gettw
      p^.lo := gettw
      p^.lab := gettw
      p := INC p
      n -= 1
    OD
  END readtabl

  readtable PROCEDURE (i PINST)
  LOCAL
    u1 WORD
    n WORD
    o PREGO
    t PREGO
  ENTRY
    o := readopnd(instop(i))
    setopnd(i, 1, POPND o)
    n := opabsval(PADRO o)
    IF instsize(i)
    CASE SBYTE THEN
      t := newtable(SBYTE, n)
      readtabb(tableof(PBW t), n)
    CASE SWORD THEN
      t := newtable(SWORD, n)
      readtabw(PPAIR tableof(PBW t), n)
    CASE SLONG THEN
      t := newtable(SLONG, n)
      readtabl(PTRIP tableof(PBW t), n)
    FI
    setopnd(i, 2, POPND t)
  END readtable

GLOBAL

  ! The save of registers (ISTMS) is left out when no register needs it. !
  readproc PROCEDURE RETURNS (first PINST)
  LOCAL
    op BYTE
    u1 BYTE
    size BYTE
    o PREGO
    last PINST
    i PINST
  ENTRY
    first := NIL
    IF gettb
    CASE %FD THEN
      RETURN
    CASE %FF THEN
    ELSE
      fatal(141)
    FI
    DO
      op := gettb
      size := gettb
      IF curproc > %FF THEN fatal(255) FI
      IF op = %33 ANDIF regsused[curproc] = 0 THEN
        o := readopnd(op)
        o := readopnd(op)
        o := readopnd(op)
        IF gettb <> %FF THEN fatal(142) FI
      ELSE
        i := newinst(op, size)
        IF op = %28 THEN
          readtable(i)
        ELSE
          readinst(i, size)
        FI
        IF first = NIL THEN
          first := i
        ELSE
          linkinst(last, i)
        FI
        last := i
        IF gettb
        CASE %FD THEN
          fatal(143)
        CASE %FC THEN
          EXIT
        CASE %FF THEN
        ELSE
          fatal(142)
        FI
      FI
    OD
  END readproc

END readsymcod

! List.p: /usr/lib/plzcg3 0x4dc6..0x58fe (PLZ/SYS), its data 0x6710..0x6a5e: the listing !

list MODULE

CONSTANT
  TNONE := 0
  MIMM := 1
  SBYTE := 1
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
  LULST := 8
  IDIV := 9
  MLAB := 9
  IEXTS := %0A
  MRA := %0A
  MIMMS := %0B
  MCC := %0C
  MSX := %0D
  ILDA := %0F
  SQUAD := %0F
  IMULT := %14
  ICPIR := %26
  ISJP := %27
  ICASE := %28
  ILDIR := %2B
  ICPSIR := %2C
  ISTMT := %2D

TYPE
  PB ^BYTE
  PL ^LONG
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

EXTERNAL
  putch PROCEDURE (BYTE BYTE)
  blanks PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE WORD)
  puthex PROCEDURE (BYTE WORD)
  putdecw PROCEDURE (BYTE WORD BYTE)
  puthexw PROCEDURE (BYTE WORD BYTE)
  putstr PROCEDURE (BYTE PB)
  badform PROCEDURE (PB)
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instsize PROCEDURE (PINST) RETURNS (BYTE)
  instlen PROCEDURE (PINST) RETURNS (BYTE)
  nextinst PROCEDURE (PINST) RETURNS (PINST)
  operand PROCEDURE (PINST BYTE) RETURNS (POPND)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  opreg PROCEDURE (PREGO) RETURNS (BYTE)
  opbase PROCEDURE (PRXO) RETURNS (BYTE)
  oprel PROCEDURE (PADRO) RETURNS (BYTE WORD)
  opabs PROCEDURE (PADRO) RETURNS (BYTE WORD)
  opnds PROCEDURE (BYTE) RETURNS (BYTE)
  ctime PROCEDURE (PL) RETURNS (PB)
  time PROCEDURE (PL) RETURNS (LONG)
  files ARRAY [9 PB]
  version ARRAY [36 BYTE]
  adrsize BYTE
  idxsize BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]List.p%T1.1 11/05/81 12:42:25 - 87wega3.2c.%00'
  ! 8 characters by the instruction (I...) !
  mnemos ARRAY [* BYTE] := 'ADD     AND     BIT     CALL    CLR     COM     CP      CP      '
  mnemo2 ARRAY [* BYTE] := 'DEC     DIV     EXTS    INC     JP      JR      LD      LDA     '
  mnemo3 ARRAY [* BYTE] := 'LD      LD      LDK     LDM     MULT    NEG     NOP     OR      '
  mnemo4 ARRAY [* BYTE] := 'POP     PUSH    PUSH    RET     SLA     SLL     SRA     SRL     '
  mnemo5 ARRAY [* BYTE] := 'ST      ST      STM     SUB     TEST    XOR     CPIR    SJP     '
  mnemo6 ARRAY [* BYTE] := 'CASE    LABEL   DJNZ    LDIR    CPSIR                           '
  mnemo7 ARRAY [* BYTE] := '                        LDM     LDM     '
  tlabel ARRAY [* BYTE] := 'LABEL %00'
  ccnames ARRAY [* BYTE] :=
      'FALSE%00LT%00   LE%00   ULE%00  OV%00   MI%00   EQ%00   ULT%00  TRUE%00 GE%00   GT%00   UGT%00  NOV%00  PL%00   NE%00   UGE%00  '
  now LONG
  datetext PB
  tlist ARRAY [* BYTE] := 'Symbolic Listing of file %00'
  tgener ARRAY [* BYTE] := '%RGenerated on %00'
  tproc ARRAY [* BYTE] := '%RProcedure %00'
  tnl2 ARRAY [3 BYTE] := [%0D %0D 0]
  tendl ARRAY [* BYTE] := '%REnd of Listing%R%00%00'

INTERNAL

  nextsize PROCEDURE (size BYTE) RETURNS (r BYTE)
  ENTRY
    IF size
    CASE SBYTE THEN
      r := SWORD
    CASE SWORD THEN
      r := SLONG
    CASE SLONG THEN
      r := SQUAD
    FI
  END nextsize

  ! The size an operand is printed with: DIV, EXTS, MULT, the searches and LDA have two. !
  opndsize PROCEDURE (i PINST, k BYTE) RETURNS (size BYTE)
  ENTRY
    size := instsize(i)
    IF instop(i)
    CASE IDIV IEXTS IMULT THEN
      IF k = 1 THEN size := nextsize(size) FI
    CASE ICPIR ISJP ILDIR ICPSIR THEN
      IF k = 3 THEN size := SWORD FI
    CASE ILDA THEN
      IF k = 1 THEN size := adrsize FI
    FI
  END opndsize

  lstop PROCEDURE (i PINST)
  LOCAL
    n BYTE
    p PB
  ENTRY
    n := 0
    p := #mnemos[WORD instop(i) * 8]
    DO
      IF p^ = %20 THEN EXIT FI
      putch(LULST, p^)
      p := INC p
      n += 1
    OD
    IF instsize(i)
    CASE SBYTE THEN
      putch(LULST, 'B')
      n += 1
    CASE SLONG THEN
      putch(LULST, 'L')
      n += 1
    FI
    blanks(LULST, 7 - n)
  END lstop

  lstreg PROCEDURE (reg BYTE, size BYTE)
  ENTRY
    putch(LULST, 'R')
    IF size
    CASE SBYTE THEN
      IF reg < 8 THEN
        putch(LULST, 'H')
      ELSE
        putch(LULST, 'L')
        reg := reg - 8
      FI
    CASE SLONG THEN
      putch(LULST, 'R')
    CASE SQUAD THEN
      putch(LULST, 'Q')
    FI
    putdec(LULST, WORD reg)
  END lstreg

  lstimm PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
    atag BYTE
    val WORD
  ENTRY
    putch(LULST, '#')
    tag, n := oprel(o)
    IF tag
    CASE TEXT THEN
      putch(LULST, 'E')
    CASE TDATA THEN
      putch(LULST, 'G')
    CASE TFRAME THEN
      putch(LULST, 'L')
    CASE TPROG THEN
      putch(LULST, 'P')
    FI
    IF tag <> TNONE THEN
      putch(LULST, ':')
      putdec(LULST, n)
    FI
    atag, val := opabs(o)
    IF atag <> TNONE THEN
      IF tag <> TNONE THEN putch(LULST, '+') FI
      putdec(LULST, val)
    FI
  END lstimm

  lstdist PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
  ENTRY
    tag, n := opabs(o)
    IF tag <> TNONE THEN
      IF SHORT_INTEGER n >= 0 THEN
        putch(LULST, '+')
        putch(LULST, %25)
        puthex(LULST, WORD (INTEGER (SHORT_INTEGER n)))
      ELSE
        putch(LULST, '-')
        putch(LULST, %25)
        puthex(LULST, WORD (-(INTEGER (SHORT_INTEGER n))))
      FI
    FI
  END lstdist

  lstlabel PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
  ENTRY
    tag, n := opabs(o)
    IF tag <> TNONE THEN
      putstr(LULST, #tlabel[0])
      putdec(LULST, n)
    FI
  END lstlabel

  lstcc PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
  ENTRY
    tag, n := opabs(o)
    IF tag <> TNONE ANDIF n < %10 THEN putstr(LULST, #ccnames[n * 6]) FI
  END lstcc

  lstadr PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
    atag BYTE
    val WORD
  ENTRY
    tag, n := oprel(o)
    IF tag
    CASE TEXT THEN
      putch(LULST, 'E')
    CASE TDATA THEN
      putch(LULST, 'G')
    CASE TFRAME THEN
      putch(LULST, 'L')
    CASE TPROG THEN
      putch(LULST, 'P')
    FI
    IF tag <> TNONE THEN
      putch(LULST, ':')
      putdec(LULST, n)
    FI
    atag, val := opabs(o)
    IF atag <> TNONE THEN
      IF tag <> TNONE THEN putch(LULST, '+') FI
      putdec(LULST, val)
    FI
  END lstadr

  lstr PROCEDURE (o PREGO, size BYTE)
  ENTRY
    lstreg(opreg(o), size)
  END lstr

  lstir PROCEDURE (o PREGO)
  ENTRY
    putch(LULST, '@')
    lstreg(opreg(o), adrsize)
  END lstir

  lstx PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
    atag BYTE
    val WORD
  ENTRY
    tag, n := oprel(o)
    IF tag
    CASE TEXT THEN
      putch(LULST, 'E')
    CASE TDATA THEN
      putch(LULST, 'G')
    CASE TFRAME THEN
      putch(LULST, 'L')
    CASE TPROG THEN
      putch(LULST, 'P')
    FI
    IF tag <> TNONE THEN
      putch(LULST, ':')
      putdec(LULST, n)
    FI
    atag, val := opabs(o)
    IF atag <> TNONE THEN
      IF tag <> TNONE THEN putch(LULST, '+') FI
      putdec(LULST, val)
    FI
    putch(LULST, '(')
    lstreg(opreg(PREGO o), idxsize)
    putch(LULST, ')')
  END lstx

  ! A short address: in bars. !
  lstsx PROCEDURE (o PADRO)
  LOCAL
    tag BYTE
    n WORD
    atag BYTE
    val WORD
  ENTRY
    tag, n := oprel(o)
    putch(LULST, '|')
    IF tag
    CASE TEXT THEN
      putch(LULST, 'E')
    CASE TDATA THEN
      putch(LULST, 'G')
    CASE TFRAME THEN
      putch(LULST, 'L')
    CASE TPROG THEN
      putch(LULST, 'P')
    FI
    IF tag <> TNONE THEN
      putch(LULST, ':')
      putdec(LULST, n)
    FI
    atag, val := opabs(o)
    IF atag <> TNONE THEN
      IF tag <> TNONE THEN putch(LULST, '+') FI
      putdec(LULST, val)
    FI
    putch(LULST, '|')
    putch(LULST, '(')
    lstreg(opreg(PREGO o), idxsize)
    putch(LULST, ')')
  END lstsx

  lstba PROCEDURE (o PRXO)
  LOCAL
    tag BYTE
    n WORD
    atag BYTE
    val WORD
  ENTRY
    lstreg(opbase(o), adrsize)
    putch(LULST, '(')
    tag, n := oprel(PADRO o)
    IF tag
    CASE TEXT THEN
      putch(LULST, 'E')
    CASE TDATA THEN
      putch(LULST, 'G')
    CASE TFRAME THEN
      putch(LULST, 'L')
    CASE TPROG THEN
      putch(LULST, 'P')
    FI
    IF tag <> TNONE THEN
      putch(LULST, ':')
      putdec(LULST, n)
    FI
    atag, val := opabs(PADRO o)
    IF atag <> TNONE THEN
      IF tag <> TNONE THEN putch(LULST, '+') FI
      putdec(LULST, val)
    FI
    putch(LULST, ')')
  END lstba

  lstbx PROCEDURE (o PRXO)
  ENTRY
    lstreg(opbase(o), adrsize)
    putch(LULST, '(')
    lstreg(opreg(PREGO o), idxsize)
    putch(LULST, ')')
  END lstbx

  lstopnd PROCEDURE (o PREGO, size BYTE)
  ENTRY
    IF opkind(PADRO o)
    CASE MREG THEN
      lstr(o, size)
    CASE MIMM THEN
      lstimm(PADRO o)
    CASE MIMMS THEN
      lstimm(PADRO o)
    CASE MCC THEN
      lstcc(PADRO o)
    CASE MDA THEN
      lstadr(PADRO o)
    CASE MX THEN
      lstx(PADRO o)
    CASE MSX THEN
      lstsx(PADRO o)
    CASE MIR THEN
      lstir(o)
    CASE MBA THEN
      lstba(PRXO o)
    CASE MBX THEN
      lstbx(PRXO o)
    CASE MRA THEN
      lstdist(PADRO o)
    CASE MLAB THEN
      lstlabel(PADRO o)
    FI
  END lstopnd

GLOBAL

  lstproc PROCEDURE (i PINST, adr WORD)
  LOCAL
    u1 WORD
    k BYTE
    o POPND
    stmt WORD
    new BYTE
  ENTRY
    stmt := 0
    new := 0
    DO
      IF i = NIL THEN EXIT FI
      IF instop(i)
      CASE ISTMT THEN
        stmt += 1
        new := 1
      CASE ICASE THEN
      ELSE
        blanks(LULST, 3)
        puthexw(LULST, adr, 5)
        blanks(LULST, 1)
        IF instlen(i) = 0 THEN
          blanks(LULST, 2)
        ELSE
          puthexw(LULST, WORD instlen(i), 2)
        FI
        IF new = 1 THEN
          putdecw(LULST, stmt, 4)
          new := 0
        ELSE
          blanks(LULST, 4)
        FI
        blanks(LULST, 3)
        lstop(i)
        k := 1
        DO
          IF opnds(instop(i)) < k THEN EXIT FI
          IF k > 1 THEN putch(LULST, ',') FI
          o := operand(i, k)
          lstopnd(PREGO o, opndsize(i, k))
          k += 1
        OD
        putch(LULST, %0D)
      FI
      adr += WORD instlen(i)
      i := nextinst(i)
    OD
  END lstproc

  lsthead PROCEDURE
  LOCAL
    p PB
  ENTRY
    putstr(LULST, #version[0])
    putstr(LULST, #tlist[0])
    p := files[5]
    DO
      IF p^ = 0 ORIF p^ = %20 THEN EXIT FI
      putch(LULST, p^)
      p := INC p
    OD
    putstr(LULST, #tgener[0])
    now := time(NIL)
    datetext := ctime(#now)
    putstr(LULST, datetext)
    putch(LULST, %0D)
  END lsthead

  lstpname PROCEDURE (k BYTE)
  ENTRY
    putstr(LULST, #tproc[0])
    putdec(LULST, WORD k)
    putstr(LULST, #tnl2[0])
  END lstpname

  lstend PROCEDURE
  ENTRY
    putstr(LULST, #tendl[0])
  END lstend

  checkmax PROCEDURE (n WORD, max WORD, text PB)
  ENTRY
    IF n > max THEN badform(text) FI
  END checkmax

END list

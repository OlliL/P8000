! PhaseTwo.p: /usr/lib/plzcg3 0x731e..0x7518 (PLZ/SYS), its data 0x727e..0x72d0: the third pass: procedure by
  procedure from the temporary file to the object file !

phasetwo MODULE

CONSTANT
  SNONE := 0
  LUTTY := 2
  RENTER := 3
  LUOBJ := 5
  LUTMP := 6
  LULST := 8
  INOP := %16

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]
  PPTAB ^PTAB

EXTERNAL
  rewind PROCEDURE (BYTE)
  flush PROCEDURE (BYTE)
  gettb PROCEDURE RETURNS (BYTE)
  putob PROCEDURE (BYTE)
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE WORD)
  putstr PROCEDURE (BYTE PB)
  resetmem PROCEDURE
  checkesc PROCEDURE
  initcases PROCEDURE
  gencases PROCEDURE (WORD) RETURNS (WORD)
  puttables PROCEDURE
  initfix PROCEDURE
  fixjumps PROCEDURE RETURNS (WORD)
  collect PROCEDURE (PINST WORD) RETURNS (WORD)
  putcode PROCEDURE (PINST)
  newinst PROCEDURE (BYTE BYTE) RETURNS (PINST)
  nextinst PROCEDURE (PINST) RETURNS (PINST)
  linkinst PROCEDURE (PINST PINST)
  lstproc PROCEDURE (PINST WORD)
  lsthead PROCEDURE
  lstpname PROCEDURE (BYTE)
  lstend PROCEDURE
  peephole PROCEDURE (PINST)
  readproc PROCEDURE RETURNS (PINST)
  stmtadrs PROCEDURE (PINST WORD)
  initstmts PROCEDURE
  putglobs PROCEDURE
  putlines PROCEDURE
  putsizes PROCEDURE (WORD WORD) RETURNS (WORD)
  datasize WORD
  optlist BYTE
  optverb BYTE
  procs PPTAB
  nprocs BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]PhaseTwo.p%T1.1 11/05/81 12:44:13 - 87wega3.2c.%00'
  first PINST
  chain PINST

GLOBAL
  curproc BYTE

INTERNAL
  procadr WORD
  tproc3 ARRAY [* BYTE] := 'Outputting procedure%00%00'

GLOBAL

  pass3 PROCEDURE RETURNS (code WORD, data WORD)
  ENTRY
    code := 0
    data := datasize
    flush(LUTMP)
    rewind(LUTMP)
    curproc := gettb
    IF optlist = 1 THEN lsthead FI
    IF optverb = 1 THEN putch(LUTTY, %0D) FI
    IF nprocs > 0 ANDIF optverb = 1 THEN putstr(LUTTY, #tproc3[0]) FI
    initstmts
    curproc := 0
    DO
      IF curproc >= nprocs THEN EXIT FI
      IF optverb = 1 THEN
        putch(LUTTY, ' ')
        putdec(LUTTY, WORD curproc)
      FI
      initfix
      initcases
      procadr := code
      procs^[curproc].adr := procadr
      resetmem
      first := newinst(INOP, SNONE)
      checkesc
      chain := readproc
      IF chain = NIL THEN EXIT FI
      linkinst(first, chain)
      peephole(nextinst(first))
      code := collect(nextinst(first), code)
      code -= fixjumps
      data := gencases(data)
      IF optlist = 1 THEN
        lstpname(curproc)
        lstproc(nextinst(first), procadr)
      FI
      stmtadrs(nextinst(first), procadr)
      checkesc
      putcode(nextinst(first))
      puttables
      curproc += 1
    OD
    IF optlist = 1 THEN lstend FI
    flush(LULST)
    putob(RENTER)
    flush(LUOBJ)
    putglobs
    putlines
    data := putsizes(code, data)
    IF nprocs > 0 ANDIF optverb = 1 THEN putch(LUTTY, %0D) FI
  END pass3

END phasetwo

! Fixups.p: /usr/lib/plzcg3 0x396c..0x40c8 (PLZ/SYS), its data 0x61ca..0x6548: labels and jumps: JR where it reaches,
  else JP !

fixups MODULE

CONSTANT
  SNONE := 0
  TABS := 1
  LUTTY := 2
  TDATA := 2
  ICALL := 3
  MDA := 4
  TPROG := 6
  LULST := 8
  MLAB := 9
  MRA := %0A
  IJP := %0C
  IJR := %0D
  ISJP := %27
  ICASE := %28
  ILABEL := %29

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]
  LABT RECORD [adr WORD lab WORD jumps WORD]
  FIXT RECORD [adr WORD lab WORD short BYTE saved WORD inst PINST]
  PPTAB ^PTAB

EXTERNAL
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE WORD)
  putstr PROCEDURE (BYTE PB)
  fatal PROCEDURE (BYTE)
  addjump PROCEDURE (PINST)
  addtable PROCEDURE (PINST WORD)
  newinst PROCEDURE (BYTE BYTE) RETURNS (PINST)
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instlen PROCEDURE (PINST) RETURNS (BYTE)
  nextinst PROCEDURE (PINST) RETURNS (PINST)
  operand PROCEDURE (PINST BYTE) RETURNS (POPND)
  setlen PROCEDURE (PINST BYTE)
  setopnd PROCEDURE (PINST BYTE POPND)
  newopnd PROCEDURE (BYTE) RETURNS (PREGO)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  oprel PROCEDURE (PADRO) RETURNS (BYTE WORD)
  opabs PROCEDURE (PADRO) RETURNS (BYTE WORD)
  setoprel PROCEDURE (PADRO BYTE WORD)
  setopabs PROCEDURE (PADRO BYTE WORD)
  replace PROCEDURE (PINST PINST)
  adrlen BYTE
  procs PPTAB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Fixups.p%T1.1 11/05/81 12:41:25 - 87wega3.2c.%00'
  labels ARRAY [51 LABT]  ! address, number, the long jumps in front of it !
  jumps ARRAY [51 FIXT]  ! the jumps: address, label, 1 when JR reaches, the bytes saved up to here !
  nlabels WORD
  njumps WORD

GLOBAL

  initfix PROCEDURE
  ENTRY
    nlabels := 1
    njumps := 1
    jumps[0].saved := 0
  END initfix

INTERNAL

  addlabel PROCEDURE (adr WORD, lab WORD)
  ENTRY
    IF nlabels > %32 THEN fatal(90) FI
    labels[nlabels].adr := adr
    labels[nlabels].lab := lab
    labels[nlabels].jumps := njumps - 1
    nlabels += 1
  END addlabel

  addjp PROCEDURE (adr WORD, lab WORD, i PINST)
  ENTRY
    IF njumps > %32 THEN fatal(91) FI
    jumps[njumps].adr := adr
    jumps[njumps].lab := lab
    jumps[njumps].short := 0
    jumps[njumps].saved := 0
    jumps[njumps].inst := i
    njumps += 1
  END addjp

  findlabel PROCEDURE (lab WORD) RETURNS (r WORD)
  ENTRY
    r := 1
    DO
      IF r = nlabels THEN fatal(92) FI
      IF labels[r].lab = lab THEN EXIT FI
      r += 1
    OD
  END findlabel

  ! The numbers of the labels replaced by their places in the table. !
  setlabels PROCEDURE
  LOCAL
    k WORD
  ENTRY
    k := 1
    DO
      IF k = njumps THEN EXIT FI
      jumps[k].lab := findlabel(jumps[k].lab)
      k += 1
    OD
  END setlabels

  lastlabel PROCEDURE RETURNS (lab WORD)
  ENTRY
    IF nlabels > 1 THEN
      lab := labels[nlabels - 1].lab
    ELSE
      lab := 0
    FI
  END lastlabel

  dumpfix PROCEDURE
  LOCAL
    k WORD
    m WORD
  ENTRY
    k := 1
    DO
      IF k = njumps THEN EXIT FI
      putdec(LUTTY, jumps[k].lab)
      putch(LUTTY, ' ')
      k += 1
    OD
    putch(LUTTY, %0D)
    m := 1
    DO
      IF m = nlabels THEN EXIT FI
      putdec(LUTTY, labels[m].lab)
      putch(LUTTY, ' ')
      m += 1
    OD
    putch(LUTTY, %0D)
  END dumpfix

GLOBAL

  labadr PROCEDURE (lab WORD) RETURNS (adr WORD)
  ENTRY
    adr := labels[findlabel(lab)].adr
  END labadr

INTERNAL

  distance PROCEDURE (k WORD) RETURNS (r WORD)
  ENTRY
    r := labels[jumps[k].lab].adr - jumps[k].adr
  END distance

  ! Counts the bytes saved; a jump not short at first stays long. !
  shorten PROCEDURE
  LOCAL
    k WORD
    d WORD
  ENTRY
    k := 1
    DO
      IF k = njumps THEN EXIT FI
      d := distance(k)
      IF INTEGER d >= -%FE ANDIF INTEGER d <= %0100 THEN
        jumps[k].short := 1
        jumps[k].saved := jumps[k - 1].saved + WORD adrlen
      ELSE
        jumps[k].saved := jumps[k - 1].saved
      FI
      k += 1
    OD
  END shorten

  movejumps PROCEDURE
  LOCAL
    k WORD
  ENTRY
    k := 1
    DO
      IF k = njumps THEN EXIT FI
      jumps[k].adr -= jumps[k - 1].saved
      k += 1
    OD
  END movejumps

  movelabels PROCEDURE
  LOCAL
    k WORD
  ENTRY
    k := 1
    DO
      IF k = nlabels THEN EXIT FI
      labels[k].adr -= jumps[labels[k].jumps].saved
      k += 1
    OD
  END movelabels

  patchjumps PROCEDURE
  LOCAL
    k WORD
    i PINST
    jr PINST
    o PREGO
  ENTRY
    k := 1
    DO
      IF k = njumps THEN EXIT FI
      i := jumps[k].inst
      IF jumps[k].short = 1 THEN
        jr := newinst(IJR, SNONE)
        setlen(jr, 2)
        o := newopnd(MRA)
        setopabs(PADRO o, TABS, WORD (INTEGER (distance(k) - 2) / 2 AND %FF))
        setopnd(jr, 2, POPND o)
        setopnd(jr, 1, operand(i, 1))
        replace(i, jr)
      ELSE
        setlen(i, adrlen + 2)
        o := newopnd(MDA)
        setoprel(PADRO o, TPROG, labels[jumps[k].lab].adr)
        setopnd(i, 2, POPND o)
      FI
      k += 1
    OD
  END patchjumps

GLOBAL

  fixjumps PROCEDURE RETURNS (saved WORD)
  ENTRY
    setlabels
    shorten
    movejumps
    movelabels
    patchjumps
    saved := jumps[njumps - 1].saved
  END fixjumps

  ! Two runs: the tables of CASE; addresses, labels, jumps, the targets of calls. !
  collect PROCEDURE (i PINST, start WORD) RETURNS (adr WORD)
  LOCAL
    p PINST
    lab PINST
    o POPND
    tag BYTE
    n WORD
    ptag BYTE
    n2 WORD
  ENTRY
    p := i
    DO
      IF p = NIL THEN EXIT FI
      IF instop(p)
      CASE ISJP THEN
        addjump(p)
      CASE ICASE THEN
        o := operand(lab, 1)
        tag, n := opabs(PADRO o)
        addtable(p, n)
      CASE ILABEL THEN
        lab := p
      FI
      p := nextinst(p)
    OD
    p := i
    adr := start
    DO
      IF p = NIL THEN EXIT FI
      IF instop(p)
      CASE ILABEL THEN
        o := operand(p, 1)
        tag, n := opabs(PADRO o)
        addlabel(adr, n)
      CASE IJP THEN
        o := operand(p, 2)
        IF opkind(PADRO o) = MLAB THEN
          tag, n := opabs(PADRO o)
          addjp(adr, n, p)
        FI
      CASE ICALL THEN
        o := operand(p, 1)
        ptag, n2 := oprel(PADRO o)
        IF ptag = TDATA THEN
          n2 := procs^[n2 - 1].adr
          setoprel(PADRO o, TPROG, n2)
        FI
      FI
      adr += WORD instlen(p)
      p := nextinst(p)
    OD
  END collect

  ! An instruction that cannot be coded: the text, then error 150. !
  badform PROCEDURE (text PB)
  ENTRY
    putch(LULST, %0D)
    putstr(LUTTY, text)
    putch(LULST, %0D)
    fatal(150)
  END badform

END fixups

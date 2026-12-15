! RegNote.p: /usr/lib/plzcg2 0xe6c2..0xeb92 (PLZ/SYS), its data 0x9d8a..0x9e60: which register holds which variable !

regnote MODULE

CONSTANT
  TNONE := 0
  MREG := 2
  TDATA := 2
  TEXT := 3
  MDA := 4
  TFRAME := 4
  MX := 5
  MBA := 6

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PRN ^RN
  RN RECORD [reg WORD tag BYTE off WORD next PRN]

EXTERNAL
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dtag PROCEDURE (PDESC) RETURNS (BYTE)
  doff PROCEDURE (PDESC) RETURNS (WORD)
  dbase PROCEDURE (PDESC) RETURNS (WORD)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  dindex PROCEDURE (PDESC) RETURNS (WORD)
  datag PROCEDURE (PDESC) RETURNS (BYTE)
  clearnote PROCEDURE
  notereg PROCEDURE (WORD)
  unnote PROCEDURE (WORD)
  sharebits PROCEDURE (WORD WORD) RETURNS (BYTE)
  regfp WORD
  regfpo WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]RegNote.p%T1.1 11/05/81 12:18:29 - 87wega3.2c.%00'
  rnotes ARRAY [16 RN]  ! what a register holds: a variable by tag and offset !

GLOBAL
  notes RN

INTERNAL
  lastnote RN
  freenote RN

GLOBAL

  initnotes PROCEDURE
  LOCAL
    k BYTE
  ENTRY
    clearnote
    notes.next := NIL
    lastnote.next := #notes
    freenote.next := #rnotes[0]
    k := 0
    DO
      IF k = %0F THEN EXIT FI
      rnotes[k].next := #rnotes[k + 1]
      k += 1
    OD
    rnotes[%0F].next := NIL
  END initnotes

INTERNAL

  ! None free: the oldest. !
  dropnote PROCEDURE
  LOCAL
    n PRN
  ENTRY
    IF freenote.next = NIL THEN
      n := notes.next
      notes.next := n^.next
      IF notes.next = NIL THEN lastnote.next := #notes FI
      n^.next := freenote.next
      freenote.next := n
    FI
  END dropnote

  addnote PROCEDURE (reg WORD, tag BYTE, off WORD)
  LOCAL
    n PRN
  ENTRY
    n := freenote.next
    freenote.next := n^.next
    lastnote.next^.next := n
    lastnote.next := n
    n^.next := NIL
    n^.reg := reg
    n^.tag := tag
    n^.off := off
  END addnote

  delnote PROCEDURE (n PRN, before PRN)
  ENTRY
    before^.next := n^.next
    IF before^.next = NIL THEN lastnote.next := before FI
    n^.next := freenote.next
    freenote.next := n
  END delnote

  copynote PROCEDURE (reg WORD, src WORD)
  LOCAL
    n PRN
  ENTRY
    n := notes.next
    DO
      IF n = NIL THEN EXIT FI
      IF n^.reg = src THEN
        IF freenote.next = NIL THEN EXIT FI
        addnote(reg, n^.tag, n^.off)
      FI
      n := n^.next
    OD
  END copynote

  isreg PROCEDURE (o PDESC) RETURNS (yes BYTE)
  ENTRY
    IF dmode(o) = MREG THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isreg

GLOBAL

  ! A variable without anything added. !
  isvar PROCEDURE (o PDESC) RETURNS (yes BYTE)
  LOCAL
    tag BYTE
    atag BYTE
    u1 ARRAY [4 BYTE]
    reg WORD
  ENTRY
    yes := 0
    IF dmode(o)
    CASE MDA THEN
      tag := dtag(o)
      atag := datag(o)
      IF (tag = TDATA ORIF tag = TEXT) ANDIF atag = TNONE THEN yes := 1 FI
    CASE MX THEN
      tag := dtag(o)
      atag := datag(o)
      reg := dindex(o)
      IF tag = TFRAME ANDIF atag = TNONE ANDIF reg = regfpo THEN yes := 1 FI
    CASE MBA THEN
      tag := dtag(o)
      atag := datag(o)
      reg := dbase(o)
      IF tag = TFRAME ANDIF atag = TNONE ANDIF reg = regfp THEN yes := 1 FI
    FI
  END isvar

  forgetall PROCEDURE
  ENTRY
    initnotes
  END forgetall

  remember PROCEDURE (reg WORD, o PDESC)
  ENTRY
    IF isvar(o) = 1 THEN
      dropnote
      addnote(reg, dtag(o), doff(o))
      notereg(reg)
    ELSE
      IF isreg(o) = 1 THEN
        copynote(reg, dreg(o))
        notereg(reg)
        notereg(dreg(o))
      FI
    FI
  END remember

  forgetreg PROCEDURE (reg WORD)
  LOCAL
    n PRN
    before PRN
  ENTRY
    n := notes.next
    before := #notes
    DO
      IF n = NIL THEN EXIT FI
      IF sharebits(n^.reg, reg) = 1 THEN
        delnote(n, before)
        n := before
      FI
      before := n
      n := n^.next
    OD
    unnote(reg)
  END forgetreg

  ! A store: not a simple variable, all are forgotten. !
  forgetvar PROCEDURE (o PDESC)
  LOCAL
    n PRN
    before PRN
  ENTRY
    IF isvar(o) = 0 THEN
      forgetall
    ELSE
      n := notes.next
      before := #notes
      clearnote
      DO
        IF n = NIL THEN EXIT FI
        IF dtag(o) = n^.tag ANDIF doff(o) = n^.off THEN
          delnote(n, before)
          n := before
        ELSE
          notereg(n^.reg)
        FI
        before := n
        n := n^.next
      OD
    FI
  END forgetvar

END regnote

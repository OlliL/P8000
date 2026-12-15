! P.GEND1.p: /usr/bin/plzsys 0x0030..0x0838 (PLZ/SYS), its data 0x0036..0x00dc: the data sections and the head of the
  Z code file: a record is collected in recbuf and written by putrec; runs of equal bytes or words (a list with ...)
  become one record !

gend1 MODULE

CONSTANT
  U80 := 0
  U8000S := 1

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  setcodes PROCEDURE
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  put PROCEDURE (BYTE PB WORD)
  machine BYTE
  debug BYTE
  luz BYTE
  tpointer POBJ
  ident PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GEND1.p%T1.1 11/05/81 09:57:19 - 87wega3.2c.%00'

GLOBAL
  rcglobal BYTE := 5  ! the record codes: of a GLOBAL name (setcodes: other ones for the Z80) !
  rcextern BYTE := 7  ! of an EXTERNAL name !
  rcintern BYTE := %0A  ! of the module and of the line numbers !
  rcdebug BYTE := %0B  ! of a debugger symbol !

INTERNAL
  modhead ARRAY [9 BYTE] := [%FD 0 9 0 ...]  ! U80: the head of the module !
  moddebug BYTE  ! 1 with debugger records !
  y0076 ARRAY [6 BYTE]
  runkind BYTE := 5  ! the open run: 1 bytes, 2 words, 3 space, 5 none !
  runval WORD
  runcnt WORD
  datapos WORD  ! the offset in the data section !
  zpos WORD  ! the position in the Z code file !

GLOBAL
  lenpos WORD  ! the places filled in at the end (finish): the size of code and data !
  tabpos WORD  ! the size of the procedure table !
  datlpos WORD  ! the size of the data !
  codlpos WORD  ! the size of the code !

INTERNAL
  recbuf ARRAY [20 BYTE]
  recptr PB := #recbuf[0]
  reclen WORD

GLOBAL

  ! Empties the record buffer. !
  recinit PROCEDURE
  ENTRY
    reclen := 0
    recptr := #recbuf[0]
  END recinit

  ! A byte into the record. !
  putb PROCEDURE (b BYTE)
  ENTRY
    recptr^ := b
    reclen += 1
    recptr := INC recptr
    zpos += 1
  END putb

  ! A word into the record, the high byte first. !
  putw PROCEDURE (w WORD)
  ENTRY
    putb(BYTE (w / %0100))
    putb(BYTE w)
  END putw

  ! Writes the record to the Z code file and empties it. !
  putrec PROCEDURE
  ENTRY
    put(luz, #recbuf[0], reclen)
    recinit
  END putrec

INTERNAL

  ! Writes the record and keeps it (for repeated values). !
  writerec PROCEDURE
  ENTRY
    put(luz, #recbuf[0], reclen)
  END writerec

  ! Writes the record and the characters of the current identifier. !
  putname PROCEDURE
  ENTRY
    putrec
    put(luz, INC ident, WORD ident^)
    zpos += WORD ident^
  END putname

  ! The name record of a section, the module name with _ and c (D data, P code, in the case of the module name);
    returns the position of its size. !
  putsect PROCEDURE (c BYTE) RETURNS (pos WORD)
  LOCAL
    p PB
  ENTRY
    putb(4)
    putb(ident^ + 5)
    putb(0)
    pos := zpos
    putw(0)
    putname
    putb(%5F)
    p := INC ident
    putb(c AND %DF OR p^ AND %20)
    putrec
  END putsect

GLOBAL

  ! The head of the Z code file: U80 a fixed head; else the module with the two sections. !
  puthead PROCEDURE
  ENTRY
    empty3
    setcodes
    IF machine = U80 THEN
      IF debug = 1 THEN moddebug := 1 FI
      put(luz, #modhead[0], %10)
    ELSE
      datapos := 0
      IF machine = U8000S THEN
        putb(1)
        putb(ident^ + 4)
        putw(0)
      ELSE
        putb(2)
        putb(ident^ + 2)
      FI
      lenpos := zpos
      putw(0)
      putname
      putb(%0C)
      putb(7)
      putb(%8F)
      putb(1)
      tabpos := zpos
      putw(0)
      IF debug = 1 THEN
        putb(1)
      ELSE
        putb(0)
      FI
      putb(%0A)
      putb(1)
      datlpos := putsect(%44)
      codlpos := putsect(%50)
      putb(%0D)
      putb(0)
      putb(%0F)
      putb(0)
    FI
    putb(rcintern)
    putb(ident^ + 7)
    putw(0)
    putw(0)
    putb(0)
    putw(%2F)
    putname
  END puthead

  ! Writes the open run as a record: one or runcnt bytes, words, or space. !
  flushrun PROCEDURE
  ENTRY
    IF runcnt <> 0 THEN
      IF runkind
      CASE 1 THEN
        IF machine = U80 THEN
          IF runcnt > 1 THEN
            putb(2)
            putb(BYTE runcnt)
          ELSE
            putb(0)
          FI
        ELSE
          IF runcnt > 1 THEN
            putb(%40)
            putb(BYTE runcnt)
          FI
          putb(%20)
        FI
        putb(BYTE runval)
      CASE 2 THEN
        IF machine = U80 THEN
          IF runcnt > 1 THEN
            putb(4)
            putb(BYTE runcnt)
          ELSE
            putb(3)
          FI
        ELSE
          IF runcnt > 1 THEN
            putb(%40)
            putb(BYTE runcnt)
          FI
          putb(%21)
        FI
        putw(runval)
      CASE 4 THEN
      CASE 3 THEN
        IF machine = U80 THEN
          putb(5)
          putw(runcnt)
        ELSE
          putb(%10)
          putw(datapos)
        FI
      CASE 5 THEN
        RETURN
      ELSE
        errorp(249)
      FI
      putrec
      runkind := 5
    FI
  END flushrun

INTERNAL

  ! Writes a run of %FF or more in pieces of %FF. !
  splitrun PROCEDURE
  LOCAL
    n WORD
    kind BYTE
  ENTRY
    IF runcnt >= %FF THEN
      n := runcnt
      kind := runkind
      runcnt := %FF
      DO
        IF n < %FF THEN EXIT FI
        flushrun
        runkind := kind
        n -= %FF
      OD
      runcnt := n
      IF runcnt = 0 THEN runkind := 5 FI
    FI
  END splitrun

GLOBAL

  ! n times an address as initial value: kind 0 1 data of this module, 2 external (base the number of the external). !
  dataaddr PROCEDURE (base WORD, off WORD, kind BYTE, n WORD)
  LOCAL
    adr WORD
  ENTRY
    empty3
    flushrun
    adr := base + off
    IF machine <> U80 THEN
      IF kind
      CASE 0 1 THEN
        IF machine = U8000S THEN
          putb(%25)
          putb(0)
        ELSE
          putb(%43)
          putb(%21)
        FI
        putw(adr)
      CASE 2 THEN
        IF off <> 0 THEN
          putb(%45)
          putw(off)
        FI
        putb(%23)
        putw(base)
      ELSE
        errorp(248)
      FI
    ELSE
      IF kind
      CASE 0 1 THEN
        putb(6)
        putw(adr)
      CASE 2 THEN
        putb(7)
        putw(base)
        putw(off)
      ELSE
        errorp(248)
      FI
    FI
    datapos += tpointer^.val * n
    DO
      IF n = 0 THEN EXIT FI
      n -= 1
      writerec
    OD
    recinit
  END dataaddr

  ! n bytes of data without a value. !
  dataspace PROCEDURE (n WORD)
  ENTRY
    empty3
    IF n <> 0 THEN
      IF runkind = 3 THEN
        runcnt += n
      ELSE
        flushrun
        runkind := 3
        runcnt := n
      FI
      datapos += n
    FI
  END dataspace

  ! n bytes of the value b. !
  databyte PROCEDURE (b BYTE, n WORD)
  ENTRY
    empty3
    IF n <> 0 THEN
      IF runkind = 1 ANDIF WORD b = runval THEN
        runcnt += n
      ELSE
        flushrun
        runkind := 1
        runval := WORD b
        runcnt := n
      FI
      splitrun
      datapos += n
    FI
  END databyte

  ! n words of the value w. !
  dataword PROCEDURE (w WORD, n WORD)
  ENTRY
    empty3
    IF n <> 0 THEN
      IF runkind = 2 ANDIF runval = w THEN
        runcnt += n
      ELSE
        flushrun
        runkind := 2
        runval := w
        runcnt := n
      FI
      splitrun
      datapos += n * 2
    FI
  END dataword

  ! A long, the words in the order of the machine. !
  datalong PROCEDURE (hi WORD, lo WORD)
  ENTRY
    IF machine = U80 THEN
      dataword(lo, 1)
      dataword(hi, 1)
    ELSE
      dataword(hi, 1)
      dataword(lo, 1)
    FI
  END datalong

  ! The last value once more for n bytes (... in a list). !
  datarep PROCEDURE (n WORD)
  ENTRY
    IF runkind
    CASE 2 THEN
      runcnt += n / 2
    CASE 1 3 THEN
      runcnt += n
    ELSE
      errorp(245)
    FI
    IF runkind <> 3 THEN splitrun FI
    datapos += n
  END datarep

  ! The current string as data. !
  datastring PROCEDURE
  ENTRY
    empty3
    flushrun
    IF machine = U80 THEN
      putb(1)
      putb(ident^)
    ELSE
      putb(%41)
      putb(ident^)
      putb(%20)
    FI
    putname
    datapos += WORD ident^
  END datastring

END gend1

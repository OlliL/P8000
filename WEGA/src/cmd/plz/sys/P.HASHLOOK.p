! P.HASHLOOK.p: /usr/bin/plzsys 0x4cde..0x5230 (PLZ/SYS), its data 0x655c..0x6e00: the search of names: the names of
  the module by a hash table, those of a procedure one by one from the last !

hashlook MODULE

CONSTANT
  OFIELD := 5
  ODIM := %0B

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  endline PROCEDURE
  giveup PROCEDURE
  addname PROCEDURE (PB) RETURNS (PB)
  putchr PROCEDURE (BYTE BYTE)
  puttext PROCEDURE (BYTE PB)
  putdec PROCEDURE (BYTE PB)
  addptr PROCEDURE (PB WORD) RETURNS (PB)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  same PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  trace PROCEDURE (BYTE)
  Exit PROCEDURE (BYTE)
  strlow PB
  numwid BYTE
  ident PB
  cached BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.HASHLOOK.p%T1.1 11/05/81 10:37:01 - 87wega3.2c.%00'

GLOBAL
  objfirst POBJ  ! the first object of the table !
  objlast POBJ  ! the last one !
  objmod POBJ  ! the first one behind the types of the language !
  objproc POBJ  ! the first one of the procedure; = objmod outside of procedures !

INTERNAL
  lastres POBJ  ! the result of the last search (find), NIL: nothing !
  lastobj POBJ  ! objlast and !
  lastlow POBJ  ! the lower bound at the last search !
  hashtab ARRAY [1024 WORD] := [%FFFF ...]  ! offsets in objtab, %FFFF free !
  nhash WORD
  nsyms WORD
  ncoll WORD
  nlook WORD
  ncompare WORD
  txstat1 ARRAY [* BYTE] := 'LOOKUPS, HASHLOOKUPS, SYMBOLCOUNT, COLLISIONS/'
  txstat2 ARRAY [* BYTE] := ', LOCAL_STRING_COMPARES:%R/'
  txhash ARRAY [* BYTE] := '%RHASH TABLE:%R/'

GLOBAL

  ! Copies n bytes from p to q. !
  copy PROCEDURE (p PB, q PB, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      q^ := p^
      n -= 1
      q := INC q
      p := INC p
    OD
  END copy

  ! Ends the program with status 1. !
  quit PROCEDURE
  ENTRY
    Exit(1)
  END quit

INTERNAL

  ! The hash value of a name: the product of three characters and the length. !
  hash PROCEDURE (id PB) RETURNS (h WORD)
  LOCAL
    n WORD
    p PB
    q PB
  ENTRY
    n := WORD id^
    IF n = 0 THEN
      h := 0
    ELSE
      p := addptr(id, WORD (INTEGER n / 2))
      q := addptr(id, n)
      id := INC id
      h := (WORD id^ * WORD p^ * WORD q^ + n) AND %03FF
    FI
  END hash

  ! The object of a name in hashtab, or NIL and the free place h. !
  hashfind PROCEDURE (id PB) RETURNS (o POBJ, h WORD)
  ENTRY
    nhash += 1
    h := hash(id)
    DO
      IF hashtab[h] = %FFFF THEN
        o := NIL
        EXIT
      FI
      o := POBJ addptr(PB objfirst, hashtab[h])
      IF same(id, o^.id, 0) = 1 THEN EXIT FI
      ncoll += 1
      h += 1
      IF h >= %0400 THEN h := 0 FI
    OD
  END hashfind

GLOBAL

  ! Error 231 and the end when objects and names meet. !
  chktable PROCEDURE
  ENTRY
    IF DEC strlow <= PB INC objlast THEN
      errorp(231)
      endline
      endline
      giveup
    FI
  END chktable

  ! A new object; loc 0: its name goes into hashtab (244 when it is there). !
  newobj PROCEDURE (id PB, loc BYTE) RETURNS (o POBJ)
  LOCAL
    old POBJ
    h WORD
  ENTRY
    empty3
    objlast := INC objlast
    chktable
    objlast^.id := addname(id)
    objlast^.typ := NIL
    objlast^.val := %FFFF
    objlast^.kind := %FF
    objlast^.link := NIL
    o := objlast
    IF loc = 0 THEN
      old, h := hashfind(id)
      IF old <> NIL THEN
        error(244)
      ELSE
        nsyms += 1
        hashtab[h] := subptr(PB o, PB objfirst)
        IF nsyms >= %0400 THEN error(228) FI
      FI
    FI
  END newobj

INTERNAL

  ! The object of the current identifier, not below low; a second search of the same token takes the result of the
    first. !
  find PROCEDURE (low POBJ) RETURNS (o POBJ)
  LOCAL
    h WORD
  ENTRY
    empty3
    nlook += 1
    o := NIL
    IF cached = 1 ANDIF lastobj = objlast THEN
      IF lastres = NIL THEN
        IF lastlow <= low THEN
          trace(%30)
          RETURN
        FI
      ELSE
        IF low <= lastres THEN o := lastres FI
        trace(%30)
        RETURN
      FI
    FI
    IF objproc > objmod THEN
      o := objlast
      DO
        IF o < objproc THEN
          o := NIL
          EXIT
        FI
        ncompare += 1
        IF o^.kind <> ODIM ANDIF same(ident, o^.id, 0) = 1 ANDIF o^.kind <> OFIELD THEN EXIT FI
        o := DEC o
      OD
    FI
    IF o = NIL ANDIF low = objmod THEN
      o, h := hashfind(ident)
    FI
    lastres := o
    lastlow := low
    lastobj := objlast
    cached := 1
    trace(%31)
  END find

GLOBAL

  ! The object of the current identifier, NIL when it is not declared. !
  lookup PROCEDURE RETURNS (o POBJ)
  ENTRY
    o := find(objmod)
  END lookup

  ! A new object for the current identifier; err 99: declared already, else %FF. !
  declare PROCEDURE RETURNS (o POBJ, err BYTE)
  ENTRY
    empty3
    o := find(objproc)
    IF o <> NIL THEN
      err := 99
    ELSE
      err := 255
      IF objproc = objmod THEN
        o := newobj(ident, 0)
      ELSE
        o := newobj(ident, 1)
      FI
      lastres := o
      lastobj := objlast
    FI
  END declare

  ! Prints the numbers of the searches and the use of hashtab (-s). !
  hashstat PROCEDURE (lu BYTE)
  LOCAL
    wid BYTE
    i WORD
    stop WORD
  ENTRY
    wid := numwid
    numwid := 7
    puttext(lu, #txstat1[0])
    puttext(lu, #txstat2[0])
    putdec(lu, PB nlook)
    putdec(lu, PB nhash)
    putdec(lu, PB nsyms)
    putdec(lu, PB ncoll)
    putdec(lu, PB ncompare)
    puttext(lu, #txhash[0])
    i := 0
    DO
      IF i >= %0400 THEN EXIT FI
      stop := i + %40
      IF stop > %0400 THEN stop := %0400 + 1 FI
      putdec(lu, PB i)
      putchr(lu, %20)
      DO
        IF i >= stop THEN EXIT FI
        IF hashtab[i] = %FFFF THEN
          putchr(lu, %2E)
        ELSE
          putchr(lu, %2A)
        FI
        i += 1
      OD
      putchr(lu, %0D)
    OD
    numwid := wid
  END hashstat

END hashlook

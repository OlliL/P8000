! P.mainu.p: /usr/bin/plzsys 0x59a2..0x6372 (PLZ/SYS), its data 0x760c..0x7818: the main program: the options, the
  files, the end !

mainu MODULE

CONSTANT
  U80 := 0
  U8000S := 1
  U8000NS := 2

TYPE
  PB ^BYTE
  LINE ARRAY [137 BYTE]
  PLINE ^LINE

EXTERNAL
  finish PROCEDURE
  empty1 PROCEDURE
  empty2 PROCEDURE
  empty3 PROCEDURE
  copy PROCEDURE (PB PB WORD)
  quit PROCEDURE
  hashstat PROCEDURE (BYTE)
  numtext PROCEDURE (WORD PB BYTE BYTE) RETURNS (PB BYTE)
  chkio PROCEDURE (BYTE)
  opentmp PROCEDURE (PB)
  deltmp PROCEDURE
  put PROCEDURE (BYTE PB WORD)
  nextch PROCEDURE
  inittypes PROCEDURE
  pctfull PROCEDURE RETURNS (BYTE)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  PUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  OPEN PROCEDURE (BYTE PB BYTE) RETURNS (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  DELETE PROCEDURE (BYTE PB) RETURNS (BYTE)
  CLOSE PROCEDURE (BYTE) RETURNS (BYTE)
  TRUNC PROCEDURE (BYTE) RETURNS (BYTE)
  Exit PROCEDURE (WORD)
  compmod PROCEDURE
  nerrors WORD
  nwarnings WORD
  target PB
  targetlen WORD
  machine BYTE
  evenalign BYTE
  bytelow BYTE
  noext BYTE
  debug BYTE
  debugcon BYTE
  tracing BYTE
  dumping BYTE
  lumsg BYTE
  lusrc BYTE
  lulst BYTE
  luz BYTE
  luerr BYTE
  line PLINE
  linetarg PB
  linename PB
  linelen WORD
  erropt BYTE
  codebuf ARRAY [1000 BYTE]
  lutrace BYTE
  versionp PB
  datasize WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.mainu.p%T1.1 11/05/81 10:42:40 - 87wega3.2c.%00'
  listopt BYTE  ! -l !
  verbose BYTE  ! -v !

GLOBAL
  iorc BYTE
  iocnt WORD

INTERNAL
  errname ARRAY [64 BYTE]

GLOBAL
  codesize WORD

INTERNAL
  statopt BYTE  ! -s !
  argptr PB
  pnam1 PB := #codebuf[0]
  zname PB := #codebuf[0]  ! the name of the Z code file: -o, else the source with .z !
  pnam2 PB := #codebuf[0]
  srcname PB := #codebuf[0]
  nameend PB  ! the p of .p at the end of the name !
  txend ARRAY [114 BYTE] := [%65 %6E %64 %20 %6F %66 %20 %63 %6F %6D %70 %69 %6C %61 %74 %69 %6F %6E %3A %20 %20 %20
      %30 %20 %65 %72 %72 %6F %72 %28 %73 %29 %20 %20 %20 %20 %20 %20 %30 %20 %77 %61 %72 %6E %69 %6E %67 %28 %73 %29
      %0D %20 %20 %20 %20 %30 %20 %64 %61 %74 %61 %20 %62 %79 %74 %65 %73 %20 %20 %20 %20 %20 %20 %30 %20 %7A %2D %63
      %6F %64 %65 %20 %62 %79 %74 %65 %73 %20 %20 %20 %20 %73 %79 %6D %62 %6F %6C %20 %74 %61 %62 %6C %65 %20 %20 %30
      %25 %20 %66 %75 %6C %6C %0D 0]
  txdata PB := #txend[%33]  ! the places of the numbers in txend !
  txcode PB := #txend[%45]
  txnerr PB := #txend[%13]
  txnwarn PB := #txend[%23]
  txfull PB := #txend[%67]
  txoption ARRAY [* BYTE] := 'plzsys: illegal option: '
  txnofile ARRAY [* BYTE] := 'plzsys: file not found: '
  txnoname ARRAY [* BYTE] := 'plzsys: no file name%R'
  txabort ARRAY [* BYTE] := 'plzsys: abort%R'
  txu8000 ARRAY [* BYTE] := 'U8000'
  txsm4 ARRAY [* BYTE] := '-SM-4'
  txnull ARRAY [* BYTE] := '/dev/null '
  crbyte BYTE := %0D

INTERNAL

  ! Closes the files; deletes the temporary file and, without errors, the error file; with errors the Z code file is
    emptied. !
  closeall PROCEDURE
  ENTRY
    iorc := CLOSE(lusrc)
    iorc := CLOSE(lulst)
    IF nerrors <> 0 ANDIF dumping = 0 ANDIF tracing = 0 THEN
      iorc := SEEK(luz, 0, 0, 0)
      iorc := TRUNC(luz)
    FI
    iorc := CLOSE(luz)
    deltmp
    IF tracing = 1 THEN iorc := CLOSE(lutrace) FI
    IF erropt = 1 THEN
      IF nerrors + nwarnings > 0 THEN
        iorc := CLOSE(luerr)
      ELSE
        iorc := DELETE(luerr, #errname[0])
        iorc := CLOSE(luerr)
      FI
    FI
    empty2
  END closeall

GLOBAL

  ! Ends the compilation with a message. !
  giveup PROCEDURE
  LOCAL
    rc BYTE
    n WORD
  ENTRY
    nerrors += 1
    closeall
    n, rc := PUTSEQ(lumsg, #txabort[0], %0E)
    quit
  END giveup

INTERNAL

  upper PROCEDURE (c BYTE) RETURNS (r BYTE)
  ENTRY
    IF c >= %61 ANDIF c <= %7A THEN
      r := c + %E0
    ELSE
      r := c
    FI
  END upper

  ! The number of equal characters (p without regard to case), at most n. !
  match PROCEDURE (p PB, q PB, n BYTE) RETURNS (i BYTE)
  ENTRY
    i := 0
    DO
      IF i >= n ORIF upper(p^) <> q^ THEN EXIT FI
      p := INC p
      q := INC q
      i += 1
    OD
  END match

  ! -o: the name of the Z code file. !
  outoption PROCEDURE RETURNS (ok BYTE)
  ENTRY
    ok := 1
    zname := argptr
    DO
      IF argptr^
      CASE %20 9 %0D THEN
        EXIT
      FI
      argptr := INC argptr
    OD
    argptr := DEC argptr
  END outoption

  ! The name of the error file is kept for its deletion. !
  keepname PROCEDURE (p PB)
  LOCAL
    q PB
  ENTRY
    q := #errname[0]
    DO
      q^ := p^
      IF q^
      CASE %20 9 %0D THEN
        EXIT
      FI
      p := INC p
      q := INC q
    OD
  END keepname

  ! -t: the target machine: U80, U8000S, U8000NS, or a word that ends in -SM-4 (as U8000NS with the byte at the lower
    address). !
  targetopt PROCEDURE RETURNS (ok BYTE)
  LOCAL
    n BYTE
  ENTRY
    ok := 1
    target := argptr
    n := match(target, #txu8000[0], 5)
    IF n = 3 THEN
      machine := U80
      evenalign := 1
      argptr := INC INC argptr
      bytelow := 1
      targetlen := subptr(INC argptr, target)
      noext := %FF
    ELSE
      IF n = 5 THEN
        argptr := INC INC INC INC INC argptr
        IF argptr^ AND %DF
        CASE %53 THEN
          machine := U8000S
          evenalign := 2
          bytelow := 0
          noext := 0
          targetlen := subptr(INC argptr, target)
          RETURN
        CASE %4E THEN
          argptr := INC argptr
          IF argptr^ AND %DF = %53 THEN
            machine := U8000NS
            evenalign := 2
            bytelow := 0
            noext := 0
            targetlen := subptr(INC argptr, target)
            RETURN
          FI
        FI
      FI
      n := match(target, #txsm4[0], 5)
      IF n = 5 THEN
        argptr := INC INC INC INC argptr
        machine := U8000NS
        evenalign := 2
        bytelow := 1
        noext := 0
        targetlen := subptr(INC argptr, target)
      ELSE
        ok := 0
      FI
    FI
  END targetopt

  ! The name of the source (.p or .P is added) and its opening. !
  source PROCEDURE
  LOCAL
    p PB
    n WORD
    c BYTE
    addp BYTE
  ENTRY
    empty3
    DO
      IF argptr^
      CASE %0D %3B THEN
        put(lumsg, #txnoname[0], %15)
        giveup
      CASE %20 9 THEN
        argptr := INC argptr
      ELSE
        EXIT
      FI
    OD
    p := #codebuf[0]
    n := 0
    c := argptr^
    DO
      IF argptr^
      CASE %20 %0D 9 %3B THEN
        EXIT
      FI
      p^ := argptr^
      p := INC p
      argptr := INC argptr
      n += 1
    OD
    argptr := DEC argptr
    p^ := %0D
    n += 1
    p := DEC p
    addp := 1
    IF p^
    CASE %50 %70 THEN
      p := DEC p
      IF p^ = %2E THEN addp := 0 FI
      p := INC p
    FI
    IF addp = 1 THEN
      p := INC p
      p^ := %2E
      p := INC p
      p^ := c AND %20 OR %50
      p := INC p
      p^ := %0D
      p := DEC p
      n += 2
    FI
    nameend := p
    empty1
    iorc := OPEN(lusrc, #codebuf[0], 0)
    IF iorc = %C7 THEN
      put(lumsg, #txnofile[0], %18)
      put(lumsg, #codebuf[0], n)
      giveup
    FI
    chkio(lusrc)
  END source

  ! Opens the listing, the Z code file, the error file, the temporary file: the name of the source with l, z, e in
    place of p. !
  openfiles PROCEDURE
  LOCAL
    p PB
  ENTRY
    p := nameend
    p^ -= %50 - %4C
    empty1
    IF listopt = 1 THEN
      iorc := OPEN(lulst, srcname, 1)
    ELSE
      iorc := OPEN(lulst, #txnull[0], 1)
    FI
    chkio(lulst)
    p^ += %5A - %4C
    empty1
    iorc := OPEN(luz, zname, 1)
    chkio(luz)
    IF erropt = 1 THEN
      p^ += %45 - %5A
      empty1
      iorc := OPEN(luerr, srcname, 1)
      keepname(srcname)
      chkio(luerr)
    FI
    IF tracing = 1 THEN
      p^ := %58
      lutrace := 9
      empty1
      iorc := OPEN(lutrace, srcname, 1)
      chkio(lutrace)
    FI
    srcname^ := %3B
    opentmp(srcname)
  END openfiles

  ! The command line up to the name of the source. !
  options PROCEDURE
  LOCAL
    u1 BYTE
    skip BYTE
    c BYTE
    ok PB
    p WORD
  ENTRY
    empty3
    verbose := 0
    statopt := 0
    tracing := 0
    erropt := 0
    verbose := 0
    listopt := 0
    c := 1
    DO
      IF argptr^
      CASE %0D %3B THEN
        openfiles
        RETURN
      CASE %20 9 THEN
      ELSE
        ok := argptr
        IF argptr^ <> %2D THEN
          source
        ELSE
          argptr := INC argptr
          skip := argptr^ AND %DF
          IF skip
          CASE %4F %54 THEN
            argptr := INC argptr
            IF argptr^
            CASE %20 9 THEN
              argptr := INC argptr
            ELSE
              EXIT
            FI
            DO
              IF argptr^
              CASE %20 9 THEN
                argptr := INC argptr
              ELSE
                EXIT
              FI
            OD
            IF skip
            CASE %54 THEN
              c := targetopt
            CASE %4F THEN
              c := outoption
            FI
            IF c = 0 THEN EXIT FI
          CASE %4C THEN
            listopt := 1
          CASE %45 THEN
            erropt := 1
          CASE %56 THEN
            verbose := 1
          CASE %58 THEN
            tracing := 1
          CASE %53 THEN
            statopt := 1
          CASE %4E THEN
            argptr := INC argptr
            IF argptr^ AND %DF
            CASE %43 THEN
              debugcon := 0
            CASE %44 THEN
              debugcon := 0
              debug := 0
            ELSE
              argptr := DEC argptr
              EXIT
            FI
          ELSE
            EXIT
          FI
        FI
      FI
      argptr := INC argptr
    OD
    put(lumsg, #txoption[0], %18)
    p := subptr(INC argptr, ok)
    put(lumsg, ok, p)
    put(lumsg, #crbyte, 1)
    giveup
  END options

GLOBAL

  ! The whole compilation, the last line with the numbers, the status. !
  compile PROCEDURE (args PB)
  LOCAL
    p PB
    n BYTE
  ENTRY
    empty3
    empty1
    argptr := args
    options
    IF verbose = 1 THEN
      copy(versionp, linename, 4)
      copy(target, linetarg, targetlen)
      put(lumsg, PB line, linelen)
    FI
    IF erropt = 1 THEN put(luerr, PB line, linelen) FI
    nextch
    inittypes
    compmod
    IF nerrors = 0 ORIF dumping = 1 ORIF tracing = 1 THEN
      finish
      p, n := numtext(datasize, txdata, %0A, 5)
      p, n := numtext(codesize, txcode, %0A, 5)
    FI
    p, n := numtext(nerrors, txnerr, %0A, 4)
    p, n := numtext(nwarnings, txnwarn, %0A, 4)
    p, n := numtext(WORD pctfull, txfull, %0A, 3)
    IF verbose = 1 THEN
      put(lumsg, #txend[0], %71)
      put(lulst, #txend[0], %71)
    FI
    IF erropt = 1 ANDIF nerrors + nwarnings > 0 THEN put(luerr, #txend[0], %71) FI
    IF statopt = 1 THEN
      hashstat(lulst)
      hashstat(lumsg)
    FI
    closeall
    IF nerrors <> 0 THEN
      Exit(1)
    ELSE
      Exit(0)
    FI
  END compile

END mainu

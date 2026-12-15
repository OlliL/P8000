! OpenFiles.p: /usr/bin/plzcg 0x29ce..0x2d04 (PLZ/SYS), its data 0x60f0..0x618c: the command line: options and file
  names !

openfiles MODULE

TYPE
  PB ^BYTE

EXTERNAL
  fatal PROCEDURE (BYTE)
  files ARRAY [9 PB]
  optlist BYTE
  opttree BYTE
  optshare BYTE
  optverb BYTE
  optdebug BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]OpenFiles.p%T1.1 11/05/81 11:56:39 - 87wega3.2c.%00'
  y6124 ARRAY [2 BYTE]

GLOBAL
  cmdptr PB

INTERNAL
  casebit BYTE := ' '  ! ' ': the extension in small letters !

GLOBAL
  nameptr PB  ! the next place in namebuf !
  extz ARRAY [* BYTE] := '.Z%00'
  nameout ARRAY [* BYTE] := 't.out%00'
  noext BYTE
  extl ARRAY [* BYTE] := '.L%00'
  extd ARRAY [* BYTE] := '.D%00'

INTERNAL

  isend PROCEDURE (c BYTE) RETURNS (yes BYTE)
  ENTRY
    IF c
    CASE ';' %0D ' ' THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isend

  isblank PROCEDURE (c BYTE) RETURNS (yes BYTE)
  ENTRY
    IF c
    CASE ' ' 9 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isblank

GLOBAL

  ! Up to a blank or the end, a blank behind it. !
  copyname PROCEDURE (src PB, dst PB) RETURNS (last PB, next PB)
  LOCAL
    c BYTE
  ENTRY
    DO
      c := src^
      IF isblank(c) = 1 ORIF isend(c) = 1 THEN EXIT FI
      dst^ := c
      src := INC src
      dst := INC dst
    OD
    dst^ := %20
    next := INC dst
    last := DEC src
  END copyname

  skipblanks PROCEDURE
  ENTRY
    DO
      IF isblank(cmdptr^) <> 1 THEN EXIT FI
      cmdptr := INC cmdptr
    OD
  END skipblanks

INTERNAL

  getname PROCEDURE (lu BYTE)
  ENTRY
    skipblanks
    files[lu] := nameptr
    cmdptr, nameptr := copyname(cmdptr, nameptr)
  END getname

GLOBAL

  ! 1: the name ends with .z or .Z. !
  hasz PROCEDURE (name PB) RETURNS (yes BYTE)
  LOCAL
    p PB
  ENTRY
    yes := 0
    p := name
    DO
      IF p^ = %20 THEN EXIT FI
      p := INC p
    OD
    p := DEC p
    IF p^ OR %20 = %7A THEN
      p := DEC p
      IF p^ = %2E THEN yes := 1 FI
    FI
  END hasz

  ! The extension .z replaced by ext, or ext added; behind a Z in capital letters. !
  setext PROCEDURE (name PB, ext PB)
  LOCAL
    p PB
    ep PB
    c BYTE
  ENTRY
    p := name
    DO
      IF p^ = %20 THEN EXIT FI
      p := INC p
    OD
    ep := p
    p := DEC p
    IF p^ = %5A THEN casebit := 0 FI
    IF p^ OR %20 = %7A THEN
      p := DEC p
      IF p^ = %2E THEN
        nameptr := p
      ELSE
        nameptr := ep
      FI
    ELSE
      nameptr := ep
    FI
    DO
      IF ext^ = 0 THEN EXIT FI
      c := ext^
      IF c <> '.' THEN c := c OR casebit FI
      nameptr^ := c
      nameptr := INC nameptr
      ext := INC ext
    OD
    nameptr^ := %20
    nameptr := INC nameptr
  END setext

  ! -o file, -l, -t, -s, -v, -d; a word without - is the Z code file. !
  options PROCEDURE
  ENTRY
    DO
      IF cmdptr^
      CASE %0D %3B THEN
        EXIT
      CASE %20 9 THEN
      CASE %2D THEN
        cmdptr := INC cmdptr
        IF cmdptr^
        CASE %6F %4F THEN
          cmdptr := INC cmdptr
          getname(5)
        CASE %6C %4C THEN
          optlist := 1
        CASE %74 %54 THEN
          opttree := 1
        CASE %73 %53 THEN
          optshare := 1
        CASE %76 %56 THEN
          optverb := 1
        CASE %64 %44 THEN
          optdebug := 1
        ELSE
          fatal(3)
        FI
      ELSE
        getname(4)
      FI
      cmdptr := INC cmdptr
    OD
  END options

END openfiles

! Driver.p: /usr/bin/plzsys 0x7a00..0x7abe (PLZ/SYS), its data 0x7f7e..0x8014: the arguments of the command line
  joined to one line !

driver MODULE

TYPE
  PB ^BYTE
  WA ARRAY [128 WORD]
  PWA ^WA

EXTERNAL
  start PROCEDURE (PB)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Driver.p%T1.1 11/05/81 10:36:15 - 87wega3.2c.%00'
  argline ARRAY [101 BYTE]

GLOBAL

  ! The arguments with blanks between them, %0D at the end; the name of the program is left out. !
  pmain PROCEDURE (argc WORD, argv PWA)
  LOCAL
    i WORD
    p PB
    n BYTE
    n1 BYTE
    u1 ARRAY [4 BYTE]
  ENTRY
    i := 0
    n := 0
    n1 := 0
    lab1: DO
      IF i = 1 THEN n1 := n FI
      IF i >= argc THEN EXIT FI
      p := PB argv^[i]
      IF i >= 1 THEN
        argline[n] := %20
        n += 1
      FI
      DO
        IF p^ = 0 THEN EXIT FI
        IF n >= %64 THEN EXIT FROM lab1 FI
        argline[n] := p^
        n += 1
        p := INC p
      OD
      i += 1
    OD
    argline[n] := %0D
    start(#argline[n1])
  END pmain

END driver

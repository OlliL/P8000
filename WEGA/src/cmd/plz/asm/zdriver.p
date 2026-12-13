! zdriver.p: /bin/as 0x0f6a..0x1028 (PLZ/SYS), pmain: the arguments joined into one line (blanks between them, CR
  at the end, at most 100 characters), handed to asmain without the name of the program. !

zdriver MODULE

CONSTANT
  CR := %0D

TYPE
  ARGV ARRAY [100 ^BYTE]

EXTERNAL
  asmain PROCEDURE (^BYTE)

INTERNAL
  cmdline ARRAY [101 BYTE]

GLOBAL

  ! The main program (called by smain.s): the arguments joined by blanks into one command line ended by CR (100
    characters at most), asmain with the part behind the program name. !
  pmain PROCEDURE (argc WORD, argv ^ARGV)
  LOCAL
    i WORD
    p ^BYTE
    n s BYTE
    x y WORD
  ENTRY
    i := 0
    n := 0
    s := 0
    loop: DO
      IF i = 1 THEN s := n FI
      IF i >= argc THEN EXIT FI
      p := argv^[i]
      IF i >= 1 THEN
        cmdline[n] := ' '
        n += 1
      FI
      DO
        IF p^ = 0 THEN EXIT FI
        IF n >= 100 THEN EXIT FROM loop FI
        cmdline[n] := p^
        n += 1
        p := INC p
      OD
      i += 1
    OD
    cmdline[n] := CR
    asmain(#cmdline[s])
  END pmain
END zdriver

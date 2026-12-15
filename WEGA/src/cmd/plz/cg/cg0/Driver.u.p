! Driver.u.p: /usr/bin/plzcg 0x038c..0x044a (PLZ/SYS), its data 0x02ea..0x0382: the command line as one text with
  blanks and %0D at its end !

driver_u MODULE

TYPE
  PB ^BYTE
  WA ARRAY [128 WORD]
  PWA ^WA

EXTERNAL
  cgmain PROCEDURE (PB)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Driver.u.p%T1.1 11/05/81 11:40:10 - 87wega3.2c.%00'
  cmdline ARRAY [101 BYTE]

GLOBAL

  pmain PROCEDURE (argv PWA, argc WORD)
  LOCAL
    k WORD
    p PB
    n BYTE
    start BYTE
    u1 ARRAY [4 BYTE]
  ENTRY
    k := 0
    n := 0
    start := 0
    lab1: DO
      IF k = 1 THEN start := n FI
      IF k >= argc THEN EXIT FI
      p := PB argv^[k]
      IF k >= 1 THEN
        cmdline[n] := %20
        n += 1
      FI
      DO
        IF p^ = 0 THEN EXIT FI
        IF n >= %64 THEN EXIT FROM lab1 FI
        cmdline[n] := p^
        n += 1
        p := INC p
      OD
      k += 1
    OD
    cmdline[n] := %0D
    cgmain(#cmdline[start])
  END pmain

END driver_u

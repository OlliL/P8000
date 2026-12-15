! Update.p: /usr/lib/plzcg3 0x7e44..0x80bc (PLZ/SYS), its data 0x7400..0x743c. !

update MODULE

TYPE
  PB ^BYTE
  PLNK ^LNK
  LNK RECORD [pos WORD next PLNK]
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PPTAB ^PTAB

EXTERNAL
  p069E PROCEDURE (BYTE PB WORD)
  p0704 PROCEDURE (BYTE PB WORD)
  p0818 PROCEDURE (BYTE WORD WORD SHORT_INTEGER)
  p13F6 PROCEDURE (BYTE)
  x03B2 BYTE
  x03D4 WORD
  x03D6 WORD
  x03D8 PLTAB
  x03DA PLNK
  x0EBA PPTAB
  x0EBC BYTE
  x73FC PLTAB
  x73FE BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Update.p%T1.1 11/05/81 12:44:55 - 87wega3.2c.%00'
  x7431 ARRAY [4 BYTE]
  x7435 BYTE
  x7436 BYTE
  x7437 ARRAY [3 BYTE]
  x743A BYTE
  x743B BYTE

GLOBAL

  p7E44 PROCEDURE
  ENTRY
    x73FC := x03D8
    x73FE := 0
  END p7E44

  p7E6A PROCEDURE
  LOCAL
    v1 PLNK
    v2 WORD
    v3 WORD
  ENTRY
    v1 := x03DA
    DO
      IF v1 = NIL THEN EXIT FI
      p0818(5, 0, v1^.pos, 0)
      p0704(5, #x7431[0], 6)
      v2 := WORD x7435 * %0100 + WORD x7436
      IF WORD x0EBC < v2 ORIF v2 = 0 THEN p13F6(%BE) FI
      v3 := x0EBA^[v2 - 1].adr
      x7436 := BYTE v3
      x7435 := BYTE (v3 / %0100)
      p0818(5, 0, v1^.pos, 0)
      p069E(5, #x7431[0], 6)
      v1 := v1^.next
    OD
  END p7E6A

  p7F38 PROCEDURE
  LOCAL
    v1 PLTAB
  ENTRY
    v1 := x03D8
    DO
      IF v1 = NIL THEN EXIT FI
      p0818(5, 0, v1^.pos, 0)
      p069E(5, PB #v1^.tab[0], 4 * WORD v1^.n)
      v1 := v1^.next
    OD
  END p7F38

  p7FAA PROCEDURE (a1 WORD, a2 WORD) RETURNS (r PB)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    p0818(5, 0, x03D4, 0)
    p0704(5, #x7437[0], 5)
    x743B := BYTE a2
    x743A := BYTE (a2 / %0100)
    p0818(5, 0, x03D4, 0)
    p069E(5, #x7437[0], 5)
    r := PB a2
    p0818(5, 0, x03D6, 0)
    p0704(5, #x7437[0], 5)
    x743B := BYTE a1
    x743A := BYTE (a1 / %0100)
    p0818(5, 0, x03D6, 0)
    p069E(5, #x7437[0], 5)
    IF x03B2 = 1 THEN
      p0818(5, 0, 4, 0)
    ELSE
      p0818(5, 0, 2, 0)
    FI
    v1b := BYTE (a2 + a1)
    v1 := BYTE ((a2 + a1) / %0100)
    p069E(5, #v1, 2)
  END p7FAA

END update

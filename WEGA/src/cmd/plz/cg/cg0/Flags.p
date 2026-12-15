! Flags.p: /usr/bin/plzcg 0x044a..0x053c (PLZ/SYS), its data 0x0382..0x04ea. !

flags MODULE

TYPE
  PB ^BYTE
  PLNK ^LNK
  LNK RECORD [pos WORD next PLNK]
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Flags.p%T1.1 11/05/81 11:40:27 - 87wega3.2c.%00'

GLOBAL
  x03B2 BYTE
  x03B3 BYTE
  x03B4 BYTE
  x03B5 BYTE
  x03B6 BYTE

INTERNAL
  x03B7 BYTE

GLOBAL
  x03B8 WORD
  x03BA WORD
  x03BC WORD
  x03BE WORD
  x03C0 WORD

INTERNAL
  x03C2 BYTE
  x03C3 BYTE
  x03C4 BYTE
  x03C5 BYTE

GLOBAL
  x03C6 WORD
  x03C8 BYTE
  x03CA PB
  x03CC BYTE
  x03CD BYTE
  x03CE BYTE
  x03CF BYTE
  x03D0 BYTE
  x03D1 BYTE
  x03D2 BYTE
  x03D4 WORD
  x03D6 WORD
  x03D8 PLTAB
  x03DA PLNK
  x03DC ARRAY [256 BYTE]
  x04DC BYTE

GLOBAL

  p044A PROCEDURE (a1 BYTE)
  ENTRY
    x03B2 := a1
    IF x03B2 = 1 THEN
      x03B3 := 7
      x03B4 := 3
      x03B6 := 4
      x03B7 := 2
      x03B8 := 8
      x03BA := %0304
      x03BC := %0306
      x03BE := %030C
      x03C0 := %030E
      x03C2 := %0C
      x03C3 := %0D
      x03C4 := %0E
      x03C5 := %0F
    ELSE
      x03B3 := 3
      x03B4 := 3
      x03B6 := 2
      x03B7 := 2
      x03B8 := 4
      x03BA := %030A
      x03BC := %030A
      x03BE := %030E
      x03C0 := %030E
      x03C2 := %0E
      x03C3 := %0E
      x03C4 := %0F
      x03C5 := %0F
    FI
    x03D1 := 0
    IF 2
    CASE 2 THEN
      x03B5 := 3
    CASE 4 THEN
      x03B5 := 7
    FI
  END p044A

END flags

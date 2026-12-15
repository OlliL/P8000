! ProcessPET.p: /usr/bin/plzcg 0x3490..0x3534 (PLZ/SYS), its data 0x625a..0x6290. !

processpet MODULE

TYPE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PPTAB ^PTAB

EXTERNAL
  p095C PROCEDURE RETURNS (BYTE)
  p09AE PROCEDURE RETURNS (WORD)
  p11CE PROCEDURE (WORD BYTE) RETURNS (PPTAB)
  x03C6 WORD
  x0EBA PPTAB
  x0EBC BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcessPET.p%T1.1 11/05/81 11:58:20 - 87wega3.2c.%00'

GLOBAL

  procpet PROCEDURE
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    IF x03C6 = 0 THEN
      x0EBA := NIL
      x0EBC := 0
    ELSE
      v1 := p095C
      x0EBC := p095C
      v1 := p095C
      x0EBA := p11CE(WORD x0EBC * 4, 7)
      v1b := 0
      DO
        IF v1b >= x0EBC THEN EXIT FI
        x0EBA^[v1b].val := p09AE
        x0EBA^[v1b].adr := %FFFF
        v1b += 1
      OD
    FI
  END procpet

END processpet

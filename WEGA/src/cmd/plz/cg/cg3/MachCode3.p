! MachCode3.p: /usr/lib/plzcg3 0x6692..0x67ec (PLZ/SYS), its data 0x6ea0..0x70c6: the codes of the instructions !

machcode3 MODULE

CONSTANT
  SNONE := 0
  SBYTE := 1
  SWORD := 3
  SLONG := 7
  SQUAD := %0F
  RWORD := %21
  RNREP := %41

TYPE
  PB ^BYTE
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  OPCT RECORD [form BYTE b WORD w WORD l WORD]

EXTERNAL
  putob PROCEDURE (BYTE)
  putow PROCEDURE (WORD)
  badform PROCEDURE (PB)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  words ARRAY [21 WORD]
  nwords WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MachCode3.p%T1.1 11/05/81 12:43:27 - 87wega3.2c.%00'
  ! by the instruction: the form (fmt1, fmt2, fmt3) and the code for byte, word and long (%FFFF: none) !
  opcodes ARRAY [53 OPCT] := [[1 0 %0100 %1600] [1 %0600 %0700 %FFFF] [5 %2600 %2700 %FFFF] [6 %FFFF %1F00 %FFFF] [2
      %0C08 %0D08 %FFFF] [2 %0C00 %0D00 %FFFF] [1 %0A00 %0B00 %1000] [%18 %0C01 %0D01 %FFFF] [3 %2A00 %2B00 %FFFF] [1
      %FFFF %1B00 %1A00] [%17 %B100 %B10A %B107] [3 %2800 %2900 %FFFF] [7 %FFFF %1E00 %FFFF] [8 %FFFF %E000 %FFFF]
      [%0C %2000 %2100 %1400] [%12 %FFFF %7600 %FFFF] [%0F %C000 %FFFF ...] [%10 %2000 %2100 %1400] [%11 %FFFF %BD00
      %FFFF] [%13 %FFFF %1C01 %FFFF] [1 %FFFF %1900 %1800] [2 %0C02 %0D02 %FFFF] [%15 %FFFF %8D07 %FFFF] [1 %0400
      %0500 %FFFF] [%0B %FFFF %1700 %1500] [%0A %FFFF %1300 %1100] [%16 %FFFF %0D09 %FFFF] [9 %FFFF %9E00 %FFFF] [4
      %B209 %B309 %B30D] [4 %B201 %B301 %B305] [4 %B209 %B309 %B30D] [4 %B201 %B301 %B305] [%0D %2E00 %2F00 %1D00]
      [%0E %0C05 %0D05 %FFFF] [%14 %FFFF %1C09 %FFFF] [1 %0200 %0300 %1200] [2 %0C04 %0D04 %1C08] [1 %0800 %0900
      %FFFF] [%19 %BA04 %BB04 %FFFF] [0 %FFFF ...] [0 %FFFF ...] [0 %FFFF ...] [%1A %F000 %F080 %FFFF] [%1B %BA01
      %BB01 %FFFF] [%1C %BA06 %BB06 %FFFF] [0 %3000 %3100 %3500] [0 %7000 %7100 %7500] [0 %3200 %3300 %3700] [0 %7200
      %7300 %7700] [0 %FFFF %3400 %FFFF] [0 %FFFF %7400 %FFFF] [%1D %FFFF %1C09 %FFFF] [%13 %FFFF %1C01 %FFFF]]
  ! by the mode of an operand: the two upper bits of the code, %FFFF: not allowed !
  modebits ARRAY [14 WORD] := [%FFFF 0 %8000 0 %4000 %4000 %FFFF %FFFF %FFFF %FFFF %FFFF 0 0 %4000]
  tgetbin ARRAY [* BYTE] := 'GetBin: QuadSize encountered%00%00'

GLOBAL

  getbin PROCEDURE (size BYTE, op BYTE) RETURNS (form BYTE, code WORD)
  ENTRY
    IF size = SNONE THEN size := SWORD FI
    form := opcodes[op].form
    IF size
    CASE SBYTE THEN
      code := opcodes[op].b
    CASE SWORD THEN
      code := opcodes[op].w
    CASE SLONG THEN
      code := opcodes[op].l
    CASE SQUAD THEN
      badform(#tgetbin[0])
    FI
  END getbin

  modeof PROCEDURE (o PREGO, text PB) RETURNS (r WORD)
  ENTRY
    r := modebits[opkind(PADRO o)]
    IF r = %FFFF THEN badform(text) FI
  END modeof

  flushwords PROCEDURE
  LOCAL
    k WORD
  ENTRY
    IF nwords > 0 THEN
      IF nwords > 1 THEN
        putob(RNREP)
        putob(BYTE nwords)
      FI
      putob(RWORD)
      k := 0
      DO
        IF k = nwords THEN EXIT FI
        putow(words[k])
        k += 1
      OD
      nwords := 0
    FI
  END flushwords

END machcode3

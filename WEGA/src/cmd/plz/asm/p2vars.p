! p2vars.p: /lib/as2 and /lib/asz2 (data only) (PLZ/SYS), module p2vars of the overlay of pass 2 (u8as: e.p2vars),
  with its data 0x5a16..0x5b8c: the global data of pass 2 !

p2vars MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC

GLOBAL
  objbuffer ARRAY [128 BYTE]
  currentsection BYTE := 1
  currentarea BYTE := 1
  secwarn WORD
  objcount WORD
  errorbuffer ARRAY [20 BYTE]
  errpcbuffer ARRAY [20 WORD]
  errcount BYTE
  instrerrflg BYTE
  errflg BYTE
  experr BYTE
  endseg BYTE
  endofile BYTE
  locntr WORD
  list ARRAY [4 BYTE] := [%FF 0 0 %4F]
  initcount BYTE
  initlimit BYTE
  x5ae6 WORD
  listcol BYTE
  x5ae9 BYTE
  newline BYTE := TRUE
  x5aeb BYTE
  stmtnum WORD := 1
  stmtcol BYTE := %13
  bitcount BYTE := %0F
  sequencecount BYTE := 1
  ttyflag BYTE
  listflag BYTE := TRUE
  bexflag BYTE
  onelineflag BYTE
  onelncount BYTE
  pageflag BYTE
  repflag BYTE
  lastline BYTE
  readiline BYTE
  offsetpart ARRAY [10 REC]
  operandtype ARRAY [6 BYTE]
END p2vars

! xopcode.p: /bin/as 0xa38c..0xa44a (PLZ/SYS), module xopcode of the overlay of pass 1 (u8as: e.xopcod (the end of the
  name guessed)): a data statement (datastmt) !

xopcode MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (BYTE)
  eolerror PROCEDURE (BYTE)
  advance PROCEDURE
  setlab PROCEDURE
  iputbyte PROCEDURE (BYTE)
  advpc PROCEDURE (WORD)
  outpc PROCEDURE
  iputopr PROCEDURE
  iputeols PROCEDURE
  initexpr PROCEDURE RETURNS (BYTE)
  slocation WORD
  lc WORD

GLOBAL
  ! A data line: BVAL, WVAL, LVAL (%CC %D6 %D7) and an expression, at the even address for words and longs. !
  datastmt PROCEDURE
  ENTRY
    iputeols
    IF slocation
    CASE %CC THEN
      outpc
      advpc(1)
      iputbyte(%1D)
    CASE %D6 THEN
      lc := alignpc(lc, %74)
      setlab
      outpc
      advpc(2)
      iputbyte(%1E)
    CASE %D7 THEN
      lc := alignpc(lc, %75)
      setlab
      outpc
      advpc(4)
      iputbyte(%1F)
    ELSE
      eolerror(%E5)
      RETURN
    FI
    advance
    IF initexpr <> 1 THEN error(%70) ELSE iputopr FI
  END datastmt
END xopcode

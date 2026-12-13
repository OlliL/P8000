! p2jpr.p: /lib/as2 and /lib/asz2 0x362c..0x3722 (PLZ/SYS), module p2jpr of the overlay of pass 2 (u8as: e.p2jpr.),
  with its data: the jump opcodes (transjprinst) !

p2jpr MODULE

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

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  getifilebyte PROCEDURE RETURNS (BYTE)
  getifileword PROCEDURE RETURNS (WORD)
  longtable ARRAY [4 BYTE]
  sectab ARRAY [15 SECT]
  shorttable ARRAY [4 BYTE]
  currentsection BYTE

GLOBAL
  transjprinst PROCEDURE RETURNS (r WORD)
  LOCAL
    p PSYM
    c BYTE
  ENTRY
    r := getifileword
    c := getifilebyte
    p := symaddr(r)
    IF p^.attr AND %80 <> 0 THEN
      p := symaddr(p^.vhi)
      sectab[currentsection].i += WORD (longtable[p^.grp] - shorttable[p^.grp])
      IF p^.attr = %DA THEN
        IF c = 1 THEN r := %B8 ELSE r := %B5 FI
      ELSE
        r := %27
      FI
    ELSE
      p := symaddr(p^.vhi)
      IF p^.attr = %DA THEN
        IF c = 1 THEN r := %BB ELSE r := %BA FI
      ELSE
        r := %29
      FI
    FI
  END transjprinst
END p2jpr

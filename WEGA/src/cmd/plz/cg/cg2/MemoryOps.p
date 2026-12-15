! MemoryOps.p: /usr/lib/plzcg2 0x87f6..0x88c0 (PLZ/SYS), its data 0x853e..0x8572: += and -= in the memory !

memoryops MODULE

CONSTANT
  IADD := 0
  MIMM := 1
  SBYTE := 1
  MREG := 2
  SWORD := 3
  IST := %20
  ZISS := %2F

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]

EXTERNAL
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dsize PROCEDURE (PDESC) RETURNS (BYTE)
  dval PROCEDURE (PDESC) RETURNS (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MemoryOps.p%T1.1 11/05/81 12:13:45 - 87wega3.2c.%00'

GLOBAL

  ! 1..16: INC, DEC. !
  isstep PROCEDURE (o PDESC) RETURNS (yes BYTE)
  LOCAL
    size BYTE
    v WORD
  ENTRY
    yes := 0
    IF dmode(o) = MIMM THEN
      size := dsize(o)
      IF size = SBYTE ORIF size = SWORD THEN
        v := dval(o)
        IF v > 0 ANDIF v < %11 THEN yes := 1 FI
      FI
    FI
  END isstep

  addmem PROCEDURE (op BYTE, o1 PDESC, o2 PDESC) RETURNS (done BYTE)
  ENTRY
    done := 0
    IF dmode(o2) = MREG ANDIF op <> ZISS THEN
      gen2(IADD, dsize(o2), o2, o1)
      gen2(IST, dsize(o2), o1, o2)
      done := 1
    FI
  END addmem

END memoryops

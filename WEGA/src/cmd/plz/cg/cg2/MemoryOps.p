! MemoryOps.p: /usr/lib/plzcg2 0x87f6..0x88c0 (PLZ/SYS), its data 0x853e..0x8572. !

memoryops MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]

EXTERNAL
  p2D52 PROCEDURE (BYTE BYTE PDESC PDESC)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B22 PROCEDURE (PDESC) RETURNS (BYTE)
  p5D42 PROCEDURE (PDESC) RETURNS (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MemoryOps.p%T1.1 11/05/81 12:13:45 - 87wega3.2c.%00'

GLOBAL

  p87F6 PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    r := 0
    IF p5AEE(a1) = 1 THEN
      v1 := p5B22(a1)
      IF v1 = 1 ORIF v1 = 3 THEN
        v2 := p5D42(a1)
        IF v2 > 0 ANDIF v2 < %11 THEN r := 1 FI
      FI
    FI
  END p87F6

  p8854 PROCEDURE (a1 BYTE, a2 PDESC, a3 PDESC) RETURNS (r BYTE)
  ENTRY
    r := 0
    IF p5AEE(a3) = 2 ANDIF a1 <> %2F THEN
      p2D52(0, p5B22(a3), a3, a2)
      p2D52(%20, p5B22(a3), a2, a3)
      r := 1
    FI
  END p8854

END memoryops

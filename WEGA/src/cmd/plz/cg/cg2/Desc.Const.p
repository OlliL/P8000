! Desc.Const.p: /usr/lib/plzcg2 0x59d2..0x5ab0 (PLZ/SYS), its data 0x660c..0x67c2. !

desc_const MODULE

TYPE
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]

EXTERNAL
  pE560 PROCEDURE (WORD) RETURNS (BYTE)
  x03B2 BYTE
  x03BA WORD
  x03BE WORD
  x03C0 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Desc.Const.p%T1.1 11/05/81 12:08:34 - 87wega3.2c.%00'
  d6642 DESC := [1 3 0 ...]

GLOBAL
  d6652 DESC := [1 8 0 ...]
  d6662 DESC := [0 2 0 ...]
  d6672 DESC := [0 2 3 0 ...]
  d6682 DESC := [1 8 0 ...]
  d6692 DESC := [0 2 0 ...]
  d66A2 DESC := [1 8 0 ...]
  d66B2 DESC := [0 1 0 0 0 0 0 1 0 ...]
  d66C2 DESC := [0 1 0 0 0 0 0 1 0 ...]
  d66D2 DESC := [0 1 0 0 0 0 0 1 1 0]
  d66E2 DESC := [0 1 0 0 0 0 0 1 2 0]
  d66F2 DESC := [0 1 0 0 0 0 0 1 3 0]
  d6702 DESC := [0 1 0 0 0 0 0 1 4 0]
  d6712 DESC := [0 1 0 0 0 0 0 1 6 0]
  d6722 DESC := [0 1 0 0 0 0 0 1 7 0]
  d6732 DESC := [0 1 0 0 0 0 0 1 8 0]
  d6742 DESC := [0 1 0 0 0 0 0 1 %0F 0]
  d6752 DESC := [0 %0C 0 0 0 0 0 1 6 0]
  d6762 DESC := [0 %0C 0 0 0 0 0 1 %0E 0]
  d6772 DESC := [0 %0C 0 0 0 0 0 1 8 0]
  d6782 DESC := [0 %0C 0 0 0 0 0 1 7 0]
  d6792 DESC := [0 %0C 0 0 0 0 0 1 5 0]
  d67A2 DESC := [0 %0C 0 0 0 0 0 1 0 ...]
  d67B2 DESC := [0 9 0 0 0 0 0 5 0 ...]

GLOBAL

  p59D2 PROCEDURE
  ENTRY
    IF x03B2 = 1 THEN
      d6642.w6 := x03BE
      d6642.b2 := pE560(x03BE)
      d6652.w6 := x03BA
      d6652.b2 := pE560(x03BA)
      d6682.w6 := x03BE
      d6682.b2 := pE560(x03BE)
      d6692.w8 := x03BE
      d6692.b2 := pE560(x03BE)
      d6672.w8 := x03C0
      d66A2.w6 := x03BE
    ELSE
      d6642.w6 := x03BE
      d6642.b2 := pE560(x03BE)
      d6652.w6 := x03BA
      d6652.b2 := pE560(x03BA)
      d6682.w6 := x03BE
      d6682.b2 := pE560(x03BE)
      d6692.w8 := x03BE
      d6692.b2 := pE560(x03BE)
      d6672.w8 := x03BE
      d66A2.w6 := d6672.w8
    FI
  END p59D2

END desc_const

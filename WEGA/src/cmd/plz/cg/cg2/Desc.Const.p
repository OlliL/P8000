! Desc.Const.p: /usr/lib/plzcg2 0x59d2..0x5ab0 (PLZ/SYS), its data 0x660c..0x67c2: descriptors used everywhere !

desc_const MODULE

TYPE
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]

EXTERNAL
  regsize PROCEDURE (WORD) RETURNS (BYTE)
  segment BYTE
  regfp WORD
  regsp WORD
  regspo WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Desc.Const.p%T1.1 11/05/81 12:08:34 - 87wega3.2c.%00'
  dtos DESC := [1 3 0 ...]  ! the value on top of the stack: @SP !

GLOBAL
  dframe DESC := [1 8 0 ...]  ! mode MSTK with the frame pointer as its base !
  dsaved DESC := [0 2 0 ...]  ! R8, the first register saved in the frame !
  dspoff DESC := [0 2 3 0 ...]  ! the offset half of the stack pointer !
  dstack DESC := [1 8 0 ...]  ! the operand of PUSH and POP !
  dsp DESC := [0 2 0 ...]  ! the stack pointer !
  dresult DESC := [1 8 0 ...]  ! a result on the stack !
  dconst DESC := [0 1 0 0 0 0 0 1 0 ...]  ! a constant; its value is set before use !
  dzero DESC := [0 1 0 0 0 0 0 1 0 ...]
  dimm1 DESC := [0 1 0 0 0 0 0 1 1 0]
  dimm2 DESC := [0 1 0 0 0 0 0 1 2 0]
  dimm3 DESC := [0 1 0 0 0 0 0 1 3 0]
  dimm4 DESC := [0 1 0 0 0 0 0 1 4 0]
  dimm6 DESC := [0 1 0 0 0 0 0 1 6 0]
  dimm7 DESC := [0 1 0 0 0 0 0 1 7 0]
  dimm8 DESC := [0 1 0 0 0 0 0 1 8 0]
  dimm15 DESC := [0 1 0 0 0 0 0 1 %0F 0]
  dcceq DESC := [0 %0C 0 0 0 0 0 1 6 0]
  dccne DESC := [0 %0C 0 0 0 0 0 1 %0E 0]
  dcctrue DESC := [0 %0C 0 0 0 0 0 1 8 0]
  dccult DESC := [0 %0C 0 0 0 0 0 1 7 0]
  dccmi DESC := [0 %0C 0 0 0 0 0 1 5 0]
  dcc DESC := [0 %0C 0 0 0 0 0 1 0 ...]  ! a condition; set before use !
  dlabel DESC := [0 9 0 0 0 0 0 5 0 ...]  ! a label; set before use !

GLOBAL

  initconst PROCEDURE
  ENTRY
    IF segment = 1 THEN
      dtos.base := regsp
      dtos.size := regsize(regsp)
      dframe.base := regfp
      dframe.size := regsize(regfp)
      dstack.base := regsp
      dstack.size := regsize(regsp)
      dsp.reg := regsp
      dsp.size := regsize(regsp)
      dspoff.reg := regspo
      dresult.base := regsp
    ELSE
      dtos.base := regsp
      dtos.size := regsize(regsp)
      dframe.base := regfp
      dframe.size := regsize(regfp)
      dstack.base := regsp
      dstack.size := regsize(regsp)
      dsp.reg := regsp
      dsp.size := regsize(regsp)
      dspoff.reg := regsp
      dresult.base := dspoff.reg
    FI
  END initconst

END desc_const

! CloseFiles.p: /usr/bin/plzcg 0x0340..0x038c (PLZ/SYS), its data 0x01b4..0x0262: the names of the files, their end !

closefiles MODULE

CONSTANT
  LUZ := 4
  LUOBJ := 5
  LUTMP := 6
  LUERR := 7
  LULST := 8

TYPE
  PB ^BYTE

EXTERNAL
  closelu PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]CloseFiles.p%T1.1 11/05/81 11:39:52 - 87wega3.2c.%00'
  errfile ARRAY [* BYTE] := '(ErrorMessageFile) '

GLOBAL
  ! the file names by the logical unit (ends with a blank or 0; pass 1: element 10 of 9, KNOWLEDGE.md) !
  files ARRAY [9 PB] := [NIL NIL NIL NIL NIL NIL NIL #errfile[0] NIL]
  datasize WORD  ! the sizes of the data and of the code from their RSECT records !
  codesize WORD
  namebuf ARRAY [80 BYTE]  ! the file names made by openall !

GLOBAL

  closeall PROCEDURE
  ENTRY
    closelu(LUZ)
    closelu(LUOBJ)
    closelu(LUERR)
    closelu(LULST)
    closelu(LUTMP)
    files[4] := NIL
    files[5] := NIL
    files[8] := NIL
    files[6] := NIL
  END closeall

END closefiles

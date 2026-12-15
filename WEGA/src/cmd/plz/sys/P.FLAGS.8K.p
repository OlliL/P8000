! P.FLAGS.8K.p: /usr/bin/plzsys 0x4cc6..0x4cde (PLZ/SYS), its data 0x6514..0x655c: the flags of the target machine and
  of the options !

flags MODULE

TYPE
  PB ^BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.FLAGS.8K.p%T1.1 11/05/81 10:36:51 - 87wega3.2c.%00'
  txtarget ARRAY [* BYTE] := 'U8000NS'

GLOBAL
  target PB := #txtarget[0]  ! the name of the target machine (-t) for the head of the listing !
  targetlen WORD := 7
  machine BYTE := 2  ! U80, U8000S (segmented), U8000NS !
  evenalign BYTE := 2  ! the alignment of words: 1 none, 2 even addresses !
  bytelow BYTE  ! 1: a byte on the stack lies at the lower address of its word !
  noext BYTE  ! %FF for the U80: no LONG, no structures as values !
  debug BYTE := 1  ! 0 with -nd: no names, types and line numbers for the debugger !
  debugcon BYTE := 1  ! 0 with -nc: no constants for the debugger !
  tracing BYTE  ! 1 with -x: the Z code is traced !
  dumping BYTE  ! not 0: the object table is printed; never set !

GLOBAL

  ! Empty; called at the end. !
  empty2 PROCEDURE
  ENTRY
  END empty2

  ! Empty; nearly every procedure calls it first. !
  empty3 PROCEDURE
  ENTRY
  END empty3

END flags

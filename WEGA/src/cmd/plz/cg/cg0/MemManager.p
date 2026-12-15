! MemManager.p: /usr/bin/plzcg 0x1176..0x126a (PLZ/SYS), its data 0x0e84..0x0ec8: the memory of the records: taken in
  order, given back as a whole (memmark) !

memmanager MODULE

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PPTAB ^PTAB

EXTERNAL
  addptr PROCEDURE (PB WORD) RETURNS (PB)
  subptr PROCEDURE (PB WORD) RETURNS (PB)
  wraps PROCEDURE (PB WORD) RETURNS (BYTE)
  maxptr PROCEDURE (PB) RETURNS (PB)
  align PROCEDURE (WORD BYTE) RETURNS (PB)
  fatal PROCEDURE (BYTE)
  getmem PROCEDURE RETURNS (PB WORD)
  freemem PROCEDURE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MemManager.p%T1.1 11/05/81 11:41:22 - 87wega3.2c.%00'

GLOBAL
  procs PPTAB  ! the procedures: number in the Z code (val) and address (adr, pass 3) !
  nprocs BYTE

INTERNAL
  y0EBD ARRAY [5 BYTE]
  memptr PB
  memmark PB
  memend PB

GLOBAL

  initmem PROCEDURE
  LOCAL
    n WORD
  ENTRY
    memptr, n := getmem
    IF wraps(memptr, n) = 1 THEN
      memend := maxptr(memptr)
    ELSE
      memend := addptr(memptr, n)
    FI
  END initmem

  endmem PROCEDURE
  ENTRY
    freemem
  END endmem

  alloc PROCEDURE (n WORD, mask BYTE) RETURNS (p PPTAB)
  ENTRY
    memptr := align(WORD memptr, mask)
    p := PPTAB memptr
    IF subptr(memend, n) < memptr ORIF memptr = NIL THEN fatal(5) FI
    memptr := addptr(memptr, n)
  END alloc

  markmem PROCEDURE
  ENTRY
    memmark := memptr
  END markmem

  ! Everything taken since markmem is free. !
  resetmem PROCEDURE
  ENTRY
    memptr := memmark
  END resetmem

END memmanager

! sysinter.p: /usr/bin/plzcg 0x1b32..0x1be4 (PLZ/SYS), its data 0x10e2..0x5f36: the memory, the end; what another
  system would need is empty !

sysinter MODULE

TYPE
  PB ^BYTE

EXTERNAL
  Exit PROCEDURE (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]sysinter.p%T1.1 11/05/81 11:45:33 - 87wega3.2c.%00'
  heap ARRAY [20001 BYTE]

INTERNAL

  quit PROCEDURE
  ENTRY
    Exit(1)
  END quit

GLOBAL

  stop PROCEDURE
  ENTRY
    quit
  END stop

  checkesc PROCEDURE
  ENTRY
  END checkesc

INTERNAL

  sysnul1 PROCEDURE RETURNS (rc BYTE)
  ENTRY
    rc := %80
  END sysnul1

  sysnul2 PROCEDURE RETURNS (rc BYTE)
  ENTRY
    rc := %80
  END sysnul2

  sysnul3 PROCEDURE RETURNS (rc BYTE)
  ENTRY
    rc := %80
  END sysnul3

GLOBAL

  getmem PROCEDURE RETURNS (p PB, n WORD)
  ENTRY
    p := #heap[0]
    n := %4E20
  END getmem

  freemem PROCEDURE
  ENTRY
  END freemem

END sysinter

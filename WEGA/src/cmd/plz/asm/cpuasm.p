! cpuasm.p: /lib/as2 and /lib/asz2 0x8044..0x8108 (as2) (PLZ/SYS), module cpuasm of the overlay of pass 2 (u8as:
  e.cpuasm), with its data: small procedures the other modules call (some empty here) !

cpuasm MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

EXTERNAL
  saverror PROCEDURE (BYTE)
  collectopcode PROCEDURE (WORD BYTE)
  oputldword PROCEDURE (BYTE BYTE WORD)
  putlistword PROCEDURE (BYTE WORD)
  instrerrflg BYTE
  initlimit BYTE
  bitcount BYTE

GLOBAL
  sectioncheck PROCEDURE
  ENTRY
  END sectioncheck

  secwarntest PROCEDURE
  ENTRY
  END secwarntest

  p805c PROCEDURE (a BYTE, b BYTE)
  ENTRY
  END p805c

  getnonabsolutebyte PROCEDURE (q WORD)
  ENTRY
    instrerrflg := TRUE
    saverror(%5D)
    collectopcode(0, 1)
  END getnonabsolutebyte

  outputcheck PROCEDURE (v WORD) RETURNS (r WORD)
  ENTRY
    r := v
    IF bitcount = TRUE THEN
      oputldword(%34, 0, v)
      putlistword(%34, v)
      bitcount := %0F
      r := 0
    FI
  END outputcheck

  outputsec PROCEDURE
  ENTRY
  END outputsec

  listinit PROCEDURE
  ENTRY
    initlimit := %0F
  END listinit
END cpuasm

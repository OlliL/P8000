! P.OTDUMP.p: /usr/bin/plzsys 0x6a40..0x6c32 (PLZ/SYS), its data 0x7926..0x79a6: the dump of the object table
  (dumping), numbers as text !

otdump MODULE

CONSTANT
  ODIM := %0B

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  numtext PROCEDURE (WORD PB BYTE BYTE) RETURNS (PB BYTE)
  put PROCEDURE (BYTE PB WORD)
  putchr PROCEDURE (BYTE BYTE)
  putstr PROCEDURE (BYTE PB WORD)
  puttext PROCEDURE (BYTE PB)
  dumping BYTE
  objfirst POBJ
  objlast POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.OTDUMP.p%T1.1 11/05/81 10:39:51 - 87wega3.2c.%00'

GLOBAL
  numwid BYTE := 4
  textend BYTE := '/'

INTERNAL
  kindchar ARRAY [* BYTE] := 'GIETiFloCNLSt'  ! by the kind of an object !

GLOBAL
  textmax WORD := %64

INTERNAL
  numbuf ARRAY [18 BYTE]
  txdump ARRAY [* BYTE] := 'OBJECT TABLE DUMP%R/'
  txloc ARRAY [* BYTE] := 'L=/'
  txtyp ARRAY [* BYTE] := ' D=/'
  txkind ARRAY [* BYTE] := ' C=/'
  txval ARRAY [* BYTE] := ' A=/'
  txlink ARRAY [* BYTE] := ' S=/'
  txid ARRAY [* BYTE] := ' I=/'

GLOBAL

  putdec PROCEDURE (lu BYTE, n PB)
  LOCAL
    p PB
    len BYTE
  ENTRY
    p, len := numtext(WORD n, #numbuf[0], %0A, numwid)
    put(lu, #numbuf[0], WORD len)
  END putdec

INTERNAL

  puthex PROCEDURE (lu BYTE, n POBJ)
  LOCAL
    p PB
    len BYTE
  ENTRY
    p, len := numtext(WORD n, #numbuf[0], %10, numwid)
    put(lu, #numbuf[0], WORD len)
  END puthex

  putid PROCEDURE (lu BYTE, p PB)
  LOCAL
    n WORD
  ENTRY
    n := WORD p^
    putstr(lu, INC p, n)
  END putid

  dumptab PROCEDURE
  LOCAL
    o POBJ
  ENTRY
    IF dumping <> 0 THEN
      puttext(5, #txdump[0])
      o := objfirst
      DO
        IF o > objlast THEN EXIT FI
        puttext(5, #txloc[0])
        puthex(5, o)
        puttext(5, #txtyp[0])
        puthex(5, o^.typ)
        puttext(5, #txkind[0])
        putchr(5, kindchar[o^.kind])
        puttext(5, #txval[0])
        puthex(5, POBJ o^.val)
        puttext(5, #txlink[0])
        puthex(5, o^.link)
        IF o^.kind <> ODIM THEN
          puttext(5, #txid[0])
          IF o^.id <> NIL THEN putid(5, o^.id) FI
        FI
        putchr(5, %0D)
        o := INC o
      OD
    FI
  END dumptab

GLOBAL

  addptr PROCEDURE (p PB, n WORD) RETURNS (q PB)
  ENTRY
    q := PB (WORD p + n)
  END addptr

END otdump

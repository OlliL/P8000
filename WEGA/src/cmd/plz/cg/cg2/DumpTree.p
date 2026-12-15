! DumpTree.p: /usr/lib/plzcg2 0x6ba4..0x6ec8 (PLZ/SYS), its data 0x6a6a..0x6eb6: the trees in the listing (-t) !

dumptree MODULE

CONSTANT
  SNONE := 0
  SBYTE := 1
  TABS := 1
  TDATA := 2
  SWORD := 3
  TEXT := 3
  TFRAME := 4
  SLONG := 7
  LULST := 8
  SMULT := %10
  SCONST := %30
  SFLEX := %31
  SCONV := %32
  SLCALL := %33
  SVOID := %FF

TYPE
  PB ^BYTE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  addptr PROCEDURE (PB WORD) RETURNS (PB)
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE WORD)
  putstr PROCEDURE (BYTE PB)
  puthex4 PROCEDURE (BYTE PNODE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodetag PROCEDURE (PNODE) RETURNS (BYTE)
  nodesign PROCEDURE (PNODE) RETURNS (BYTE)
  nodefirst PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  nodeval2 PROCEDURE (PNODE) RETURNS (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]DumpTree.p%T1.1 11/05/81 12:10:17 - 87wega3.2c.%00'
  opnames ARRAY [810 BYTE] := [%7A %6C %64 %63 %20 %20 %20 %20 %20 0 %7A %6C %64 %20 %20 %20 %20 %20 %20 0 %7A %6C
      %64 %69 %20 %20 %20 %20 %20 0 %7A %6C %64 %66 %6C %64 %20 %20 %20 0 %7A %6C %64 %78 %20 %20 %20 %20 %20 0 %7A
      %73 %74 %20 %20 %20 %20 %20 %20 0 %7A %73 %74 %69 %20 %20 %20 %20 %20 0 %7A %73 %74 %66 %6C %64 %20 %20 %20 0
      %7A %73 %74 %78 %20 %20 %20 %20 %20 0 %7A %6C %64 %61 %20 %20 %20 %20 %20 0 %7A %69 %78 %61 %20 %20 %20 %20 %20
      0 %7A %63 %6C %72 %6D %20 %20 %20 %20 0 %7A %69 %6E %63 %6D %20 %20 %20 %20 0 %7A %64 %65 %63 %6D %20 %20 %20
      %20 0 %7A %69 %61 %73 %20 %20 %20 %20 %20 0 %7A %62 %69 %6E %20 %20 %20 %20 %20 0 %7A %75 %6F %70 %20 %20 %20
      %20 %20 0 %7A %69 %6E %63 %20 %20 %20 %20 %20 0 %7A %63 %6E %76 %20 %20 %20 %20 %20 0 %7A %63 %6A %70 %20 %20
      %20 %20 %20 0 %7A %6A %6D %70 %20 %20 %20 %20 %20 0 %7A %73 %6A %70 %20 %20 %20 %20 %20 0 %7A %63 %61 %6C %6C
      %20 %20 %20 %20 0 %7A %6D %73 %74 %20 %20 %20 %20 %20 0 %7A %65 %6E %74 %20 %20 %20 %20 %20 0 %7A %72 %65 %74
      %20 %20 %20 %20 %20 0 %7A %6E %6F %70 %20 %20 %20 %20 %20 0 %7A %73 %68 %69 %66 %74 %20 %20 %20 0 %7A %6C %61
      %62 %65 %6C %20 %20 %20 0 %7A %63 %61 %73 %65 %20 %20 %20 %20 0 %7A %72 %74 %6E %74 %79 %70 %20 %20 0 %7A %6A
      %6D %20 %20 %20 %20 %20 %20 0 %7A %6A %6D %76 %20 %20 %20 %20 %20 0 %7A %6D %6F %76 %20 %20 %20 %20 %20 0 %7A
      %6C %64 %6D %20 %20 %20 %20 %20 0 %7A %73 %74 %6D %20 %20 %20 %20 %20 0 %7A %65 %71 %20 %20 %20 %20 %20 %20 0
      %7A %6C %65 %20 %20 %20 %20 %20 %20 0 %7A %67 %65 %20 %20 %20 %20 %20 %20 0 %7A %6C %74 %20 %20 %20 %20 %20 %20
      0 %7A %67 %74 %20 %20 %20 %20 %20 %20 0 %7A %6E %65 %20 %20 %20 %20 %20 %20 0 %7A %75 %6C %65 %20 %20 %20 %20
      %20 0 %7A %75 %67 %65 %20 %20 %20 %20 %20 0 %7A %75 %6C %74 %20 %20 %20 %20 %20 0 %7A %75 %67 %74 %20 %20 %20
      %20 %20 0 %64 %69 %73 %70 %20 %20 %20 %20 %20 0 %7A %69 %73 %73 %20 %20 %20 %20 %20 0 %7A %61 %64 %64 %20 %20
      %20 %20 %20 0 %7A %73 %75 %62 %20 %20 %20 %20 %20 0 %7A %6D %75 %6C %20 %20 %20 %20 %20 0 %7A %64 %69 %76 %20
      %20 %20 %20 %20 0 %7A %6D %6F %64 %20 %20 %20 %20 %20 0 %7A %61 %6E %64 %20 %20 %20 %20 %20 0 %7A %69 %6F %72
      %20 %20 %20 %20 %20 0 %7A %78 %6F %72 %20 %20 %20 %20 %20 0 %7A %61 %62 %73 %20 %20 %20 %20 %20 0 %7A %6E %65
      %67 %20 %20 %20 %20 %20 0 %7A %6E %6F %74 %20 %20 %20 %20 %20 0 %7A %64 %65 %63 %20 %20 %20 %20 %20 0 %7A %73
      %32 %69 %20 %20 %20 %20 %20 0 %7A %62 %32 %77 %20 %20 %20 %20 %20 0 %7A %77 %32 %62 %20 %20 %20 %20 %20 0 %7A
      %77 %32 %6C %20 %20 %20 %20 %20 0 %7A %6C %32 %77 %20 %20 %20 %20 %20 0 %7A %62 %32 %6C %20 %20 %20 %20 %20 0
      %7A %6C %32 %62 %20 %20 %20 %20 %20 0 %7A %69 %32 %6C %69 %20 %20 %20 %20 0 %7A %73 %32 %6C %69 %20 %20 %20 %20
      0 %7A %69 %32 %73 %20 %20 %20 %20 %20 0 %7A %6C %69 %32 %73 %20 %20 %20 %20 0 %7A %6C %69 %32 %69 %20 %20 %20
      %20 0 %7A %62 %32 %73 %20 %20 %20 %20 %20 0 %7A %73 %32 %62 %20 %20 %20 %20 %20 0 %20 %20 %20 %20 %20 %20 %20
      %20 %20 0 %20 %20 %20 %20 %20 %20 %20 %20 %20 0 %20 %20 %20 %20 %20 %20 %20 %20 %20 0 %20 %20 %20 %20 %20 %20
      %20 %20 %20 0 %7A %6B %63 %75 %66 %20 %20 %20 %20 0 %73 %6C %61 %20 %20 %20 %20 %20 %20 0 %73 %72 %61 %20 %20
      %20 %20 %20 %20 0]  ! 10 characters by the operator (Z...): the names of the original !
  tgap ARRAY [* BYTE] := '         %00'
  tnosize ARRAY [* BYTE] := 'NoSize    %00'
  tbyte ARRAY [* BYTE] := 'Byte      %00'
  tword ARRAY [* BYTE] := 'Word      %00'
  tlong ARRAY [* BYTE] := 'Long      %00'
  tmult ARRAY [* BYTE] := 'Multiple  %00'
  tconst ARRAY [* BYTE] := 'Constant  %00'
  tflex ARRAY [* BYTE] := 'Flexable  %00'
  tconv ARRAY [* BYTE] := 'Convert   %00'
  tlcall ARRAY [* BYTE] := 'LongCall  %00'
  tvoid ARRAY [* BYTE] := 'Void      %00'
  twierd ARRAY [* BYTE] := 'WierdSize %00'
  tg ARRAY [* BYTE] := 'G %00'
  te ARRAY [* BYTE] := 'E %00'
  tl ARRAY [* BYTE] := 'L %00'
  tc ARRAY [* BYTE] := 'C %00'
  ts ARRAY [* BYTE] := 'S %00'
  tu ARRAY [* BYTE] := 'U %00'
  t2nd ARRAY [* BYTE] := '2nd %00'
  t1st ARRAY [* BYTE] := '1st %00'
  tquest ARRAY [* BYTE] := '?   %00'
  tcolon ARRAY [* BYTE] := ': %00'

INTERNAL

  dumpop PROCEDURE (p PNODE)
  LOCAL
    t PB
  ENTRY
    t := addptr(#opnames[0], WORD nodeop(p) * %0A)
    putstr(LULST, t)
  END dumpop

  dumpsub PROCEDURE (p PNODE)
  LOCAL
    t PB
  ENTRY
    putstr(LULST, #tgap[0])
    t := addptr(#opnames[0], WORD nodesub(p) * %0A)
    putstr(LULST, t)
  END dumpsub

  dumpsize PROCEDURE (p PNODE)
  ENTRY
    IF nodesize(p)
    CASE SNONE THEN
      putstr(LULST, #tnosize[0])
    CASE SBYTE THEN
      putstr(LULST, #tbyte[0])
    CASE SWORD THEN
      putstr(LULST, #tword[0])
    CASE SLONG THEN
      putstr(LULST, #tlong[0])
    CASE SMULT THEN
      putstr(LULST, #tmult[0])
    CASE SCONST THEN
      putstr(LULST, #tconst[0])
    CASE SFLEX THEN
      putstr(LULST, #tflex[0])
    CASE SCONV THEN
      putstr(LULST, #tconv[0])
    CASE SLCALL THEN
      putstr(LULST, #tlcall[0])
    CASE SVOID THEN
      putstr(LULST, #tvoid[0])
    ELSE
      putstr(LULST, #twierd[0])
    FI
  END dumpsize

  dumptag PROCEDURE (p PNODE)
  ENTRY
    IF nodetag(p)
    CASE TDATA THEN
      putstr(LULST, #tg[0])
    CASE TEXT THEN
      putstr(LULST, #te[0])
    CASE TFRAME THEN
      putstr(LULST, #tl[0])
    CASE TABS THEN
      putstr(LULST, #tc[0])
    FI
  END dumptag

  dumpsign PROCEDURE (p PNODE)
  ENTRY
    IF nodesign(p)
    CASE 1 THEN
      putstr(LULST, #ts[0])
    CASE 0 THEN
      putstr(LULST, #tu[0])
    FI
  END dumpsign

  dumpfirst PROCEDURE (p PNODE)
  ENTRY
    IF nodefirst(p)
    CASE 0 THEN
      putstr(LULST, #t2nd[0])
    CASE 1 THEN
      putstr(LULST, #t1st[0])
    CASE %FF THEN
      putstr(LULST, #tquest[0])
    FI
  END dumpfirst

  dumpvals PROCEDURE (p PNODE)
  ENTRY
    putdec(LULST, nodeval(p))
    putch(LULST, ' ')
    putdec(LULST, nodeval2(p))
  END dumpvals

  indent PROCEDURE (n BYTE)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      putch(LULST, ' ')
      putch(LULST, ' ')
      n -= 1
    OD
  END indent

GLOBAL

  dumpnode PROCEDURE (p PNODE, n BYTE)
  ENTRY
    puthex4(LULST, p)
    putstr(LULST, #tcolon[0])
    indent(n)
    dumpop(p)
    dumpsub(p)
    dumpsize(p)
    dumptag(p)
    dumpsign(p)
    dumpfirst(p)
    dumpvals(p)
    putch(LULST, %0D)
  END dumpnode

END dumptree

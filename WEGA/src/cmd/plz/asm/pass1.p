! pass1.p: /bin/as (data only) (PLZ/SYS), module pass1 of the overlay of pass 1 (u8as: e.pass1.), with its data
  0x5a06..0x5b7c (guess): the global data of pass 1 !

pass1 MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  PW ^WORD
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

GLOBAL
  x5a06 BYTE
  typ BYTE := TRUE
  tok BYTE := TRUE
  sflags BYTE := TRUE
  lflags BYTE := 2
  tvalhi WORD := TRUE
  slocation WORD := TRUE
  nexttyp BYTE := TRUE
  nexttok BYTE := TRUE
  nextsflags BYTE := TRUE
  nextsection WORD := TRUE
  nextslocation WORD := TRUE
  condcode BYTE
  cndlevel WORD
  cpbid WORD
  cplid WORD
  cpwid WORD
  curid WORD
  curprocid WORD
  cursym PSYM
  datasectid WORD
  deflabfound BYTE
  dolabelid WORD
  emptybrks BYTE
  x5a30 WORD
  eols WORD
  endopbufptr WORD
  x5a36 BYTE := 'R'
  x5a38 WORD
  x5a3a WORD
  x5a3c WORD
  x5a3e WORD
  x5a40 WORD
  lastlabelid WORD
  lastlocal WORD
  lastopbufptr WORD
  lastopr BYTE
  lastpsym WORD
  lc WORD
  listoff BYTE
  localdecl BYTE
  x5a50 BYTE
  locflag BYTE
  locmode BYTE
  longval WORD
  x5a56 WORD
  initmode BYTE
  modid WORD
  nexteols WORD
  nextid WORD := 2
  nextloc WORD := 999
  pnval PW
  noerror BYTE := TRUE
  nostars BYTE
  nxt_ch BYTE := TRUE
  x5a68 WORD
  oprexprflag BYTE
  progsectid WORD
  x5a6e WORD
  regsectid WORD
  sameflag BYTE := TRUE
  savesc BYTE := 1
  sc BYTE := TRUE
  x5a75 BYTE
  ptval PW
  sectdefault BYTE := TRUE
  seencode BYTE
  sflag BYTE
  stararray BYTE
  x5a7c WORD := 1
  symtab_top WORD := %7FFF
  x5a80 WORD := TRUE
  x5a82 WORD := 2
  pwtab PW
  errmsg ARRAY [* BYTE] := 'ERROR '
  opbuffer ARRAY [128 BYTE]
  oprbuf ARRAY [6 BYTE]
  tokbuf BYTE
  toktext ARRAY [127 BYTE]
  endopbuf ^BYTE := #opbuffer[127]
  endopr ^BYTE := #oprbuf[5]
  opbufptr ^BYTE := #opbuffer[0]
  oprptr ^BYTE := #oprbuf[0]
  tokstr ^BYTE := #tokbuf
END pass1

! zobj.p: /lib/asz2 0x5efa..0x6a82 (PLZ/SYS), module zobj of the overlay of pass 2 of asz2 (u8asz2: e.zobj), with its
  data 0x63de..0x67ba: the output in zobj (the object of the PLZ tools, -z): the object buffer (unit 6), runs of bytes
  and of words (records A, space, exclamation mark), the relocation items (B, E, F G H I J, #, $, %, quote), the
  section, origin and data records, the symbols and sections and the head of the module; the files of pass 2 opened
  (inip2f: no relocation file). The procedures the other modules call carry the names of sout.p. !

zobj MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  NAME ARRAY [128 BYTE]
  NR RECORD [h ARRAY [8 BYTE] name NAME]
  PNR ^NR

EXTERNAL
  fixsecsize PROCEDURE (WORD) RETURNS (WORD)
  ofilerr PROCEDURE (BYTE)
  findsym2 PROCEDURE (WORD) RETURNS (PSYM)
  getifilebyte PROCEDURE RETURNS (BYTE)
  writefile PROCEDURE (BYTE ^BYTE WORD)
  wtab ARRAY [2 WORD]
  nextpos WORD
  obj BYTE
  nextsect BYTE
  sectab ARRAY [15 SECT]
  segmode BYTE
  objbuffer ARRAY [128 BYTE]
  objcount WORD
  fopen PROCEDURE (BYTE ^BYTE BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  readfile PROCEDURE (BYTE ^BYTE WORD)
  lstfnb ARRAY [71 BYTE]
  objfnb ARRAY [73 BYTE]
  ifilebuf ARRAY [256 BYTE]
  ifileflg BYTE
  mlist BYTE

GLOBAL
  osymcnt WORD
  bssoffset WORD
  bssiz BYTE
  x63e4 PNR
  codeoffset ^NAME
  codesiz PSYM
  x63ea BYTE
  x63eb BYTE
  dataoffset WORD
  datasiz ^WORD
  x63f0 ARRAY [255 BYTE]
  x64f0 ARRAY [255 WORD]
  x66ee BYTE := 1
  x66ef BYTE
  x66f0 WORD

GLOBAL
  pz5efa PROCEDURE (c BYTE)
  ENTRY
    IF obj = TRUE THEN
      objbuffer[objcount] := c
      objcount += 1
      IF objcount = %80 THEN
        writefile(6, #objbuffer[0], %80)
        objcount := 0
      FI
    FI
  END pz5efa

  pz5f4a PROCEDURE (w WORD)
  ENTRY
    pz5efa(BYTE (w / 256))
    pz5efa(BYTE w)
  END pz5f4a

  pz5f70 PROCEDURE
  ENTRY
    IF x66ee > 1 THEN
      pz5efa('A')
      pz5efa(x66ee)
    FI
    pz5efa(' ')
    x63eb := 0
    DO
      pz5efa(x63f0[x63eb])
      x63eb += 1
      IF x63eb = x66ee THEN EXIT FI
    OD
  END pz5f70

  pz5fbe PROCEDURE
  ENTRY
    IF x66ee > 1 THEN
      pz5efa('A')
      pz5efa(x66ee)
    FI
    pz5efa('!')
    x63eb := 0
    DO
      pz5f4a(x64f0[x63eb])
      x63eb += 1
      IF x63eb = x66ee THEN EXIT FI
    OD
  END pz5fbe

  pz6010 PROCEDURE (k BYTE)
  ENTRY
    IF x66ef
    CASE %32 THEN pz5f70
    CASE %34 THEN pz5fbe
    FI
    x66ef := k
  END pz6010

  oputldbyte PROCEDURE (op BYTE, s BYTE, c BYTE)
  ENTRY
    IF op
    CASE %32 THEN
      IF x66ef = %32 THEN
        x63f0[x66ee] := c
        x66ee += 1
        IF x66ee = %FF THEN
          pz6010(%32)
          x66ef := 0
        FI
      ELSE
        pz6010(%32)
        x63f0[0] := c
        x66ee := 1
      FI
    CASE %33 THEN
      pz6010(%33)
      pz5efa('B')
      pz5efa(s)
      pz5efa(' ')
      pz5efa(c)
    ELSE
      ofilerr(1)
    FI
  END oputldbyte

  oputldword PROCEDURE (op BYTE, s BYTE, w WORD)
  ENTRY
    IF op
    CASE %34 THEN
      IF x66ef = %34 THEN
        x64f0[x66ee] := w
        x66ee += 1
        IF x66ee = %FF THEN
          pz6010(%34)
          x66ef := 0
        FI
      ELSE
        pz6010(%34)
        x64f0[0] := w
        x66ee := 1
      FI
    CASE %35 %75 %B5 THEN
      IF op
      CASE %35 THEN pz6010(%35)
      CASE %75 THEN
        pz6010(%75)
        pz5efa('G')
      CASE %B5 THEN
        pz6010(%B5)
        pz5efa('F')
      FI
      pz5efa('B')
      pz5efa(s)
      pz5efa('!')
      pz5f4a(w)
    ELSE
      ofilerr(3)
    FI
  END oputldword

  oputexref PROCEDURE (op BYTE, hi WORD, lo WORD)
  ENTRY
    pz6010(%23)
    IF op AND %80 <> 0 THEN pz5efa('H') FI
    IF op
    CASE %23 %A3 THEN
    CASE %63 %E3 THEN pz5efa('J')
    CASE %33 %B3 THEN pz5efa('I')
    CASE %2B THEN pz5efa('G')
    CASE %27 THEN pz5efa('F')
    ELSE
      ofilerr(%0F)
    FI
    IF hi > 0 THEN
      pz5efa('E')
      pz5f4a(hi)
    FI
    pz5efa('#')
    pz5f4a(lo)
  END oputexref

  oputldlong PROCEDURE (op BYTE, s BYTE, a WORD, b WORD)
  ENTRY
    pz6010(op)
    IF op
    CASE %36 THEN
    CASE %37 THEN
      pz5efa('B')
      pz5efa(s)
    CASE %23 THEN
      oputldword(%34, 0, 0)
      oputexref(%23, a, b)
      RETURN
    ELSE
      ofilerr(2)
    FI
    pz5efa('"')
    pz5f4a(a)
    pz5f4a(b)
  END oputldlong

  oputsaddr PROCEDURE (k BYTE, s BYTE, v WORD)
  ENTRY
    pz6010(k)
    IF k
    CASE 0 THEN
      pz5efa('%%')
      pz5efa(s)
      pz5f4a(v)
    CASE 1 THEN
      pz5efa('$')
      pz5efa(s)
      oputldword(%34, s, v)
    CASE 2 3 THEN
      pz5efa('$')
      pz5efa(s)
    CASE 4 THEN oputldword(%35, s, v)
    CASE 5 THEN oputldword(%34, s, v)
    CASE 6 THEN
      pz5efa('H')
      pz5efa('%%')
      pz5efa(s)
      pz5f4a(v)
    CASE 8 9 THEN
      pz5efa('H')
      pz5efa('$')
      pz5efa(s)
    CASE %0A THEN oputldbyte(%33, s, BYTE v)
    CASE 7 THEN
      pz5efa('H')
      pz5efa('$')
      pz5efa(s)
      oputldbyte(%32, s, BYTE v)
    CASE %0B THEN oputldbyte(%32, s, BYTE v)
    ELSE
      ofilerr(%0D)
    FI
  END oputsaddr

  oputbegsec PROCEDURE (s BYTE)
  ENTRY
    pz6010(%0F)
    pz5efa(%0F)
    pz5efa(s)
  END oputbegsec

  oputlocnt PROCEDURE (k BYTE, v WORD)
  ENTRY
    pz6010(k)
    pz5efa(k)
    pz5f4a(v)
  END oputlocnt

  oputmess PROCEDURE
  ENTRY
    pz6010(%0C)
    x63eb := getifilebyte
    pz5efa(%0C)
    pz5efa(x63eb)
    DO
      pz5efa(getifilebyte)
      x63eb -= 1
      IF x63eb = 0 THEN EXIT FI
    OD
  END oputmess

  oputrep PROCEDURE (n BYTE)
  ENTRY
    pz6010(%40)
    pz5efa(%40)
    pz5efa(n)
  END oputrep

  pz6508 PROCEDURE
  ENTRY
    x63eb := 0
    DO
      pz5efa(codeoffset^[x63eb])
      x63eb += 1
      IF x63eb = x63ea THEN EXIT FI
    OD
  END pz6508

  pz6546 PROCEDURE (n WORD)
  ENTRY
    codesiz := findsym2(n)
    x63ea := codesiz^.len AND %7F
    x63e4 := PNR codesiz
    codeoffset := #x63e4^.name
  END pz6546

  oputsym PROCEDURE (k BYTE, s BYTE, n WORD) RETURNS (r WORD)
  ENTRY
    pz6546(n)
    r := 0
    IF k
    CASE 4 THEN
      pz5efa(k)
      pz5efa(x63ea + 3)
      pz5efa(BYTE codesiz^.vlo)
      pz5f4a(sectab[s].f)
    CASE 7 THEN
      pz5efa(k)
      pz5efa(x63ea + 2)
      pz5f4a(0)
      r := 1
    CASE 5 6 THEN
      pz5efa(k)
      pz5efa(x63ea + 7)
      IF codesiz^.kind
      CASE %71 %6F %6E THEN codesiz := findsym2(codesiz^.vlo)
      FI
      pz5f4a(codesiz^.vhi)
      pz5f4a(codesiz^.vlo)
      pz5efa(0)
      pz5f4a(0)
    ELSE
      ofilerr(%10)
    FI
    pz6508
  END oputsym

  scansym PROCEDURE (k BYTE)
  LOCAL
    n WORD
    i WORD
    t WORD
    wp ^WORD
    a BYTE
    len BYTE
  ENTRY
    n := 0
    wp := #wtab[0]
    i := wp^
    DO
      IF i >= nextpos THEN EXIT FI
      codesiz := findsym2(i)
      len := codesiz^.len AND %7F
      IF codesiz^.kind
      CASE %6E %6B %6F %71 THEN
        IF len <> 0 THEN
          IF codesiz^.kind
          CASE %6F %71 THEN
            t := codesiz^.vlo
            codesiz := findsym2(codesiz^.vlo)
          CASE %6E THEN t := codesiz^.vlo
          ELSE
            t := i
          FI
          a := codesiz^.attr
          IF k
          CASE %0A THEN
          CASE %0E THEN
            IF a AND %80 <> 0 THEN osymcnt += oputsym(%0E, 0, i) FI
          CASE 5 THEN
            IF a AND 4 <> 0 ANDIF a AND %10 <> 0 THEN
              IF a AND 1 = 0 THEN
                osymcnt += oputsym(5, 0, i)
              ELSE
                osymcnt += oputsym(6, 0, i)
              FI
            FI
          CASE 7 THEN
            IF a AND 8 <> 0 ANDIF a AND %20 <> 0 THEN
              n := oputsym(7, 0, i)
              codesiz := findsym2(t)
              codesiz^.vlo := osymcnt
              osymcnt := osymcnt + n
            FI
          FI
        FI
      FI
      i := (WORD len + 8 + 1) / 2 + i
    OD
  END scansym

  oputsyms PROCEDURE
  ENTRY
    bssiz := 0
    IF nextsect > 0 THEN
      DO
        IF sectab[bssiz].a <> %FFFF THEN osymcnt += oputsym(4, bssiz, sectab[bssiz].a) FI
        bssiz += 1
        IF bssiz = nextsect THEN EXIT FI
      OD
    FI
    scansym(7)
    scansym(5)
  END oputsyms

  pz68f0 PROCEDURE (n BYTE, s BYTE)
  ENTRY
    DO
      dataoffset := fixsecsize(sectab[s].f)
      sectab[s].f := dataoffset
      bssoffset := bssoffset + dataoffset
      s += 1
      IF s = n THEN EXIT FI
    OD
  END pz68f0

  oputmod PROCEDURE
  ENTRY
    pz68f0(nextsect, 0)
    datasiz := #wtab[0]
    pz6546(datasiz^)
    IF segmode = TRUE THEN
      pz5efa(1)
      pz5efa(x63ea + 4)
      pz5f4a(0)
    ELSE
      pz5efa(2)
      pz5efa(x63ea + 2)
    FI
    pz5f4a(bssoffset)
    pz6508
    pz5efa(%0C)
    pz5efa(1)
    pz5efa(0)
  END oputmod

  oputendmod PROCEDURE
  ENTRY
    pz6010(3)
    pz5efa(3)
  END oputendmod

  inip2f PROCEDURE
  ENTRY
    IF mlist = TRUE THEN fopen(5, #lstfnb[0], 1) FI
    IF obj = TRUE THEN fopen(6, #objfnb[0], 1) FI
    IF ifileflg = TRUE THEN
      IF SEEK(7, 0, 0, 0) <> %80 THEN ofilerr(%0E) FI
      readfile(7, #ifilebuf[0], %100)
    FI
    IF SEEK(4, 0, 0, 0) <> %80 THEN ofilerr(%0C) FI
  END inip2f
END zobj

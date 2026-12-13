! sout.p: /lib/as2 0x5efa..0x7718 (PLZ/SYS), module sout of the overlay of pass 2 of as2 (u8as: e.sout), with its data
  0x63de..0x65ea: the output in a.out: the object buffer (unit 6) and the relocation buffer (unit 8), the relocation
  records, the positions in the object file (SEEK), the symbol table (entries of 14 bytes), the segment table and the
  header (E607 segmented, E711 not), the relocation file copied behind the code; the files of pass 2 opened
  (inip2f). !

sout MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  UNIX := 1
  HILO := 1
  OUTKIND := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  LW ARRAY [2 WORD]
  PLW ^LW
  PB ^BYTE
  NREC RECORD [w0 w2 WORD b4 b5 BYTE]
  NR RECORD [h ARRAY [8 BYTE] name ARRAY [1 BYTE]]
  PNR ^NR
  PNREC ^NREC
  SEG RECORD [b0 b1 b2 b3 BYTE w4 w6 w8 wa wc we WORD]
  PSEG ^SEG
  HDR ARRAY [12 WORD]
  PHDR ^HDR

EXTERNAL
  ladd PROCEDURE (PLW PLW PLW)
  fixsecsize PROCEDURE (WORD) RETURNS (WORD)
  fatal PROCEDURE (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  get PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  ofilerr PROCEDURE (BYTE)
  findsym2 PROCEDURE (WORD) RETURNS (PSYM)
  getifilebyte PROCEDURE RETURNS (BYTE)
  writefile PROCEDURE (BYTE ^BYTE WORD)
  readfile PROCEDURE (BYTE ^BYTE WORD)
  hashtab ARRAY [2039 WORD]
  wtab ARRAY [2 WORD]
  iolun BYTE
  ioerrn BYTE
  obj BYTE
  nextsect BYTE
  sectab ARRAY [15 SECT]
  segmode BYTE
  uoption BYTE
  objbuffer ARRAY [128 BYTE]
  currentsection BYTE
  objcount WORD
  fopen PROCEDURE (BYTE ^BYTE WORD)
  lstfnb ARRAY [71 BYTE]
  objfnb ARRAY [73 BYTE]
  relfnb ARRAY [71 BYTE]
  ifilebuf ARRAY [256 BYTE]
  ifileflg BYTE
  mlist BYTE

GLOBAL
  barrptr PNR
  bssoffset WORD
  bssiz LW
  codeoffset WORD
  codesiz LW
  dataoffset WORD
  datasiz LW
  header PHDR
  hiword WORD
  imsiz LW
  limit WORD
  loword WORD
  offset WORD
  orepcnt BYTE
  osegtptr PSEG
  osymbyteptr PB
  osymbyts BYTE
  osymcnt WORD
  osymptr PNREC
  osymsize BYTE
  x640d BYTE
  rel BYTE := TRUE
  relbuffer ARRAY [128 BYTE]
  relcount WORD
  relsiz LW
  relword WORD
  seek_bytes LW
  x649c WORD
  symbyteptr PB
  symptr1 PSYM
  symnamsize BYTE
  tempb BYTE
  templ LW
  tempw WORD

GLOBAL
  rputbyte PROCEDURE (c BYTE)
  ENTRY
    IF rel = TRUE THEN
      relbuffer[relcount] := c
      relcount += 1
      IF relcount = %80 THEN
        writefile(8, #relbuffer[0], %80)
        relcount := 0
      FI
    FI
  END rputbyte

  rputword PROCEDURE (w WORD)
  ENTRY
    rputbyte(BYTE (w / 256))
    rputbyte(BYTE w)
  END rputword

  objchk PROCEDURE (n BYTE) RETURNS (r WORD)
  ENTRY
    IF WORD n + objcount > %80 THEN
      writefile(6, #objbuffer[0], objcount)
      objcount := 0
    FI
    r := objcount
    objcount += WORD n
  END objchk

  oputbyte PROCEDURE (c BYTE)
  ENTRY
    IF obj = TRUE THEN
      IF sectab[currentsection].e <> 2 THEN
        objbuffer[objchk(1)] := c
        IF sectab[currentsection].c AND 1 = 0 THEN rputword(relword) FI
        sectab[currentsection].c += 1
      ELSE
        ofilerr(%54)
      FI
    FI
  END oputbyte

  oputword PROCEDURE (w WORD)
  ENTRY
    oputbyte(BYTE (w / 256))
    oputbyte(BYTE w)
  END oputword

  arelocate PROCEDURE
  ENTRY
    relword := 0
  END arelocate

  relocate PROCEDURE (s BYTE) RETURNS (r WORD)
  ENTRY
    IF segmode = TRUE THEN
      relword := WORD s * 256 AND %FF00 OR 1
    ELSE
      relword := 0
    FI
    IF sectab[s].e
    CASE 0 THEN relword := relword OR 2
    CASE 1 THEN relword := relword OR 4
    CASE 2 THEN relword := relword OR 6
    FI
    r := sectab[s].b
  END relocate

  oputldbyte PROCEDURE (op BYTE, s BYTE, c BYTE)
  ENTRY
    IF op
    CASE %32 THEN arelocate
    CASE %33 THEN ofilerr(%0A)
    ELSE
      ofilerr(1)
    FI
    DO
      oputbyte(c)
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END oputldbyte

  oputldword PROCEDURE (op BYTE, s BYTE, w WORD)
  ENTRY
    IF op
    CASE %34 THEN arelocate
    CASE %35 THEN
      offset := relocate(s)
      w += offset
    ELSE
      ofilerr(3)
    FI
    DO
      oputword(w)
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END oputldword

  oputexref PROCEDURE (op BYTE, hi WORD, lo WORD)
  ENTRY
    IF lo > %0FFF THEN
      ofilerr(%E3)
      lo := lo AND %0FFF
    FI
    lo := lo * 16
    DO
      IF segmode = TRUE THEN
        IF op
        CASE %23 THEN
          relword := lo OR 9
          oputword(%8000)
          relword := lo OR 8
          oputword(hi)
        CASE %A3 %E3 %B3 THEN
          relword := lo OR %0A
          IF hi > %FF THEN
            ofilerr(%E2)
            hi := hi AND %FF
          FI
          oputword(hi OR 0)
        CASE %63 THEN
          relword := lo OR 9
          oputword(%8000)
        CASE %33 THEN
          relword := lo OR 8
          oputword(hi)
        ELSE
          ofilerr(%0F)
        FI
      ELSE
        IF op = %23 THEN
          relword := lo OR 8
          oputword(hi)
        ELSE
          ofilerr(5)
        FI
      FI
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END oputexref

  oputldlong PROCEDURE (op BYTE, s BYTE, a WORD, b WORD)
  ENTRY
    DO
      arelocate
      IF op
      CASE %36 THEN
        oputword(a)
        arelocate
        oputword(b)
      CASE %37 THEN
        oputword(a)
        oputldword(%35, s, b)
      CASE %23 THEN
        oputword(0)
        oputexref(%23, a, b)
      ELSE
        ofilerr(2)
      FI
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END oputldlong

  oputsaddr PROCEDURE (k BYTE, s BYTE, v WORD)
  ENTRY
    IF k AND 1 <> 0 THEN arelocate ELSE tempw := relocate(s) FI
    x649c := WORD s * 256 OR %8000
    DO
      IF k
      CASE 0 1 THEN
        relword := relword OR %11
        oputword(x649c)
        relword := relword AND %FFEF OR 1
        oputword(v)
      CASE 2 3 THEN
        relword := relword OR %11
        oputword(x649c)
      CASE 4 5 THEN
        relword := relword OR 1
        oputword(v)
      CASE 6 8 %0A 7 9 %0B THEN
        relword := relword OR %21
        oputword(WORD s * 256 OR v AND %FF)
      ELSE
        ofilerr(%0D)
      FI
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END oputsaddr

  oputrep PROCEDURE (n BYTE)
  ENTRY
    orepcnt := n - 1
  END oputrep

  ocalcoffset PROCEDURE (v WORD)
  ENTRY
    templ[0] := 0
    seek_bytes[0] := 0
    seek_bytes[1] := 0
    IF segmode = TRUE THEN
      tempb := 0
      DO
        IF tempb = currentsection THEN EXIT FI
        IF sectab[tempb].e <> 2 THEN
          templ[1] := sectab[tempb].f
          ladd(#templ, #seek_bytes, #seek_bytes)
        FI
        tempb += 1
      OD
    ELSE
      IF sectab[currentsection].e = 1 THEN
        seek_bytes[0] := codesiz[0]
        seek_bytes[1] := codesiz[1]
      FI
      templ[1] := sectab[currentsection].b
      ladd(#templ, #seek_bytes, #seek_bytes)
    FI
    templ[1] := v
    ladd(#templ, #seek_bytes, #seek_bytes)
  END ocalcoffset

  oseekchk PROCEDURE (RCODE BYTE)
  ENTRY
    IF RCODE <> %80 THEN
      iolun := 6
      ioerrn := tempb
      fatal(4)
    FI
  END oseekchk

  oseek PROCEDURE (k BYTE, v WORD)
  ENTRY
    writefile(6, #objbuffer[0], objcount)
    seek_bytes[0] := 0
    IF k
    CASE 0 THEN seek_bytes[1] := 0
    CASE 1 THEN seek_bytes[1] := %18
    CASE 2 4 3 THEN
      seek_bytes[0] := imsiz[0]
      seek_bytes[1] := imsiz[1]
      IF k
      CASE 2 THEN ocalcoffset(v)
      CASE 3 THEN ladd(#seek_bytes, #seek_bytes, #seek_bytes)
      FI
      IF segmode = TRUE THEN
        templ[1] := WORD (16 * nextsect + %18)
      ELSE
        templ[1] := %18 + SIZEOF SEG
      FI
      ladd(#templ, #seek_bytes, #seek_bytes)
    ELSE
      ofilerr(7)
    FI
    tempb := SEEK(6, seek_bytes[0], seek_bytes[1], 0)
    oseekchk(tempb)
    readfile(6, #objbuffer[0], %80)
    objcount := 0
    tempb := SEEK(6, seek_bytes[0], seek_bytes[1], 0)
    oseekchk(tempb)
  END oseek

  rseekchk PROCEDURE (RCODE BYTE)
  ENTRY
    IF RCODE <> %80 THEN
      iolun := 8
      ioerrn := tempb
      fatal(4)
    FI
  END rseekchk

  rseek PROCEDURE (k BYTE, v WORD)
  ENTRY
    writefile(8, #relbuffer[0], relcount)
    IF k
    CASE 5 THEN
      seek_bytes[0] := 0
      seek_bytes[1] := 0
    CASE 2 THEN
      ocalcoffset(v)
      IF seek_bytes[1] AND 1 <> 0 THEN
        templ[1] := 1
        templ[0] := 0
        ladd(#templ, #seek_bytes, #seek_bytes)
      FI
    CASE 6 THEN
      seek_bytes[0] := imsiz[0]
      seek_bytes[1] := imsiz[1]
    ELSE
      ofilerr(%0C)
    FI
    tempb := SEEK(8, seek_bytes[0], seek_bytes[1], 0)
    rseekchk(tempb)
    IF k
    CASE 5 2 THEN
      readfile(8, #relbuffer[0], %80)
      tempb := SEEK(8, seek_bytes[0], seek_bytes[1], 0)
      rseekchk(tempb)
    FI
    relcount := 0
  END rseek

  oputbegsec PROCEDURE (s BYTE)
  ENTRY
    currentsection := s
  END oputbegsec

  oputlocnt PROCEDURE (k BYTE, v WORD)
  ENTRY
    IF k
    CASE %11 THEN ofilerr(8)
    CASE %10 THEN
    ELSE
      ofilerr(4)
    FI
    IF sectab[currentsection].e <> 2 THEN
      rseek(2, v)
      oseek(2, v)
    FI
    sectab[currentsection].c := v
  END oputlocnt

  oputmess PROCEDURE
  ENTRY
    tempb := getifilebyte
    DO
      tempw := WORD getifilebyte
      tempb -= 1
      IF tempb = 0 THEN EXIT FI
    OD
  END oputmess

  assigntype PROCEDURE (k BYTE) RETURNS (r BYTE)
  ENTRY
    r := 0
    IF segmode = TRUE ANDIF k <> 4 THEN r := r OR %40 FI
    IF k
    CASE 4 THEN r := r OR %1E
    CASE 7 THEN r := r OR %20
    CASE 6 THEN r := r OR 1 OR %20
    CASE 5 %0E THEN
      IF k = 5 THEN r := r OR %20 FI
      IF sectab[symptr1^.vhi].e
      CASE 0 THEN r := r OR 2
      CASE 1 THEN r := r OR 3
      CASE 2 THEN r := r OR 4
      FI
    ELSE
      ofilerr(8)
    FI
  END assigntype

  revword PROCEDURE (w WORD) RETURNS (r WORD)
  ENTRY
    IF HILO = 1 THEN
      r := w
    ELSE
      r := w / 256 + w * 256
    FI
  END revword

  oputsym PROCEDURE (k BYTE, s BYTE, n WORD) RETURNS (RET_BYTE WORD)
  ENTRY
    osymptr := PNREC (#objbuffer[objchk(14)])
    symptr1 := findsym2(n)
    symnamsize := symptr1^.len AND %7F
    barrptr := PNR symptr1
    symbyteptr := #barrptr^.name[0]
    hiword := 0
    osymptr^.b5 := 0
    IF segmode = TRUE THEN
      IF k
      CASE 4 THEN
        osymptr^.b5 := s
        hiword := WORD s * 256
        loword := sectab[s].b
      CASE 5 6 7 %0E THEN
        IF symptr1^.kind
        CASE %71 %6F %6E THEN symptr1 := findsym2(symptr1^.vlo)
        FI
        IF k <> 7 THEN
          osymptr^.b5 := BYTE symptr1^.vhi
          hiword := symptr1^.vhi * 256
        FI
        loword := symptr1^.vlo
      ELSE
        ofilerr(9)
      FI
    ELSE
      IF k
      CASE 4 THEN loword := sectab[s].b
      CASE 5 6 7 %0E THEN
        IF symptr1^.kind
        CASE %71 %6F %6E THEN symptr1 := findsym2(symptr1^.vlo)
        FI
        loword := symptr1^.vlo
        IF k = 5 ORIF k = %0E THEN loword += sectab[symptr1^.vhi].b FI
      ELSE
        ofilerr(9)
      FI
    FI
    osymptr^.w0 := revword(hiword)
    osymptr^.w2 := revword(loword)
    osymptr^.b4 := assigntype(k)
    osymbyts := 6
    osymbyteptr := PB (WORD osymptr + 6)
    IF symnamsize > 8 THEN
      symnamsize += 1
      osymbyts += 1
      osymbyteptr^ := symnamsize OR %80
      osymbyteptr := INC osymbyteptr
    FI
    osymsize := symnamsize + 6
    DO
      IF osymbyts MOD 14 = 0 THEN osymbyteptr := PB (#objbuffer[objchk(14)]) FI
      osymbyteptr^ := symbyteptr^
      osymbyteptr := INC osymbyteptr
      symbyteptr := INC symbyteptr
      osymbyts += 1
      IF osymbyts = osymsize THEN EXIT FI
    OD
    DO
      IF osymbyts MOD 14 = 0 THEN EXIT FI
      osymbyteptr^ := 0
      osymbyteptr := INC osymbyteptr
      osymbyts += 1
    OD
    RET_BYTE := WORD osymbyts / 14
  END oputsym

  oputosymsiz PROCEDURE
  ENTRY
    oseek(0, %FF)
    header := PHDR (#objbuffer[objchk(%18)])
    header^[6] := revword(osymcnt * 14)
  END oputosymsiz

  scansym PROCEDURE
  LOCAL
    i WORD
    n WORD
    t WORD
    wp ^WORD
    a BYTE
  ENTRY
    i := 0
    wp := #wtab[0]
    DO
      IF i = %07F7 THEN EXIT FI
      IF hashtab[i] >= wp^ THEN
        symptr1 := findsym2(hashtab[i])
        IF symptr1^.kind
        CASE %6E %6B %6F %71 THEN
          IF symptr1^.len AND %7F <> 0 THEN
            IF symptr1^.kind
            CASE %6F %71 THEN
              t := symptr1^.vlo
              symptr1 := findsym2(symptr1^.vlo)
            CASE %6E THEN t := symptr1^.vlo
            ELSE
              t := hashtab[i]
            FI
            a := symptr1^.attr
            IF (8 OR %10 OR %80) AND a = 0 THEN
              IF uoption <> 0 ANDIF a AND %20 <> 0 THEN
                symptr1^.attr := a OR 8
                n := oputsym(7, 0, hashtab[i])
                symptr1 := findsym2(t)
                symptr1^.vlo := osymcnt
                osymcnt := osymcnt + n
              FI
            ELSE
              IF a AND %80 = 0 THEN
                IF a AND %10 <> 0 THEN
                  IF a AND 1 = 0 THEN
                    osymcnt += oputsym(5, 0, hashtab[i])
                  ELSE
                    osymcnt += oputsym(6, 0, hashtab[i])
                  FI
                ELSE
                  IF a AND 8 <> 0 THEN
                    n := oputsym(7, 0, hashtab[i])
                    symptr1 := findsym2(t)
                    symptr1^.vlo := osymcnt
                    osymcnt := osymcnt + n
                  FI
                FI
              FI
            FI
          FI
        FI
      FI
      i += 1
    OD
  END scansym

  oputsyms PROCEDURE
  ENTRY
    oseek(3, %FF)
    tempb := 0
    IF nextsect > 0 THEN
      DO
        IF sectab[tempb].a <> %FFFF THEN osymcnt += oputsym(4, tempb, sectab[tempb].a) FI
        tempb += 1
        IF tempb = nextsect THEN EXIT FI
      OD
    FI
    scansym
    oputosymsiz
  END oputsyms

  oputsegt PROCEDURE
  ENTRY
    tempb := 0
    DO
      IF tempb = nextsect THEN EXIT FI
      osegtptr := PSEG (#objbuffer[objchk(%10)])
      osegtptr^.b0 := 0
      osegtptr^.b1 := 0
      osegtptr^.b2 := 0
      osegtptr^.b3 := 0
      osegtptr^.w4 := 0
      osegtptr^.w6 := 0
      osegtptr^.w8 := 0
      osegtptr^.wa := 0
      osegtptr^.wc := 0
      osegtptr^.we := 0
      IF segmode = TRUE THEN
        osegtptr^.b0 := tempb
        IF sectab[tempb].e
        CASE 0 THEN
          osegtptr^.w4 := revword(sectab[tempb].f)
          osegtptr^.wa := revword(1)
        CASE 1 THEN
          osegtptr^.w6 := revword(sectab[tempb].f)
          osegtptr^.wa := revword(2)
        CASE 2 THEN
          osegtptr^.w8 := revword(sectab[tempb].f)
          osegtptr^.wa := revword(4)
        FI
      ELSE
        osegtptr^.b0 := 0
        osegtptr^.w4 := revword(codesiz[1])
        osegtptr^.w6 := revword(datasiz[1])
        osegtptr^.w8 := revword(bssiz[1])
        osegtptr^.wa := revword(2 OR 4 OR 1)
        EXIT
      FI
      tempb += 1
    OD
  END oputsegt

  modulesize PROCEDURE (n BYTE, s BYTE)
  ENTRY
    templ[0] := 0
    DO
      templ[1] := fixsecsize(sectab[s].f)
      sectab[s].f := templ[1]
      IF sectab[s].e
      CASE 0 THEN ladd(#templ, #codesiz, #codesiz)
      CASE 1 THEN ladd(#templ, #datasiz, #datasiz)
      CASE 2 THEN ladd(#templ, #bssiz, #bssiz)
      FI
      s += 1
      IF s = n THEN EXIT FI
    OD
    ladd(#codesiz, #datasiz, #imsiz)
  END modulesize

  setupaddresses PROCEDURE
  ENTRY
    tempb := 0
    DO
      IF segmode = TRUE THEN
        sectab[tempb].b := 0
      ELSE
        IF sectab[tempb].e
        CASE 0 THEN
          sectab[tempb].b := codeoffset
          codeoffset += sectab[tempb].f
        CASE 1 THEN
          sectab[tempb].b := dataoffset
          dataoffset += sectab[tempb].f
        CASE 2 THEN
          sectab[tempb].b := datasiz[1] + bssoffset
          bssoffset += sectab[tempb].f
        FI
      FI
      sectab[tempb].c := 0
      tempb += 1
      IF tempb = nextsect THEN EXIT FI
    OD
  END setupaddresses

  oputheader PROCEDURE
  ENTRY
    header := PHDR (#objbuffer[objchk(%18)])
    IF segmode = TRUE THEN
      header^[0] := revword(%E607)
      header^[5] := revword(WORD nextsect * 16)
    ELSE
      header^[0] := revword(%E711)
      header^[5] := revword(%10)
    FI
    header^[1] := revword(imsiz[0])
    header^[2] := revword(imsiz[1])
    header^[3] := revword(bssiz[0])
    header^[4] := revword(bssiz[1])
    header^[7] := 0
    header^[8] := 0
    header^[9] := 0
    header^[10] := 0
    header^[11] := 0
  END oputheader

  p7462 PROCEDURE
  ENTRY
    IF obj = TRUE THEN objbuffer[objchk(1)] := 0 FI
    rputbyte(0)
  END p7462

  p749a PROCEDURE
  ENTRY
    IF segmode = TRUE THEN
      tempw := WORD (nextsect * 16 + %18)
    ELSE
      tempw := 2 * 16 + %18
    FI
    rel := 0
    DO
      IF tempw = 0 THEN EXIT FI
      p7462
      tempw -= 1
    OD
    tempb := 0
    tempw := 1
    seek_bytes[0] := 0
    seek_bytes[1] := 1
    DO
      IF tempb = 2 THEN EXIT FI
      templ[0] := 0
      templ[1] := 0
      DO
        IF templ[0] = imsiz[0] ANDIF templ[1] = imsiz[1] THEN EXIT FI
        p7462
        ladd(#seek_bytes, #templ, #templ)
      OD
      rel := TRUE
      tempb += 1
    OD
    seek_bytes[1] := 0
    rseek(5, %FFFF)
    oseek(0, %FFFF)
  END p749a

  oputmod PROCEDURE
  ENTRY
    modulesize(nextsect, 0)
    IF OUTKIND <> 1 ANDIF OUTKIND <> 2 THEN p749a FI
    oputheader
    oputsegt
    setupaddresses
  END oputmod

  p75ac PROCEDURE
  ENTRY
    templ[0] := 0
    DO
      templ[1], x640d := get(8, #relbuffer[0], %80)
      IF x640d = %80 ORIF x640d = %C9 THEN
        IF templ[1] > 0 THEN
          ladd(#templ, #relsiz, #relsiz)
          writefile(6, #relbuffer[0], templ[1])
        FI
        IF x640d = %C9 THEN EXIT FI
      ELSE
        ofilerr(6)
        EXIT
      FI
    OD
    IF UNIX = 0 ANDIF (relsiz[0] <> imsiz[0] ORIF relsiz[1] <> imsiz[1]) THEN ofilerr(%0B) FI
  END p75ac

  oputendmod PROCEDURE
  ENTRY
    rseek(6, %FF)
    oseek(4, %FF)
    rseek(5, %FF)
    p75ac
  END oputendmod

  inip2f PROCEDURE
  ENTRY
    IF mlist = TRUE THEN fopen(5, #lstfnb[0], 1) FI
    IF obj = TRUE THEN fopen(6, #objfnb[0], 1) FI
    fopen(8, #relfnb[0], 1)
    IF ifileflg = TRUE THEN
      IF SEEK(7, 0, 0, 0) <> %80 THEN ofilerr(%0E) FI
      readfile(7, #ifilebuf[0], %100)
    FI
    IF SEEK(4, 0, 0, 0) <> %80 THEN ofilerr(%0C) FI
  END inip2f
END sout

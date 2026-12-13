! aout2.p: /lib/as2 0x5efa..0x7682 (PLZ/SYS), the fifth module of the overlay of pass 2 of as2, with its data
  0x63de..0x65ea: the output in a.out: the object buffer (unit 6) and the relocation buffer (unit 8), the
  relocation records, the positions in the object file (SEEK), the symbol table (entries of 14 bytes), the
  segment table and the plineb (E607 segmented, E711 not), the relocation file copied behind the code. !

aout2 MODULE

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
  align PROCEDURE (WORD) RETURNS (WORD)
  fatal PROCEDURE (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  get PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  ofilerr PROCEDURE (BYTE)
  findsym2 PROCEDURE (WORD) RETURNS (PSYM)
  getifilebyte PROCEDURE RETURNS (BYTE)
  writefile PROCEDURE (BYTE ^BYTE WORD)
  p7e30 PROCEDURE (BYTE ^BYTE WORD)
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

GLOBAL
  x63de PNR
  bssoffset WORD
  bssiz LW
  codeoffset WORD
  codesiz LW
  dataoffset WORD
  datasiz LW
  header PHDR
  x63f4 WORD
  imsiz LW
  x63fa WORD
  x63fc WORD
  x63fe WORD
  orepcnt BYTE
  x6402 PSEG
  x6404 PB
  x6406 BYTE
  osymcnt WORD
  x640a PNREC
  x640c BYTE
  x640d BYTE
  rel BYTE := TRUE
  relbuffer ARRAY [128 BYTE]
  relcount WORD
  x6492 LW
  relword WORD
  seek_bytes LW
  x649c WORD
  x649e PB
  symptr1 PSYM
  x64a2 BYTE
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

  p5f4a PROCEDURE (w WORD)
  ENTRY
    rputbyte(BYTE (w / 256))
    rputbyte(BYTE w)
  END p5f4a

  objchk PROCEDURE (n BYTE) RETURNS (r WORD)
  ENTRY
    IF WORD n + objcount > %80 THEN
      writefile(6, #objbuffer[0], objcount)
      objcount := 0
    FI
    r := objcount
    objcount += WORD n
  END objchk

  p5fcc PROCEDURE (c BYTE)
  ENTRY
    IF obj = TRUE THEN
      IF sectab[currentsection].e <> 2 THEN
        objbuffer[objchk(1)] := c
        IF sectab[currentsection].c AND 1 = 0 THEN p5f4a(relword) FI
        sectab[currentsection].c += 1
      ELSE
        ofilerr(%54)
      FI
    FI
  END p5fcc

  p604c PROCEDURE (w WORD)
  ENTRY
    p5fcc(BYTE (w / 256))
    p5fcc(BYTE w)
  END p604c

  p6072 PROCEDURE
  ENTRY
    relword := 0
  END p6072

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

  p6128 PROCEDURE (op BYTE, s BYTE, c BYTE)
  ENTRY
    IF op
    CASE %32 THEN p6072
    CASE %33 THEN ofilerr(%0A)
    ELSE
      ofilerr(1)
    FI
    DO
      p5fcc(c)
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END p6128

  p6182 PROCEDURE (op BYTE, s BYTE, w WORD)
  ENTRY
    IF op
    CASE %34 THEN p6072
    CASE %35 THEN
      x63fe := relocate(s)
      w += x63fe
    ELSE
      ofilerr(3)
    FI
    DO
      p604c(w)
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END p6182

  p61e8 PROCEDURE (op BYTE, hi WORD, lo WORD)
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
          p604c(%8000)
          relword := lo OR 8
          p604c(hi)
        CASE %A3 %E3 %B3 THEN
          relword := lo OR %0A
          IF hi > %FF THEN
            ofilerr(%E2)
            hi := hi AND %FF
          FI
          p604c(hi OR 0)
        CASE %63 THEN
          relword := lo OR 9
          p604c(%8000)
        CASE %33 THEN
          relword := lo OR 8
          p604c(hi)
        ELSE
          ofilerr(%0F)
        FI
      ELSE
        IF op = %23 THEN
          relword := lo OR 8
          p604c(hi)
        ELSE
          ofilerr(5)
        FI
      FI
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END p61e8

  p631a PROCEDURE (op BYTE, s BYTE, a WORD, b WORD)
  ENTRY
    DO
      p6072
      IF op
      CASE %36 THEN
        p604c(a)
        p6072
        p604c(b)
      CASE %37 THEN
        p604c(a)
        p6182(%35, s, b)
      CASE %23 THEN
        p604c(0)
        p61e8(%23, a, b)
      ELSE
        ofilerr(2)
      FI
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END p631a

  p63aa PROCEDURE (k BYTE, s BYTE, v WORD)
  ENTRY
    IF k AND 1 <> 0 THEN p6072 ELSE tempw := relocate(s) FI
    x649c := WORD s * 256 OR %8000
    DO
      IF k
      CASE 0 1 THEN
        relword := relword OR %11
        p604c(x649c)
        relword := relword AND %FFEF OR 1
        p604c(v)
      CASE 2 3 THEN
        relword := relword OR %11
        p604c(x649c)
      CASE 4 5 THEN
        relword := relword OR 1
        p604c(v)
      CASE 6 8 %0A 7 9 %0B THEN
        relword := relword OR %21
        p604c(WORD s * 256 OR v AND %FF)
      ELSE
        ofilerr(%0D)
      FI
      IF orepcnt = 0 THEN EXIT FI
      orepcnt -= 1
    OD
  END p63aa

  oputrep PROCEDURE (n BYTE)
  ENTRY
    orepcnt := n - 1
  END oputrep

  p64c4 PROCEDURE (v WORD)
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
  END p64c4

  p659a PROCEDURE (RCODE BYTE)
  ENTRY
    IF RCODE <> %80 THEN
      iolun := 6
      ioerrn := tempb
      fatal(4)
    FI
  END p659a

  p65c6 PROCEDURE (k BYTE, v WORD)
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
      CASE 2 THEN p64c4(v)
      CASE 3 THEN ladd(#seek_bytes, #seek_bytes, #seek_bytes)
      FI
      IF segmode = TRUE THEN
        templ[1] := WORD (BYTE (WORD nextsect * WORD (BYTE SIZEOF SEG)) + %18)
      ELSE
        templ[1] := %18 + SIZEOF SEG
      FI
      ladd(#templ, #seek_bytes, #seek_bytes)
    ELSE
      ofilerr(7)
    FI
    tempb := SEEK(6, seek_bytes[0], seek_bytes[1], 0)
    p659a(tempb)
    p7e30(6, #objbuffer[0], %80)
    objcount := 0
    tempb := SEEK(6, seek_bytes[0], seek_bytes[1], 0)
    p659a(tempb)
  END p65c6

  rseekchk PROCEDURE (RCODE BYTE)
  ENTRY
    IF RCODE <> %80 THEN
      iolun := 8
      ioerrn := tempb
      fatal(4)
    FI
  END rseekchk

  p6728 PROCEDURE (k BYTE, v WORD)
  ENTRY
    writefile(8, #relbuffer[0], relcount)
    IF k
    CASE 5 THEN
      seek_bytes[0] := 0
      seek_bytes[1] := 0
    CASE 2 THEN
      p64c4(v)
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
      p7e30(8, #relbuffer[0], %80)
      tempb := SEEK(8, seek_bytes[0], seek_bytes[1], 0)
      rseekchk(tempb)
    FI
    relcount := 0
  END p6728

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
      p6728(2, v)
      p65c6(2, v)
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

  p68fc PROCEDURE (k BYTE) RETURNS (r BYTE)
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
  END p68fc

  revword PROCEDURE (w WORD) RETURNS (r WORD)
  ENTRY
    IF HILO = 1 THEN
      r := w
    ELSE
      r := w / 256 + w * 256
    FI
  END revword

  p6a3a PROCEDURE (k BYTE, s BYTE, n WORD) RETURNS (RET_BYTE WORD)
  ENTRY
    x640a := PNREC (#objbuffer[objchk(14)])
    symptr1 := findsym2(n)
    x64a2 := symptr1^.len AND %7F
    x63de := PNR symptr1
    x649e := #x63de^.name[0]
    x63f4 := 0
    x640a^.b5 := 0
    IF segmode = TRUE THEN
      IF k
      CASE 4 THEN
        x640a^.b5 := s
        x63f4 := WORD s * 256
        x63fc := sectab[s].b
      CASE 5 6 7 %0E THEN
        IF symptr1^.kind
        CASE %71 %6F %6E THEN symptr1 := findsym2(symptr1^.vlo)
        FI
        IF k <> 7 THEN
          x640a^.b5 := BYTE symptr1^.vhi
          x63f4 := symptr1^.vhi * 256
        FI
        x63fc := symptr1^.vlo
      ELSE
        ofilerr(9)
      FI
    ELSE
      IF k
      CASE 4 THEN x63fc := sectab[s].b
      CASE 5 6 7 %0E THEN
        IF symptr1^.kind
        CASE %71 %6F %6E THEN symptr1 := findsym2(symptr1^.vlo)
        FI
        x63fc := symptr1^.vlo
        IF k = 5 ORIF k = %0E THEN x63fc += sectab[symptr1^.vhi].b FI
      ELSE
        ofilerr(9)
      FI
    FI
    x640a^.w0 := revword(x63f4)
    x640a^.w2 := revword(x63fc)
    x640a^.b4 := p68fc(k)
    x6406 := 6
    x6404 := PB (WORD x640a + 6)
    IF x64a2 > 8 THEN
      x64a2 += 1
      x6406 += 1
      x6404^ := x64a2 OR %80
      x6404 := INC x6404
    FI
    x640c := x64a2 + 6
    DO
      IF x6406 MOD 14 = 0 THEN x6404 := PB (#objbuffer[objchk(14)]) FI
      x6404^ := x649e^
      x6404 := INC x6404
      x649e := INC x649e
      x6406 += 1
      IF x6406 = x640c THEN EXIT FI
    OD
    DO
      IF x6406 MOD 14 = 0 THEN EXIT FI
      x6404^ := 0
      x6404 := INC x6404
      x6406 += 1
    OD
    RET_BYTE := WORD x6406 / 14
  END p6a3a

  oputosymsiz PROCEDURE
  ENTRY
    p65c6(0, %FF)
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
                n := p6a3a(7, 0, hashtab[i])
                symptr1 := findsym2(t)
                symptr1^.vlo := osymcnt
                osymcnt := osymcnt + n
              FI
            ELSE
              IF a AND %80 = 0 THEN
                IF a AND %10 <> 0 THEN
                  IF a AND 1 = 0 THEN
                    osymcnt += p6a3a(5, 0, hashtab[i])
                  ELSE
                    osymcnt += p6a3a(6, 0, hashtab[i])
                  FI
                ELSE
                  IF a AND 8 <> 0 THEN
                    n := p6a3a(7, 0, hashtab[i])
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
    p65c6(3, %FF)
    tempb := 0
    IF nextsect > 0 THEN
      DO
        IF sectab[tempb].a <> %FFFF THEN osymcnt += p6a3a(4, tempb, sectab[tempb].a) FI
        tempb += 1
        IF tempb = nextsect THEN EXIT FI
      OD
    FI
    scansym
    oputosymsiz
  END oputsyms

  p6fdc PROCEDURE
  ENTRY
    tempb := 0
    DO
      IF tempb = nextsect THEN EXIT FI
      x6402 := PSEG (#objbuffer[objchk(%10)])
      x6402^.b0 := 0
      x6402^.b1 := 0
      x6402^.b2 := 0
      x6402^.b3 := 0
      x6402^.w4 := 0
      x6402^.w6 := 0
      x6402^.w8 := 0
      x6402^.wa := 0
      x6402^.wc := 0
      x6402^.we := 0
      IF segmode = TRUE THEN
        x6402^.b0 := tempb
        IF sectab[tempb].e
        CASE 0 THEN
          x6402^.w4 := revword(sectab[tempb].f)
          x6402^.wa := revword(1)
        CASE 1 THEN
          x6402^.w6 := revword(sectab[tempb].f)
          x6402^.wa := revword(2)
        CASE 2 THEN
          x6402^.w8 := revword(sectab[tempb].f)
          x6402^.wa := revword(4)
        FI
      ELSE
        x6402^.b0 := 0
        x6402^.w4 := revword(codesiz[1])
        x6402^.w6 := revword(datasiz[1])
        x6402^.w8 := revword(bssiz[1])
        x6402^.wa := revword(2 OR 4 OR 1)
        EXIT
      FI
      tempb += 1
    OD
  END p6fdc

  modulesize PROCEDURE (n BYTE, s BYTE)
  ENTRY
    templ[0] := 0
    DO
      templ[1] := align(sectab[s].f)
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

  p7264 PROCEDURE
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
  END p7264

  p735e PROCEDURE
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
  END p735e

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
    p6728(5, %FFFF)
    p65c6(0, %FFFF)
  END p749a

  p7572 PROCEDURE
  ENTRY
    modulesize(nextsect, 0)
    IF OUTKIND <> 1 ANDIF OUTKIND <> 2 THEN p749a FI
    p735e
    p6fdc
    p7264
  END p7572

  p75ac PROCEDURE
  ENTRY
    templ[0] := 0
    DO
      templ[1], x640d := get(8, #relbuffer[0], %80)
      IF x640d = %80 ORIF x640d = %C9 THEN
        IF templ[1] > 0 THEN
          ladd(#templ, #x6492, #x6492)
          writefile(6, #relbuffer[0], templ[1])
        FI
        IF x640d = %C9 THEN EXIT FI
      ELSE
        ofilerr(6)
        EXIT
      FI
    OD
    IF UNIX = 0 ANDIF (x6492[0] <> imsiz[0] ORIF x6492[1] <> imsiz[1]) THEN ofilerr(%0B) FI
  END p75ac

  oputendmod PROCEDURE
  ENTRY
    p6728(6, %FF)
    p65c6(4, %FF)
    p6728(5, %FF)
    p75ac
  END oputendmod
END aout2

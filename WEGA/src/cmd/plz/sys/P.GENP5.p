! P.GENP5.p: /usr/bin/plzsys 0x37e0..0x3ef8 (PLZ/SYS), its data 0x0494..0x0546: the code of a procedure goes to the
  temporary file, cut into records; constants of LONG type and the tables of CASE get records of their own !

genp5 MODULE

CONSTANT
  QRET := %54

TYPE
  PB ^BYTE

EXTERNAL
  putzn PROCEDURE (WORD)
  store_opc PROCEDURE (BYTE WORD)
  store_ext PROCEDURE (BYTE BYTE BYTE WORD)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  put PROCEDURE (BYTE PB WORD)
  putchr PROCEDURE (BYTE BYTE)
  puttext PROCEDURE (BYTE PB)
  putdec PROCEDURE (BYTE PB)
  addptr PROCEDURE (PB WORD) RETURNS (PB)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  trace PROCEDURE (BYTE)
  prev_jp BYTE
  warned BYTE
  nerrors WORD
  tracing BYTE
  lumsg BYTE
  lutmp BYTE
  codeptr PB
  codebuf ARRAY [1000 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP5.p%T1.1 11/05/81 10:26:03 - 87wega3.2c.%00'
  ghrec BYTE := %0C  ! a record without code (putghost) !
  ghlen BYTE
  ghbyte BYTE
  skrec BYTE := %0C
  sklen BYTE := 3
  sktag BYTE
  skhi BYTE
  sklo BYTE
  cdrec BYTE := %41  ! the record of code !
  cdlen BYTE
  y04D0 ARRAY [2 BYTE] := [%20 0]
  parec BYTE := %0C  ! the record of a parameter !
  palen BYTE := 6
  pakind BYTE
  pabase BYTE
  pasize WORD
  paoff WORD
  pcrec BYTE := %0C  ! the record of the numbers of parameters !
  pclen BYTE := 2
  pcin BYTE
  pcout BYTE
  tx6 ARRAY [* BYTE] := 'ghost_f6 error%R/'
  tx2err ARRAY [* BYTE] := 'ghost_f2 error%R/'
  txcase ARRAY [* BYTE] := 'case error%R/'

INTERNAL

  ! Behind a number of one or two bytes. !
  skipnum PROCEDURE (p PB) RETURNS (r WORD)
  ENTRY
    r := WORD INC p
    IF p^ AND %80 <> 0 THEN r += 1 FI
  END skipnum

  ! A record of n bytes of code. !
  putcode PROCEDURE (p PB, n WORD)
  LOCAL
    i WORD
  ENTRY
    cdlen := BYTE n
    put(lutmp, #cdrec, 3)
    put(lutmp, p, n)
    IF tracing <> 0 THEN
      i := 0
      DO
        IF i >= n THEN EXIT FI
        putdec(lumsg, PB (WORD p^))
        p := INC p
        i += 1
      OD
      putchr(lumsg, %0D)
    FI
  END putcode

  ! The table of a CASE. !
  putcases PROCEDURE (p PB, size WORD) RETURNS (q PB)
  LOCAL
    n WORD
  ENTRY
    q := p
    n := WORD q^
    IF n >= %80 THEN
      q := INC q
      n := (n - %80) * %0100 + WORD q^
    FI
    q := INC q
    n := subptr(q, p) + (size + 2) * n
    q := addptr(p, n)
    DO
      IF n <= %FF THEN EXIT FI
      putcode(p, %FF)
      p := addptr(p, %FF)
      n -= %FF
    OD
    putcode(p, n)
  END putcases

  ! The record of a code without machine code. !
  putghost PROCEDURE (p PB) RETURNS (q PB)
  LOCAL
    size WORD
  ENTRY
    size := 0
    ghlen := 1
    q := INC p
    IF p^
    CASE %3C THEN
      ghlen := q^
      IF q^ <> 0 THEN
        error(242)
        puttext(lumsg, #tx6[0])
      FI
      q := INC q
    CASE %37 THEN
      ghbyte := 0
    CASE %4A THEN
      IF q^
      CASE 1 THEN
        ghbyte := 4
      CASE 2 THEN
        ghbyte := 8
      CASE 4 THEN
        sktag := %10
        q := INC q
        skhi := q^
        q := INC q
        sklo := q^
        q := INC q
        put(lutmp, #skrec, WORD sklen + 2)
        RETURN
      ELSE
        error(242)
        puttext(lumsg, #tx2err[0])
      FI
      q := INC q
    ELSE
      ghbyte := p^ - %0A
      IF ghbyte
      CASE 2 THEN
        size := 1
      CASE 1 THEN
        size := 2
      CASE 3 THEN
        size := 4
      ELSE
        error(242)
        puttext(lumsg, #txcase[0])
      FI
    FI
    put(lutmp, #ghrec, WORD ghlen + 2)
    IF size <> 0 THEN q := putcases(q, size) FI
  END putghost

  ! Behind a code with the prefix %3E. !
  skipwide PROCEDURE (p PB) RETURNS (r WORD)
  LOCAL
    op BYTE
  ENTRY
    r := WORD p
    op := p^
    IF op = %20 ORIF op >= %80 ANDIF %80 + %10 >= op ORIF op = %94 ORIF op = %96 THEN
      r += 1
    ELSE
      IF op >= %21 ANDIF op <= %23 ORIF op >= %A8 ANDIF %F0 + 8 > op THEN
        r += 2
      ELSE
        IF op >= %28 ANDIF op <= %30 THEN
          r += 1
          r := skipnum(PB r)
          r += 1
        ELSE
          IF op >= %98 ANDIF op < %A8 ORIF op >= %70 ANDIF op < %80 THEN
            r += 2
            r := skipnum(PB r)
          ELSE
            error(241)
          FI
        FI
      FI
    FI
  END skipwide

  ! As many codes as fit into a record. !
  coderun PROCEDURE (p PB) RETURNS (q PB, n WORD, ghost BYTE)
  LOCAL
    back WORD
    stop PB
    op BYTE
  ENTRY
    q := p
    stop := addptr(p, %FF - 5)
    ghost := 0
    back := 0
    DO
      IF q <> codeptr THEN
        op := q^
        IF op
        CASE %37 %3C %4A THEN
          ghost := 1
        ELSE
          IF op < %3A ORIF op >= %3F ANDIF op <= %42 ORIF op >= %80 ANDIF op < %A8 THEN
            q := INC q
          ELSE
            IF op = %3A THEN
              q := INC q
              IF q^
              CASE %0C %0B %0D THEN
                ghost := 1
                back := 1
                EXIT
              FI
              q := INC q
              op := q^
              q := PB skipnum(q)
              IF op >= %0F ANDIF op <= %11 THEN q := INC q FI
            ELSE
              IF op = %3B THEN
                q := INC INC q
              ELSE
                IF op = %3D THEN
                  q := INC INC INC INC INC q
                ELSE
                  IF op = %3E THEN
                    q := INC q
                    q := PB skipwide(q)
                  ELSE
                    IF op < %80 THEN
                      q := INC q
                      q := PB skipnum(q)
                    ELSE
                      q := INC INC q
                    FI
                  FI
                FI
              FI
            FI
          FI
          IF q <= stop THEN REPEAT FI
        FI
      FI
      EXIT
    OD
    n := subptr(q, p) - back
  END coderun

GLOBAL

  ! The code of a procedure in records. !
  writecode PROCEDURE
  LOCAL
    p PB
    n WORD
    q PB
    ghost BYTE
  ENTRY
    empty3
    IF tracing = 1 THEN putchr(lumsg, %0D) FI
    p := #codebuf[1]
    n := subptr(codeptr, #codebuf[1])
    DO
      q, n, ghost := coderun(p)
      IF n > 0 THEN putcode(p, n) FI
      IF q = codeptr THEN EXIT FI
      IF ghost = 1 THEN q := putghost(q) FI
      p := q
    OD
  END writecode

  ! The record of a parameter or result. !
  putparm PROCEDURE (kind BYTE, base BYTE, size WORD, off WORD)
  ENTRY
    pakind := kind
    pabase := base
    pasize := size
    paoff := off
    put(lutmp, #parec, WORD palen + 2)
  END putparm

  ! The record of their numbers. !
  putparmcnt PROCEDURE (nin BYTE, nout BYTE)
  ENTRY
    pcin := nin
    pcout := nout
    put(lutmp, #pcrec, WORD pclen + 2)
  END putparmcnt

  ! The end code of a procedure, n the size of its frame. !
  endproc PROCEDURE (n WORD)
  ENTRY
    trace(%F6)
    empty3
    IF prev_jp = 1 THEN
      IF warned = 1 ANDIF nerrors = 0 THEN errorp(8) FI
      prev_jp := 0
    FI
    IF n = 0 THEN
      store_opc(%34, 0)
    ELSE
      store_ext(0, QRET, %34, n)
      putzn(n)
    FI
  END endproc

END genp5

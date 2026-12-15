! P.GENP2.p: /usr/bin/plzsys 0x1dc0..0x28ba (PLZ/SYS), its data 0x02ec..0x03d8: the codes of variables, operators and
  calls: a load or store takes the address code before it back and becomes one code with the address !

genp2 MODULE

CONSTANT
  OGLOBAL := 0
  BBYTE := 1
  OINTERN := 1
  BWORD := 2
  OEXTERN := 2
  BLONG := 3
  BSHORT := 4
  BINT := 5
  PLUS := 5
  BLINT := 6
  MINUS := 6
  BPTR := 7
  STAR := 7
  SLASH := 8
  BCONST := %0B
  KOR := %2C
  QADD := %31
  QSUB := %32
  KAND := %37
  KABS := %38
  KDEC := %39
  KINC := %3B
  KMOD := %3C
  KNOT := %3D
  KXOR := %3E
  QLDIL := %3F
  QSTIL := %40
  QADDL := %41
  QSUBL := %42
  QLDMM := %4B
  QSTMM := %4C
  QCALLWG := %4F
  QCALLBG := %50
  QCALLWE := %51
  QCALLBE := %52
  QMOVM := %55
  QINC := %69
  QIXA := %6E
  QLDAWE := %6F
  QLDAWG := %70
  QLDAWL := %71
  QLDC := %7F

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]
  TW ARRAY [2 BYTE]

EXTERNAL
  putz PROCEDURE (BYTE)
  putzw PROCEDURE (WORD)
  putzn PROCEDURE (WORD)
  store_opc PROCEDURE (BYTE WORD)
  store_ext PROCEDURE (BYTE BYTE BYTE WORD)
  backup PROCEDURE
  store_pseudo PROCEDURE (BYTE WORD)
  getw PROCEDURE (PB) RETURNS (WORD)
  putwat PROCEDURE (PB WORD)
  addlong PROCEDURE (PB)
  putconst PROCEDURE (WORD WORD POBJ)
  addoffset PROCEDURE (WORD)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  compatible PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  trace PROCEDURE (BYTE)
  opc1 BYTE
  opc2 BYTE
  opc3 BYTE
  rand1 WORD
  ptr1 PB
  ptr2 PB
  ptr3 PB
  pc WORD
  nerrors WORD
  codeptr PB
  casestk PB
  codebuf ARRAY [1000 BYTE]
  tword POBJ
  tconst POBJ
  tnil POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP2.p%T1.1 11/05/81 10:20:42 - 87wega3.2c.%00'
  ldext ARRAY [3 TW] := [['y' 'y'] ['x' 'x'] ['G' 'G']]  ! the codes of a load by size (1, 2, 4 bytes): external !
  ldglob ARRAY [3 TW] := [[%7B 6] [%7A 5] [%48 %12]]  ! data of the module, the second for addresses from %8000 !
  ldloc ARRAY [3 TW] := [[%10 %7D] [0 %7C] ['I' 'I']]  ! frame: short offsets, long ones !
  stext ARRAY [3 TW] := [['s' 's'] ['r' 'r'] ['D' 'D']]  ! the codes of a store !
  stglob ARRAY [3 TW] := [[%75 9] [%74 8] [%45 %13]]
  stloc ARRAY [3 TW] := [['w' 'w'] ['v' 'v'] ['F' 'F']]

INTERNAL

  ! Loads through the address on the stack. !
  loadind PROCEDURE (size BYTE)
  ENTRY
    IF size = 4 THEN
      store_opc(QLDIL, 0)
    ELSE
      store_opc(2 - size + %29, 0)
    FI
  END loadind

GLOBAL

  ! Loads the variable whose address the last code gives. !
  load PROCEDURE (size BYTE)
  LOCAL
    adr WORD
    k BYTE
    op BYTE
  ENTRY
    adr := rand1
    IF size = 4 THEN
      k := 2
    ELSE
      k := size - 1
    FI
    IF opc1
    CASE QLDAWE THEN
      backup
      store_opc(ldext[k][0], adr)
      putzn(adr)
    CASE QLDAWG THEN
      backup
      op := ldglob[k][0]
      IF adr < %8000 THEN
        store_opc(op, adr)
      ELSE
        store_ext(%3A, ldglob[k][1], op, adr)
        adr -= %8000
      FI
      putzn(adr)
    CASE QLDAWL THEN
      backup
      op := ldloc[k][1]
      IF adr < %10 ANDIF size <> 4 THEN
        store_ext(0, ldloc[k][0] + BYTE adr, op, adr)
      ELSE
        store_opc(op, adr)
        putzn(adr)
      FI
    CASE QINC THEN
      IF size = 4 THEN
        store_opc(QLDIL, 0)
      ELSE
        backup
        store_opc(2 - size + %6C, adr)
        putzn(adr)
      FI
    CASE QIXA THEN
      IF WORD size = rand1 ANDIF size <> 4 THEN
        backup
        store_opc(2 - size + %2D, 0)
      ELSE
        loadind(size)
      FI
    ELSE
      loadind(size)
    FI
  END load

INTERNAL

  ! Stores through the address on the stack. !
  storeind PROCEDURE (size BYTE)
  ENTRY
    IF size = 4 THEN
      store_opc(QSTIL, 0)
    ELSE
      store_opc(2 - size + %2B, 0)
    FI
  END storeind

GLOBAL

  ! Stores into the variable whose address the last code gives. !
  store PROCEDURE (size BYTE)
  LOCAL
    adr WORD
    k BYTE
    op BYTE
  ENTRY
    adr := rand1
    IF size = 4 THEN
      k := 2
    ELSE
      k := size - 1
    FI
    IF opc1
    CASE QLDAWE THEN
      backup
      store_opc(stext[k][0], adr)
      putzn(adr)
    CASE QLDAWG THEN
      backup
      op := stglob[k][0]
      IF adr < %8000 THEN
        store_opc(op, adr)
      ELSE
        store_ext(%3A, stglob[k][1], op, adr)
        adr -= %8000
      FI
      putzn(adr)
    CASE QLDAWL THEN
      backup
      store_opc(stloc[k][0], adr)
      putzn(adr)
    CASE QINC THEN
      IF size = 4 THEN
        store_opc(QSTIL, 0)
      ELSE
        backup
        store_opc(2 - size + %6A, adr)
        putzn(adr)
      FI
    CASE QIXA THEN
      IF WORD size = rand1 ANDIF size <> 4 THEN
        backup
        store_opc(2 - size + %2F, 0)
      ELSE
        storeind(size)
      FI
    ELSE
      storeind(size)
    FI
  END store

INTERNAL

  ! A code for a structure of n bytes; opx for sizes from %8000. !
  structcode PROCEDURE (op BYTE, opx BYTE, n WORD)
  ENTRY
    IF n < %8000 THEN
      IF n <> 0 THEN store_opc(op, n) FI
    ELSE
      store_ext(%3A, opx, op, n)
      n -= %8000
    FI
    putzn(n)
  END structcode

GLOBAL

  ! The address of a structure as its value. !
  loadstruct PROCEDURE (n WORD)
  ENTRY
    structcode(QLDMM, %14, n)
  END loadstruct

  ! Stores the structure on the stack. !
  storestruct PROCEDURE (n WORD)
  ENTRY
    structcode(QSTMM, %15, n)
  END storestruct

  ! Copies a structure of n bytes. !
  copystruct PROCEDURE (n WORD)
  ENTRY
    structcode(QMOVM, %0A, n)
  END copystruct

  ! Whether the last code is the value of a structure, and its place. !
  isstruct PROCEDURE RETURNS (r BYTE, start PB, stop PB)
  ENTRY
    IF opc1 = QLDMM THEN
      r := 1
      start := ptr1
      stop := DEC codeptr
    ELSE
      r := 0
    FI
  END isstruct

  ! Makes the code start .. stop no operations (a structure value that is not needed), or takes it back. !
  dropcode PROCEDURE (start PB, stop PB)
  ENTRY
    IF start^ <> %3A ANDIF start^ <> %4B THEN errorp(247) FI
    IF start = ptr1 THEN
      backup
    ELSE
      IF start = ptr2 THEN
        opc2 := %4A
      ELSE
        IF start = ptr3 THEN opc3 := %4A FI
      FI
      DO
        IF start > stop THEN EXIT FI
        start^ := %39
        start := INC start
      OD
    FI
  END dropcode

  ! The code of a unary operator for a value of the type t; constants are computed at once. !
  unary PROCEDURE (op BYTE, t POBJ, want POBJ) RETURNS (r POBJ)
  LOCAL
    b BYTE
    n WORD
    k BYTE
    wide BYTE
  ENTRY
    trace(%E6)
    empty3
    r := t
    IF r = tconst THEN
      b := basetype(want)
    ELSE
      b := basetype(t)
    FI
    IF op
    CASE KINC KDEC THEN
      IF b <> BPTR ORIF t = tnil THEN
        errorp(151)
      ELSE
        t := t^.link
        IF op = KINC THEN
          addoffset(t^.val)
        ELSE
          addoffset(-t^.val)
        FI
      FI
    ELSE
      IF b < BPTR ORIF b = BCONST THEN
        IF opc1 = QLDC THEN
          n := rand1
          wide := opc1
          backup
          IF op
          CASE KABS THEN
            n := WORD (ABS (INTEGER n))
          CASE KNOT THEN
            n := NOT n
          CASE MINUS THEN
            n := -n
          FI
          putconst(0, n, tword)
        ELSE
          IF op
          CASE KABS THEN
            wide := 9
          CASE KNOT THEN
            wide := %0B
          CASE MINUS THEN
            wide := %0A
          FI
          IF b
          CASE BLONG BLINT BCONST THEN
            k := %16
          ELSE
            k := 0
          FI
          store_ext(%3B, wide + k, wide, 0)
          IF b = BCONST ANDIF k <> 0 THEN addlong(ptr1) FI
        FI
      ELSE
        errorp(151)
      FI
    FI
  END unary

  ! The code of a binary operator; error 150 for types that do not match. !
  binary PROCEDURE (op BYTE, t1 POBJ, t2 POBJ, want POBJ) RETURNS (r POBJ)
  LOCAL
    b BYTE
    k BYTE
    wide BYTE
    uns BYTE
  ENTRY
    trace(%E5)
    empty3
    IF compatible(t1, t2) = 0 THEN
      errorp(150)
    ELSE
      IF t1 = tconst THEN
        r := t2
      ELSE
        r := t1
      FI
      IF r = tconst THEN
        b := basetype(want)
      ELSE
        b := basetype(r)
      FI
      IF b
      CASE BBYTE BWORD THEN
        uns := 1
        wide := 0
      CASE BINT BSHORT THEN
        uns := 0
        wide := 0
      CASE BCONST BLONG THEN
        uns := 1
        wide := %16
      CASE BLINT THEN
        uns := 0
        wide := %16
      ELSE
        errorp(152)
      FI
      IF op
      CASE PLUS THEN
        IF wide = 0 THEN
          store_opc(QADD, 0)
        ELSE
          store_ext(0, QADDL, QADD, 0)
        FI
      CASE MINUS THEN
        IF wide = 0 THEN
          store_opc(QSUB, 0)
        ELSE
          store_ext(0, QSUBL, QSUB, 0)
        FI
      ELSE
        IF op
        CASE STAR THEN
          k := 0
        CASE SLASH THEN
          k := 2
        CASE KMOD THEN
          k := 4
        CASE KAND THEN
          k := 6
          uns := 0
        CASE KOR THEN
          k := 7
          uns := 0
        CASE KXOR THEN
          k := 8
          uns := 0
        ELSE
          errorp(254)
        FI
        store_ext(%3B, k + uns + wide, k, 0)
      FI
      IF b = BCONST ANDIF wide <> 0 THEN addlong(ptr1) FI
    FI
  END binary

  ! The call of the procedure p, size the bytes of its single result. !
  gencall PROCEDURE (p POBJ, size BYTE)
  LOCAL
    op BYTE
    op2 BYTE
    n WORD
  ENTRY
    trace(%E1)
    empty3
    IF p^.kind
    CASE OEXTERN THEN
      IF size = 1 THEN
        op := QCALLBE
      ELSE
        op := QCALLWE
      FI
      store_opc(op, 0)
      putzn(p^.val)
    CASE OINTERN OGLOBAL THEN
      IF size = 1 THEN
        op := %A0
        op2 := QCALLBG
      ELSE
        op := %98
        op2 := QCALLWG
      FI
      n := p^.val
      IF n <= 8 THEN
        store_opc(BYTE n - 1 + op, 0)
      ELSE
        store_opc(op2, 0)
        putzn(n)
      FI
      opc1 := op
    ELSE
      errorp(253)
    FI
    IF size = 4 THEN store_pseudo(3, 0) FI
  END gencall

INTERNAL

  ! A word from the stack at the end of codebuf. !
  casepop PROCEDURE RETURNS (r WORD)
  ENTRY
    casestk := INC INC casestk
    r := getw(casestk)
  END casepop

GLOBAL

  ! A word on the stack at the end of codebuf (the values of a CASE). !
  casepush PROCEDURE (w WORD)
  ENTRY
    putwat(casestk, w)
    casestk := DEC DEC casestk
    IF casestk <= codeptr THEN
      errorp(232)
      codeptr := #codebuf[1]
    FI
  END casepush

  ! The table of a CASE: the values and the jumps to their statements. !
  casetable PROCEDURE (size WORD, n WORD)
  LOCAL
    k WORD
    cnt WORD
    pc0 WORD
  ENTRY
    trace(%E0)
    empty3
    IF nerrors = 0 THEN
      IF size = 4 THEN
        k := 2
      ELSE
        k := 2 - size
      FI
      store_pseudo(%0B, k)
      putzn(n)
      DO
        cnt := casepop
        IF cnt = 0 THEN EXIT FI
        pc0 := casepop
        DO
          IF cnt = 0 THEN EXIT FI
          cnt -= 1
          IF size = 1 THEN
            putz(BYTE casepop)
          ELSE
            IF size = 4 THEN putzw(casepop) FI
            putzw(casepop)
          FI
          putzw(pc0 - (pc + 2))
        OD
      OD
    FI
  END casetable

END genp2

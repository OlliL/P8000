! P.GENP6.p: /usr/bin/plzsys 0x3ef8..0x4930 (PLZ/SYS), its data 0x0546..0x063e: addresses, constants, conversions; the
  queue of constants that were taken as LONG before their type was known; the list of errors of a line !

genp6 MODULE

CONSTANT
  OGLOBAL := 0
  U80 := 0
  OINTERN := 1
  BWORD := 2
  OEXTERN := 2
  BLONG := 3
  BSHORT := 4
  OPARM := 4
  BINT := 5
  BLINT := 6
  OLOCAL := 6
  BPTR := 7
  ORESULT := 7
  BARRAY := 8
  BRECORD := 9
  BCONST := %0B
  QS2I := %35
  QB2W := %36
  QLDCL := %3D
  QMST := %4E
  QENT := %53
  QDEC := %68
  QINC := %69
  QIXA := %6E
  QLDAWE := %6F
  QLDAWG := %70
  QLDAWL := %71
  QLDC2 := %7E
  QLDC := %7F

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]
  PPB ^PB

EXTERNAL
  msbfirst PROCEDURE (WORD) RETURNS (WORD)
  putzw PROCEDURE (WORD)
  putzn PROCEDURE (WORD)
  store_opc PROCEDURE (BYTE WORD)
  storew PROCEDURE (WORD PB)
  store_ext PROCEDURE (BYTE BYTE BYTE WORD)
  backup PROCEDURE
  store_pseudo PROCEDURE (BYTE WORD)
  getw PROCEDURE (PB) RETURNS (WORD)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  trace PROCEDURE (BYTE)
  opc1 BYTE
  opc2 BYTE
  rand1 WORD
  ptr1 PB
  machine BYTE
  noext BYTE
  tpointer POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP6.p%T1.1 11/05/81 10:27:01 - 87wega3.2c.%00'
  longq ARRAY [16 PB]  ! the codes of constants planned as LONG !
  lqget PPB := #longq[0]
  lqput PPB := #longq[0]
  lqcnt BYTE
  convcode ARRAY [5 ARRAY [5 BYTE]] := [[0 %36 %22 %0F 1] [%0C 0 %13 %0D 1] [%23 %35 0 %12 1] [%10 %0E %14 0 1] [1
      ...]]  ! the code of a conversion by the sizes from, to !

GLOBAL

  ! The start code of a procedure, n the frame of its locals. !
  beginproc PROCEDURE (n WORD)
  ENTRY
    trace(%F5)
    empty3
    IF n = 0 THEN
      store_opc(%33, n)
    ELSE
      store_ext(0, QENT, %33, n)
      putzn(n)
    FI
  END beginproc

  ! Space for the results of a call. !
  reserve PROCEDURE (n WORD)
  ENTRY
    trace(%F4)
    empty3
    IF n
    CASE 0 THEN
    CASE 2 THEN
      store_ext(0, %92, %91, n)
    CASE 4 THEN
      store_ext(0, %93, %91, n)
    ELSE
      store_ext(0, QMST, %91, n)
      putzn(n)
    FI
  END reserve

  ! A constant planned as LONG into the queue; error 236 at 16. !
  addlong PROCEDURE (p PB)
  ENTRY
    IF lqcnt = %10 THEN
      error(236)
    ELSE
      lqput^ := p
      lqput := INC lqput
      lqcnt += 1
    FI
  END addlong

INTERNAL

  ! The next one from the queue. !
  nextlong PROCEDURE RETURNS (p PB)
  ENTRY
    IF lqget = lqput THEN
      p := NIL
    ELSE
      p := lqget^
      lqget := INC lqget
      lqcnt -= 1
    FI
  END nextlong

GLOBAL

  ! Empties the queue. !
  clearlongs PROCEDURE RETURNS (empty BYTE)
  ENTRY
    IF lqget = lqput THEN
      empty := 1
    ELSE
      empty := 0
    FI
    lqcnt := 0
    lqput := #longq[0]
    lqget := #longq[0]
  END clearlongs

  ! The type t is known: unless it is LONG the constants of the queue become words and no operations. !
  fixlongs PROCEDURE (t POBJ)
  LOCAL
    n WORD
    p PB
    v WORD
    q PB
    e BYTE
  ENTRY
    IF basetype(t)
    CASE BLONG BLINT THEN
      e := clearlongs
    ELSE
      DO
        q := nextlong
        IF q = NIL THEN EXIT FI
        IF q^
        CASE %3E THEN
          q^ := %39
        CASE %3B THEN
          q := INC q
          q^ -= %16
        CASE %41 THEN
          q^ := %31
        CASE %42 THEN
          q^ := %32
        ELSE
          p := INC INC INC q
          n := msbfirst(getw(p))
          IF INTEGER n < 0 THEN
            v := NOT n
            q^ := %7E
          ELSE
            v := n
            q^ := %7F
          FI
          q := INC q
          IF v < %80 THEN
            storew(v * %0100 + %39, q)
          ELSE
            storew(v OR %8000, q)
          FI
          storew(%3939, INC INC q)
        FI
      OD
    FI
  END fixlongs

  ! The code of a constant of the type t. !
  putconst PROCEDURE (hi WORD, lo WORD, t POBJ)
  LOCAL
    b BYTE
  ENTRY
    trace(%F2)
    empty3
    b := basetype(t)
    IF b = BPTR ANDIF tpointer^.val = 4 THEN b := BLONG FI
    IF noext <> 0 ANDIF b = BCONST THEN b := BWORD FI
    IF b
    CASE BLONG BLINT BCONST THEN
      IF hi = 0 ANDIF lo <= %10 THEN
        store_ext(%3E, BYTE lo + %80, QLDCL, lo)
      ELSE
        IF hi = %FFFF ANDIF lo = %FFFF THEN
          store_ext(%3E, %20, QLDCL, %FFFF)
        ELSE
          store_opc(QLDCL, lo)
          putzw(hi)
          putzw(lo)
        FI
      FI
      IF b = BCONST THEN addlong(ptr1) FI
    ELSE
      IF INTEGER lo >= 0 THEN
        IF lo <= %10 THEN
          store_ext(0, BYTE (lo + %80), QLDC, lo)
        ELSE
          store_opc(QLDC, lo)
          putzn(lo)
        FI
      ELSE
        IF lo = %FFFF THEN
          store_ext(0, %20, QLDC, %FFFF)
        ELSE
          store_ext(0, QLDC2, QLDC, lo)
          putzn(NOT lo)
        FI
      FI
    FI
  END putconst

INTERNAL

  ! The address of an external. !
  extaddr PROCEDURE (n WORD)
  ENTRY
    empty3
    store_opc(QLDAWE, n)
    putzn(n)
  END extaddr

GLOBAL

  ! The address of data of the module. !
  dataadr PROCEDURE (a WORD)
  ENTRY
    trace(%ED)
    empty3
    IF a < %8000 THEN
      store_opc(QLDAWG, a)
      putzn(a)
    ELSE
      store_ext(%3A, 7, QLDAWG, a)
      putzn(a - %8000)
    FI
  END dataadr

INTERNAL

  ! The address of a local, parameter or result. !
  frameadr PROCEDURE (a WORD)
  ENTRY
    empty3
    store_opc(QLDAWL, a)
    putzn(a)
  END frameadr

GLOBAL

  ! The address of the variable o. !
  varaddr PROCEDURE (o POBJ)
  ENTRY
    trace(%EC)
    empty3
    IF o^.kind
    CASE OINTERN OGLOBAL THEN
      dataadr(o^.val)
    CASE OEXTERN THEN
      extaddr(o^.val)
    CASE OLOCAL OPARM ORESULT THEN
      frameadr(o^.val)
    ELSE
      errorp(255)
    FI
  END varaddr

  ! An address by its kind: 0 external, 1 data, 2 frame. !
  addr PROCEDURE (k BYTE, a WORD)
  ENTRY
    IF k
    CASE 0 THEN
      extaddr(a)
    CASE 1 THEN
      dataadr(a)
    CASE 2 THEN
      frameadr(a)
    ELSE
      errorp(255)
    FI
  END addr

  ! U8000S: the pointer on the stack made comparable. !
  segcmp PROCEDURE
  ENTRY
    IF opc1 <> QLDCL THEN store_ext(%3B, %24, %24, 0) FI
  END segcmp

  ! Adds an offset to the address on the stack. !
  addoffset PROCEDURE (n WORD)
  LOCAL
    m WORD
  ENTRY
    trace(%F1)
    empty3
    IF n <> 0 THEN
      m := rand1
      IF opc1
      CASE QINC THEN
        backup
        addoffset(n + m)
      CASE QLDAWG THEN
        backup
        dataadr(n + m)
      CASE QLDAWL THEN
        backup
        frameadr(n + m)
      ELSE
        IF INTEGER n > 0 THEN
          IF INTEGER n <= 4 THEN
            store_ext(0, BYTE (n - 1 + %21), QINC, n)
          ELSE
            store_opc(QINC, n)
            putzn(n)
          FI
        ELSE
          IF INTEGER n >= -4 THEN
            store_ext(0, BYTE ((-n) - 1 + %25), QINC, n)
          ELSE
            store_ext(0, QDEC, QINC, n)
            putzn(-n)
          FI
        FI
      FI
    FI
  END addoffset

  ! Multiplies the index by the size of an element. !
  mulindex PROCEDURE (n WORD)
  LOCAL
    m WORD
  ENTRY
    trace(%EF)
    empty3
    IF opc1 = QLDC THEN
      m := rand1
      backup
      addoffset(m * n)
    ELSE
      store_opc(QIXA, n)
      putzn(n)
    FI
  END mulindex

  ! A SHORT_INTEGER made an INTEGER. !
  extshort PROCEDURE
  ENTRY
    IF machine = U80 THEN
      store_opc(QS2I, 0)
    ELSE
      store_ext(%3B, %22, %22, 0)
    FI
  END extshort

INTERNAL

  ! The size of a type for convcode: 0, 1, 2, 3; pointers 2, structures 4. !
  sizeclass PROCEDURE (t POBJ) RETURNS (r BYTE)
  ENTRY
    IF basetype(t)
    CASE BSHORT THEN
      r := 2
    CASE BARRAY BRECORD THEN
      r := 4
    ELSE
      r := typesize(t) - 1
    FI
  END sizeclass

GLOBAL

  ! The code of a conversion. !
  convert PROCEDURE (t1 POBJ, t2 POBJ)
  LOCAL
    k2 BYTE
    k1 BYTE
    op BYTE
  ENTRY
    empty3
    k2 := sizeclass(t2)
    k1 := sizeclass(t1)
    IF k2 > 4 ORIF k1 > 4 THEN
      errorp(163)
    ELSE
      op := convcode[k1][k2]
      IF op
      CASE 0 THEN
      CASE 1 THEN
        IF t1^.val <> t2^.val THEN errorp(163) FI
      CASE QB2W THEN
        store_opc(QB2W, 0)
      CASE %22 THEN
        IF machine = U80 THEN
          store_opc(QS2I, 0)
        ELSE
          store_ext(%3B, op, op, 0)
        FI
      CASE %23 THEN
        IF machine <> U80 THEN store_ext(%3B, op, op, 0) FI
      CASE %13 THEN
        IF machine = U80 THEN
          store_ext(%3B, %0C, %0C, 0)
          store_opc(QS2I, 0)
        ELSE
          store_ext(%3B, op, op, 0)
        FI
      CASE QS2I THEN
        IF machine = U80 THEN
          IF opc1 = QS2I ANDIF opc2 <> %4A THEN backup FI
          store_pseudo(%35, 0)
        FI
        store_opc(QS2I, 0)
      ELSE
        IF op >= %0C ANDIF op <= %15 THEN
          IF op = %0D ANDIF basetype(t1) = BINT THEN op := %11 FI
          store_ext(%3B, op, op, 0)
        ELSE
          errorp(250)
        FI
      FI
    FI
  END convert

END genp6

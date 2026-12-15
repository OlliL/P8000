! CreateInst.p: /usr/lib/plzcg3 0x3462..0x396c (PLZ/SYS), its data 0x6194..0x61ca: instructions from their operands !

createinst MODULE

CONSTANT
  MIMM := 1
  TABS := 1
  TDATA := 2
  MIR := 3
  MDA := 4
  MX := 5
  TPROG := 6
  MRA := %0A
  MCC := %0C

TYPE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  newinst PROCEDURE (BYTE BYTE) RETURNS (PINST)
  setopnd PROCEDURE (PINST BYTE POPND)
  regopnd PROCEDURE (BYTE) RETURNS (PREGO)
  newopnd PROCEDURE (BYTE) RETURNS (PREGO)
  setopreg PROCEDURE (PREGO BYTE)
  setoprel PROCEDURE (PADRO BYTE WORD)
  setopabs PROCEDURE (PADRO BYTE WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]CreateInst.p%T1.1 11/05/81 12:41:01 - 87wega3.2c.%00'

GLOBAL

  ! op reg,#val !
  instri PROCEDURE (op BYTE, size BYTE, reg BYTE, val WORD) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MIMM)
    setopabs(PADRO o2, TABS, val)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instri

  ! op reg,@reg2 !
  instrir PROCEDURE (op BYTE, size BYTE, reg BYTE, reg2 BYTE) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MIR)
    setopreg(o2, reg2)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instrir

  ! op reg,$+dist !
  instrra PROCEDURE (op BYTE, size BYTE, reg BYTE, dist WORD) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MRA)
    setopabs(PADRO o2, TABS, dist)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instrra

INTERNAL

  ! op reg,address in the code !
  instrpr PROCEDURE (op BYTE, size BYTE, reg BYTE, adr WORD) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MDA)
    setoprel(PADRO o2, TPROG, adr)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instrpr

GLOBAL

  ! op reg,address in the data !
  instrda PROCEDURE (op BYTE, size BYTE, reg BYTE, adr WORD) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MDA)
    setoprel(PADRO o2, TDATA, adr)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instrda

  instcpir PROCEDURE (op BYTE, size BYTE, reg BYTE, radr BYTE, rcnt BYTE, cc WORD) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
    o3 PREGO
    o4 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MIR)
    setopreg(o2, radr)
    o3 := regopnd(rcnt)
    o4 := newopnd(MCC)
    setopabs(PADRO o4, TABS, cc)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
    setopnd(r, 3, POPND o3)
    setopnd(r, 4, POPND o4)
  END instcpir

INTERNAL

  instrpx PROCEDURE (op BYTE, size BYTE, reg BYTE, adr WORD, ireg BYTE) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MX)
    setopreg(o2, ireg)
    setoprel(PADRO o2, TPROG, adr)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instrpx

GLOBAL

  ! op reg,address(ireg) !
  instrdx PROCEDURE (op BYTE, size BYTE, reg BYTE, adr WORD, ireg BYTE) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := regopnd(reg)
    o2 := newopnd(MX)
    setopreg(o2, ireg)
    setoprel(PADRO o2, TDATA, adr)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instrdx

  ! op cc,@reg !
  instjp PROCEDURE (op BYTE, size BYTE, cc WORD, reg BYTE) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := newopnd(MCC)
    setopabs(PADRO o1, TABS, cc)
    o2 := newopnd(MIR)
    setopreg(o2, reg)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instjp

  instjr PROCEDURE (op BYTE, size BYTE, cc WORD, dist WORD) RETURNS (r PINST)
  LOCAL
    o1 PREGO
    o2 PREGO
  ENTRY
    r := newinst(op, size)
    o1 := newopnd(MCC)
    setopabs(PADRO o1, TABS, cc)
    o2 := newopnd(MRA)
    setopabs(PADRO o2, TABS, dist)
    setopnd(r, 1, POPND o1)
    setopnd(r, 2, POPND o2)
  END instjr

END createinst

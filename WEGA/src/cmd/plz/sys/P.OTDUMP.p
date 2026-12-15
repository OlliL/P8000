! P.OTDUMP.p: /usr/bin/plzsys 0x6a40..0x6c32 (PLZ/SYS), its data 0x7926..0x79a6. !

otdump MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p5230 PROCEDURE (WORD PB BYTE BYTE) RETURNS (PB BYTE)
  p545A PROCEDURE (BYTE PB WORD)
  p69A4 PROCEDURE (BYTE BYTE)
  p69C4 PROCEDURE (BYTE PB WORD)
  p69E6 PROCEDURE (BYTE PB)
  x655B BYTE
  x6592 POBJ
  x6594 POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.OTDUMP.p%T1.1 11/05/81 10:39:51 - 87wega3.2c.%00'

GLOBAL
  x7959 BYTE := 4
  x795A BYTE := %2F

INTERNAL
  x795B ARRAY [* BYTE] := 'GIETiFloCNLSt'

GLOBAL
  x7968 WORD := %64

INTERNAL
  x796A ARRAY [18 BYTE]
  x797C ARRAY [19 BYTE] := [%4F %42 %4A %45 %43 %54 %20 %54 %41 %42 %4C %45 %20 %44 %55 %4D %50 %0D %2F]
  x798F ARRAY [* BYTE] := 'L=/'
  x7992 ARRAY [* BYTE] := ' D=/'
  x7996 ARRAY [* BYTE] := ' C=/'
  x799A ARRAY [* BYTE] := ' A=/'
  x799E ARRAY [* BYTE] := ' S=/'
  x79A2 ARRAY [* BYTE] := ' I=/'

GLOBAL

  p6A40 PROCEDURE (a1 BYTE, a2 PB)
  LOCAL
    v1 PB
    v2 BYTE
  ENTRY
    v1, v2 := p5230(WORD a2, #x796A[0], %0A, x7959)
    p545A(a1, #x796A[0], WORD v2)
  END p6A40

INTERNAL

  p6A7C PROCEDURE (a1 BYTE, a2 POBJ)
  LOCAL
    v1 PB
    v2 BYTE
  ENTRY
    v1, v2 := p5230(WORD a2, #x796A[0], %10, x7959)
    p545A(a1, #x796A[0], WORD v2)
  END p6A7C

  p6AB8 PROCEDURE (a1 BYTE, a2 PB)
  LOCAL
    v1 WORD
  ENTRY
    v1 := WORD a2^
    p69C4(a1, INC a2, v1)
  END p6AB8

  p6AF4 PROCEDURE
  LOCAL
    v1 POBJ
  ENTRY
    IF x655B <> 0 THEN
      p69E6(5, #x797C[0])
      v1 := x6592
      DO
        IF v1 > x6594 THEN EXIT FI
        p69E6(5, #x798F[0])
        p6A7C(5, v1)
        p69E6(5, #x7992[0])
        p6A7C(5, v1^.typ)
        p69E6(5, #x7996[0])
        p69A4(5, x795B[v1^.kind])
        p69E6(5, #x799A[0])
        p6A7C(5, POBJ v1^.size)
        p69E6(5, #x799E[0])
        p6A7C(5, v1^.link)
        IF v1^.kind <> %0B THEN
          p69E6(5, #x79A2[0])
          IF v1^.id <> NIL THEN p6AB8(5, v1^.id) FI
        FI
        p69A4(5, %0D)
        v1 := INC v1
      OD
    FI
  END p6AF4

GLOBAL

  p6C04 PROCEDURE (a1 PB, a2 WORD) RETURNS (r PB)
  ENTRY
    r := PB (WORD a1 + a2)
  END p6C04

END otdump

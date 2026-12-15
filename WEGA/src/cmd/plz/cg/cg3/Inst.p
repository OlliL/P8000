! Inst.p: /usr/lib/plzcg3 0x4302..0x4dc6 (PLZ/SYS), its data 0x6586..0x6710. !

inst MODULE

TYPE
  PB ^BYTE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  PIDXO ^IDXO
  IDXO RECORD [kind BYTE b1 BYTE b2 BYTE w4 WORD b6 BYTE w8 WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE b1 BYTE b2 BYTE]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]
  PBW ^BW
  BW RECORD [b0 BYTE w2 WORD]

EXTERNAL
  p11CE PROCEDURE (WORD BYTE) RETURNS (PREGO)
  p6A18 PROCEDURE (BYTE) RETURNS (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Inst.p%T1.1 11/05/81 12:41:56 - 87wega3.2c.%00'
  y65B5 ARRAY [51 BYTE]
  x65E8 ARRAY [16 REGO] := [[2 0] [2 1] [2 ...] [2 3] [2 4] [2 5] [2 6] [2 7] [2 8] [2 9] [2 %0A] [2 %0B] [2 %0C] [2
      %0D] [2 %0E] [2 %0F]]

GLOBAL

  p4302 PROCEDURE (a1 PINST) RETURNS (r BYTE)
  ENTRY
    r := a1^.op
  END p4302

  p432C PROCEDURE (a1 PINST) RETURNS (r BYTE)
  ENTRY
    r := a1^.b1
  END p432C

  p4358 PROCEDURE (a1 PINST) RETURNS (r BYTE)
  ENTRY
    r := a1^.b2
  END p4358

  p4384 PROCEDURE (a1 PINST) RETURNS (r PINST)
  ENTRY
    r := a1^.next
  END p4384

INTERNAL

  p43B0 PROCEDURE (a1 PINST) RETURNS (r PINST)
  ENTRY
    r := a1^.prev
  END p43B0

GLOBAL

  p43DC PROCEDURE (a1 PINST, a2 BYTE) RETURNS (r POPND)
  ENTRY
    IF p6A18(a1^.op) >= a2 THEN
      r := a1^.opnds[a2 - 1]
    ELSE
      r := NIL
    FI
  END p43DC

INTERNAL

  p4430 PROCEDURE (a1 PB, a2 BYTE)
  ENTRY
    a1^ := a2
  END p4430

  p4456 PROCEDURE (a1 PINST, a2 BYTE)
  ENTRY
    a1^.b1 := a2
  END p4456

GLOBAL

  p447E PROCEDURE (a1 PINST, a2 BYTE)
  ENTRY
    a1^.b2 := a2
  END p447E

INTERNAL

  p44A6 PROCEDURE (a1 PINST, a2 PINST)
  ENTRY
    a1^.next := a2
  END p44A6

  p44CE PROCEDURE (a1 PINST, a2 PINST)
  ENTRY
    a1^.prev := a2
  END p44CE

GLOBAL

  p44F6 PROCEDURE (a1 PINST, a2 BYTE, a3 POPND)
  ENTRY
    IF p6A18(a1^.op) >= a2 THEN a1^.opnds[a2 - 1] := a3 FI
  END p44F6

  p453E PROCEDURE (a1 BYTE) RETURNS (r PREGO)
  ENTRY
    r := #x65E8[a1]
  END p453E

  p4564 PROCEDURE (a1 BYTE) RETURNS (r PREGO)
  LOCAL
    pr PREGO
    pi PIDXO
    pa PADRO
    px PRXO
  ENTRY
    IF a1
    CASE 3 THEN
      pr := p11CE(2, 3)
      pr^.b1 := 0
      r := pr
    CASE 1 4 %0A 9 %0C %0B THEN
      pa := PADRO p11CE(8, 3)
      pa^.b1 := 0
      pa^.b4 := 0
      r := PREGO pa
    CASE 5 %0D 6 THEN
      pi := PIDXO p11CE(%0A, 3)
      pi^.b1 := 0
      pi^.b2 := 0
      pi^.b6 := 0
      r := PREGO pi
    CASE 7 THEN
      px := PRXO p11CE(3, 3)
      px^.b2 := 0
      px^.b1 := 0
      r := PREGO px
    ELSE
      r := NIL
    FI
    r^.kind := a1
  END p4564

  p465E PROCEDURE (a1 PADRO) RETURNS (r BYTE)
  ENTRY
    r := a1^.kind
  END p465E

  p4688 PROCEDURE (a1 PREGO) RETURNS (r BYTE)
  LOCAL
    pr PREGO
    pi PIDXO
    px PRXO
  ENTRY
    IF a1^.kind
    CASE 2 3 THEN
      pr := a1
      r := pr^.b1
    CASE 5 %0D THEN
      pi := PIDXO a1
      r := pi^.b1
    CASE 7 THEN
      px := PRXO a1
      r := px^.b2
    ELSE
      r := 0
    FI
  END p4688

  p470C PROCEDURE (a1 PRXO) RETURNS (r BYTE)
  LOCAL
    px PRXO
    pi PIDXO
  ENTRY
    IF a1^.kind
    CASE 7 THEN
      px := a1
      r := px^.b1
    CASE 6 THEN
      pi := PIDXO a1
      r := pi^.b1
    ELSE
      r := 0
    FI
  END p470C

  p4778 PROCEDURE (a1 PADRO) RETURNS (r1 BYTE, r2 WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF a1^.kind
    CASE 1 4 %0A 9 THEN
      pa := a1
      r1 := pa^.b1
      IF r1 <> 0 THEN
        r2 := pa^.w2
      ELSE
        r2 := 0
      FI
    CASE 5 %0D 6 THEN
      pi := PIDXO a1
      r1 := pi^.b2
      IF r1 <> 0 THEN
        r2 := pi^.w4
      ELSE
        r2 := 0
      FI
    ELSE
      r1 := 0
      r2 := 0
    FI
  END p4778

  p4822 PROCEDURE (a1 PADRO) RETURNS (r WORD)
  LOCAL
    pa PADRO
    pi PIDXO
    v3 BYTE
  ENTRY
    IF a1^.kind
    CASE 1 4 %0A 9 THEN
      pa := a1
      v3 := pa^.b1
      IF v3 <> 0 THEN
        r := pa^.w2
      ELSE
        r := 0
      FI
    CASE 5 %0D 6 THEN
      pi := PIDXO a1
      v3 := pi^.b2
      IF v3 <> 0 THEN
        r := pi^.w4
      ELSE
        r := 0
      FI
    ELSE
      r := 0
    FI
  END p4822

  p48C4 PROCEDURE (a1 PADRO) RETURNS (r1 BYTE, r2 WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF a1^.kind
    CASE 1 4 %0A 9 %0C %0B THEN
      pa := a1
      r1 := pa^.b4
      IF r1 <> 0 THEN
        r2 := pa^.w6
      ELSE
        r2 := 0
      FI
    CASE 5 %0D 6 THEN
      pi := PIDXO a1
      r1 := pi^.b6
      IF r1 <> 0 THEN
        r2 := pi^.w8
      ELSE
        r2 := 0
      FI
    ELSE
      r1 := 0
      r2 := 0
    FI
  END p48C4

  p496E PROCEDURE (a1 PADRO) RETURNS (r WORD)
  LOCAL
    pa PADRO
    pi PIDXO
    v3 BYTE
  ENTRY
    IF a1^.kind
    CASE 1 4 %0A 9 %0C %0B THEN
      pa := a1
      v3 := pa^.b4
      IF v3 <> 0 THEN
        r := pa^.w6
      ELSE
        r := 0
      FI
    CASE 5 %0D 6 THEN
      pi := PIDXO a1
      v3 := pi^.b6
      IF v3 <> 0 THEN
        r := pi^.w8
      ELSE
        r := 0
      FI
    ELSE
      r := 0
    FI
  END p496E

  p4A10 PROCEDURE (a1 PREGO, a2 BYTE)
  ENTRY
    a1^.kind := a2
  END p4A10

  p4A36 PROCEDURE (a1 PREGO, a2 BYTE)
  LOCAL
    pr PREGO
    pi PIDXO
    px PRXO
  ENTRY
    IF a1^.kind
    CASE 3 THEN
      pr := a1
      pr^.b1 := a2
    CASE 5 %0D THEN
      pi := PIDXO a1
      pi^.b1 := a2
    CASE 7 THEN
      px := PRXO a1
      px^.b2 := a2
    FI
  END p4A36

  p4AB0 PROCEDURE (a1 PRXO, a2 BYTE)
  LOCAL
    px PRXO
    pi PIDXO
  ENTRY
    IF a1^.kind
    CASE 7 THEN
      px := a1
      px^.b1 := a2
    CASE 6 THEN
      pi := PIDXO a1
      pi^.b1 := a2
    FI
  END p4AB0

  p4B12 PROCEDURE (a1 PADRO, a2 BYTE, a3 WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF a1^.kind
    CASE 1 4 %0A 9 THEN
      pa := a1
      pa^.b1 := a2
      pa^.w2 := a3
    CASE 5 %0D 6 THEN
      pi := PIDXO a1
      pi^.b2 := a2
      pi^.w4 := a3
    FI
  END p4B12

  p4B8E PROCEDURE (a1 PADRO, a2 BYTE, a3 WORD)
  LOCAL
    pa PADRO
    pi PIDXO
  ENTRY
    IF a1^.kind
    CASE 1 4 %0A 9 %0C %0B THEN
      pa := a1
      pa^.b4 := a2
      pa^.w6 := a3
    CASE 5 %0D 6 THEN
      pi := PIDXO a1
      pi^.b6 := a2
      pi^.w8 := a3
    FI
  END p4B8E

INTERNAL

  p4C0A PROCEDURE (a1 BYTE, a2 WORD) RETURNS (r WORD)
  ENTRY
    IF a1
    CASE 1 THEN
      r := 4 * a2
    CASE 3 THEN
      r := 4 * a2
    CASE 7 THEN
      r := a2 * 6
    FI
  END p4C0A

GLOBAL

  p4C6E PROCEDURE (a1 BYTE, a2 WORD) RETURNS (r PREGO)
  LOCAL
    u1 WORD
  ENTRY
    r := p11CE(p4C0A(a1, a2), 3)
  END p4C6E

  p4C9E PROCEDURE (a1 PBW) RETURNS (r PBW)
  ENTRY
    r := a1
  END p4C9E

  p4CC6 PROCEDURE (a1 PINST, a2 PINST)
  LOCAL
    v1 PINST
    v2 PINST
  ENTRY
    v1 := a1^.prev
    v2 := a1^.next
    v1^.next := a2
    a2^.prev := v1
    DO
      IF a2^.next = NIL THEN EXIT FI
      a2 := a2^.next
    OD
    a2^.next := v2
    v2^.prev := a2
  END p4CC6

  p4D46 PROCEDURE (a1 PINST) RETURNS (r PINST)
  LOCAL
    v1 PINST
  ENTRY
    r := a1^.prev
    v1 := a1^.next
    r^.next := v1
    v1^.prev := r
  END p4D46

  p4D92 PROCEDURE (a1 PINST, a2 PINST)
  ENTRY
    a1^.next := a2
    a2^.prev := a1
  END p4D92

END inst

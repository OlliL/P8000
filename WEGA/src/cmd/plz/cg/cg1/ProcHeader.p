! ProcHeader.p: /usr/bin/plzcg 0x323c..0x3490 (PLZ/SYS), its data 0x6206..0x625a. !

procheader MODULE

TYPE
  PB ^BYTE
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PPTAB ^PTAB

EXTERNAL
  p044A PROCEDURE (BYTE)
  p095C PROCEDURE RETURNS (BYTE)
  p09AE PROCEDURE RETURNS (WORD)
  p0B46 PROCEDURE (BYTE)
  p0B92 PROCEDURE (WORD)
  p0C00 PROCEDURE RETURNS (BYTE)
  p0C22 PROCEDURE RETURNS (WORD)
  p0C6A PROCEDURE (PB BYTE)
  p0CA2 PROCEDURE (PB BYTE)
  p0CDA PROCEDURE RETURNS (WORD)
  p11CE PROCEDURE (WORD BYTE) RETURNS (PPTAB)
  p13F6 PROCEDURE (BYTE)
  x020E PB
  x0210 PB
  x03B2 BYTE
  x03C6 WORD
  x03C8 BYTE
  x03CA PB
  x03CE BYTE
  x03D2 BYTE
  x03D4 WORD
  x03D6 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcHeader.p%T1.1 11/05/81 11:57:57 - 87wega3.2c.%00'
  x623B ARRAY [* BYTE] := 'LOCAL_STACK'

INTERNAL

  p323C PROCEDURE RETURNS (r PB)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    IF p0C00 <> 4 THEN p13F6(%86) FI
    v1b := p0C00 - 3
    v1 := p0C00
    r := PB p0C22
    DO
      IF v1b = 0 THEN EXIT FI
      v1 := p0C00
      v1b -= 1
    OD
  END p323C

  p3294 PROCEDURE
  ENTRY
    IF x03B2 <> 0 ANDIF x03CE <> 1 THEN
      p0B46(4)
      p0B46(%0E)
      p0B46(0)
      p0B92(0)
      p0CA2(#x623B[0], %0B)
    FI
  END p3294

GLOBAL

  prochdr PROCEDURE
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v3 WORD
    v4 BYTE
  ENTRY
    v1 := p0C00
    v1b := p0C00
    IF v1
    CASE 1 THEN
      x03B2 := 1
      v3 := p09AE
      v3 := p09AE
      p0B92(0)
      p0B92(0)
      v1b -= 4
    CASE 2 THEN
      IF x03CE = 1 THEN p13F6(%87) FI
      x03B2 := 0
      v3 := p09AE
      p0B92(0)
      v1b -= 2
    ELSE
      p13F6(%82)
    FI
    p044A(x03B2)
    x03CA := PB p11CE(WORD v1b, 0)
    p0C6A(x03CA, v1b)
    p0CA2(x03CA, v1b)
    IF p0C00 <> %0C THEN p13F6(%83) FI
    v1b := p095C
    v2 := p095C
    v4 := p095C
    IF v4
    CASE 0 THEN
      x03D2 := 0
      v1b += 1
    CASE 1 THEN
      x03D2 := 1
    ELSE
      p13F6(%84)
    FI
    p0B46(v1b)
    p0B46(0)
    p0B46(1)
    x03C6 := p0C22
    x03C8 := p0C00
    v2 := p0C00
    IF x03D2 = 1 THEN
      v2 := p0C00
      IF v2 <> 1 THEN p13F6(%84) FI
    ELSE
      p0B46(0)
    FI
    x03D4 := p0CDA
    x020E := p323C
    x03D6 := p0CDA
    x0210 := p323C
    p3294
    v3 := p0C22
    IF p0C00 <> %0F ORIF p0C00 <> 0 THEN p13F6(%85) FI
  END prochdr

END procheader

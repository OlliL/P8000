! OperandSor.p: /usr/lib/plzcg2 0xcece..0xcf7a (PLZ/SYS), its data 0x99a8..0x99de. !

operandsor MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]OperandSor.p%T1.1 11/05/81 12:15:37 - 87wega3.2c.%00'

GLOBAL

  pCECE PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pF672(a1) = 0 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pCECE

  pCEFE PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pCECE(a1) = 1 ANDIF pF778(a1) = 0 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pCEFE

  pCF3C PROCEDURE (a1 PNODE) RETURNS (r BYTE)
  ENTRY
    IF pCECE(a1) = 1 ANDIF pF778(a1) = 1 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pCF3C

END operandsor

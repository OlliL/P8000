! OperandSor.p: /usr/lib/plzcg2 0xcece..0xcf7a (PLZ/SYS), its data 0x99a8..0x99de: constants 0 and 1 !

operandsor MODULE

CONSTANT
  ZLDC := 0

TYPE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]OperandSor.p%T1.1 11/05/81 12:15:37 - 87wega3.2c.%00'

GLOBAL

  isconst PROCEDURE (p PNODE) RETURNS (yes BYTE)
  ENTRY
    IF nodeop(p) = ZLDC THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isconst

  iszero PROCEDURE (p PNODE) RETURNS (yes BYTE)
  ENTRY
    IF isconst(p) = 1 ANDIF nodeval(p) = 0 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END iszero

  isone PROCEDURE (p PNODE) RETURNS (yes BYTE)
  ENTRY
    IF isconst(p) = 1 ANDIF nodeval(p) = 1 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isone

END operandsor

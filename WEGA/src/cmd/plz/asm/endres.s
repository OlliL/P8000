! endres.s: /bin/as 0x2c36..0x2c6a (PLZ/ASM): 52 zero bytes in the code behind the resident part (the overlays
  start at 0x2c6a); $SECTION puts the array into the code section. !

endres MODULE
$SECTION endres_p
INTERNAL
pad ARRAY [52 BYTE]
END endres

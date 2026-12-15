! pad.s: PADSIZE zero bytes of code (Makefile: -DPADSIZE) behind a group of modules, up to the next multiple of 256 bytes
  from the start of the group; $SECTION puts the array into the code section. !

pad MODULE
$SECTION pad_p
INTERNAL
pad ARRAY [PADSIZE BYTE]
END pad

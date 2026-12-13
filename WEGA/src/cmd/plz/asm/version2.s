! version2.s: /lib/as2d and /lib/asz2d data 0x02d0..0x03d8 (PLZ/ASM, data only): version.s with the copyright
  line as WEGA patched it in the data files of pass 2 ("COPYRIGHT by ZILOG, INC." made "COPYRIGHT by 87wega3.2 ."
  there, dots in /bin/as); the SCCS line, the head of a listing page (_plineb: the version for
  -v, from 18 on the string of -d). The head is cut into four arrays: a string longer than about 80 characters is
  error 230 of as. !

version MODULE

GLOBAL
copyright ARRAY [* BYTE] := 'plzasm    1.6 800206 COPYRIGHT by 87wega3.2 . 1978, 1979, 1980, 1981, 1982'
sccsid ARRAY [* BYTE] := '@[$]S8K.VERSION.S%T1.6 05/10/82 17:22:19 87wega3.2%00'
_plineb ARRAY [* BYTE] := 'plzasm    1.6                                  %R'
header2 ARRAY [* BYTE] := '                                           '
header3 ARRAY [* BYTE] := '                                            '
header4 ARRAY [5 BYTE]

END version

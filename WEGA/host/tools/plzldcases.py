#!/usr/bin/env python3
"""plzldcases.py: the test cases of plzld (host/PLZ, ld/tests).

    host/tools/plzldcases.py [--out DIR] [--jobs N] [PATTERN]

plzld is a loader of its own (not /bin/ld of WEGA); its cases get their expected files from a model applied to what
the original /bin/ld (of segmented objects /bin/sld) writes for the same objects under the emulator (paths.py: EMU, WEGA_ROOT), never from plzld:

    load module   the header, the segment table and the image of the original's output, the code without the
                  padding the original adds in front of an area with an address (-bd, -i), the symbol table of its
                  global entries only (the byte behind the type 0)
    bin, ihex     model_image(): the options -F, -W, -P, -Z, -D (segmented: -S) on that load module
    segmented     model_saout(): the load module of sld with its global symbols only. The links are chosen without the
                  bugs of sld that plzld does not have (KNOWLEDGE.md: _etext, _edata, _end after an overflow or with
                  an address, numbers after an overflow); such a link is reported as skipped

The cases whose expected result no original gives (the errors) are written by hand in HAND below and checked by
reading. Written to OUT (default: host/PLZ/ld/tests, the format: tests/README.md there):

    base/              the objects and archives of compare/ld/fixtures.py (made by the original cc, ar, ranlib),
                       crt0.o and libc.a of the WEGA root, the PLZ/ASM modules of ZSRC assembled by the original
                       as into s.out (.o) and the Zilog format (.z), the PLZ/SYS modules of PSRC by the
                       original plzsys and plzcg (.z) and uimage (.o); the segmented ones: s*.o of compare/sld
                       (scc, cas), scrt0.o and slibc.a of the WEGA root, SZSRC and SPSRC
    cases/NAME/args, out/, stdout, stderr (when not empty), status
"""
import argparse
import concurrent.futures
import importlib.util
import os
import shutil
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import paths  # noqa: E402

TIMEOUT = 600

# the links (the archives of these are searched alike by the original and plzld)
LINKS = {
    'c': ['crt0.o', 'a.o', 'b.o', 'u.o', 'libc.a'],
    'o': ['b.o', 'u.o'],
    'r': ['crt0.o', 'a.o', 'r4.o', 'b.o', 'u.o', 'libc.a'],
    'ro': ['crt0.o', 'r1.o', 'u.o', 'libc.a'],
    'x': ['crt0.o', 'a2.o', 'b.o', 'u.o', 'libc.a'],
}
# PLZ/ASM modules, assembled by the original /bin/as into s.out (.o) and the Zilog format (-z: .z); the links z and
# zm give the original the .o and plzld the .z (zm: m1.z and m2.o); m3 has $ABS (only the Zilog format has it: no .o)
ZSRC = {
    'm1.s': '''m1 MODULE
EXTERNAL
  subr PROCEDURE
  tab ARRAY [4 WORD]
  cnt WORD
GLOBAL
  gw WORD := 5
  ptr WORD := gw
  lp LONG := 70000
INTERNAL
  msg ARRAY [5 BYTE] := 'hallo'
  odd BYTE := 7
GLOBAL
main PROCEDURE
ENTRY
  ld r0,gw
  ld r1,#msg
  ld r2,tab+4
  ld r3,#tab+6
  inc cnt,#1
  call subr
  call helper
  ret
END main
$SECTION m1x_p
INTERNAL
helper PROCEDURE
ENTRY
  ld r4,#main
  ld buf,r4
  ret
END helper
$SECTION m1b_b
GLOBAL
  buf WORD
  big ARRAY [9 BYTE]
END m1
''',
    'm2.s': '''m2 MODULE
EXTERNAL
  gw WORD
  buf WORD
GLOBAL
  tab ARRAY [4 WORD] := [1 2 3 4]
  cnt WORD := 0
GLOBAL
subr PROCEDURE
ENTRY
  ld r5,gw
  ld r6,buf
  ld tab,r5
  ret
END subr
GLOBAL
  back WORD := subr
END m2
''',
    'm4.s': '''m4 MODULE
EXTERNAL
  _lv LONG
  _tp WORD
GLOBAL
_subr PROCEDURE
ENTRY
  ldl rr2,_lv
  ld r4,_tp
  ret
END _subr
GLOBAL
  back WORD := _subr
END m4
''',
    'm3.s': '''m3 MODULE
EXTERNAL
  gw WORD
  tab ARRAY [4 WORD]
  subr PROCEDURE
GLOBAL
vec PROCEDURE
ENTRY
  $ABS %200
  ld r2,gw
  ld r3,tab+2
  call subr
  call m3go
  jr vec
  $REL
END vec
GLOBAL
m3go PROCEDURE
ENTRY
  call vec
  ret
END m3go
END m3
''',
}
# PLZ/SYS modules: the original plzsys and plzcg make the Zilog object (.z), uimage the s.out object (.o) of it
PSRC = {
    'p1.p': '''p1 MODULE
TYPE
  PB ^BYTE
  R RECORD [a BYTE b WORD p ^BYTE]
EXTERNAL
  outside_name PROCEDURE (WORD PB) RETURNS (WORD)
  shared ARRAY [4 WORD]
  subr PROCEDURE
GLOBAL
  text ARRAY [* BYTE] := 'hello%R'
  tp PB := #text[2]
  names ARRAY [3 PB] := [#'in' #'out' NIL]
  odd BYTE := 7
  lv LONG := 70
  rec ARRAY [2 R] := [[1 2 #text[0]] [3 4 #odd]]
INTERNAL
  hidden WORD := 9
  area ARRAY [40 BYTE]
  sp ^WORD := #shared[1]

  pick PROCEDURE (w WORD) RETURNS (v WORD)
  ENTRY
    IF w
    CASE 1 4 THEN v := shared[w]
    CASE 2 THEN v := hidden
    CASE 1000 THEN v := rec[1].b
    ELSE v := SIZEOF R
    FI
  END pick

GLOBAL
  a_long_procedure_name PROCEDURE (b BYTE l LONG) RETURNS (v WORD)
  LOCAL
    i WORD
  ENTRY
    i := 0
    DO
      IF i = 3 THEN EXIT FI
      area[i + 5] := text[i]
      shared[2] += pick(i)
      i += 1
    OD
    IF b
    CASE 'a' THEN lv := l
    CASE 'b' THEN lv := l * 3
    FI
    IF l
    CASE 1 2 THEN hidden := 1
    CASE 70 THEN hidden := 2
    FI
    v := outside_name(hidden, #area[3])
    subr
  END a_long_procedure_name
END p1
''',
    'p2.p': '''p2 MODULE
TYPE
  PB ^BYTE
EXTERNAL
  text ARRAY [8 BYTE]
  odd BYTE
  a_long_procedure_name PROCEDURE (BYTE LONG) RETURNS (WORD)
GLOBAL
  shared ARRAY [4 WORD] := [1 2 ...]
  sink BYTE
  where PB := #text[1]

  outside_name PROCEDURE (w WORD p PB) RETURNS (r WORD)
  ENTRY
    sink := p^ + odd
    text[3] := sink
    where := #text[4]
    r := w + shared[3]
    IF r > 400 THEN r := a_long_procedure_name('b', LONG w) FI
  END outside_name
END p2
''',
}
# the segmented ones: PLZ/ASM (.o and .z as above) and PLZ/SYS (plzsys -t u8000s, plzcg, uimage)
SZSRC = {
    'sm1.s': '''sm1 MODULE
$SEGMENTED
EXTERNAL
  subr PROCEDURE
  tab ARRAY [4 WORD]
  cnt WORD
GLOBAL
  gw WORD := 5
  ptr LONG := gw
  far LONG := tab+2
INTERNAL
  msg ARRAY [5 BYTE] := 'hallo'
  odd BYTE := 7
GLOBAL
main PROCEDURE
ENTRY
  ld r0,gw
  ld r0,|gw|
  ldl rr2,#msg
  ld r1,tab+4
  ld r4,#SEG gw
  ld r5,#OFFSET msg
  ld r4,#SEG tab
  ld r5,#OFFSET tab+6
  ld r6,<<3>>%1234
  inc cnt,#1
  WVAL OFFSET gw
  call subr
  call helper
  jp main
  ret
END main
$SECTION sm1x_p
INTERNAL
helper PROCEDURE
ENTRY
  ldl rr4,#main
  ldl buf,rr4
  ret
END helper
$SECTION sm1b_b
GLOBAL
  buf LONG
  big ARRAY [9 BYTE]
END sm1
''',
    'sm2.s': '''sm2 MODULE
$SEGMENTED
EXTERNAL
  gw WORD
  buf LONG
GLOBAL
  tab ARRAY [4 WORD] := [1 2 3 4]
  cnt WORD := 0
GLOBAL
subr PROCEDURE
ENTRY
  ld r5,gw
  ldl rr6,buf
  ld tab,r5
  ret
END subr
GLOBAL
  back LONG := subr
END sm2
''',
    'sm3.s': '''sm3 MODULE
$SEGMENTED
GLOBAL
_main PROCEDURE
ENTRY
  ret
END _main
END sm3
''',
    # the short addresses sld gets wrong (KNOWLEDGE.md): only in the case ssh_bin, by hand
    'sm6.s': '''sm6 MODULE
$SEGMENTED
EXTERNAL
  _xd ARRAY [3 WORD]
GLOBAL
shrt PROCEDURE
ENTRY
  ld r1,|_xd+4|
  ld r6,|<<3>>%12|
  ret
END shrt
END sm6
''',
    'sm5.s': '''sm5 MODULE
$SEGMENTED
GLOBAL
_subr PROCEDURE
ENTRY
  ret
END _subr
END sm5
''',
    'sm4.s': '''sm4 MODULE
$SEGMENTED
GLOBAL
vec PROCEDURE
ENTRY
  $ABS %200
  ld r2,r3
  $REL
END vec
END sm4
''',
}
SPSRC = {
    'sp1.p': PSRC['p1.p'].replace('p1', 'sp1'),
    'sp2.p': PSRC['p2.p'].replace('p2', 'sp2'),
    'sp3.p': '''sp3 MODULE
GLOBAL
  total WORD
  far PROCEDURE (p ^WORD) RETURNS (r WORD)
  ENTRY
    r := p^
  END far
  sum PROCEDURE (a WORD p ^WORD) RETURNS (r WORD)
  LOCAL
    x ARRAY [4 WORD]
    i WORD
  ENTRY
    i := 0
    DO
      IF i = 4 THEN EXIT FI
      x[i] := a + i
      i += 1
    OD
    p^ := x[2]
    r := far(#x[1]) + total
  END sum
END sp3
''',
}
LINKS['z'] = LINKS['zm'] = ['m1.o', 'm2.o']
LINKS['p'] = LINKS['pm'] = ['p1.o', 'p2.o', 'm4.o']
PLZLD_FILES = {'z': ['m1.z', 'm2.z'], 'zm': ['m1.z', 'm2.o'], 'p': ['p1.z', 'p2.z', 'm4.z'], 'pm': ['p1.o', 'p2.z', 'm4.z']}
# records no tool of WEGA writes: a module with the low and the high byte of a word, an offset added to an address in
# the code section ('E' 'D'), one of them
HANDOBJ = {
    'fg.z': bytes.fromhex('02040006' '6667' '0c018f' '0406000006' + b'x_p'.hex() + '0f00' '46211234' '47211234' '450002' '44210002' '450001' '210100' '03'),
    'fgrel.z': bytes.fromhex('02040002' '6667' '0c018f' '0406000002' + b'x_p'.hex() + '0f00' '4200' '46210000' '03'),
}
# the segmented objects of compare/ld/test that the links below use, as sNAME
SOBJ = ('a.o', 'b.o', 'u.o', 'c.o', 'd.o', 'e.o', 'big5.o', 'big7.o', 'big8.o', 'al1.o', 'abs1.o', 'psec1.o', 'gx1.o', 'gx2.o')
# the links of segmented objects (the original is /bin/sld); sz, szm, sp, spm: plzld gets the .z as above
SLINKS = {
    'sc': ['scrt0.o', 'sa.o', 'sb.o', 'su.o', 'slibc.a'],
    'so': ['sb.o', 'su.o', 'sc.o', 'se.o'],
    'sl': ['scrt0.o', 'sa.o', 'sd.o', 'slibs1.a', 'slibc.a'],
    'sg': ['sgx1.o', 'sgx2.o'],
    'sabs': ['sabs1.o'],
    'spsec': ['spsec1.o'],
    'sbig': ['sbig7.o', 'sm3.o', 'sbig8.o', 'sbig5.o', 'sb.o', 'su.o'],
    'sz': ['sm1.o', 'sm2.o'], 'szm': ['sm1.o', 'sm2.o'],
    'sp': ['sp1.o', 'sp2.o', 'sp3.o', 'sm5.o'], 'spm': ['sp1.o', 'sp2.o', 'sp3.o', 'sm5.o'], 'sps': ['sp3s.o', 'sb.o', 'su.o'],
}
LINKS.update(SLINKS)
PLZLD_FILES.update({'sz': ['sm1.z', 'sm2.z'], 'szm': ['sm1.z', 'sm2.o'], 'sp': ['sp1.z', 'sp2.z', 'sp3.z', 'sm5.z'],
                    'spm': ['sp1.z', 'sp2.o', 'sp3.z', 'sm5.o'], 'sps': ['sp3s.z', 'sb.o', 'su.o'],
                    'sl': ['scrt0.o', 'sa.o', 'sd.o', '-L', '.', '-ls1', '-lc']})
# (name, link, layout options of plzld, those of the original, image options)
CASES = []
for _k in ('c', 'o', 'r', 'ro', 'x'):
    CASES += [('%s_aout' % _k, _k, [], [], []), ('%s_t200' % _k, _k, ['-t', '0x200'], ['-bt', '0x200'], []),
              ('%s_bin' % _k, _k, [], [], ['-F', 'bin']), ('%s_ihex' % _k, _k, [], [], ['-F', 'ihex'])]
CASES += [
    ('o_d4000', 'o', ['-d', '0x4000'], ['-bd', '0x4000'], []),
    ('o_d4000_bin', 'o', ['-d', '0x4000'], ['-bd', '0x4000'], ['-F', 'bin']),
    ('o_d4000_ihex', 'o', ['-d', '0x4000'], ['-bd', '0x4000'], ['-F', 'ihex']),
    ('o_b8000', 'o', ['-b', '0x8000'], ['-bb', '0x8000'], []),
    ('o_i', 'o', ['-i'], ['-i'], []),
    ('o_i_bin', 'o', ['-i'], ['-i'], ['-F', 'bin']),
    ('o_i_dspace', 'o', ['-i'], ['-i'], ['-D', '-F', 'bin']),
    ('o_i_d4000', 'o', ['-i', '-d', '0x4000'], ['-i', '-bd', '0x4000'], []),
    ('c_s', 'c', ['-s'], ['-s'], []),
    ('c_win', 'c', [], [], ['-F', 'bin', '-W', '0x100:0x0fff', '-P', '0']),
    ('c_winwide', 'c', ['-t', '0x200'], ['-bt', '0x200'], ['-F', 'bin', '-W', '0:0x3fff']),
    ('c_split', 'c', [], [], ['-F', 'bin', '-W', '0:0x1fff', '-Z', '2048:2']),
    ('c_split1', 'c', [], [], ['-F', 'bin', '-Z', '4096']),
    ('c_ihex_win', 'c', [], [], ['-F', 'ihex', '-W', '0x1000:0x17ff', '-P', '0x55']),
    ('c_ihex_split', 'c', [], [], ['-F', 'ihex', '-W', '0:0x1fff', '-Z', '0x1000:2']),
    ('c_ihex_t200', 'c', ['-t', '0x200'], ['-bt', '0x200'], ['-F', 'ihex']),
    ('z_bin', 'z', [], [], ['-F', 'bin']),
    ('z_ihex', 'z', [], [], ['-F', 'ihex']),
    ('z_t200_ihex', 'z', ['-t', '0x200'], ['-bt', '0x200'], ['-F', 'ihex']),
    ('z_d4000_bin', 'z', ['-d', '0x4000'], ['-bd', '0x4000'], ['-F', 'bin', '-W', '0:0x403f']),
    ('z_i_bin', 'z', ['-i'], ['-i'], ['-F', 'bin']),
    ('z_i_dspace', 'z', ['-i'], ['-i'], ['-D', '-F', 'bin']),
    ('z_split', 'z', [], [], ['-F', 'bin', '-W', '0:0x7f', '-Z', '32:2']),
    ('zm_bin', 'zm', [], [], ['-F', 'bin']),
    ('zm_ihex', 'zm', [], [], ['-F', 'ihex']),
    ('p_aout', 'p', [], [], []),
    ('p_bin', 'p', [], [], ['-F', 'bin']),
    ('p_t200_ihex', 'p', ['-t', '0x200'], ['-bt', '0x200'], ['-F', 'ihex']),
    ('p_i', 'p', ['-i'], ['-i'], []),
    ('p_i_dspace', 'p', ['-i'], ['-i'], ['-D', '-F', 'bin']),
    ('p_d4000_bin', 'p', ['-d', '0x4000'], ['-bd', '0x4000'], ['-F', 'bin']),
    ('pm_aout', 'pm', [], [], []),
    ('pm_bin', 'pm', [], [], ['-F', 'bin']),
]

# the warnings of plzld in segmented cases
WARN = {
    'sc_Mfile': 'segment 7: the code and the data overlap: an overlay',
    'sc_R1': 'segment 1 is reserved (-R): its contents go to segment 2',
    'so_overlay': 'segment 2: the code and the data overlap: an overlay',
}
# segmented: the layout options are those of sld but for -t, -d, -b (sld: -bt, -bd, -bb)
for _n, _k, _o, _i in (
    ('sc_aout', 'sc', '', ''), ('sc_i', 'sc', '-i', ''), ('sc_z', 'sc', '-z', ''), ('sc_iz', 'sc', '-i -z', ''),
    ('sc_e', 'sc', '-e start', ''), ('sc_s', 'sc', '-s -i', ''), ('sc_M5', 'sc', '-M5', ''), ('sc_iM5Mt4', 'sc', '-i -M5 -Mt4', ''),
    ('sc_Mt4', 'sc', '-Mt4', ''), ('sc_Md2Mb3', 'sc', '-Md2 -Mb3', ''), ('sc_Ms62', 'sc', '-Ms62', ''), ('sc_R1', 'sc', '-R1 -i -z', ''),
    ('sc_R9', 'sc', '-R9 -z', ''), ('sc_Ns', 'sc', '-Ns', ''), ('sc_Mfile', 'sc', '-i -M7 + sb.o su.o +', ''),
    ('sl_aout', 'sl', '', ''), ('sl_i', 'sl', '-i', ''),
    ('so_aout', 'so', '', ''), ('so_i', 'so', '-i', ''), ('so_t', 'so', '-t 0x200', ''), ('so_tdb', 'so', '-i -t 0x400 -d 0x1000 -b 0x2000', ''),
    ('so_Maddr', 'so', '-Mt3:b 0x800 -Md4:b0x1200 -Mb4:b0x3000', ''), ('so_Mtop', 'so', '-Mt3:t 0xff00 -Md4:t 0x8000', ''),
    ('so_Mseg', 'so', '-M3:b 0x500', ''), ('so_overlay', 'so', '-Mt2:b0 -Md2:b0 -Mb3', ''),
    ('sg_aout', 'sg', '', ''), ('sg_i', 'sg', '-i', ''), ('sabs_aout', 'sabs', '', ''), ('spsec_aout', 'spsec', '', ''), ('spsec_i', 'spsec', '-i', ''),
    ('sbig_aout', 'sbig', '', ''), ('sbig_i', 'sbig', '-i', ''),
    ('sc_bin', 'sc', '', '-F bin -S 0'), ('sc_ihex', 'sc', '-i', '-F ihex'), ('sc_iz_bin', 'sc', '-i -z', '-F bin'),
    ('sc_seg1_ihex', 'sc', '-i', '-F ihex -S 1'), ('sc_M62_ihex', 'sc', '-i -M62', '-F ihex'),
    ('sc_win', 'sc', '-i', '-F bin -W 0xff00:0x100ff -P 0'), ('sc_ihex_win', 'sc', '-i', '-F ihex -W 0xfff8:0x1001f'),
    ('sc_split', 'sc', '-i', '-F bin -S 0 -W 0:0x1fff -Z 2048:2'), ('so_tdb_ihex', 'so', '-i -t 0x400 -d 0x1000 -b 0x2000', '-F ihex'),
    ('sz_bin', 'sz', '', '-F bin'), ('sz_i_ihex', 'sz', '-i', '-F ihex'), ('sz_M3_ihex', 'sz', '-M3 -Md5 -Mb6', '-F ihex'),
    ('szm_bin', 'szm', '', '-F bin'), ('szm_i_ihex', 'szm', '-i', '-F ihex'),
    ('sp_aout', 'sp', '', ''), ('sp_i', 'sp', '-i', ''), ('sp_i_ihex', 'sp', '-i', '-F ihex'), ('sp_Ms9', 'sp', '-i -M2 -Ms9', ''),
    ('spm_aout', 'spm', '', ''), ('spm_iz', 'spm', '-i -z', ''), ('sps_i_ihex', 'sps', '-i', '-F ihex'),
):
    _l = _o.split()
    CASES.append((_n, _k, _l, [{'-t': '-bt', '-d': '-bd', '-b': '-bb'}.get(x, x) for x in _l if x != '-s'], _i.split()))

MAP_ABS = b'''AREA  START  END    SIZE
code  0000   003C   003C
data  0100   011A   001A
bss   011A   0126   000C
entry 0000

OBJECT                          CODE       DATA       BSS
m1.z                            0000 0028  0100 000E  011A 000C
m2.z                            0028 000E  010E 000C  0126 0000
m3.z                            0036 0006  011A 0000  0126 0000
  absolute 0200 0012

SYMBOLS BY ADDRESS
0000  code   main                             m1.z
0028  code   subr                             m2.z
0036  code   m3go                             m3.z
0100  data   gw                               m1.z
0102  data   ptr                              m1.z
0104  data   lp                               m1.z
010E  data   tab                              m2.z
0116  data   cnt                              m2.z
0118  data   back                             m2.z
011A  bss    buf                              m1.z
011C  bss    big                              m1.z
0200  abs    vec                              m3.z

SYMBOLS BY NAME
0118  data   back                             m2.z
011C  bss    big                              m1.z
011A  bss    buf                              m1.z
0116  data   cnt                              m2.z
0100  data   gw                               m1.z
0104  data   lp                               m1.z
0036  code   m3go                             m3.z
0000  code   main                             m1.z
0102  data   ptr                              m1.z
0028  code   subr                             m2.z
010E  data   tab                              m2.z
0200  abs    vec                              m3.z
'''
MAP_SEG = b'''SEG  AREA  START  END    SIZE
  1  reserved
  3  code  0000   0100   0100
  4  data  0000   0016   0016
  4  bss   0016   0100   00EA
  9  stack
entry 5:1234

OBJECT                          CODE           DATA           BSS
sgx1.o                            3:0000 0026    -              -
sgx1.o                            -              4:0000 0010    -
sgx2.o                            3:0026 000A    -              -
sgx2.o                            -              4:0010 0006    -
(commons)                         -              -              4:0016 0014

SYMBOLS BY ADDRESS
  3:0000  code   _x1                              sgx1.o
  3:0026  code   _xf                              sgx2.o
  3:002C  code   _xf2                             sgx2.o
  4:0000  data   _x1d                             sgx1.o
  4:0010  data   _xd                              sgx2.o
  4:0016  bss    _xc                              (common)
  4:001A  bss    _xb                              (common)

SYMBOLS BY NAME
  3:0000  code   _x1                              sgx1.o
  4:0000  data   _x1d                             sgx1.o
  4:001A  bss    _xb                              (common)
  4:0016  bss    _xc                              (common)
  4:0010  data   _xd                              sgx2.o
  3:0026  code   _xf                              sgx2.o
  3:002C  code   _xf2                             sgx2.o
'''

# the cases written by hand: (name, args, files afterwards {name: bytes}, stdout, stderr, status)
HAND = [
    ('err_undef', ['-o', 't', 'a.o'], {}, b'',
     b'plzld: undefined: _b1 (first used in a.o)\nplzld: undefined: _bc (first used in a.o)\n'
     b'plzld: undefined: _printf (first used in a.o)\nplzld: 3 errors, no output\n', 1),
    ('err_twice', ['-o', 't', 'b.o', 'u.o', 'u.o'], {}, b'',
     b'plzld: _undef_f: defined in u.o and in u.o\nplzld: 1 error, no output\n', 1),
    ('err_overlap', ['-o', 't', '-d', '0x10', 'b.o', 'u.o'], {}, b'',
     b'plzld: the code and the data overlap\nplzld: 1 error, no output\n', 1),
    ('err_entry', ['-o', 't', '-e', '_nosuch', 'b.o', 'u.o'], {}, b'', b'plzld: undefined: _nosuch (first used in the command line)\nplzld: 1 error, no output\n', 1),
    ('err_format', ['-F', 'elf', 'b.o', 'u.o'], {}, b'', b'plzld: -F: unknown format elf (aout, bin, ihex)\n', 1),
    ('err_window', ['-W', '0x200:0x100', 'b.o', 'u.o'], {}, b'', b'plzld: -W: 0x200:0x100: the end before the start\n', 1),
    ('err_lib', ['-o', 't', 'b.o', 'u.o', '-lnosuch'], {}, b'', b'plzld: -lnosuch: libnosuch.a not found (-L)\n', 1),
    ('err_noobj', ['-o', 't', 'b.c'], {}, b'', b'plzld: b.c: not an object\n', 1),
    # $ABS (no original links it): checked by reading against the listing of m3.s and the map of the link
    ('zabs_ihex', ['-F', 'ihex', '-o', 't', 'm1.z', 'm2.z', 'm3.z'], {'t': b':100000006100003C210100446102004E21030050C8\n:10001000690000525F0000285F00001E9E08210456\n:1000200000006F0400569E086105003C6106005602\n:100030006F05004A9E085F0002009E080005003C14\n:100040000001117068616C6C6F0700010002000311\n:060050000004000000287E\n:100200006102003C6103004C5F0000285F00003683\n:02021000E8F70D\n:00000001FF\n'}, b'', b'', 0),
    ('zabs_win', ['-F', 'bin', '-W', '0x200:0x211', '-o', 't', 'm1.z', 'm2.z', 'm3.z'],
     {'t': bytes.fromhex('6102003c6103004c5f0000285f000036e8f7')}, b'',
     b'plzld: warning, 86 bytes outside the window\n', 0),
    ('err_zabs_aout', ['-o', 't', 'm1.z', 'm2.z', 'm3.z'], {}, b'',
     b'plzld: m3.z: bytes at absolute addresses ($ABS) need -F bin or -F ihex\n', 1),
    ('err_zabs_overlap', ['-t', '0x200', '-F', 'bin', '-o', 't', 'm1.z', 'm2.z', 'm3.z'], {}, b'',
     b'plzld: m3.z: absolute 0x200..0x211 overlaps the program\nplzld: 1 error, no output\n', 1),
    ('zfg_bin', ['-t', '0x200', '-F', 'bin', '-o', 't', 'fg.z'], {'t': bytes.fromhex('341202040101')}, b'', b'', 0),
    ('err_zfg', ['-o', 't', 'fgrel.z'], {}, b'', b'plzld: fgrel.z: a record not supported yet (Zilog object, offset 0x16)\n', 1),
    # the maps: read against the links (smap: those of the case sg_i)
    ('map_abs', ['-d', '0x100', '-m', 'm', '-F', 'bin', '-W', '0:0xf', '-o', 't', 'm1.z', 'm2.z', 'm3.z'],
     {'t': bytes.fromhex('61000100210101086102011221030114'), 'm': MAP_ABS}, b'', b'plzld: warning, 88 bytes outside the window\n', 0),
    ('smap', ['-i', '-M3', '-Ms9', '-R1', '-e', '5:0x1234', '-m', 'm', '-F', 'bin', '-S', '4', '-o', 't', 'sgx1.o', 'sgx2.o'],
     {'t': bytes.fromhex('00100400001003000026' '0400001a0016' '000700080009'), 'm': MAP_SEG}, b'',
     b'plzld: the program does not use _stkseg, the number of the stack segment\n', 0),
    # short addresses sld gets wrong (KNOWLEDGE.md): _xd is at 3:0000
    ('ssh_bin', ['-M2', '-i', '-F', 'bin', '-S', '2', '-W', '0:9', '-o', 't', 'sm6.z', 'sgx2.o'],
     {'t': bytes.fromhex('61010304610603129e08')}, b'', b'plzld: warning, 246 bytes outside the window\n', 0),
    ('ssh_sout_bin', ['-M2', '-i', '-F', 'bin', '-S', '2', '-W', '0:9', '-o', 't', 'sm6.o', 'sgx2.o'],
     {'t': bytes.fromhex('61010304610603129e08')}, b'', b'plzld: warning, 246 bytes outside the window\n', 0),
    ('err_smix', ['-o', 't', 'sb.o', 'b.o'], {}, b'',
     b'plzld: b.o: a non-segmented object, but sb.o is segmented\n', 1),
    ('err_segment', ['-S', '1', '-F', 'bin', '-o', 't', 'b.o', 'u.o'], {}, b'',
     b'plzld: -S: only for segmented objects\n', 1),
    ('err_sdspace', ['-D', '-F', 'bin', '-o', 't', 'sb.o', 'su.o'], {}, b'',
     b'plzld: -D: only for non-segmented objects (-S gives the image of one segment)\n', 1),
    ('err_memory', ['-M3', '-o', 't', 'b.o', 'u.o'], {}, b'',
     b'plzld: -M: only for segmented objects\n', 1),
    ('err_segnumber', ['-Mt200', '-o', 't', 'sb.o', 'su.o'], {}, b'',
     b'plzld: -Mt200: bad segment number (0 to 127)\n', 1),
    ('err_sentry', ['-o', 't', '-e', '3:0x10000', 'sb.o', 'su.o'], {}, b'',
     b'plzld: -e: bad address 3:0x10000\n', 1),
    ('err_swindow', ['-F', 'bin', '-S', '0', '-W', '0:0x10000', '-o', 't', 'sb.o', 'su.o'], {}, b'',
     b'plzld: -W: the window goes beyond 64 KiB\n', 1),
    ('err_sabs', ['-F', 'bin', '-o', 't', 'sm4.z'], {}, b'',
     b'plzld: sm4.z: $ABS in a segmented object is not supported (Zilog object, offset 0x31)\n', 1),
    ('err_soverlay', ['-F', 'bin', '-Mt2:b0', '-Md2:b0', '-Mb3', '-o', 't', 'sb.o', 'su.o', 'sc.o', 'se.o'], {}, b'',
     b'plzld: segment 2: the code and the data overlap: an overlay\nplzld: t: an image cannot hold an overlay (two areas at the same address)\n', 1),
    ('err_aout_addr', ['-o', 't', '-t', '0x123', 'b.o', 'u.o'], {}, b'',
     b'plzld: t: the load module needs the code at a multiple of 0x100\n', 1),
]


def fixtures(prog='ld'):
    spec = importlib.util.spec_from_file_location('fixtures_' + prog, os.path.join(paths.REPO, 'compare', prog, 'fixtures.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.ROOT = paths.WEGA_ROOT
    m.EMU = paths.EMU
    return m


def w16(d, o):
    return struct.unpack('>H', d[o:o + 2])[0]


def objsizes(base, files):
    """the objects of a link (no archive): the sums of their code and of their data sizes; None with an archive"""
    t = dt = 0
    for f in files:
        d = open(os.path.join(base, f), 'rb').read()
        if d[:2] == b'\xff\x65':
            return None
        t += (w16(d, 28) + 1) & ~1
        dt += (w16(d, 30) + 1) & ~1
    return t, dt


def model_aout(w, tsize, dsize, nosyms):
    """the load module of plzld for the original's output w: its code cut to tsize and its data to dsize (the
    padding of the original off), its global symbols"""
    ims = struct.unpack('>I', w[2:6])[0]
    ns = w16(w, 12)
    code, data = w16(w, 28), w16(w, 30)
    img = w[40:40 + ims]
    if tsize is not None and tsize < code:
        img = img[:tsize] + img[code:]
        code = tsize
    if dsize is not None and dsize < data:
        img = img[:code + dsize]
        data = dsize
    st = w[40 + ims:40 + ims + ns]
    out = b''
    i = 0
    while i < len(st):
        k = 14
        if st[i + 6] & 0x80:
            n = (st[i + 6] & 0x7F) - 8
            while n > 0:
                k += 14
                n -= 14
        if st[i + 4] & 0x20 and not nosyms:
            e = bytearray(st[i:i + k])
            e[5] = 0
            out += bytes(e)
        i += k
    h = bytearray(w[:40])
    h[2:6] = struct.pack('>I', code + data)
    h[12:14] = struct.pack('>H', len(out))
    h[28:30] = struct.pack('>H', code)
    h[30:32] = struct.pack('>H', data)
    return bytes(h) + img + out


def seg_areas(lm):
    """the areas of a segmented load module: [(segment, 0 code 1 data 2 bss, address, size, place in the image)]"""
    r = []
    at = 24 + w16(lm, 10)
    for i in range(24, at, 16):
        size = [w16(lm, i + 4 + 2 * k) for k in range(3)]
        atr = w16(lm, i + 10)
        org = [lm[i + 1] << 8, lm[i + 2] << 8, lm[i + 3] << 8]
        if not atr & 0x20:
            org[1] = 0 if w16(lm, 0) == 0xE611 else org[0] + size[0]
        if not atr & 0x40:
            org[2] = org[1] + size[1] if size[1] else org[0] + size[0]
        for k in range(3):
            if size[k]:
                r.append((lm[i], k, org[k], size[k], at if k < 2 else None))
                at += size[k] if k < 2 else 0
    return r


def model_saout(w, nosyms):
    """the load module of plzld for the output w of sld: its global symbols only; or why the link is not usable"""
    at = 24 + w16(w, 10) + struct.unpack('>I', w[2:6])[0]
    st = w[at:at + w16(w, 12)]
    ends = {(s, k, a + n & 0xFFFF) for s, k, a, n, _ in seg_areas(w)}
    if 255 in (s for s, *_ in seg_areas(w)):
        return None, 'a segment 255 (a bug of sld)'
    out = b''
    i = 0
    while i < len(st):
        n = (st[i + 6] & 0x7F) - 8 if st[i + 6] & 0x80 else 0
        k = 14 + (n + 13) // 14 * 14 if n > 0 else 14
        name = st[i + 6:i + 14].rstrip(b'\0')
        if name in (b'_etext', b'_edata', b'_end') and st[i + 4] & 0x20:
            if (st[i], (b'_etext', b'_edata', b'_end').index(name), w16(st, i + 2)) not in ends:
                return None, '%s is not the end of an area (a bug of sld)' % name.decode()
        if st[i + 4] & 0x20 and not nosyms:
            e = bytearray(st[i:i + k])
            e[5] = e[0]
            if n > -8 and st[i + 6] & 0x80:	# sld leaves bytes of the name before behind a long name
                e[14 + n:] = bytes(k - 14 - n)
            out += bytes(e)
        i += k
    return w[:12] + struct.pack('>H', len(out)) + w[14:at] + out, None


def model_image(lm, img):
    """the files of the image options img for the load module lm: ([(name suffix, bytes)], standard error)"""
    o = {'-F': 'aout', '-W': None, '-P': '0xff', '-Z': None, '-S': None}
    dspace = False
    i = 0
    while i < len(img):
        if img[i] == '-D':
            dspace = True
            i += 1
        else:
            o[img[i]] = img[i + 1]
            i += 2
    magic = w16(lm, 0)
    if magic >> 8 == 0xE6:
        mem = {}
        for seg, k, addr, n, at in seg_areas(lm):
            if k < 2 and (o['-S'] is None or seg == int(o['-S'])):
                addr += seg << 16 if o['-S'] is None else 0
                mem.update((addr + j, lm[at + j]) for j in range(n))
        return image_files(mem, o)
    code, data, atr = w16(lm, 28), w16(lm, 30), w16(lm, 34)
    sep = magic == 0xE711
    caddr = lm[25] << 8 if atr & 0x10 else 0
    daddr = lm[26] << 8 if atr & 0x20 else 0 if sep else caddr + code
    mem = {}
    if not sep or not dspace:
        mem.update((caddr + k, lm[40 + k]) for k in range(code))
    if not sep or dspace:
        mem.update((daddr + k, lm[40 + code + k]) for k in range(data))
    return image_files(mem, o)


def image_files(mem, o):
    """the files of the image options o for the memory mem {address: byte}"""
    fill = int(o['-P'], 0)
    err = b''
    if o['-W']:
        lo, hi = (int(x, 0) for x in o['-W'].split(':'))
        n = sum(1 for a in mem if a < lo or a > hi)
        if n:
            err = b'plzld: warning, %d bytes outside the window\n' % n
        whole = True
    else:
        lo, hi = min(mem), max(mem)
        whole = o['-Z'] is not None or o['-F'] == 'bin'
    span = [mem.get(a, fill) for a in range(lo, hi + 1)]
    defined = [whole or a in mem for a in range(lo, hi + 1)]
    if o['-Z']:
        size, _, lanes = o['-Z'].partition(':')
        size, lanes = int(size, 0), int(lanes or '1', 0)
        per = len(span) // lanes
        files = []
        for p in range((per + size - 1) // size):
            for ln in range(lanes):
                b = [span[(p * size + k) * lanes + ln] for k in range(size) if (p * size + k) * lanes + ln < len(span)]
                files.append(('.%d' % p if lanes == 1 else '.%d.%d' % (p, ln), b, [True] * len(b), 0))
    else:
        files = [('', span, defined, lo)]
    out = []
    for sfx, b, dfn, base in files:
        if o['-F'] == 'bin':
            out.append((sfx, bytes(b)))
            continue
        lines = []
        upper = i = 0
        while i < len(b):
            if not dfn[i]:
                i += 1
                continue
            if base + i >> 16 != upper:
                upper = base + i >> 16
                rec = bytes([2, 0, 0, 4, upper >> 8, upper & 0xFF])
                lines.append(':' + rec.hex().upper() + '%02X' % (-sum(rec) & 0xFF))
            m = 0
            while m < 16 and i + m < len(b) and dfn[i + m] and base + i + m >> 16 == upper:
                m += 1
            a = (base + i) & 0xFFFF
            rec = bytes([m, a >> 8, a & 0xFF, 0]) + bytes(b[i:i + m])
            lines.append(':' + rec.hex().upper() + '%02X' % (-sum(rec) & 0xFF))
            i += m
        out.append((sfx, ('\n'.join(lines + [':00000001FF']) + '\n').encode()))
    return out, err


def write_case(out, name, args, files, stdout, stderr, status):
    c = os.path.join(out, 'cases', name)
    shutil.rmtree(c, ignore_errors=True)
    os.makedirs(os.path.join(c, 'out'))
    for f, v in files.items():
        open(os.path.join(c, 'out', f), 'wb').write(v)
    open(os.path.join(c, 'args'), 'w').write(''.join(a + '\n' for a in args))
    open(os.path.join(c, 'stdout'), 'wb').write(stdout)
    if stderr:
        open(os.path.join(c, 'stderr'), 'wb').write(stderr)
    open(os.path.join(c, 'status'), 'w').write('%d\n' % status)


def run(case, base, out):
    name, link, lay, olay, img = case
    files = LINKS[link]
    with tempfile.TemporaryDirectory(prefix='plzldcases.') as d:
        for f in os.listdir(base):
            shutil.copy(os.path.join(base, f), d)
        ld = 'sld' if link in SLINKS else 'ld'
        p = subprocess.run([paths.EMU, '-r', paths.WEGA_ROOT, '-0', ld, '/bin/' + ld] + olay + ['-o', 't'] + files,
                           cwd=d, capture_output=True, timeout=TIMEOUT)
        if p.returncode or not os.path.exists(os.path.join(d, 't')):
            return name, 'the original: status %d %s' % (p.returncode, p.stderr.decode('latin-1').strip()[:60])
        w = open(os.path.join(d, 't'), 'rb').read()
    if link in SLINKS:
        lm, why = model_saout(w, '-s' in lay)
        if why:
            return name, why
    else:
        padded = '-d' in lay or '-i' in lay or '-b' in lay
        sizes = objsizes(base, files) if padded else None
        if padded and sizes is None:
            return name, 'an archive with -d, -i or -b: no sizes without padding'
        tsize = sizes[0] if '-d' in lay or '-i' in lay else None
        dsize = sizes[1] if '-b' in lay else None
        lm = model_aout(w, tsize, dsize, '-s' in lay)
    if img:
        fs, err = model_image(lm, img)
        outs = {'t' + sfx: b for sfx, b in fs}
    else:
        outs, err = {'t': lm}, b''
    if name in WARN:
        err += b'plzld: %s\n' % WARN[name].encode()
    write_case(out, name, lay + img + ['-o', 't'] + PLZLD_FILES.get(link, files), outs, b'', err, 0)
    return name, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=os.path.join(paths.REPO, 'host', 'PLZ', 'ld', 'tests'))
    ap.add_argument('--jobs', type=int, default=4)
    ap.add_argument('pattern', nargs='?', default='')
    a = ap.parse_args()
    fx = fixtures()
    base = os.path.join(a.out, 'base')
    shutil.rmtree(base, ignore_errors=True)
    shutil.rmtree(os.path.join(a.out, 'root'), ignore_errors=True)
    w = tempfile.mkdtemp(prefix='plzldbase.')
    try:
        fx.W = w
        fx.setup()
        shutil.copytree(os.path.join(w, 'base'), base)
    finally:
        shutil.rmtree(w, ignore_errors=True)
    w = tempfile.mkdtemp(prefix='plzldbase.')
    try:
        fs = fixtures('sld')
        fs.W = w
        fs.setup_seg()
        for f in SOBJ:
            shutil.copy(os.path.join(w, 'sbase', f), os.path.join(base, 's' + f))
        shutil.copy(os.path.join(w, 'sbase', 'libs1.a'), os.path.join(base, 'slibs1.a'))
    finally:
        shutil.rmtree(w, ignore_errors=True)
    for f in ('crt0.o', 'libc.a', 'scrt0.o', 'slibc.a'):
        shutil.copy(os.path.join(paths.WEGA_ROOT, 'lib', f), base)
    for f, src in list(ZSRC.items()) + list(SZSRC.items()):
        open(os.path.join(base, f), 'w').write(src)
        m = f[:-2]
        for opts in ([] if m in ('m3', 'sm4') else [['-o', m + '.o']]) + [['-z', '-o', m + '.z']]:
            p = subprocess.run([paths.EMU, '-r', paths.WEGA_ROOT, '-0', 'as', '/bin/as', f, '-u'] + opts,
                               cwd=base, capture_output=True, timeout=TIMEOUT)
            if p.returncode or b'ERROR' in p.stdout:
                sys.exit('as %s %s: status %d %s' % (f, ' '.join(opts), p.returncode, p.stdout.decode('latin-1')[-200:]))
    for f, src, m, t, sh in [(f, v, f[:-2], 'u8000ns', []) for f, v in PSRC.items()] + [
            (f, v, f[:-2] + x, 'u8000s', o) for f, v in SPSRC.items() for x, o in (('', []), ('s', ['-s'])) if not x or f == 'sp3.p']:
        open(os.path.join(base, f), 'w').write(src)
        for c in (['/usr/bin/plzsys', '-t', t, '-o', 'zc.z', f], ['/usr/bin/plzcg'] + sh + ['-o', m + '.zo', 'zc.z'],
                  ['/usr/bin/uimage', m + '.zo', '-o', m + '.o']):
            p = subprocess.run([paths.EMU, '-r', paths.WEGA_ROOT] + c, cwd=base, capture_output=True, timeout=TIMEOUT)
            if p.returncode:
                sys.exit('%s: status %d %s' % (' '.join(c), p.returncode, p.stdout.decode('latin-1')[-300:]))
        os.rename(os.path.join(base, m + '.zo'), os.path.join(base, m + '.z'))
        os.unlink(os.path.join(base, 'zc.z'))
        os.chmod(os.path.join(base, m + '.z'), 0o644)
    for f, b in HANDOBJ.items():
        open(os.path.join(base, f), 'wb').write(b)
    if not a.pattern:
        shutil.rmtree(os.path.join(a.out, 'cases'), ignore_errors=True)
    os.makedirs(os.path.join(a.out, 'cases'), exist_ok=True)
    cs = [c for c in CASES if a.pattern in c[0]]
    skipped = []
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        for name, why in ex.map(lambda c: run(c, base, a.out), cs):
            if why:
                skipped.append('%s: %s' % (name, why))
    for name, args, files, so, se, st in HAND:
        if a.pattern in name:
            write_case(a.out, name, args, files, so, se, st)
    n = len(cs) + sum(1 for h in HAND if a.pattern in h[0])
    print('%d cases, %d written, %d skipped' % (n, n - len(skipped), len(skipped)))
    for s in skipped:
        print('  skipped ' + s)


if __name__ == '__main__':
    main()

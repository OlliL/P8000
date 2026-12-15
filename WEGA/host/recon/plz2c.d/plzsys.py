# plzsys (src/cmd/plz/sys) for host/tools/plz2c.py
SRC = 'src/cmd/plz/sys'
HEADER = 'plzsys.h'
_g = '''P.GEND1 P.GEND2 P.GENP0 P.GENP1 P.GENP2 P.GENP3 P.GENP4 P.GENP5 P.GENP6 P.ERRU P.firstmod P.FLAGS.8K
 P.HASHLOOK P.inoutu P.INOUTZ P.LASTMOD P.mainu P.OBJTAB P.OBJTABZ P.OTDUMP P.PTR.WORD P.scan P.SCANZ P.TRACEU
 P.VERSIONU PLZ.IO.N Driver P.PARD1 P.PARD2 P.PARD3 P.PARD4 P.PARD5 P.PARD6 P.PARD7 P.PARP1 P.PARP2 P.PARP3 P.PARP4
 P.PARP5'''.split()
_n = {'P.FLAGS.8K': 'flags.c', 'P.PTR.WORD': 'ptrword.c', 'PLZ.IO.N': None}
MODULES = [(m + '.p', _n.get(m, m.replace('P.', '').lower() + '.c')) for m in _g]
RENAME = {}
LOCREN = {'struct': 'isstr', 'signed': 'sgn'}

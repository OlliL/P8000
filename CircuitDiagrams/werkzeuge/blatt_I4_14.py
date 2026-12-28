"""Index_4 Blatt 14 (Busstecker X9 - X13)."""
from plan_a2 import *
ZIEL = '16-Bit-Rechner/Index_4/svg/Stromlaufplan_14'
# je Reihe 32..1: Kontakte a, b, c als (Name, Blatt); '' = keine Leitung
S = '''BUSAD 1,8 BUSPE-,10 BUSAD Ø,8|BUSAD 3,8 Masse BUSAD 2,8|BUSAD 5,8 Masse BUSAD 4,8|BUSAD 7,8 Masse BUSAD 6,8|BUSAD 9,8 Masse BUSAD 8,8|BUSAD 11,8 Masse BUSAD 10,8|BUSAD 13,8 Masse BUSAD 12,8|BUSAD 15,8 Masse BUSAD 14,8
* BUS CLR PARITY-,1 *|BUSA 1,8 ,8 BUSA Ø,8|BUSA 3,8 MSDOSNMI,5 BUSA 2,8|BUSA 5,8 * BUSA 4,8|BUSA 7,8 * BUSA 6,8|BUSA 9,8 BUS2CLOCK,1 BUSA 8,8|BUSA 11,8 BUSNVIACK-,2 BUSA 10,8|BUSA 13,8 * BUSA 12,8|BUSA 15,8 * BUSA 14,8
BUSA 17,8 BUS BAUD CLOCK,10 BUSA 16,8|BUSA 19,8 TAPEQUIT-,10 BUSA 18,8|BUSA 21,8 TESTDATA-,8 BUSA 20,8|BUSA 23,8 * BUSA 22,8|BUS IORQ-,2 BUSTEST RESET-,6 BUS RD-,2|BUSAS-,2 SSNC,6 BUS M1-,2|BUS RFSN-,2 SSNO,6 BUSMREQ-,2|BUSWAIT-,9 RUN/HALT-,6 BUS I/O-,2
BUSREQ-,1 BUSNMI-,1 BUSMRESET-,1|BUSVI-,1 BUSN/S-,1 BUSNVI-,1|BUS BUSACK-,1 5P BUS STOP-,1|BUS DS-,1 5P BUS CLOCK,1|BUS R/W-,1 5P BUS B/W-,1|BUS ST2,1 5P BUS ST3,1|BUS STØ,1 5P BUS ST1,1'''
LANG = {'BUS CLR PARITY-': 33.3, 'BUS BAUD CLOCK': 35.5, 'BUSTEST RESET-': 32.8, 'TAPEQUIT-': 24.6, 'BUSNVIACK-': 24.8, 'BUSMRESET-': 25, 'BUS BUSACK-': 26, 'TESTDATA-': 23}
def zeichne():
    import re
    p = BlattA2('I4_14', 14); V, L = p.v_, p.L; o = lambda x, y: p.kreis(x, y, .5, .25)
    X = lambda r, k: 168.2+(32-r)*12.02+k*4.03; Y = [(99.9, 94.7, 89.8), (129, 124, 119.5), (159, 154, 149), (189, 184, 179), (219, 214, 209)]; U = 285.5
    for i, z in enumerate(Y):
        p.rtext(160.5+(i == 0), (101.6, 126.5, 155, 184.7, 215.2)[i], f'X {13-i}' if i < 4 else 'X9', 3.4)
        for y, b in zip(z, 'abc'): p.rtext(167, y+1.6, b, 2.7)
        for r in range(1, 33):
            for k in range(3): o(X(r, k), z[k])
            if i in (0, 4): p.rtext(X(r, 1)+3.3-.35*(r == 24 and i == 0), z[1]+1.9-3.4*(r == 24 and i == 0), str(r), 2.2, 6)
    R = [q for z in S.split('\n') for q in z.split('|')]; assert len(R) == 32
    for i, q in enumerate(R):
        r = 32-i; m = re.match(r'(\*|[^,*]*,\d+) (\*|Masse|5P|[^,]*,\d+) (\*|[^,]*,\d+)$', q); assert m, q
        for k, a in enumerate(m.groups()):
            if a == '*': continue
            x = X(r, k); oben = Y[4 if r in (6, 7, 8, 9, 10, 11, 13, 18, 19, 22, 23) and k == 1 else 0][k]; V(x, oben, U)
            n, _, b = a.partition(','); xs = 285 if n != '5P' else 282.5
            if n: e = p.rtext(x-.85, xs, n if n in ('Masse', '5P') else balken(n), 2.5, 8, True)
            if b: d = LANG.get(n, (21 if r > 29 else 19) if 'AD ' in n else 17.8); p.rtext(x-.85, xs-(max(d, rechts(e)+1.2) if n else 18), 'Bl.'+b, 2.4, 12, True)
    # Prioritaetskette BUS IEO, Bruecke 12b - 8a
    V(X(24, 0), 48.7, 99.9); p.rtext(X(24, 0)-1, 80.6, 'BUS ^IEO', 2.8, 12, True); p.rtext(X(24, 0)-1, 58.8, 'Bl.13', 2.6, 14, True)
    for i in range(4): L((X(24, 0), Y[i+1][0]), (X(24, 2), Y[i][2]))
    L((X(12, 1), 214), (X(12, 1), 233.6), (X(8, 0), 233.6)); p.punkt(X(8, 0), 233.6)
    p.feld(); stempel_nfd(p, 513, 310, 0); stempel_datum(p, 564.5, 286, -9)
    return p

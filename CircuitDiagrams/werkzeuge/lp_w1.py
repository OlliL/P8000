"""WDC Index 1: Grundplatte (Raster 149,5 x 98,4), Tabellen, Achsen und Schriftfeld fuer beide Bestueckungsplaene. Daten: lp_daten_w1.py"""
import math, lp_daten_w1 as D
from blatt_LP1_01 import LP, rahmen_a2, schriftfeld
from blatt_LP8_01 import P8
from lp_a3 import LPA3
from nb_teile import glatt
from plan_zeichnen import rechts
Z = lambda s: list(map(float, s.split()))
class WP(LP):
    X0, Y0, G = 522.9, 278.2, 2.54
    R, P, RL, pl, pfeil = LPA3.R, LPA3.P, LPA3.RL, LPA3.pl, P8.pfeil
    def B(s, x, y, t, h=2.5, rot=False, sp=6, w=None, fest=True):
        x, y = s.R(x, y); w = w or h*.14; e = s.text(0, 0, h, t, sp=sp, stift=w, fix=True, dreh=(x, y, -90)) if rot else s.t(x, y, t, h, sp, stift=w); e['fest'] = 1; return e
    def RR(s, x0, y0, x1, y1, w=.4, weiss=False): s.RL([(x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)], w, weiss)
    def loch(s, x, y, r=2.2, k=3.4): x, y = s.R(x, y); s.kreis(x, y, r, .45); s.h_(y, x-k, x+k, .3); s.v_(x, y-k, y+k, .3)
    def schraube(s, x, y, rr=(2.2, 1.6, 1), k=0, wb=0):
        a, b = s.R(x, y); [s.kreis(a, b, r, .35) for r in rr]; s.dot(a, b, .55); q = k or rr[0]+.4; s.h_(b, a-q, a+q, .25); s.v_(a, b-q, b+q, .25)
def platte(p):
    p.ebene = 'Raster'
    for i in range(1, 150): p.RL([(i, 0), (i, 98.4)], .07)
    for i in range(1, 99): p.RL([(0, i), (149.5, i)], .07)
    p.ebene = 'Plan'; p.RL('149.5 98.4 25 98.4', .6); p.RL('18.4 98.4 0 98.4 0 0 149.5 0 149.5 98.4', .6)
    for q in ((147.4, 96.5), (78.4, 96.5), (2, 96.5), (147.4, 2), (78.4, 2), (2, 1.9)): p.loch(*q)
def teile(p):
    for z in D.IC.split('\n'):
        a, b, s, k, t, n = z.split('|'); pl, name = a.split(); x0, x1, y = Z(b); p.RL([(x0, y), (x1, y)], .6); u, v = Z(s); p.RL([(x1, u), (x1, v)], .6); p.dot(*p.R(*Z(k)), .95); p.B(*Z(t), name, 2.6); nx, ny = Z(n); p.B(nx+.25, ny, pl, 2.3, sp=4)
    for z in D.ICQ.split('\n'):
        a, b, s, k, t, n = z.split('|'); pl, name = a.split(); x, y0, y1 = Z(b); p.RL([(x, y0), (x, y1)], .6); y, u, v = Z(s); p.RL([(u, y), (v, y)], .6); p.dot(*p.R(*Z(k)), .95)
        for q, c, h in ((t, name, 2.6), (n, pl, 2.5)): w = q.endswith('w'); p.B(*Z(q.rstrip(' w')), c, h, not w)
    for z in D.ZWEI.split('\n'):
        n, a, k, t = z.split('|'); x0, y0, x1, y1 = Z(a); p.RL([(x0, y0), (x1, y1)], .45); [p.dot(*p.R(*q), 1.15 if n == 'R8' else 1) for q in ((x0, y0), (x1, y1))]; k != '-' and p.pl(*Z(k), .85)
        w = t.endswith('w'); eng = n[-2:] in ('R6', 'R3', 'R1') and n not in ('1R1', '1R6') or n in ('R14', 'R16') or n[-3:] == 'R11' and x0 == 133; p.B(*Z(t.rstrip(' w')), n, 1.8 if n[-3:] == 'R11' and x0 == 133 else 1.85 if eng else 1.95 if n[-2:] in ('C9', 'C7', 'C6') and x0 == x1 else 2.4, x0 == x1 and not w, 5)
    for x, y in D.KREUZ: p.pl(x, y, .9)
    for x, y, t in ((92.5, 87.5, 'XP1'), (90.5, 87.5, 'XP2'), (88.5, 87.5, 'XP3')): p.kreis(*p.R(x, y), .85, .4); p.B(x-.4, 88.7, t, 2.5, True)
    for x, t, a in ((105, 'XP4', 107), (102, 'XP5', 103), (99, 'XP6', 98.9)): p.kreis(*p.R(x, 9.4), .85, .4); p.B(a, 7.85, t, 2.4)
    p.B(60, 26.1, '5X10', 2.4)
    # C1/C12: gemeinsamer Platz
    p.RR(120.6, 84.3, 117.2, 79.4, .7); p.RR(121, 84.5, 116.9, 79, .35); p.RL('119.2 84.3 119 83.5', .3); p.B(119.7, 81, 'C1'); p.B(118.6, 77.8, 'C12', 2.4)
    for x in (120, 118): p.RL([(x, 85.9), (x, 84.4)], .5); p.dot(*p.R(x, 85.9), 1)
    for x0, x1, y1, y0, nr, n, pl, tx, wx in ((105.5, 93.4, 72.4, 65.4, '889.390', '1D34', '55', (102.9, 69.1, 101.4, 67.8), (96.9, 70, 95.9, 67)), (106, 94, 64.5, 57.5, '889.391', '2D34', '56', (103.3, 61.2, 101.8, 59.9), (97.3, 62.2, 96.3, 59.1))):   # EPROM auf Fassung
        p.RR(x0, y1, x1, y0, .55); m = (y0+y1)/2
        for y in (y1-.5, y0+.5): p.strichel(p.R(x0-.1, y), p.R(x1+.1, y), 1.9, 1.3, .35)
        a, b = p.R(x0-.1, y1-1), p.R(x1+.3, y0+1); p.rund(*a, *b, 1.6, 'olor', .5); c = p.R(x1+.05, m); p.linie(p.bogen(c[0], c[1], 1.7, 90, 270), .5)
        a, b = p.R(x0-1.8, y1-1.7), p.R(x0-8, y0+1.8); p.rund(*a, *b, 2, 'olorurul', .5); p.B(tx[0], tx[1], nr, 2.4); p.B(tx[2], tx[3], '1.0', 2.4); p.B(wx[0], wx[1], n, 2.5); p.B(wx[2], wx[3], pl, 2.5)
def stecker(p):
    # X4
    p.RR(87.5, 87.4, 82.4, 52.1, .6); p.RL('87.5 85.2 82.4 85.2', .55); p.RL('87.5 54.5 82.4 54.5', .55)
    for x in (87.1, 82.8): p.RL([(x, 87.4), (x, 85.2)], .35); p.RL([(x, 54.5), (x, 52.1)], .35)
    for y, d in ((84.3, 85.2), (55.2, 54.5)): [p.RL([(x, y), (x, d)], .35) for x in (85.5, 84.4)]
    p.RL('86.9 84.3 83.1 84.3 83.1 81.8 83.4 81.8 83.4 80.9 83.1 80.9 83.1 57.2 83.4 57.2 83.4 56.3 83.1 56.3 83.1 55.2 86.9 55.2 86.9 56.3 86.6 56.3 86.6 57.2 86.9 57.2 86.9 80.9 86.6 80.9 86.6 81.8 86.9 81.8 86.9 84.3', .4)
    for x, y0, d in ((84, 87.4, -1), (85.9, 52.1, 1)): a = p.R(x+.55, y0); b = p.R(x-.55, y0+d*1.1); m = p.R(x, y0+d*1.1); p.linie([a, (a[0], b[1])]+p.bogen(m[0], m[1], .55*2.54, *((180, 0) if d < 0 else (180, 360)))+[b, (b[0], a[1])], .4)
    p.schraube(86, 86.4); p.schraube(84, 52.9)
    for x in (86, 84): p.strichel(p.R(x, 81), p.R(x, 57.2), 2.6, 1.4, .35); [p.pl(x, y, 1) for y in (83.5, 82.4, 81.4, 56.7, 56)]
    p.B(86.4, 87.8, 'C', 2.4); p.B(84.3, 87.8, 'A', 2.4); p.B(82, 83, '1', 2.4); p.B(86.5, 50.8, 'X4', 2.9)
    # X3
    p.RR(25.1, 99, 18.4, 96.5, .5); p.RL('25.1 99 24.7 99.4 18.8 99.4 18.4 99', .5); [p.RL([(x, 99), (x, 96.5)], .5) for x in (20.6, 19.6)]
    for a, b, c, d in ((27.9, 25.8, 27.6, 25.5), (17.9, 15.8, 18.1, 16)): p.RR(c, 98.8, d, 96.5, .5); p.RR(a, 96.5, b, 94.5, .5); p.schraube((a+b)/2+.1, 95.45, (2, 1.5, .95))
    p.RR(25.8, 96.5, 17.9, 94.9, .5); [p.RL([(x, 94.9), (x, 91.6)], .6) for x in (23.9, 22.9, 21.9, 20.9, 19.9)]
    for q in ((25.6, 93.65, 'A1', 2), (25.6, 91.6, 'B1'), (19.5, 93.65, 'A5', 2), (19.5, 91.6, 'B5'), (22.8, 95.25, 'X3', 2.6)): p.B(*q)
    # X2
    p.RL('10.8 91.9 10.8 83.9', .5); p.RL('9.1 93.3 7.1 93.3 7.1 91.3 4.9 91.3 4.9 84.4 7.1 84.4 7.1 82.3 9.1 82.3', .5); p.RR(8.95, 90.6, 8.45, 85.5, .5)
    for a, b, c in ((93.8, 91.9, 92.9), (83.9, 81.9, 82.9)): p.RR(11.1, a, 9.1, b, .5); p.schraube(10.05, c, (2, 1.5, .95))
    [p.RL([(14, y), (10.8, y)], .6) for y in (89.9, 88.9, 87.8, 86.8, 85.8)]
    for q in ((14.8, 90.2, 'B5'), (12.6, 90.2, 'A5'), (14.8, 84.7, 'B1'), (12.6, 84.7, 'A1'), (7.5, 88, 'X2', 2.8)): p.B(*q)
    # XR, XS1: Auswurfhebel oben, unten gespiegelt
    for o, u, x, n, tab, kr, tx in ((77.7, 53.2, 7.8, 'XR', (66.4, 64.5), (73.4, 57.4), (11, 70)), (48.8, 31.2, 7.9, 'XS1', (40.8, 39.1), (44.4, 35.4), (10.9, 42.8))):
        p.RL([(13.05, o), (13.05, u)], .55); p.RL([(x, o-3), (x, u+3)], .55); p.RL([(x, tab[0]), (10.7, tab[0]), (10.7, tab[1]), (x, tab[1])], .5)
        for y0, d in ((o, 1), (u, -1)):
            q = lambda *z: [(a, y0+d*b) for a, b in z]; p.RL(q((13.05, 0), (10.4, 0), (9, -.4), (7.1, -.85), (6.35, -1), (6.35, -2.7), (x, -3)), .55); p.RL(q((8.8, -.45), (4.05, 1.75), (4.5, -.3)), .55); p.RL(q((7.1, -.85), (4.95, .15), (4.45, .35)), .55); p.linie(glatt(p.P(q((5, .15), (4.95, -.3), (4.75, -.6), (4.5, -.3)))), .5)
            p.RL(q((13.05, -.8), (11.35, -.8), (10.8, -1.8), (11.35, -2.8), (13.05, -2.8)), .5); p.schraube(12.2, y0-d*1.8, (2.1, 1.55, 1))
        p.strichel(p.R(12.2, kr[0]-.4), p.R(12.2, kr[1]+.4), 2.1, 1.2, .4); [p.pl(a, b, 1.1) for a in (13.05, 12.2) for b in kr]; p.B(*tx, n, 2.8)
    # X1, 25polig
    p.RR(123.6, 6, 103.4, 0, .55); p.RL('123.6 .33 103.4 .33', .5); p.RL('120.6 3.1 120.6 5 106.8 5 106.8 3.1', .5); p.RL('123.6 .8 121.95 .8 121.95 2.7 105.1 2.7 105.1 .8 103.4 .8', .5); [p.RL([(120.8, y), (106.6, y)], .4) for y in (3.1, 2.4)]
    a, b = p.R(121.7, 2.2), p.R(105.3, .8); p.linie([(a[0], b[1])]+p.bogen(a[0]+1.5, a[1]+1.5, 1.5, 180, 270)+p.bogen(b[0]-1.5, a[1]+1.5, 1.5, 270, 360)+[(b[0], b[1])], .4)
    for i in range(13): x = 120.2-i*1.075; p.RL([(x, 4.55), (x, 2.2)], .6); i < 12 and p.RL([(x-.54, 3.5), (x-.54, 2.2)], .5)
    a, b = p.R(121.7, 0), p.R(105.9, -2.4); p.rund(*a, *b, 2.2, 'urul', .55); p.schraube(122.4, 4.1, (2.7, 1.9, 1.2)); p.schraube(104.4, 4, (2.7, 1.9, 1.2))
    for q in ((121.6, 5.2, '13', 1.6), (121.8, 2.95, '25', 1.4), (106.6, 4.4, '1', 2), (106.4, 3.15, '14', 1.7), (120.7, .95, 'X1', 2.4)): p.B(*q)
def achsen(p):
    f = lambda v: f'{v:.2f}'.replace('.', ','); y = 302.6; X0, Y0 = p.X0, p.Y0
    p.h_(y, 97, X0, .4); p.pfeil(97, y, 180, 6, 1); p.t(91, 306.6, 'X', 4, stift=.5); p.v_(X0, Y0, y+1.6, .3)
    for i in range(4, 149, 4): p.v_(X0-i*2.54, y, y+2.4, .35); p.mitte(X0-i*2.54, y+5.8, '254' if i == 100 else f(i*2.54), 2.2, 0)
    x = 528.7; p.v_(x, 13, Y0, .35); p.pfeil(x, 13, -90, 5, .8); p.t(534.4, 16.4, 'Y', 4, stift=.5); p.h_(Y0, X0, x+1, .4)
    for i in range(4, 97, 4): p.h_(Y0-i*2.54, x, x+2.8, .35); p.t(x+3.4, Y0-i*2.54+1.1, {80: '203,2', 20: '50,8'}.get(i, f(i*2.54)), 2.4, 6)
    p.t(528.8, 292, '0 - Punkt', 3.3, 12, stift=.45)
def tabellen(p):
    a, m, b, c, o, k, u = 36.8, 54.6, 100.6, 123, 26.3, 32, 196; p.rechteck(a, o, c, u, .45); p.v_(m, o, u, .4); p.v_(b, o, u, .4); p.h_(k, a, c, .4)
    for x, t in ((37.8, 'Schaltkreis'), (63.4, 'Platznummer'), (108, 'Typ')): p.t(x, 30.2, t, 2.7, 4, stift=.4)
    y = 32.4
    for z in D.PLATZ.split('\n'):
        n, pl, typ = z.split('|')
        for i, t in enumerate(pl.split('/')):
            y += 4.075
            if not i: p.t(42, y, n, 2.6, 8); p.t(102.8, y, typ, 2.6, 8)
            e = p.t(56.6, y, t, 2.5, 4 if len(t) > 27 else 8); assert rechts(e) < b-.4, (t, rechts(e))
    x0, xa, xb, xc = 49.3, 79.4, 95.2, 114.2; p.rechteck(x0, 207.2, xc, 281.6, .45); p.v_(xa, 207.2, 281.6, .35); p.v_(xb, 207.2, 281.6, .35); p.h_(215.2, x0, xc, .4); [p.h_(v, x0, xb, .35) for v in (249.2, 254.5, 276.2)]
    for x, v, t in ((50.4, 212.4, 'Kurzbezeichnung'), (82, 212.4, 'Raster'), (96.2, 212.4, 'BohrungsØ'), (52.6, 221.3, 'C1,C2,C3,C4,C5,'), (52.6, 225.5, 'C6,C7,C8,C12'), (85.6, 235.8, '5'), (100.8, 245.2, '0,9'), (52.8, 253.2, 'C9'), (84.4, 253, '7,5'), (51.8, 259.6, 'R1,R2,R3,R4,R5,'), (51.4, 263.7, 'R6,R7,R9,R11,R14,'), (51.4, 267.5, 'R16'), (84, 266.4, '12,5'), (52.4, 280.7, 'R8'), (84.2, 280.4, '11,3')): p.t(x, v, t, 2.7, 6, stift=.35)
    p.t(119, 319, 'Diese Unterlage gilt für die Lp  889420 (1)', 3, 6); p.h_(320.4, 117.3, 188.6, .4)
    for x, v, t in ((227.6, 321, 'Die  Eprom, vollst.  1D34, 2D34  ( Platz-Nr.: 55, 56)'), (227.6, 325.2, 'sind  nach  dem  Schwallöten  auf  die Fassung  (Pos. 39)'), (227.6, 328.9, 'zu  setzen .')): p.t(x, v, t, 2.7, 9, stift=.4)
    for x, v, t in ((228.4, 343.6, 'Schaltkreis  auf  Platz  27  darf  nur  Typ  DL 004 D  sein.'), (235, 347.6, '"'), (247.6, 347.6, '"'), (255.6, 347.6, '"'), (262.6, 347.6, '4'), (270.6, 347.6, '"'), (277.4, 347.6, '"'), (283.6, 347.6, '"'), (289, 347.6, 'DL 008 D'), (306, 347.6, '"'), (227.8, 359.4, 'Vor  dem  Schwallöten  die  Bohrungen  für  die  Prüfpunkte'), (227.8, 363.3, 'XP1.....XP6  auf  der  Lötseite  abkleben!')): p.t(x, v, t, 2.9, 5)
def feld(p, zn, ben, dat3, von, werk, ersatz):
    e = lambda x, y, t, h=2.6, sp=10, w=.3: p.t(x, y, t, h, sp, stift=w)
    e(336, 317, 'AS 0.0.17/ 9999 EAW-S9033', 2.8, 14); e(410, 317, 'zugehöriger  Stromlaufplan :  Ms 889 433 - 2,3,4  Bl. 1 - 9', 2.6, 12, .35)
    e(415.6, 336.6, 'Hierzu :   Ms St  '+zn, 3.3, 14, .4); e(413, 363, 'Leiterplatte  P8000/ WDC', 4.4, 8, .5); e(486.4, 363, ',', 4.4); e(491.4, 363, ben, 4.4, 12, .5); e(444, 391.4, von, 4.4, 26, .5); e(552.4, 357.4, '1 : 1', 4, 10, .4); e(553.6, 392, 'EAW', 4.2, 12, .45); e(566, 398.8, werk, 2.8, 8, .35); e(421.4, 402.6, ersatz, 2.6, 10)
    for y, n, a, d in ((351.6, '3', '317 616', dat3), (358, '2', '317 274', '16.11.87'), (365.4, '1', '317 273', '4.11.87')): e(339.6, y, n, 2.7); e(348.6, y, 'ÄM '+a, 2.7, 8); e(375.8, y, d, 2.6, 8)
    F = lambda *q: p.linie(glatt(list(q)), .3)
    for y in (351.6, 358): F((393, y-2), (394, y-2.6), (394.6, y-2), (393.2, y-.2), (394.8, y-.2)); F((395.8, y-1.6), (395.6, y-.1)); p.dot(396.2, y-2.4, .2); p.dot(396.9, y-.2, .2)
    p.unterschrift = None
    from nb_teile import A2; A2.unterschrift(p, 'Heyer neu', 392.6, 365, .8)
    e(340.4, 379.2, '1987', 2.7, 14); e(358.4, 385.2, '8.9.', 2.7); e(358.4, 391.2, '8.9.', 2.7)
    F((384.6, 381.6), (383.4, 385.2)); F((386.4, 383), (383.8, 384.4), (386, 385), (388.4, 384.8), (390.4, 384.6)); F((391, 383.6), (390.6, 384.9), (392, 384.8)); F((394.4, 383.4), (392.6, 383.8), (392.6, 384.9), (394.2, 384), (395.2, 381.2), (394.6, 384.9)); A2.unterschrift(p, 'Heyer neu', 381, 391.6, 1.2)
def grund(name, titel):
    p = WP(name, 594, 420, titel); rahmen_a2(p); schriftfeld(p, True); return p

"""WDOS-Erweiterungsmodul, 1-MByte-RAM-Karte 721 074 (Lp 721 073): ENTWURF nach Platinenfotos, keine Originalunterlage. Lage in Platinen-mm (foto_wd2.py), Blatt = Platine + (OX, OY)."""
from lp_ew import *
from blatt_LPWD_01 import tisch
from nb_rahmen_e import rahmen_e
from plan_zeichnen import Plan
ZIEL = 'WDOS/svg/Leiterplatte_RAM_01'
OX, OY = 114.8, 71.6
# liegende Schaltkreise: x, y, Breite (Hoehe 7.4), Typ; stehende: x, y, Hoehe (Breite 7.4), Typ
LIEGEND = [(30.6, 5.6, 19.2, 'DL 008 D'), (52.6, 5.6, 19.2, 'DL 004 D'), (74.4, 5.6, 19.2, 'DL 002 D'), (119.6, 5.6, 19.2, 'DL 000 D'), (30.6, 21, 19.2, 'DL 010 D'), (52.6, 21, 19.2, 'DL 000 D'), (73.8, 18.8, 19.2, 'DL 000 D'), (111.8, 62.2, 19.2, 'DL 003 D'), (113.4, 74.2, 20.4, 'DS 8205 D'), (110.2, 87.4, 25.4, 'DL 541 D'), (110.2, 99.8, 25.4, 'DL 541 D'), (110.2, 110.2, 25.4, 'DS 8287 D'), (110.2, 120.6, 25.4, 'DS 8287 D')]
STEHEND = [(9.8, 5, 25.4, 'DL 299 D'), (20, 5, 25.4, 'DL 299 D'), (98.6, 3.6, 19.2, 'DL 000 D'), (110.4, 3.6, 19.2, 'DL 002 D'), (134.4, 16.2, 19.2, 'DL 004 D'), (98.6, 71.4, 25.4, 'DS 8282 D'), (98.6, 109.4, 25.4, 'DS 8282 D')]
def zeichne():
    p = LPW.__new__(LPW); Plan.__init__(p, 'WD2_01', 420, 297, 'P 8000 WDOS, 1-MByte-RAM-Karte 721 074, Bestückung (Rekonstruktion nach Fotos, keine Originalunterlage)'); p.name_ = 'WD2_01'; rahmen_e(p, eigentum=False, kopf='darg')
    H, V, f = p.h_, p.v_, p.f; X = lambda v: v+OX; Y = lambda v: v+OY; T = lambda x, y, *a, **k: p.T(X(x), Y(y), *a, **k); L = lambda *q, w=.5: p.linie([(X(a), Y(b)) for a, b in q], w); re = lambda x, y, b, h, w=.5: p.re(X(x), Y(y), X(x+b), Y(y+h), w)
    L((148.4, 39.9), (148.4, 0), (0, 0), (0, 140.6), (148.4, 140.6), (148.4, 134.6))
    for x, y in ((3.4, 4), (3.4, 136.8), (143.4, 5.2)): p.kr(X(x), Y(y), 1.3, .5); H(Y(y), X(x-2.2), X(x+2.2), .2); V(X(x), Y(y-2.2), Y(y+2.2), .2)
    p.x1(263.2, 119.3, '', 0, 0); p.T(265, 158.9, 'X1', 2.4, 8); p.T(254, 118.3, '1', 1.8); p.T(252.8, 201.3, '32', 1.8, 6)
    # Schaltkreise mit eigener Platzzaehlung
    n = 0
    for x, y, h, t in STEHEND[:2]: n += 1; steh(p, X(x), Y(y), h, n, t)
    for x, y, b, t in LIEGEND[:3]: n += 1; lieg(p, X(x), Y(y), b, n, t)
    for x, y, h, t in STEHEND[2:4]: n += 1; steh(p, X(x), Y(y), h, n, t)
    x, y, b, t = LIEGEND[3]; n += 1; lieg(p, X(x), Y(y), b, n, t)
    for x, y, b, t in LIEGEND[4:7]: n += 1; lieg(p, X(x), Y(y), b, n, t)
    x, y, h, t = STEHEND[4]; n += 1; steh(p, X(x), Y(y), h, n, t)
    n += 1; kuehler(p, X(100.4), Y(26.4), n)
    for x, y, b, t in LIEGEND[7:10]: n += 1; lieg(p, X(x), Y(y), b, n, t)
    x, y, h, t = STEHEND[5]; n += 1; steh(p, X(x), Y(y), h, n, t)
    for x, y, b, t in LIEGEND[10:]: n += 1; lieg(p, X(x), Y(y), b, n, t)
    x, y, h, t = STEHEND[6]; n += 1; steh(p, X(x), Y(y), h, n, t)
    for i in range(9):
        for j in range(4): n += 1; lieg(p, X(5.8+22.86*j), Y(47.4+10.16*i), 19.4, n, '256K x 1', 7, j == 0 and i == 0)
    assert n == 57
    # Kondensatoren (blau, orange, gelb)
    st = [(26.9, y) for y in (48.6, 58.8, 68.9, 79.1, 89.2, 99.4, 109.6, 119.7, 129.9)]+[(49.8, y) for y in (48.6, 58.8, 68.9, 79.1, 89.2, 99.4, 109.6, 119.7, 129.9)]+[(72.7, y) for y in (48.6, 58.8, 68.9, 79.1, 89.2, 99.4, 109.6, 119.7, 129.9)]+[(28.4, 21.5), (51.2, 21.5), (72.8, 20), (51.2, 8), (95.2, 4)]
    for x, y in st: re(x-.9, y, 1.8, 5.4, .4)
    for x, y in ((120.4, 18.7), (118.4, 58.2), (96.6, 98.4), (119, 97.2), (111.8, 131.4), (98, 136.6)): re(x, y, 6.6, 1.8, .4)
    re(133.9, 74.6, 1.8, 6, .4)
    for x, y, b, t, tx in ((57.6, 13.8, 7.6, 'C*', 60.2), (30.8, 15.6, 5.6, 'C*', 32.4)): re(x, y, b, 1.8, .4); T(tx, y+1.45, t, 1.1, 4)
    p.kr(X(51.2), Y(6.2), .9, .4); T(49.6, 4.6, 'C**', 1.4, 4)
    # Widerstaende
    for i in range(14): re(57.2+2.62*i, 32.4, 1.7, 11, .4)
    for x, y, h in ((2.5, 8, 11), (28.2, 8, 11.4), (95.4, 10.8, 7.4), (132.6, 40.6, 14.4), (132.6, 57.4, 11.4)): re(x, y, 1.7, h, .4)
    for x, y, b in ((45.6, 16, 11), (31.4, 18.2, 11), (99.6, 58, 10.6), (99.6, 60.7, 10.6), (99.6, 63.4, 10.6), (99.6, 66.1, 10.6), (99.6, 68.8, 10.6)): re(x, y, b, 1.7, .4)
    # Loetpunktreihe, Drahtbruecke, Aufschrift
    for i in range(9): p.voll((X(110.8+2.54*i), Y(83)), (X(112.4+2.54*i), Y(83)), (X(112.4+2.54*i), Y(84.8)), (X(110.8+2.54*i), Y(84.8)))
    p.frei(*[(X(a), Y(b)) for a, b in ((31.4, 47), (28, 45.8), (22, 45.4), (17.6, 46.6), (15.4, 50.2), (17.4, 53), (24, 55), (31.4, 57))], w=.3)
    # Steckverbinder am Flachbandkabel
    for y0, nr in ((17.6, 1), (84.2, 2)):
        re(-4, y0, 10, 40.4); V(X(-1), Y(y0+3), Y(y0+37.4), .4); V(X(2), Y(y0+3), Y(y0+37.4), .4)
        for i in range(13): p.dot(X(-1), Y(y0+4.96+2.54*i), .45); p.dot(X(2), Y(y0+4.96+2.54*i), .45)
        for i in range(26): H(Y(y0+4.3+1.27*i), X(-20), X(-4), .15)
        p.frei(*[(X(a), Y(y0+b)) for a, b in ((-20, 3), (-21.2, 12), (-19, 22), (-20, 37.4))], w=.25)
    # Hinweise
    f(48, 74, 104.5, 2.6, 'Flachbandkabel', .35); f(48, 77, 108.7, 2.6, '26polig, 2 Stück,', .35); f(48, 79, 112.9, 2.6, 'zu 1XS2 und 2XS2', .35); f(48, 71, 117.1, 2.6, 'der CPU-Karte', .35)
    h = lambda t, x, y, x1, *z: (f(x, x1, y, 2.6, t, .35), p.linie([(x, y+1.1), (x1, y+1.1)] if z[0][0] > x1 else [(x1, y+1.1), (x, y+1.1)], .25), p.linie([(x1 if z[0][0] > x1 else x, y+1.1), *z], .25))
    p.linie([(48, 118.2), (80, 118.2), (X(-14), Y(48))], .25); p.linie([(80, 118.2), (X(-14), Y(94))], .25)
    f(X(20), X(36), Y(39.5), 2.4, 'Drahtbrücke', .3); p.linie([(X(36.5), Y(40.5)), (X(19.6), Y(40.5)), (X(16.8), Y(47.2))], .25)
    f(284, 322, 176, 2.6, '9 Lötflächen, ohne Namen', .35); p.linie([(322, 177.1), (284, 177.1), (X(132.7), Y(83.9))], .25)
    f(284, 318, 120, 2.6, 'Kühlkörper auf Platz 13', .35); p.linie([(318, 121.1), (284, 121.1), (X(127), Y(40))], .25)
    f(36, 176, 38, 5, 'ENTWURF  NACH  FOTOS  -  KEINE  ORIGINALUNTERLAGE', .6)
    f(36, 200, 45, 2.7, 'Lage der Bauteile auf etwa 1 mm genau. Platznummern sind eigene Zählung; die Leiterplatte trägt keine Bauteilnamen.', .35)
    f(36, 151, 49.4, 2.7, 'Aufdruck der Leiterplatte: EAW 721 073 B2, Aufkleber: 721 074.', .35)
    # Tabelle der Bauelemente
    xs, y0, dy = (330, 354, 390, 402), 40, 4.7
    Z = [('Platz', 'Typ', 'Stück'), ('6,8,10,11', 'DL 000 D', '4'), ('5, 7', 'DL 002 D', '2'), ('14', 'DL 003 D', '1'), ('4, 12', 'DL 004 D', '2'), ('3', 'DL 008 D', '1'), ('9', 'DL 010 D', '1'), ('1, 2', 'DL 299 D', '2'), ('16, 18', 'DL 541 D', '2'), ('15', 'DS 8205 D', '1'), ('17, 21', 'DS 8282 D', '2'), ('19, 20', 'DS 8287 D', '2'), ('13', 'R 8207-8', '1'), ('22...57', 'KM 41256 AP-12', '36')]
    tisch(p, xs, [y0+dy*i for i in range(len(Z)+1)], [y0+dy*i for i in range(1, len(Z))])
    for i, z in enumerate(Z): [p.T(xs[j]+1.5, y0+dy*i+3.6, z[j], 2.5, 6) for j in range(3)]
    y1 = y0+dy*len(Z)+8; W = [('Zeichen', 'Bauelement', 'Stück'), ('schmal, lang', 'Widerstand', '26'), ('schmal, kurz', 'Kondensator blau', '39'), ('C*', 'Kondensator orange', '2'), ('C**', 'Kondensator gelb', '1')]
    tisch(p, xs, [y1+dy*i for i in range(len(W)+1)], [y1+dy*i for i in range(1, len(W))])
    for i, z in enumerate(W): [p.T(xs[j]+1.5, y1+dy*i+3.6, z[j], 2.5, 3) for j in range(3)]
    f(322, 396, 267.6, 3.8, 'WDOS, 1-MByte-RAM-Karte, bestückt', .4); f(401.8, 409, 267.6, 3.8, '1:1', .4); f(331, 370, 282.9, 4.2, 'Rekonstruktion', .45); f(290, 377, 246.2, 3, 'zugehörige  Lp :  721 073       Karte :  721 074', .35)
    f(278.4, 284.7, 260.3, 2.3, '2026', .4); f(288, 295.8, 264.6, 2.3, '28.12.'); f(281, 313, 281.8, 2.6, 'nach Fotos gezeichnet', .35)
    return p
def lieg(p, x, y, b, n, t, h=7.4, links=False):
    from plan_zeichnen import rechts
    p.re(x, y, x+b, y+h, .5); p.voll((x+b-1.6, y), (x+b, y), (x+b, y+1.6), (x+b-1.6, y+1.6)); p.T(x+1.2, y+3, str(n), 1.9, 6); e = p.text(0, y+h-1.2, 1.7, t, sp=6, fix=True); e['x0'] = x+.9 if links else x+b-1.4-rechts(e)
def steh(p, x, y, h, n, t, b=7.4): p.ic(x, y, b, h, e=1.6); p.hoch(x+5.6, y+h/2+3.2, t, 1.7, 6); p.T(x+1.2, y+h-1.2, str(n), 1.9, 6)
def kuehler(p, x, y, n):
    p.re(x, y, x+30.4, y+30.4); p.voll((x+27.8, y+30.4), (x+30.4, y+30.4), (x+30.4, y+27.8))
    for i in range(6): [p.h_(y+3.6+4.6*i+d, x, x+30.4, .3) for d in (0, .7) if i != 3]; p.h_(y+17.4, x, x+8, .3); p.h_(y+17.4, x+22.4, x+30.4, .3); p.h_(y+18.1, x, x+8, .3); p.h_(y+18.1, x+22.4, x+30.4, .3)
    p.mw(x+15.2, y+17.7, 'R 8207-8', 2, 6); p.T(x+1.4, y+30.4-1.6+.2, str(n), 1.9, 6)

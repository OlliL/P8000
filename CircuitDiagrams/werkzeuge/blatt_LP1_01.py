"""Leiterplatte, bestueckt, P 8000/16.1 (Index 1), Ms 889213-2 Bl.1, A2. Daten: lp_daten.py (ICs), lp_teile1.py (Rest)."""
import json, math, numpy as np
from plan_basis import ARBEIT, ROOT
from plan_zeichnen import Plan, rechts
from lp_daten import IC1
import lp_teile1 as T
ZIEL = '16-Bit-Rechner/Index_1/svg/Leiterplatte_01'
X0, Y0, G = 506.68, 278.07, 2.54
A = np.array(json.load(open(f'{ROOT}/daten/lp_einmessung.json'))['1']['A'])
def S(px, py):
    """Scanpixel -> Blatt-mm (entzerrt)"""
    x, y = np.linalg.solve(A[:, :2], np.array([px, py])-A[:, 2]); return X0-x, Y0-y
R = lambda x, y: (X0-x*G, Y0-y*G)   # Platinenraster -> Blatt
K_ = lambda k, x, y: R(*T.kachel(k, x, y))
r1 = lambda x, y: S(x/.8, y/.8+1646); r2 = lambda x, y: S(x+797, y+2572); r3 = lambda x, y: S(x/.95+2546, y/.95+2572)
r4 = lambda x, y: S(x, y+360); r5 = lambda x, y: S(x+3935, y+437); sg = lambda x, y: S(x/2.4+2560, y/2.4+3140)
DUENN, MITTEL, DICK, RAHMEN = .2, .35, .5, 1.1
class LP(Plan):
    def t(s, x, y, t, h=2.4, sp=8, **k): return s.text(x, y, h, t, sp=sp, fix=True, **k)
    def L(s, *p, w=MITTEL): s.linie(list(p), w)
    def dot(s, x, y, r=.75): s.kreis(x, y, r, .1, True)
    def strichel(s, a, b, strich=5, luecke=2.5, w=DUENN):
        n = math.hypot(b[0]-a[0], b[1]-a[1]); d = 0; f = lambda q: (a[0]+(b[0]-a[0])*q/n, a[1]+(b[1]-a[1])*q/n)
        while d < n: s.linie([f(d), f(min(d+strich, n))], w); d += strich+luecke
    def bogen(s, x, y, r, a, b, w=MITTEL, **k): return [(x+r*math.cos(math.radians(a+(b-a)*i/16)), y+r*math.sin(math.radians(a+(b-a)*i/16))) for i in range(17)]
    def mitte(s, x, y, t, h, sp=8, **k):
        e = s.t(x, y, t, h, sp, **k); e['x0'] -= (rechts(e)-x)/2; return e
    def rund(s, x0, y0, x1, y1, r, ecken, w=MITTEL, weiss=False):
        """Rechteck mit runden Ecken; ecken = Teil von 'olorurul'"""
        p = []
        for e, cx, cy, a in (('ol', x0+r, y0+r, 180), ('or', x1-r, y0+r, 270), ('ur', x1-r, y1-r, 0), ('ul', x0+r, y1-r, 90)):
            p += s.bogen(cx, cy, r, a, a+90) if e in ecken else [{'ol': (x0, y0), 'or': (x1, y0), 'ur': (x1, y1), 'ul': (x0, y1)}[e]]
        s.linie(p+p[:1], w, weiss=weiss)
def rahmen_a2(p, vordruck_neu=False):
    """A2-Vordruck nach Dynamischer-RAM/Stromlaufplan.tiff (einziger Scan mit vollstaendigem Rand, siehe rahmen_linien.py): 7 mm Rand rundum, Heftrand links nur in den Reihen C-H
    (oben links ausgeklinkt), Buchstaben links und rechts, Mittenmarken rechts (D/E) und unten (4/5). Masse in Scan-mm; p.versatz legt das Blatt (594x420) beim Schreiben richtig."""
    p.versatz = (-5.6, 1.); L, O, RE, U = 6.2, -.4, 599., 418.4   # Aussenlinie
    p.ebene = 'Rahmen'; V = lambda x0, x1, y, h, t: p.text(x0, y, h, t, 'Vordruck', h*.19, x1, 0, fix=True)
    p.rechteck(L, O, RE, U, 1.2); IL, IO, IR, IU, HX, HY = 12.2, 7, 593.4, 411.2, 19.2, 120.8; TX, TY = [80.4+73.8*i for i in range(7)], [52.1+51.8*i for i in range(7)]
    p.linie([(IL, HY), (IL, IO), (IR, IO), (IR, IU), (HX, IU), (HX, HY)], RAHMEN); p.h_(HY, 8.6, 25.2, RAHMEN); p.v_(25.2, HY, IU, RAHMEN)
    for x in TX: p.v_(x, O, IO, DUENN); p.v_(x, IU, U, DUENN)
    for y in TY: p.h_(y, IR, RE, DUENN); p.h_(y, *((L, IL) if y < HY else (HX, 25.2)), DUENN)
    for i in range(8): x = 43.5+73.8*i; V(x, None, 4.7, 2.7, str(i+1)); V(x, None, 416.2, 2.7, str(i+1))
    for i, c in enumerate('ABCDEFGH'): V(8.1 if i < 2 else 21, None, (27.6, 79.4, 139, 183, 234.8, 286.6, 338.4, 390.2)[i], 2.7, c); V(595.2, None, 27.6+51.8*i, 2.7, c)
    def dreieck(*q): p.linie(list(q)+[q[0]], .1); p.el[-1]['voll'] = 1
    x, y = TX[3], TY[3]
    for v in (-1, 1): dreieck((RE, y+.8*v), (RE, y+5*v), (IR+.9, y+.8*v)); dreieck((x+1.2*v, U), (x+5.6*v, U), (x+1.2*v, IU+1))
    # Eigentumsvermerk einheitlich auf allen A2-Blaettern (Nutzer, 28.12.2026), Wortlaut wie Dynamischer-RAM/Stromlaufplan.tiff
    for x, t, l in ((9.6, 'Vervielfältigungen, Weitergabe an Dritte, Bekanntmachung oder andere Nutzung', 84.5), (12.5, 'dieses Konstruktionsdokumentes sind ohne Genehmigung nicht gestattet. Zuwider-', 84.5), (15.4, 'handlung zieht rechtliche Folgen nach sich.', 46.4)):
        p.text(0, 0, 1.8, t, 'Vordruck', .32, l, 0, dreh=(x, 410, -90), fix=True)
def schriftfeld(p, nur_vordruck=False):
    V = lambda x0, x1, y, h, t: p.text(x0, y, h, t, 'Vordruck', h*.19, x1, 0, fix=True)
    X = [sum(r3(x, y)[0] for y in (310, 980))/2 for x in (26, 113, 323, 446, 555, 1495, 1799)]; X.append(593.4)
    Y = lambda y, a=26, b=1960: (r3(a, y)[1]+r3(b, y+(b-a)*.0036)[1])/2
    o, u = Y(295), 411.2; ob = lambda y: Y(y, 26, 555)
    p.h_(o, X[0], X[7], RAHMEN); p.v_(X[0], o, u, RAHMEN); p.v_(X[4], o, u, .9); p.v_(X[5], o, u, .9)
    for q in (348, 399, 450, 501, 552, 602, 653): p.h_(ob(q), X[0], X[4], DUENN)
    ae, da = ob(709), ob(602)
    p.h_(ae, X[0], X[4], .6)
    for x in X[1:4]: p.v_(x, o, ae, DUENN)
    x1, x2 = r3(169, 850)[0], r3(294, 850)[0]
    for x in (x1, x2): p.v_(x, ae, u, DUENN)
    for q in (754, 799, 845, 890, 935): p.h_(ob(q), X[0], X[4], DUENN)
    a, b, c = Y(511), Y(717), Y(893); p.h_(a, X[4], X[7], .35); p.h_(b, X[4], X[7], .35); p.h_(c, X[4], X[5], .35); p.h_(Y(618), X[5], X[7], .35)
    p.v_(X[6], o, Y(618), .35); xs = r3(1880, 580)[0]; p.v_(xs, Y(550), Y(618), .4); xe = r3(1020, 930)[0]; p.v_(xe, c, u, .35)
    def v(x, y, t, xr=None, h=2.5): a_, y_ = r3(x, y); V(a_, r3(xr, y)[0] if xr else None, y_, h, t)
    v(572, 331, 'Halbzeug/Werkstoff', 808); v(572, 539, 'Benennung', 698); v(572, 747, 'Zeichnungs-Nr.', 745); v(572, 921, 'Ers. für', 663); v(1040, 921, 'Ers. durch', 1160)
    v(1533, 332, 'zul. Abw. für Maße', 1762); v(1541, 366, 'ohne Toleranzang.', 1753); v(1512, 540, 'Maßstab', 1610); v(1806, 541, 'Bl.-Anz.', 1884, 2.2); v(1893, 541, 'Bl.-Nr.', 1948, 2.2); v(1512, 647, 'Masse', 1582)
    v(53, 690, 'ÄZ', 87); v(160, 690, 'Mitteilung', 277); v(347, 690, 'Datum', 423); v(469, 690, 'Name', 533); v(195, 739, 'Datum', 270); v(393, 739, 'Name', 457)
    for y, t, r in ((790, 'Bearb.', 110), (836, 'Konstr.', 114), (881, 'Technol.', 131), (970, 'Stand.', 107)): v(37, y, t, r)
    p.ebene = 'Plan'
    if nur_vordruck: return
    e = lambda f, x, y, t, h=2.7, sp=10, w=.3: p.t(*f(x, y), t, h, sp, stift=w)
    e(r3, 666, 400, 'Hierzu : Ms st 889 213 - 213 - 4', 3.2, 14)
    e(r3, 777, 617, 'Leiterplatte, bestückt', 4.9, 16, .5); e(r3, 903, 672, 'P 8000 / 16.1', 4.9, 16, .5)
    e(r3, 827, 820, 'Ms  889 213 - 2', 4, 16, .5); e(r3, 1306, 820, 'Bl.1', 3.8, 16, .35); e(r3, 1671, 580, '1:1', 4.2, 14, .4); e(r3, 1674, 868, 'EAW', 4.4, 14, .5)
    e(r3, 697, 921, 'gl. Nr. (h)', 2.5, 12); e(r3, 1925, 974, '2', 3.2, 10, .4); e(r3, 657, 283, 'AS 0.0.17/09999  EAW-S 9033', 2.8, 18, .25)
    for q in ((130, 130, '1'), (290, 122, 'ÄM 317274'), (822, 117, '9.11.87'), (124, 258, '0'), (298, 262, 'ÄM 317273'), (800, 250, '4.11.87')): e(sg, *q, h=2.9, sp=12)
    for q in ((128, 514, '1986'), (432, 618, '03.11.'), (446, 738, '17.11.')): e(sg, *q, h=2.7, sp=12)
    kringel(p, *r3(1395, 632), 2.3)
    heyer = [[(1138,60),(1122,122)],[(1165,64),(1145,125)],[(1120,102),(1160,92),(1180,95),(1188,84),(1172,86),(1168,104),(1184,110),(1202,88),(1202,106),(1222,88),(1212,126),(1192,150),(1186,140),(1222,110),(1240,90),(1240,104),(1258,86),(1272,92),(1298,90)]]
    z = lambda q, f, dx, dy: [p.linie([sg((x-1120)*f+1120+dx, (y-60)*f+60+dy) for x, y in l], .3) for l in q]
    z(heyer, 1, 0, 0); z(heyer, 1, 4, 135)
    p.linie([sg(x, y) for x, y in ((1258,227),(1280,212),(1306,208))], .3)
    z(heyer, 1.25, -285, 632); p.linie([sg(x, y) for x, y in ((1058,729),(1062,712),(1126,712))], .3)
    for l in ([(912,560),(918,612)],[(970,558),(940,580),(920,598),(942,590),(958,604),(976,594),(990,606),(1008,592),(1020,606),(1040,594),(1062,602),(1080,590)],[(1086,580),(1108,578)],[(1168,566),(1140,574),(1128,594),(1142,606),(1160,590),(1172,562),(1168,596),(1192,602)]): p.linie([sg(*q) for q in l], .3)
def kringel(p, x, y, r=2): p.kreis(x, y, r, .3); p.mitte(x, y+1.2, '1', 2.4)
def tabellen(p):
    e = lambda f, x, y, t, h=2.7, sp=8, **k: p.t(*f(x, y), t, h, sp, **k)
    x0, xm, x1 = r1(124, 700)[0], r1(441, 700)[0], r1(598, 700)[0]; o, k, u = r1(300, 53)[1], r1(300, 87)[1], r1(300, 1411)[1]
    Z = [q.split('|') for q in '''10,12,15|B084;4,5|B3170V;34,62,121|DL 000D;25,33,83,107|DL 002D;40,42|DL 003D;8,22,30,64,103,120|DL 004D;32,65,93,102,116|DL 008D;17,27,47|DL 010D;23,63,94,99|DL 011D;48|DL 014D;24,28,109|DL 020D;85,92|DL 021D;100|DL 030D;79,101,108,117|DL 032D;80|DL 040D;57,78,81,91,95,96,118|DL 074D;119|DL 093D;115|DL 175D;49|DL 193D;38,43,44,45|DL 374D|1;18,69|DL 540D;37,41,46,50,53,54,56,84,90,97,98,114|DL 541D;36|DL 8127D;70,71,104,105,106|DS 8205D;55,68,88|DS 8282|1;20,39,52,66,67|DS 8286;26|MH 74S00;35|MH 74S04;16|MH 74S51;82|MH 74S74;29|MH 74S112|1;86,87|K531 SP1P;11,13,14|K.170.UP.2;7|D 461D;21|UB 8001C;1,2,3|UB 8010C;19,110,111|UA 855D;76,77|UA 8560D;112,113|UA 857D;72,73,74,75|U 214D20;58,59,60,61|U 2732C45;6,9|MB 111'''.split(';')]
    st = (u-k)/len(Z); p.rechteck(x0, o, x1, u, .3); p.v_(xm, o, u, .3); p.h_(k, x0, x1, .3)
    e(r1, 190, 76, 'Platz - Nr.', 2.8, 16); e(r1, 472, 76, 'Typ', 2.8, 14)
    for i, z in enumerate(Z):
        y = k+st*(i+1)
        if i < len(Z)-1: p.h_(y, x0, x1, DUENN)
        eng = len(z[0]) > 30; a = p.t(x0+2.2, y-1.2, z[0], 2.4 if eng else 2.7, 1 if eng else 8); assert rechts(a) < xm-.5, (z, rechts(a), xm)
        p.t(xm+2.6, y-1.2, z[1], 2.5, 20, form='Aufrecht')
        if len(z) > 2: kringel(p, x1+3.8, y-st/2, 1.9)
    x0, xa, xb, xc = [r2(x, 620)[0] for x in (28, 344, 462, 581)]; Y = lambda y, x=300: r2(x, y)[1]
    p.rechteck(x0, Y(346), xc, Y(904), .3); p.v_(xa, Y(346), Y(904), .3); p.v_(xb, Y(346), Y(904), .3); p.h_(Y(383), x0, xc, .3)
    for y in (542, 660, 739, 858): p.h_(Y(y), x0, xb, .3)
    for x, y, t in ((48, 415, '1VD1 - 2VD1'), (48, 453, '1C2 - 4C2'), (48, 491, '1C5 - 3C5'), (376, 456, '2,5'), (50, 573, '1C1 - 2C1'), (50, 610, '1C4 - 12C4'), (389, 610, '5'), (494, 632, '0,9'),
                    (62, 690, 'C6'), (50, 729, '1C3 - 119C3'), (380, 714, '7,5'), (58, 807, 'R1 ...... R11'), (370, 810, '12,5'), (58, 891, 'R12'), (374, 891, '15')): e(r2, x, y, t, 2.8)
    for x, t in ((45, 'Kurzbezeichnung'), (362, 'Raster'), (474, 'Bohrung')): p.t(r2(x, 372)[0], Y(371.5), t, 2.5, 4)
    x0, xa, xb, xc = [r2(x, 420)[0] for x in (667, 864, 1061, 1337)]; p.rechteck(x0, Y(317, 1000), xc, Y(515, 1000), .3); p.v_(xa, Y(317, 1000), Y(515, 1000), .3); p.v_(xb, Y(317, 1000), Y(515, 1000), .3)
    for y in (355, 386, 418, 449, 482): p.h_(Y(y, 1000), x0, xc if y != 418+31+33 else xb, .3)
    for x, y, t in ((672, 346, 'Wickelbrücke'), (880, 346, 'Verbindung'), (1092, 346, 'Kodierung'), (707, 381, '1 XR1'), (705, 412, '2'), (705, 442, '3'), (704, 474, '4'), (704, 506, '5'),
                    (874, 381, '2XL1'), (948, 381, '- 6XL1'), (876, 412, '5'), (948, 412, '- 10'), (874, 443, '11'), (948, 443, '- 12'), (874, 475, '14'), (948, 475, '- 15'), (874, 507, '16'), (948, 507, '- 17'),
                    (1072, 381, 'BAUD.CLOCK SIO Ø.A int.'), (1100, 412, '"'), (1175, 412, '"'), (1238, 412, '"'), (1280, 412, 'B int.'), (1072, 442, 'BUSACK - für Test'), (1072, 474, 'nach Prüfung der Lp'), (1070, 505, 'Wickelbrücken legen!')): e(r2, x+(4 if x < 1000 else 3), y, t, 2.4, 2)
    for x, y, t in ((660, 639, 'Zugehörige Lp: Ms 889131 (1)'), (658, 680, 'Zugehöriger Stromlaufplan P8000/16.1'), (836, 720, 'Zeichn.-Nr Ms 889255 Bl.1-14')): e(r2, x, y, t, 3, 10)
    kringel(p, *r2(1237, 596), 2.3)
    for x, y, t in ((1395, 612, 'Polarität von 1N1 bzw 2N1'), (1390, 648, 'beachten! (In Leseansicht der'), (1385, 681, 'Kennzeich. muß sich der Anschl.'), (1385, 712, '1 links befinden)'), (1384, 817, 'Kond.  C10  auf Schaltkreis'), (1380, 849, '3D9 (Pin 7) und 5D16 (Pin 10)'), (1381, 881, 'löten.'),
                    (1360, 980, '6. Rechter Anschluß von R12 an'), (1378, 1010, 'Pin 11 von 2D5 (Platz 40) anlöten.')): e(r2, x-12, y, t, 2.6, 2)
def achsen(p, notiz=True):
    xr = lambda v: X0-v; yb = r2(900, 170)[1]; a = r2(128, 167)[0]
    p.h_(yb, a, X0, .3); p.linie([(a, yb), (a+4.6, yb-.7), (a+4.6, yb+.7), (a, yb), (a+4.6, yb-.25), (a+4.6, yb+.25), (a, yb)], .5); p.t(*r2(146, 146), 'X', 3.4)
    p.v_(X0, Y0, yb+1.2, .25); p.t(*r3(1361, 106), '0 - Punkt', 4, 24, form='Aufrecht', stift=.5)
    for i in range(4, 149, 4):
        v = round(i*2.54, 2); p.v_(xr(v), yb, yb+2.2, .3)
        t = f'{v:.2f}'.replace('.', ','); t = {'355,60': '355,6', '304,80': '304,8', '254,00': '254'}.get(t, t); p.mitte(xr(v), yb+7, t, 2.3, 0, form='Achse')
    xy = r5(181, 700)[0]; yo = r5(184, 38)[1]; p.v_(xy, yo, Y0, .3); p.linie([(xy, yo), (xy-.7, yo+5), (xy+.7, yo+5), (xy, yo), (xy-.25, yo+5), (xy+.25, yo+5), (xy, yo)], .5); p.t(*r5(218, 70), 'Y', 3.8); p.h_(Y0, X0, xy, .3)
    for i in range(4, 97, 4):
        v = round(i*2.54, 2); y = Y0-v; p.h_(y, xy, xy+3, .3)
        if notiz and i in (40, 44): continue   # im Original von der Bauabweichung verdeckt
        p.t(xy+3.6, y+1.2, f'{v:.2f}'.replace('.', ','), 2.5, 6)
    if not notiz: return
    y = Y0-40*2.54; p.t(xy+3.6, y+1.2, 'verklebt', 2.6, 8)
    x, y = xy+3.8, Y0-44*2.54; p.t(x, y, 'Bauabweichung :', 2.8, 8); p.h_(y+1.2, x, x+23.5, .35)
    for i, t in enumerate(('C9 auf 2D7 auf-', 'liegend mit', 'Pos. 74 verklebt')): p.t(x+30.2, y+4.1*i, t, 2.8, 5)
def schnitt(p):
    f = r4; p.t(*f(272, 241), 'A - A', 3.4, 8); p.L(f(262, 250), f(374, 250), w=.4)
    p.t(*f(200, 318), '71', 4.6, 6, stift=.45); p.L(f(188, 323), f(250, 323), f(366, 412), w=DUENN); p.t(*f(553, 322), '72', 4.6, 6, stift=.45); p.L(f(596, 328), f(532, 328), f(420, 412), w=DUENN)
    p.t(*f(610, 347), 'unterhalb der', 2.9, 6); p.t(*f(604, 380), 'Lp umgebogen', 2.9, 6)
    a, b = f(328, 372), f(420, 410); 
    for x in (333, 338, 409, 414): p.L(f(x, 404), f(x, 419), w=.3)
    p.rund(*a, *b, (b[1]-a[1])/2-.01, 'olorurul', .45, True)
    c, d = f(257, 419), f(522, 431); p.rechteck(*c, *d, .35)
    for i in range(22): x = c[0]+.6+i*1.5; p.linie([(x, c[1]), (min(x+1, d[0]), d[1])], .18)
    for x in (356, 393): p.dot(*f(x, 389), .8); p.L(f(x, 389), f(x, 419), w=.45); p.L(f(x, 431), f(x, 445), w=.45)
    p.L(f(334, 431), f(342, 441), w=.5); p.L(f(414, 431), f(407, 441), w=.5)
def raster(p):
    p.ebene = 'Raster'
    for i in range(150): p.linie([R(i, 0), R(i, 98.4)], .08, .62)
    for i in range(99): p.linie([R(0, i), R(149.5, i)], .08, .62)
    p.ebene = 'Plan'
def grundplatte(p):
    p.ebene = 'Plan'; a, b = R(149.5, 98.4), R(0, 0); p.rechteck(*a, *b, .8); p.L(R(145.5, 98.4), R(145.5, 0), w=.4)
    for k, z in T.HATCH.items():
        for q in z.split('|'):
            x, y, u, v = map(float, q.split()); m = ((x+u)/2-5, (y+v)/2-5); p.L(K_(k, x, y), K_(k, *m), K_(k, u, v), w=.25)
    for k, x, y, kr in T.LOCH:
        x, y = K_(k, x, y); p.kreis(x, y, 1.75, .45)
        if kr: p.h_(y, x-3.1, x+3.1, .18); p.v_(x, y-3.1, y+3.1, .18)
    p.kreis(*K_('20', 770, 826), .9, .3)
def ics(p, IC, kurz=(52, 85, 62, 18, 115, 6, 9), flach=(7,)):
    for k, d in IC.items():
        x, y, n, w = d['x'], d['y'], d['pins']//2, d['w']
        if k in (110, 111):
            m = y-w/2; p.L(R(x-1, m), R(x+n-1, m), w=DICK); p.L(R(x-1, y), R(x-1, y-w), w=DICK); p.dot(*R(x, y)); continue
        if k in (58, 59, 60, 61): continue
        f = y-(.72 if k in kurz+flach else 1); a, b = (.6, .5) if k in kurz else (0, 0)
        p.dot(*R(x, y)); p.L(R(x+w-a, f), R(x+b, f), w=DICK); p.L(R(x+w/2, f), R(x+w/2, y+n-(k != 9)-(k == 47)), w=DICK)
def eprom(p, nummern=('889385', '889383', '889386', '889384')):
    for a, l, r, bo in ((198, 240, 392, 426), (432, 466, 618, 648), (656, 687, 842, 874), (880, 912, 1062, 1096)):
        i = [198, 432, 656, 880].index(a); x = (63, 56, 49, 42)[i]; f = lambda u, v: K_('12', u, v)
        p.rechteck(*f(a, 692), *f(bo, 1077), .5); lx, rx = f(l, 0)[0], f(r, 0)[0]; o, u = f(0, 697)[1], f(0, 1077)[1]
        p.rund(lx, o, rx, u, 1.2, 'olorurul', .45); z = {58: 0}; w = ((260, 373), (488, 595), (711, 817), (937, 1042))[i]
        p.rund(*f(w[0], 770), *f(w[1], 965), 1.4, 'olorurul', .4)
        m = (lx+rx)/2; b = p.bogen(m, u+.35, 1.75, 180, 360); p.linie(b, .45); p.h_(u, m-1.7, m+1.7, .5)
        for q in (x, x+6):
            X_ = R(q, 0)[0]
            for j in range(12): yy = R(0, 35+j)[1]; p.v_(X_, yy-.75, yy+.35, .4)
            p.dot(*R(q, 34)); p.dot(*R(q, 33))
        zn = nummern[i] if nummern else ''; zn and p.text(0, 0, 3, zn, sp=6, fix=True, dreh=(f((299, 527, 749, 976)[i], 0)[0], f(0, 948)[1], -90))
        p.t(*f((290, 512, 738, 968)[i], (737, 737, 739, 741)[i]), str(58+i), 2.8); p.t(*f((280, 498, 742, 948)[i], 1062), ('4D41', '3D41', '2D41', '1D41')[i], 2.7)
def bauteile(p):
    for n, (x0, y0, x1, y1) in T.ZWEI.items(): p.L(R(x0, y0), R(x1, y1), w=.4); p.dot(*R(x0, y0)); p.dot(*R(x1, y1))
    for n, ((x, y), q, r, off) in T.RUND.items():
        cx, cy = R(x, y); c = 3.2 if n != '4C2' else 2.4
        if off: p.linie(p.bogen(cx, cy, c, off[1], off[0]+360), .4)
        else: p.kreis(cx, cy, c, .4)
        for u in q: p.dot(*(R(u, y) if r == 'x' else R(x, u)))
    for k, z in T.PLUS.items():
        for q in z.split('|'): x, y = K_(k, *map(float, q.split())); plus(p, x, y, 1)
    for q in T.PLUSR: plus(p, *R(*q), .65)
    f = lambda x, y: K_('03', x, y)   # Quarz C8 mit Buegel, Schnitt A-A
    p.rund(*f(711, 360), *f(880, 487), 2, 'orur', .45); p.L(f(711, 343), f(711, 503), w=.4); p.L(f(768, 360), f(768, 487), w=.45); p.dot(*f(768, 360)); p.dot(*f(768, 487))
    for y in (391, 456): p.dot(*f(668, y)); p.L(f(668, y), f(711, y), w=.4)
    for y in (354, 487):
        p.L(f(590, y), f(641, y), w=.3); a, b = f(641, y); p.linie([(a, b), (a-2.6, b-.6), (a-2.6, b+.6), (a, b)], .45); p.L(f(643, y-23), f(643, y+23), w=.7)
    f = lambda x, y: K_('13', x, y)   # Quarz C9 auf 2D7
    p.rund(*f(1063, 791), *f(1172, 947), 1.6, 'olor', .55); p.L(f(1048, 947), f(1183, 947), w=.8)
    for x in (5, 3): p.dot(*R(x, 37)); p.L(R(x, 37), (R(x, 0)[0], f(0, 947)[1]), w=.4)
    p.t(0, 0, 'C9', 2.7, dreh=(*f(1108, 908), -90))
    f = lambda x, y: K_('21', x, y)   # 1D2/2D2, 1VD1/2VD1
    p.rechteck(*f(452, 872), *f(692, 903), .4); p.L(f(572, 872), f(572, 903), w=.4); p.L(f(452, 881), f(476, 881), w=.4); p.L(f(512, 881), f(622, 881), w=.4); p.L(f(664, 881), f(692, 881), w=.4)
    p.t(*f(484, 899), '4', 1.9)['fest'] = 1; p.t(*f(636, 899), '5', 1.9)['fest'] = 1
    for k, d in (('21', [(936, 855), (1006, 855), (1006, 897), (968, 858)]), ('22', [(384, 791), (468, 791), (468, 825), (430, 794)])): p.L(*[K_(k, *q) for q in d], w=.35)
    p.dot(*K_('21', 990, 873)); p.dot(*K_('22', 447, 805)); p.dot(*K_('22', 247, 763), .7)
    # Netzwerke und Fassungsreihe D35 als schmale Streifen
    for k0, x0, x1, y0, k1, y1, pu in (('11', 520, 554, 1045, '21', 723, ((537, 1062), None)), ('11', 843, 878, 1046, '21', 726, ((860, 1063), None)), ('11', 909, 942, 1046, '21', 279, ((924, 1064), None)), ('11', 1100, 1131, 1046, '21', 281, ((1115, 1065), None))):
        a = K_(k0, x0, y0); b = K_(k1, x1, y1); p.rechteck(a[0], a[1], b[0], b[1], .3); p.dot(*K_(k0, *pu[0]))
    p.dot(*K_('21', 538, 708)); p.dot(*K_('21', 861, 711))
    p.t(*K_('11', 899, 1036), '1', 2.4); p.t(*K_('11', 1097, 1036), '1', 2.4)
    # Wickelstifte XL1
    r = .7; q = []
    for i in range(5): q += [(45, 12.85-i, str(6+i), -1), (44, 12.85-i, str(1+i), 1)]
    for x, y, t, s in q:
        a, b = R(x, y); p.kreis(a, b, r, .35); e = p.t(a+1.35, b+.95, t, 1.9, 4); e['fest'] = 1
        if s < 0: e['x0'] = a-1.25-(rechts(e)-e['x0'])
    p.L(R(44.9, 12.5), R(44.1, 12.2), w=.6); p.L(R(44.7, 8.85), R(44.3, 8.85), w=.6)
    for k, x, y, t, tx, ty in (('01', 1165, 424, '17', 1147, 472), ('01', 1198, 423, '16', 1200, 473), ('02', 80, 386, '14', 60, 370), ('02', 145, 386, '15', 134, 368), ('21', 1058, 361, '13', 1034, 332), ('21', 1089, 361, '12', 1083, 340), ('21', 1121, 362, '11', 1132, 389)):
        p.kreis(*K_(k, x, y), .85 if k != '21' else .75, .4); p.t(*K_(k, tx, ty), t, 2.1, 4)
    p.L(K_('01', 1178, 424), K_('01', 1186, 424), w=.7); p.L(K_('02', 91, 386), K_('02', 134, 386), w=.8); p.L(K_('21', 1099, 361), K_('21', 1111, 361), w=.7)
def plus(p, x, y, r): p.h_(y, x-r, x+r, .3); p.v_(x, y-r, y+r, .3)
def stecker(p, dx23=0):
    for name, xm in (('X13', 127), ('X12', 118), ('X11', 109), ('X10', 100), ('X9', 91)):   # indirekte Steckverbinder, 96polig
        q = lambda dx, y: (R(xm, 0)[0]+dx/KM, R(0, y)[1]); o, u = 89.85, 52.6
        a, b = q(-64, o), q(64, u); p.linie([a, (b[0], a[1]), b, (a[0], b[1]), a], .5, weiss=True)
        yo, y2, y3 = 88.12, 87.72, 87.5; yu, v2, v3 = 54.4, 54.9, 55.2
        p.L(q(-12, yo), q(-53, yo), q(-53, yu), q(0, yu), w=.4); p.L(q(-48, yo), q(-48, yu), w=.3); p.L(q(57, y2), q(-42, y2), q(-42, v2), q(57, v2), q(57, y2), w=.4)
        p.L(q(0, y2), q(0, y3), q(46, y3), q(46, v3), q(0, v3), q(0, v2), w=.4); p.L(q(51, y2), q(51, v2), w=.3)
        for y in (89, 53.55):
            c = R(xm, y); p.kreis(*c, 2.4, .4); p.kreis(*c, 1.8, .4); p.h_(c[1], c[0]-3.6, c[0]+3.6, .18); p.v_(c[0], c[1]-3.6, c[1]+3.6, .18)
        for dx, t in ((-1, 'a'), (0, 'b'), (1, 'c')):
            X_ = R(xm-dx, 0)[0]; p.dot(X_, R(0, 86.85)[1]); p.dot(X_, R(0, 55.85)[1]); p.mitte(X_-.15, R(0, 85.55)[1], t, 1.8, form='Aufrecht')['fest'] = 1; p.strichel((X_, R(0, 85.3)[1]), (X_, R(0, 56.3)[1]), 9, 1.8)
        e = p.t(0, R(0, 86.85)[1]+1, '1', 2.1); e['x0'] = R(xm, 0)[0]-5.9; e = p.t(0, R(0, 55.85)[1]+1, '32', 2.1, 4); e['x0'] = R(xm, 0)[0]-7.6
    fx = lambda x, y: S(x/.75+1500, y/.75+330)
    for x0, xa, xb in ((333, 96.1, 84), (906, 58, 46)):   # X2, X3 mit Auswurfhebeln (dx23: Versatz nach links in Rastern)
        d = x0-333-dx23*2.54*7.888*.75; xa += dx23; xb += dx23; f = lambda x, y: fx(x+d, y); a, b = f(333, 163), f(633, 250); a = (a[0], (a[1]+f(633, 163)[1])/2); u = R(0, 94.1)[1]; m = f(480, 214)[1]; l = f(362, 0)[0]; r_ = f(604, 0)[0]
        X1, X2 = f(333, 200)[0], f(632, 200)[0]; o = R(0, 99.9)[1]; m = R(0, 96.5)[1]; e = R(0, 93.4)[1]
        for sgn, bx in ((1, X1), (-1, X2)):
            g = lambda dx, y: (bx+sgn*dx/.75/7.888, f(480, y)[1]); p.linie([g(0, 170), g(0, 103), g(-22, 97), g(-20, 89), g(23, 101), g(21, 111), g(15, 109), g(15, 170)], .45, weiss=True); p.L(g(23, 101), g(15, 106), w=.3); p.L(g(15, 103), g(15, 109), w=.4)
        p.linie([(X1, o), (X2, o), (X2, e), (X2-4.9, e), (X2-4.9, u), (X1+4.9, u), (X1+4.9, e), (X1, e), (X1, o)], .5, weiss=True); p.h_(m, X1, X2, .4)
        for x in (X1, X2-4.9): p.v_(x, m, e, .4); p.v_(x+4.9, m, e, .4); c = (x+2.45, R(0, 95.35)[1]); p.kreis(*c, 1.5, .4); p.h_(c[1], c[0]-3, c[0]+3, .18); p.v_(c[0], c[1]-3, c[1]+3, .18)
        for x in (xa, xb): p.L((R(x, 0)[0], u), R(x, 91.4), w=.4); p.dot(*R(x, 93.35)); p.dot(*R(x, 91.4))
        z = 5.2; [p.strichel((R(xa, 0)[0]+z+2.3, R(0, y)[1]), (R(xb, 0)[0]-1.4, R(0, y)[1]), 4, 3) for y in (93.35, 91.4)]
    f = lambda x, y: S(x/1.9+3609, y/1.9+1980)   # X1 Stromversorgung
    q = [f(*a) for a in ((282, 386), (422, 386), (422, 471), (498, 471), (498, 740), (418, 740), (418, 825), (282, 825), (282, 761), (291, 761), (291, 449), (282, 449), (282, 386))]
    p.linie(q, .5, weiss=True); p.rechteck(*f(282, 386), *f(346, 449), .5); p.rechteck(*f(281, 761), *f(346, 825), .5); p.kreis(*f(315, 418), 1.95, .4); p.kreis(*f(315, 795), 1.95, .4); p.rechteck(*f(338, 506), *f(353, 693), .35)
    for y, n, dy in ((15, '5', -1.4), (11, '1', 3.4)):
        l = f(291, 600)[0]; a, b = R(12, y), R(10, y); p.L(a, (l, a[1]), w=.4); p.dot(*a); p.dot(*b); p.mitte(a[0]+.2, a[1]+dy, 'B'+n, 2, form='Aufrecht'); p.mitte(b[0]+.3, b[1]+dy, 'A'+n, 2, form='Aufrecht')
    p.strichel(R(10, 14.6), R(10, 11.4), 3, 1.6)
    KZ = KM
    for name, li, in (('X8', 116.2), ('X7', 94.68), ('X6', 68.12), ('X5', 46.72), ('X4', 25.22)):   # D-Sub 25polig, Masse in Pixeln ab linker Kante
        x_ = R(li, 0)[0]; f = lambda x, y: (x_+x/KZ, Y0+(y-1095)/KZ); B = 663
        a, b = f(0, 915), f(B, 1095); p.linie([a, (b[0], a[1]), b, (a[0], b[1]), a], .45, weiss=True)
        for i in (0, 1):
            m = lambda x, y: f(B-x if i else x, y); s = sorted
            for q in ((0, 1095, 66, 1127),): u, v = s((m(q[0], 0), m(q[2], 0))); y0, y1 = m(0, q[1])[1], m(0, q[3])[1]; p.linie([(u[0], y0), (u[0], y1), m(24 if not i else 42, 1127), m(24 if not i else 42, 1115), m(42 if not i else 24, 1115), m(42 if not i else 24, 1127), (v[0], y1), (v[0], y0)], .4, weiss=True)
            c = m(33, 966); p.kreis(*c, 2.5, .4); p.h_(c[1], c[0]-3, c[0]+3, .18); p.v_(c[0], c[1]-3, m(0, 1135)[1], .18)
            p.L(m(16, 1025), m(16, 1010), m(50, 1010), m(50, 1025), w=.4); p.L(m(0, 1036), m(3, 1025), m(66, 1025), m(72, 1025), w=.4); p.L(m(0, 1037), m(72, 1037), w=.4); p.L(m(0, 1063), m(72, 1063), w=.4)
        p.rechteck(*f(107, 943), *f(561, 1007), .4)
        g, h = f(72, 1025), f(590, 1095); p.linie([g, (h[0], g[1]), h, (g[0], h[1]), g], .4, weiss=True); p.rund(*f(74, 1037), *f(588, 1083), 2.2, 'olor', .4)
        p.h_(f(0, 1083)[1], f(0, 0)[0], f(B, 0)[0], .4); p.h_(Y0, f(0, 0)[0], f(B, 0)[0], .7)
        p.rund(*f(87, 1095), *f(580, 1154), 3, 'urul', .45)
        for x, y in ((128, 958), (543, 958), (145, 984), (528, 987)): p.dot(*f(x, y), .7); p.L(f(x, y), f(x, 1025), w=.4)
        p.strichel(f(140, 953), f(535, 953), 5, 2.3); p.strichel(f(212, 985), f(480, 985), 5, 2.3)
        p.t(*f(70, 958), '13', 2, 4, form='Aufrecht'); p.t(*f(160, 981), '25', 2, 4, form='Aufrecht'); p.t(*f(480, 981), '14', 2, 4, form='Aufrecht'); p.t(*f(538, 938), '1', 2, form='Aufrecht'); p.mitte(*f(300, 1141), name, 3.1, 14)
KM = 32.06/2.54
def draht(p):
    for n, q in T.DRAHT.items():
        z = []
        for a in q+[None]:
            if a: z.append(R(*a))
            elif z: p.L(*z, w=.5); z = []
    for x, y, g in T.ENDEN: p.dot(*R(x, y), 1.05 if g else .75)
    p.t(*r5(22, 1195), 'XR10', 2.7, 6); p.t(*r5(27, 1372), 'XR5', 2.7, 6)
    e = r5(18, 1190); p.L(e, K_('13', 1023, 708), K_('13', 1057, 783), w=DUENN); p.L(r5(20, 1364), K_('13', 1205, 940), w=DUENN)
    # Hinweislinien 69/70 (Fassungen)
    a = r2(1732, 115); b = r3(56, 107); p.L(K_('21', 860, 437), a, (b[0], a[1]), w=DUENN); p.dot(*K_('21', 860, 437), .4); p.t(b[0]-6.6, a[1]-1.2, '69', 4.6, 6, stift=.45)
    a = r3(277, 107); b = r3(340, 107); p.L(K_('12', 230, 1050), a, b, w=DUENN); p.dot(*K_('12', 230, 1050), .4); p.t(b[0]-6.4, a[1]-1.2, '70', 4.6, 6, stift=.45)
def texte(p):
    import re
    for k, z in T.TEXTE.items():
        for q in z.split(';'):
            x, y, t = q.split(maxsplit=2)
            if (k, t) in T.WEG: continue
            h = 2.7 if re.match(r'\d*D\d*$|\d+$|XR|\dU', t) else 3.1 if re.match(r'X\d', t) else 2.1 if re.match(r'[AB]\d|[123]XR1', t) else 2.6
            e = p.t(*K_(k, float(x), float(y)), t, T.KLEIN.get(t, h), 14 if h == 3.1 and t != 'X9' else 6, form='Aufrecht' if re.match(r'[AB]\d', t) else 'Schrift')
            if t in T.FEST: e['fest'] = 1
    for k, z in T.ROT.items():
        for q in z.split(';'):
            q = q.split()
            if len(q) == 3: p.t(0, 0, q[2], 2.6, 6, dreh=(*K_(k[:2], float(q[0]), float(q[1])), -90))
    x, y = K_('03', 1000, 278); p.t(0, 0, '18R5', 2.6, 6, dreh=(x, y, 17))
def zeichne():
    p = LP('LP1_01', 594, 420, 'P 8000/16.1 Leiterplatte, bestückt (Index 1) - Ms 889 213-2 Bl. 1')
    rahmen_a2(p); raster(p); schriftfeld(p); grundplatte(p); stecker(p); ics(p, IC1); eprom(p); bauteile(p); draht(p); texte(p); achsen(p); schnitt(p); tabellen(p)
    from lp_frei import frei; frei(p); return p

"""Bausteine fuer den Winchester-Disk-Controller (Index 1 und 3), aufbauend auf nb_teile.A3/A2. '/' am Namensanfang ist hier ein echter Schraegstrich (/RESET), Querstrich nur ueber {...}."""
from nb_teile import *
class WB:
    ph = 2.3
    def T(s, x, y, t, h=2.6, sp=8, re=False, dreh=False, dy=.6, stift=.3, eng=None):
        """x = linke (re: rechte, eng='m': mittlere) Lage, eng = groesste Breite"""
        o = ''; teil = []
        for c in t:
            if c == '{': a = o
            elif c == '}': teil.append((a, o))
            else: o += c
        def w(q):
            if not q: return 0
            s.text(0, 0, h, q, sp=sp, fix=True); r = rechts(s.el[-1]); s.el.pop(); return r
        br = w(o); q = min(1, eng/br) if eng else 1; balk = [((w(a)+sp*h/100+.15) if a else 0, w(b)) for a, b in teil]; x1 = {}
        if dreh:
            y = y+br if re else y; e = s.text(0, 0, h, o, 'Schrift', stift, sp=sp, fix=True, dreh=(x, y, -90)); [s.v_(x-h-dy, y-b, y-a, .3) for a, b in balk]; return e
        x0 = x-br*q if re else x; e = s.text(x0, y, h, o, 'Schrift', stift, x1=x0+br*q if q < 1 else None, sp=sp, fix=True); [s.h_(y-h-dy, x0+(a+.3)*q, x0+b*q, .3) for a, b in balk]; return e
    def M(s, x, y, t, h=2.6, eng=None, sp=6, dreh=False, **k):
        """mittig um x (dreh: um y)"""
        z = len(s.el); s.T(0, 0, t, h, sp); br = rechts(s.el[z]); del s.el[z:]; b = min(br, eng) if eng else br
        return s.T(x, y+br/2, t, h, sp, dreh=True) if dreh else s.T(x-b/2, y, t, h, sp, eng=eng, **k)
    def Z(s, *q, h=2.6, **k): [s.T(x, y, t, h, **k) for x, y, t in q]
    def box(s, x0, ys, x1, *namen, h=2.9, w=.4):
        """Verweiskaesten 'Bl.n' untereinander, ys = Trennlinien"""
        ys = [float(y) for y in ys.split()]; s.rechteck(x0, ys[0], x1, ys[-1], w); [s.h_(y, x0, x1, w) for y in ys[1:-1]]
        for a, b, n in zip(ys, ys[1:], namen): g = min(h, (b-a)*.72); s.M((x0+x1)/2, (a+b)/2+g/2, 'Bl.'+n, g)
    def bus(s, *q, w=1.1): s.linie(list(q), w)
    def W(s, *q, w=.25): s.linie(list(q), w)
    def pin(s, x, li, liste, ph=None, d=.7):
        """'y [o]Pin xEnde; ...' an der Kastenkante x"""
        ph = ph or s.ph
        for q in liste.split(';'):
            if not q.strip(): continue
            y, n, xe = (q.split()+['-'])[:3]; y = float(y); k = n[0] == 'o'; n = n.lstrip('o')
            if xe != '-': s.h_(y, *sorted((x, float(xe))))
            if k: s.kreis(x, y, .8)
            if n and n != '-': s.T(x-d-.4*k if li else x+d+.5*k, y-.65, n, ph, 4, re=li)
    def g(s, x0, y0, x1, y1, typ, name, li, re, nr=None, h=2.4, ph=None, ty=3.15, ny=.95, w=.45):
        """Gatter: Typ oben, Name unten, Platznummer nr = (x, y, Text) mittig darunter"""
        s.rechteck(x0, y0, x1, y1, w); m = (x0+x1)/2; f = lambda l, a, b: any(q.split()[1][0] == 'o' and a < float(q.split()[0]) < b for q in l.split(';') if q.strip())
        for y, t, g in ((y0+ty, typ, h), (y1-ny, name, h)):
            a, b = x0+(1.2 if f(li, y-g-.7, y+.7) else .6), x1-(1.2 if f(re, y-g-.7, y+.7) else .6); s.M((a+b)/2, y, t, g, b-a)
        s.pin(x0, True, li, ph); s.pin(x1, False, re, ph); nr and s.M(nr[0], nr[1], nr[2], nr[3] if len(nr) > 3 else 2.8)
    def ic(s, x0, y0, x1, y1, xa, xb, li, re, mitte=(), quer='', lh=2.5, ph=None, dl=1, w=.45):
        """li/re: 'y [o]Pin Name [xEnde]; ...', Name '-' = ohne, '_' = Leerzeichen; quer: 'Ly Ry' waagerechte Trennungen in den Randspalten; mitte: (y, h, Text)"""
        s.kasten(x0, y0, x1, y1, *[x for x in (xa, xb) if x], w=w)
        for x, li_, l in ((x0, True, li), (x1, False, re)):
            for q in l.split(';'):
                if not q.strip(): continue
                y, n, la, xe = (q.split()+['-', '-'])[:4]; s.pin(x, li_, f'{y} {n} {xe}', ph); k = n[0] == 'o'; br = (xa or x1)-x0 if li_ else x1-(xb or x0)
                if la != '-': s.T(x+(dl+.3*k)*(1 if li_ else -1), max(float(y)+lh*.45, y0+lh+.7), la.replace('_', ' '), lh, 5, re=not li_, eng=br-dl-.3*k-.4)
        for q in quer.split(): y = float(q[1:]); s.h_(y, *((x0, xa) if q[0] == 'L' else (xb, x1)), .35)
        m = ((xa or x0)+(xb or x1))/2; [s.M(m, y, t, h, (xb or x1)-(xa or x0)-1) for y, h, t in mitte]
    def zf(s, x, ys, von=0, h=2.2, re=False, schritt=1, auf=.7):
        """Leitungsziffern ueber den Leitungen (0 = durchgestrichene Null)"""
        for i, y in enumerate(ys.split()): s.T(x, float(y)-auf, str(von+i*schritt).replace('0', 'Ø') if von+i*schritt == 0 else str(von+i*schritt), h, re=re)
    def kont(s, x, y, li=True, l=3.7, b=1.4, w=.55): q = 1 if li else -1; s.linie([(x+q*l, y-b), (x, y), (x+q*l, y+b)], w)
    def hpf(s, x, y, x1, tx, h=2.6, ty=None):
        """Pfeil nach H: Leitung von x1 nach x"""
        s.h_(y, *sorted((x, x1))); s.spitze(x, y, 180 if x < x1 else 0, 2, 1.2); s.T(tx, (ty or y+h*.5), 'H', h)
    def opf(s, x, y, x1, tx, h=2.8):
        """offener Pfeil nach H"""
        s.h_(y, x, x1); s.linie([(x+2.7, y-1.1), (x, y), (x+2.7, y+1.1)], .3); s.T(tx, y+h*.5, 'H', h)
    def r5(s, x, yr, y0, y1, y2, links='', rechts_='', oben='5P', dp=None, tl=2.6, **k):
        """Widerstand (y0..y1) von der Leitung y2 nach dem Anschlusskreis yr"""
        s.ring(x, yr, .75); s.v_(x, yr+.75, y0); s.rs(x, y0, y1); s.v_(x, y1, y2); oben and s.T(*(dp or (x+1.4, yr-.6)), oben, 2.6)
    def elk(s, x, y0, y, y1, b=2.1):
        """Kondensator in senkrechter Leitung y0..y1, unten Masse"""
        s.v_(x, y0, y-.45); s.h_(y-.45, x-b, x+b, .5); s.h_(y+.45, x-b, x+b, .5); s.v_(x, y+.45, y1)
    def brk(s, x0, x1, y):
        """gesteckte Bruecke"""
        s.linie([(x0, y), (x1, y)], .7); s.punkte((x0, y), (x1, y))
    def ste(s, x, rows, xn, li=False, eng=None):
        """Steckerreihen: (y, Kontakt, xk, Name, xAnfang)"""
        for y, k, xk, n, xa in rows: s.kont(x, y, li, 3, 1.5, .45); xa is not None and s.h_(y, *sorted((xa, x))); k and s.T(xk, y-.7, k, 2.4); n and s.T(xn, y+1.1, n, 2.7, eng=eng)
    def sig(s, *q, h=2.6, **k): [s.T(x, y-(.6 if h < 2.45 else .8), t, h, dy=.35 if h < 2.45 else .6, **k) for x, y, t in q]
    # Unterschriften, am vergroesserten Schriftfeld abgelesen; (x, y) in Bildpunkten ab Schriftfeldecke
    ZU = {'Beh': (((558,1262),(590,1262),(575,1280),(592,1290),(560,1302)), ((572,1262),(560,1302)), ((590,1300),(612,1285),(608,1300),(625,1290),(640,1285),(672,1248),(655,1280),(645,1303),(665,1285),(672,1300),(685,1285),(690,1305)), ((690,1300),(715,1285),(735,1298),(760,1290),(790,1298)), ((790,1298),(812,1285),(800,1302),(835,1250),(825,1300),(850,1290),(878,1250),(855,1300)), ((845,1278),(882,1275))),
      'Mo': (((592,1465),(625,1465),(660,1435),(668,1440),(655,1462),(690,1438),(690,1462),(720,1472),(745,1440),(725,1475),(760,1455),(790,1440),(800,1465),(830,1440),(835,1465),(860,1445),(880,1465),(905,1455),(920,1450),(905,1472)), ((735,1407),(765,1407)), ((850,1430),(882,1427))),
      'Lo': (((552,1112),(542,1160),(538,1225),(555,1222),(565,1195),(560,1222)), ((582,1112),(575,1150))),
      'We': (((545,1165),(542,1215),(560,1225),(580,1175),(575,1160),(590,1205),(600,1220),(600,1190),(612,1200),(605,1218),(622,1216)),),
      'Vi': (((565,1170),(572,1190),(610,1155),(595,1185),(580,1225)), ((600,1185),(612,1195),(608,1230)), ((627,1167),(630,1169))),
      'Sb': (((545,1161),(540,1226),(565,1211),(575,1186),(555,1191)), ((573,1141),(560,1171),(555,1206)))}
    def zug_(s, n, dx=0, dy=0): [s.linie([(230.4+dx+x*.0494, 265.8+dy+(y-1032)*.0494) for x, y in glatt(list(q))], .3) for q in s.ZU[n]]
    def wkopf(s, bl, bearb, init, ers, dx=0, dy=0, nr='3', aend1=False, titel=((308, 339, 253.3, 4.4), (286.5, 368.5, 260.4, 4.4), (300, 335.5, 265.3, 3.8)), ms=(301, 343.5, 278.2), striche=((306.7, 346.4, 239.9),)):
        """Schriftfeld Ms 889 433; dx, dy fuer die A2-Blaetter"""
        s.ebene = 'Plan'; f = lambda x, x1, y, h, t, w=.3: s.f(x+dx, x1 and x1+dx, y+dy, h, t, w)
        for (x, x1, y, h), t in zip(titel, ('P8000/WDC', '(Winchester-Disk-Controller)', 'Stromlaufplan')): f(x, x1, y, h, t, .5)
        f(ms[0], ms[1], ms[2], 4.4, 'Ms 889 433-'+nr, .5); f(385.5, 393, 279, 3.4, 'EAW', .35); f(395.5, 403, 287, 2.2, 'WKEK'); f(402.2, None, 255.9, 3.3, '9', .4); f(409.5, None, 255.9, 3.3, str(bl), .4)
        f(232, 240, 269.8, 2.6, '1986'); f(244.4 if len(bearb) > 6 else 245, 255.3 if len(bearb) > 6 else 252.6, 273.9, 2.6, bearb); f(244.6, 254.6, 278.1, 2.6, '8.1.87'); f(245.5, 254, 286.5, 2.4, '2?.12.'); f(292.8+1, 308.5, 286.6, 2.5, ers)
        f(233.8, None, 260.6, 2.5, '0'); f(240.6, 257, 260.6, 2.5, 'ÄM 317273'); f(260.4, 270.4, 260.6, 2.4, '4.11.87'); s.unterschrift('Heyer neu', 272.6+dx, 260.6+dy, .8)
        s.zug_('Beh', dx, dy); s.zug_('Mo', dx, dy); init and s.zug_(init, dx, dy); [s.h_(y+dy, x+dx, x1+dx, .25) for x, x1, y in striche]
        if aend1:
            f(233.6, None, 256.3, 2.5, '1'); f(240.6, 258.6, 256.3, 2.6, 'ÄM 317274'); f(260.6, 271.2, 256.3, 2.6, '3.2.88')
            for q in (((1310,180),(1315,235)), ((1365,175),(1320,215),(1350,235),(1385,230)), ((1400,210),(1390,232),(1410,230),(1415,205)), ((1440,165),(1425,235)), ((1460,205),(1455,235)), ((1490,215),(1475,225),(1485,237),(1510,230)), ((1545,170),(1530,235)), ((1515,195),(1580,190))): s.linie([(229+x/30, 249+y/30) for x, y in q], .3)
class W3A(WB, A3): pass
class W2A(WB, A2): pass
def _wkopf_a2(s, bl, bearb, init, ers, titel, ms, striche, zahl=(575, 585, 360.4), datum='2?.12.', idy=0):
    """Schriftfeld Ms 889 433-2 auf Rahmen A; Lagen in mm ab Blattecke"""
    s.ebene = 'Plan'; f = s.f
    for (x, x1, y, h), t in zip(titel, ('P8000/WDC', '(Winchester-Disk-Controller)', 'Stromlaufplan')): f(x, x1, y, h, t, .5)
    f(ms[0], ms[1], ms[2], 4.6, 'Ms 889 433-2', .5); f(555.6, 562.8, 392.2, 3.2, 'EAW', .35); f(569, 575.8, 404.3, 2.2, 'WKEK'); f(zahl[0], None, zahl[2], 4, '9', .4); f(zahl[1], None, zahl[2], 4, str(bl), .4)
    f(343.4, 352.4, 380.2, 3, '1986'); f(355, 366, 386.6, 2.9, bearb); f(355, 367.6, 392.8, 2.9, '8.1.87'); f(356.8, 365.6, 403.4, 2.4, datum); f(422.4, 437.4, 403, 2.9, ers)
    f(339.4, None, 367, 2.8, '0'); f(349, 368.6, 367, 2.9, 'ÄM 317273'); f(376.4, 387.8, 367, 2.7, '4.11.87'); s.unterschrift('Heyer neu', 393.4, 367, .85)
    s.zug_('Beh', 114, 114.3); s.zug_('Mo', 113.5, 116.2); init and s.zug_(init, 114.8, 112.5+idy); [s.h_(y, x, x1, .4) for x, x1, y in striche]
W2A.wkopf = _wkopf_a2
def _hochkant(s, n0, hoehe=297):
    """alle Elemente ab n0, gezeichnet in gedrehten Lagen (u nach rechts, v nach unten, siehe rot.py), auf das Blatt drehen: x = v, y = hoehe-u"""
    for e in s.el[n0:]:
        if e['t'] == 'l': e['p'] = [(v, hoehe-u) for u, v in e['p']]
        elif e['t'] == 'k': e['p'] = (e['p'][1], hoehe-e['p'][0])
        elif e['t'] == 'r': a, b, c, d = e['p']; e['p'] = (b, hoehe-c, d, hoehe-a)
        elif e.get('dreh'): u, v, w = e['dreh']; e['dreh'] = (v, hoehe-u, w-90)
        else:
            e['dreh'] = (e['y'], hoehe-e['x0'], -90); e['x1'] = None if e['x1'] is None else e['x1']-e['x0']; e['x0'] = e['y'] = 0
WB.hochkant = _hochkant
def reihe(ys, pins, namen, xe):
    """Pinreihe fuer ic(): namen ein Name fuer alle oder Liste, xe ein Ende fuer alle oder Liste"""
    ys, pins = ys.split(), pins.split(); namen = namen.split(); xe = str(xe).split(); n = len(ys); assert len(pins) == n
    namen = namen*n if len(namen) == 1 else namen; xe = xe*n if len(xe) == 1 else xe
    return ';'.join(f'{y} {q} {l} {e}' for y, q, l, e in zip(ys, pins, namen, xe))
from nb_rahmen_g import rahmen_g
class W4A(WB, A2):
    """A4 hoch mit Rahmen G"""
    def __init__(s, name, titel): Plan.__init__(s, name, 210, 297, titel); s.name_ = name; rahmen_g(s); s.ebene = 'Plan'

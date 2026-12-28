"""Bausteine fuer die Stromlaufplaene des 8-Bit-Rechners. Verfahren wie beim 16-Bit-Rechner: jede Leitung, jeder Knoten und jeder Kreis
steht ausdruecklich im Blattskript (r8_geo_*.json dient nur als Masstabelle).
Text: '/NAME' = Querstrich ueber allem, 'C/{D} SEL' = Querstrich nur ueber dem Teil in Klammern, '^I' = I mit Querbalken."""
import json, math, os
from plan_a2 import BlattA2
from plan_zeichnen import Plan, rechts
from blatt_LP1_01 import rahmen_a2, schriftfeld
class R8(BlattA2):
    def __init__(s, name, bl, rahmen=True):
        Plan.__init__(s, name, 594, 420, f'P 8000/8.1 Stromlaufplan, Ms 889 254-2, Bl. {bl} von 4'); s.bl = bl; s.name_ = name
        if rahmen == 'C': from r8_rahmen_c import rahmen_c; rahmen_c(s)
        elif rahmen: rahmen_a2(s, True); schriftfeld(s, True)
        s.ebene = 'Plan'
    # --- Text
    def T(s, x, y, t, h=2.6, sp=8, re=False, dreh=False, dy=.6):
        """x = linke (re: rechte) Kante, y = Grundlinie; dreh: von unten nach oben, x = Grundlinie, y = unteres Ende"""
        ganz = t.startswith('/'); t = t[1:] if ganz else t; teil = []; o = ''; i = 0
        while i < len(t):
            if t[i] == '{': a = o
            elif t[i] == '}': teil.append((a, o))
            else: o += t[i]
            i += 1
        def w(q): s.text(0, 0, h, q, sp=sp, fix=True); r = rechts(s.el[-1]); s.el.pop(); return r
        br = w(o); balk = [(0, br)] if ganz else [((w(a)+sp*h/100+.15) if a else 0, w(b)) for a, b in teil]
        if dreh:
            e = s.text(0, 0, h, o, sp=sp, fix=True, dreh=(x, y, -90)); [s.v_(x-h-dy, y-b, y-a, .3) for a, b in balk]
        else:
            x0 = x-br if re else x; e = s.text(x0, y, h, o, sp=sp, fix=True); [s.h_(y-h-dy, x0+a+.3, x0+b, .3) for a, b in balk]
        return e
    # --- IC: li/re = 'y Pin Name [Signal[@x]] [Leitungsende x]; ...'; 'o' vor der Pinnummer = Negationskreis, '-' = nichts, '_' = Leerzeichen, Name '>C' = Takteingang
    def ic8(s, name, nx, ny, x0, y0, x1, y1, pos, li='', re='', lx=None, rx=None, t=(), h=2.4, ph=1.8, nh=3, w=.45, sh=2.4):
        s.kasten(x0, y0, x1, y1, *t, w=w); s.T(nx, ny, name.replace('D', '^D'), nh, 8); pos and s.T(*pos, 2.7, 8)
        for f, liste, x in ((-1, li, x0), (1, re, x1)):
            for q in (q.split() for q in liste.split(';') if q.strip()):
                y, pin, la, si, xe = (q+['-']*4)[:5]; y = float(y); k = pin[0] == 'o'; pin = pin.lstrip('o')
                if xe != '-': s.h_(y, *sorted((x, float(xe))))
                if k: s.kreis(x, y)
                if pin != '-': s.T(x+f*(1.1 if k else .6), y-(.8 if '(' in pin else .55), pin, ph, 4, re=f < 0)
                if la[0] == '>': g = 1.5 if t and t[0]-x0 < 4.2 else 2; s.linie([(x, y-1.4), (x+g, y), (x, y+1.4)], .3); s.T(x+g+.2-(g < 2)*.1, y+1, la[1:], 2.1 if g == 2 else 1.9, 6)
                elif la != '-': s.T(x-f*(1.4 if k else .9), y+1.1-max(0, 2-(y1-y)), la.replace('_', ' '), h, 6, re=f > 0)
                if si != '-': si, _, xx = si.partition('@'); s.T(float(xx) if xx else lx if f < 0 else rx, y-.7, si.replace('_', ' '), sh, 6, re=f > 0)
    def g8(s, name, nx, ny, x0, y0, x1, y1, z, nr, li, re, nh=3):
        """Gatter: Funktionszeichen z oben, Platznummer nr darunter; li/re wie ic8 ohne Namen: 'y Pin xEnde'"""
        f = lambda l: ';'.join('{} {} - - {}'.format(*(q.split()+['-'])[:3]) for q in l.split(';') if q); s.ic8(name, nx, ny, x0, y0, x1, y1, None, f(li), f(re), nh=nh); m = (x0+x1)/2
        for t, y, h in ((z, y0+3.9, 2.8), (nr, y0+7.8, 2.6))[z == ' ':]:
            fr = lambda l: 1.15 if any(q.split()[1][0] == 'o' and y-h-.8 < float(q.split()[0]) < y+.8 for q in l.split(';') if q) else .5
            a, b = x0+fr(li), x1-fr(re); e = s.text(m, y, h, t, sp=6, fix=True); br = rechts(e)-m
            if br > b-a: s.el.pop(); e = s.text(m, y-.2, h*(b-a)/br*.97, t, sp=3, fix=True); br = rechts(e)-m
            c = min(max(m, a+br/2), b-br/2); e['x0'] = c-br/2
    def sg(s, name, nx, ny, x0, y0, x1, y1, z, nr, li, re, nh=2.5):
        """kleines Gatter (etwa 4 x 8 mm, Blatt 3 und 4): Funktionszeichen oben, Platznummer unten"""
        f = lambda l: ';'.join('{} {} - - {}'.format(*(q.split()+['-'])[:3]) for q in l.split(';')); s.ic8(name, nx, y0-.8 if name in ('3D2', '5D5', '4D5') and y0-ny > .8 and y0 != 116.5 else ny, x0, y0, x1, y1, None, f(li), f(re), nh=nh, ph=1.7); m = (x0+x1)/2
        k = any(q.split()[1][0] == 'o' and y1-float(q.split()[0]) < 4.6 for q in f(li+';'+re).split(';'))
        for t, y, h in ((z, y0+3.2, 2.3), (nr, y1-(.6 if k else 1.1), 1.7 if k else 2)): e = s.text(m, y, h, t, sp=2, fix=True); e['x0'] = m-(rechts(e)-m)/2
    def dio(s, x, y0, y1, bar, base, name, tx, ty):
        """Diode senkrecht, Katode oben (bar), Anode unten (base)"""
        s.v_(x, y0, y1); s.h_(bar, x-2, x+2, .6); s.linie([(x-2, base), (x+2, base), (x, bar+.2), (x-2, base)], .35); s.T(tx, ty, name, 2.6, 6); s.punkte((x, y0), (x, y1))
    def ck(s, x, y, name, tx):
        """kleiner Kondensator von der Leitung y nach Masse"""
        s.v_(x, y, y+1.05); [s.h_(y+d, x-1.8, x+1.8, .45) for d in (1.2, 2)]; s.v_(x, y+2.1, y+2.8); s.h_(y+2.9, x-1.3, x+1.3, .6); s.punkte((x, y)); s.T(tx, y+3.3, name, 2.4, 6)
    def ff(s, name, nx, ny, x0, y0, x1, y1, tx, nr, ny_, li, re):
        """D-Flipflop, Namen S D C R / Q Q-quer der Reihe nach; li/re = 'y Pin xEnde'"""
        f = lambda l, n: ';'.join('{} {} {} - {}'.format(q[0], q[1], a, (q+['-'])[2]) for q, a in zip((q.split() for q in l.split(';')), n))
        s.ic8(name, nx, ny, x0, y0, x1, y1, (tx+1.2, ny_, nr), f(li, ('S', 'D', '>C', 'R')), f(re, ('Q', '{Q}')), t=(tx,))
    # --- Bauteile
    def rs(s, x, y0, y1, *t, dreh=False): s.rechteck(x-1.35, y0, x+1.35, y1, .3); t and s.T(t[1], t[2], t[0], 2.5, 6, dreh=dreh)
    def rq(s, x0, x1, y, *t): s.rechteck(x0, y-1.35, x1, y+1.35, .3); t and s.T(t[1], t[2], t[0], 2.5, 6)
    def cs(s, x, y0, y, y1, *t, b=2.1):
        """Kondensator in senkrechter Leitung y0..y1, y = Mitte der Platten"""
        [s.h_(y+d, x-b, x+b, .7) for d in (-.75, .75)]; s.v_(x, y0, y-.75); s.v_(x, y+.75, y1); t and s.T(t[1], t[2], t[0], 2.5, 6)
    def gnd(s, x, y, b=3.2): s.h_(y, x-b/2, x+b/2, .8)
    def gnds(s, x, y, b=2.8): s.v_(x, y-b/2, y+b/2, .8)
    def plus(s, x, y, r=1.1): s.h_(y, x-r, x+r, .3); s.v_(x, y-r, y+r, .3)
    def spitze(s, x, y, w=0, l=3, b=1.1):
        """gefuellte Pfeilspitze, Spitze bei (x, y), w = Richtung in Grad (0 rechts, 90 unten)"""
        c, d = math.cos(math.radians(w)), math.sin(math.radians(w)); q = [(x, y)]+[(x-l*c-e*b*d/2, y-l*d+e*b*c/2) for e in (1, -1)]; s.linie(q+q[:1], .15); s.el[-1]['voll'] = 1
    def pf(s, x0, y, x1, t=None, tx=None, bl=None, bx=None, by=None, h=2.4):
        """Pfeil waagerecht von x0 nach x1 mit Name ueber der Leitung und Blattverweis (by = Grundlinie, sonst neben dem Namen)"""
        s.h_(y, *sorted((x0, x1))); s.spitze(x1, y, 0 if x1 > x0 else 180); t and s.T(tx, y-.8, t, h, 6); bl and s.T(bx, by or y-.8, f'(Bl.{bl})', 2, 8)
    def ringnr(s, x, y, n, r=2.2): s.kreis(x, y, r, .35); e = s.text(x, y+1.3, 2.7, n, fix=True); e['x0'] = x-(rechts(e)-x)/2
    def kopf(s, bearb, konstr, aend, ers='gl. Nr. Ausg. (b)', stand='WGSK', dy=0):
        """aend = (Nr, Mitteilung, Datum) von unten nach oben; Unterschriften aus r8_zug_<Name>.json"""
        e = lambda x, x1, y, h, t, w=.3: s.text(x, y+dy, h, t, 'Schrift', w, x1=x1, sp=8, fix=True)
        e(435.5, 504, 361.6, 4.3, 'Stromlaufplan P8000/8.1', .4); e(443.3, 484.3, 390.8, 4.2, 'Ms 889 254 - 2', .4); e(549, 558.8, 396.8, 4, 'EAW', .4); e(574, None, 360.2, 3, '4', .35); e(585.3, None, 360.2, 3, str(s.bl), .35); e(339.5, 348.3, 379.6, 2.6, '1986'); e(358, None, 385.8, 2.5, bearb); e(357.5, None, 392.1, 2.5, konstr); e(421, 453.5, 404.4, 2.5, ers); e(574.5, 584, 408.6, 2.1, stand)
        for i, (n, nr, d) in enumerate(aend): y = 365.4-6.3*i; e(339.7, None, y, 2.5, n); e(348.5 if 'M' in nr else 351, 366.5, y, 2.5, nr); e(375.6, 388, y, 2.4, d)
    def zug(s, name, dx=0, dy=0, k=1):
        """Unterschrift nachgezogen (Punkte am 70fach vergroesserten Scan von Blatt 1 abgelesen), dx/dy = Versatz in mm"""
        ox, oy, z = ZUEGE[name]; [s.linie([(ox+dx+x/70*k, oy+dy+y/70*k) for x, y in q], .3) for q in z]
def folge_(y, pins, lab='-', sig='-', xe='-', von=0, seite=''):
    """fortlaufende Anschluesse: y und pins als Zahlenlisten, lab/sig = Vorsilben, seite = '@x' fuer die Signallage"""
    n = lambda v, i: '-' if v == '-' else v+('Ø' if i == 0 else str(i)); return ';'.join(f"{a} {p} {n(lab, i)} {n(sig, i)}{seite if sig != '-' else ''} {xe}" for i, (a, p) in enumerate(zip(y.split(), pins.split()), von))+';'
ZUEGE = {
 'Zippel': (372, 382, (((465,135),(520,108),(575,100),(588,118),(565,150),(510,190),(450,215),(415,255),(430,225),(475,205),(505,235),(520,255)), ((602,160),(575,185),(565,208)), ((665,105),(712,55)), ((725,150),(680,170),(630,225),(590,310),(555,385),(530,425)), ((820,125),(795,180),(735,255),(690,325),(640,385),(615,405)),
   ((905,245),(918,205),(975,185),(1035,165),(1062,135),(1035,122),(970,138),(905,170),(915,185)), ((1185,95),(1150,140),(1120,200),(1110,250)), ((1295,135),(1345,160),(1420,140),(1465,105),(1460,75),(1425,80),(1385,115),(1348,170),(1360,210),(1450,300),(1550,395),(1550,420),(1500,442),(1450,450),(1415,425),(1400,390),(1412,340)), ((1630,97),(1640,95)))),
 'Heyer': (372, 382, (((490,515),(465,585),(395,665),(350,698)), ((395,680),(480,655),(550,620)), ((622,518),(555,620),(510,715),(530,725),(575,690)), ((695,570),(635,625),(585,690),(585,712),(630,700),(685,680)), ((840,525),(800,590),(700,670),(700,695),(760,690),(815,665)), ((955,512),(880,590),(820,665),(830,688),(910,695),(1020,692),(1060,675),(1105,715),(1140,770),(1155,830),(1130,880),(1085,888),(1020,875),(935,855)), ((1110,710),(1210,682),(1330,660)), ((1435,620),(1480,605)), ((1520,600),(1590,592)), ((1015,730),(900,752),(785,792)), ((785,792),(840,822),(880,837)))),
 'Heyer kurz': (391, 355, (((180,95),(125,165),(100,240),(82,310)), ((130,195),(180,190),(190,240),(200,285)), ((125,240),(160,262),(205,270),(260,205),(300,90)), ((205,275),(280,240),(305,175),(300,215),(290,265),(315,272),(350,205),(365,260),(395,240),(412,190),(395,255),(340,305),(340,350),(362,372),(385,320),(405,260),(475,220),(535,160)), ((490,225),(510,265),(550,292),(585,288),(595,250),(588,205),(610,188),(685,185)))),
 'Zi': (391, 355, (((138,578),(190,572),(240,572),(200,600),(125,655),(90,715),(140,705),(188,708)), ((288,612),(262,665),(222,712),(240,710)), ((312,555),(322,540)), ((308,705),(312,692)))),
}

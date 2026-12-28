"""Leiterplatte, bestueckt, P 8000/16.4 (Index 4), Blatt 1 Bestueckung: Rekonstruktion nach den Platinenfotos auf der Grundlage von Index 1. Daten: lp_daten4.py"""
import re, math
import blatt_LP1_01 as B, lp_teile1 as T
from blatt_LP1_01 import R, K_, LP, X0, Y0, G, r1, r2, r3, DUENN, plus
from lp_daten import IC1, mitte
from lp_daten4 import *
ZIEL = '16-Bit-Rechner/Index_4/svg/Leiterplatte_01'
def kopf(p, blatt, titel):
    B.schriftfeld(p, True); e = lambda x, y, t, h=2.7, sp=10, w=.3: p.t(*r3(x, y), t, h, sp, stift=w)
    e(666, 400, 'Rekonstruktion nach zwei Platinenfotos', 3.2, 12); e(666, 440, 'Grundlage: Ms 889 213-2 Bl.1/2 (Index 1)', 3.2, 12)
    e(700, 617, titel, 4.6, 12, .5); e(903, 672, 'P 8000 / 16.4', 4.9, 16, .5)
    e(666, 820, 'keine Originalzeichnung', 4, 12, .5); e(1306, 820, f'Bl.{blatt}', 3.8, 16, .35); e(1671, 580, '1:1', 4.2, 14, .4); e(1835, 612, '2', 3.2, 10, .4); e(1925, 612, str(blatt), 3.2, 10, .4)
    e(124, 648, 'nach Fotos', 2.5, 6); e(334, 648, '27.12.26', 2.5, 4)
def ics4(p): B.ics(p, IC4)
def grund(p, texte=True):
    B.grundplatte(p); B.stecker(p, 4); ics4(p); B.eprom(p, None)
def teile(p):
    for n, (a, b, c, d) in ZWEI4.items(): p.L(R(a, b), R(c, d), w=.4); p.dot(*R(a, b)); p.dot(*R(c, d))
    for x, y in RUND4.values(): p.kreis(*R(x, y), 3.2, .4)
    for x, y in KLEIN4.values(): cx, cy = R(x, y); p.rechteck(cx-1.9, cy-1.2, cx+1.9, cy+1.2, .4)
    for x, o, u in NETZ4.values(): a, b = R(x, o), R(x, u); p.rechteck(a[0]-1.05, a[1]-1.3, a[0]+1.05, b[1]+1.3, .3)
    for n in ('1VT1?', '2VT1?'): a, b = KLEIN4[n]; p.L(R(a, b+.5), R(a+.8, 9.4), w=.18)
    f = lambda x, y: K_('03', x, y)   # Quarz C8
    p.rund(*f(711, 360), *f(880, 487), 2, 'orur', .45); p.L(f(711, 343), f(711, 503), w=.4); p.L(f(768, 360), f(768, 487), w=.45)
    for y in (391, 456): p.dot(*f(668, y)); p.L(f(668, y), f(711, y), w=.4)
    a, b = R(3.9, 37.6), R(-.4, 33.4); p.rund(*a, *b, 1.6, 'orur', .5); p.L((a[0], a[1]-1), (a[0], b[1]+1), w=.8)   # Quarz C9 am Plattenrand
    for y in (36.4, 34.6): p.dot(*R(5.3, y)); p.L(R(5.3, y), R(3.9, y), w=.4)
    for y, n in ((80, '5?'), (75, '4?')):   # 1D2/2D2 liegend, angeschraubt
        a, b = R(143, y+2), R(137.2, y-2); p.rechteck(*a, *b, .5); m = R(140.7, y); p.v_(m[0], a[1], b[1], .4); c = R(141.8, y); p.kreis(*c, 1.7, .4); p.L((c[0]-1.2, c[1]+1.2), (c[0]+1.2, c[1]-1.2), w=.4)
        for j, xx in ((1, 135), (0, 134), (-1, 135)): p.L(R(137.2, y+j), R(xx, y+j), w=.4); p.dot(*R(xx, y+j))
        p.t(*R(140.3, y-1.5), n, 2.5); p.t(*R(140.3, y+.5), {'5?': '1D2?', '4?': '2D2?'}[n], 2.3, 4)
    r = .7   # Wickelstifte XL1
    for i in range(5):
        for x, t, s in ((45, 6+i, -1), (44, 1+i, 1)):
            a, b = R(x, 12.85-i); p.kreis(a, b, r, .35); e = p.t(a+1.35, b+.95, str(t), 1.9, 4); e['fest'] = 1
            if s < 0: e['x0'] = a-1.25-(B.rechts(e)-e['x0'])
    p.L(R(44.72, 12.75), R(44.3, 11.95), w=.6); p.L(R(44.7, 8.85), R(44.3, 8.85), w=.6)
    for x, t, tx, ty in ((1058, '13', 1034, 332), (1089, '12', 1083, 340), (1121, '11', 1132, 389)): p.kreis(*K_('21', x, 361), .75, .4); p.t(*K_('21', tx, ty), t, 2.1, 4)
    p.L(K_('21', 1099, 361), K_('21', 1111, 361), w=.7)
def namen(p):
    neu = {}
    for k, d in IC1.items():
        if k in IC4 and k != 7: v = ((IC4[k]['x']-d['x'])*-G, (IC4[k]['y']-d['y'])*-G); neu[d['name']] = (IC4[k]['name'], v); neu[str(k)] = (str(k), v)
    neu['3D25'] = ('3D25', (0, 0)); da = set()
    for k, z in T.TEXTE.items():
        for q in z.split(';'):
            x, y, t = q.split(maxsplit=2); a, b = K_(k, float(x), float(y)); h = 2.7
            if (k, t) in T.WEG: continue
            if t in neu and neu[t][0] in SEITE4: t = neu[t][0]; da.add(t); p.t(*R(*SEITE4[t]), t, 2.4, 6); continue
            if t in neu: t, (dx, dy) = neu[t]; a += dx; b += dy; da.add(t)
            elif re.fullmatch(r'[AB]1?3?', t) and k in ('01', '02') and t in ('A13', 'A1', 'B13', 'B1') or t in ('X2', 'X3'): a -= 4*G; h = 2.1 if t[0] != 'X' else 3.1
            elif re.fullmatch(r'X\d+', t): h = 3.1
            elif t in ('1XR1', '2XR1', '3XR1'): h = 2.1
            else: continue
            e = p.t(a, b, t, T.KLEIN.get(t, h), 14 if h == 3.1 and t != 'X9' else 6, form='Aufrecht' if re.match(r'[AB]\d', t) else 'Schrift')
            if t in T.FEST: e['fest'] = 1
    for k, z in T.ROT.items():
        for q in z.split(';'):
            q = q.split()
            if len(q) == 3 and q[2] in ZWEI4 and ZWEI4[q[2]] == T.ZWEI.get(q[2]): da.add(q[2]); p.t(0, 0, q[2], 2.6, 6, dreh=(*K_(k[:2], float(q[0]), float(q[1])), -90))
            if len(q) == 3 and q[2] in neu: t = neu[q[2]][0]; da.add(t); p.t(0, 0, t, 2.6, 6, dreh=(*K_(k[:2], float(q[0]), float(q[1])), -90))
    for k, d in IC4.items():   # was im Index-1-Plan nicht als Text stand
        if d['name'] not in da and k not in (58, 59, 60, 61): p.t(*R(d['x']+1.35, d['y']+.2), d['name'], 2.2, 4); print('Name ergaenzt', k, d['name'])
    p.t(*R(76.9, 8), '7', 2.7)
    for n, (a, b, c, d) in ZWEI4.items():
        t = n.split('~')[0]; s = SEITE4.get(n)
        if t in da: continue
        if isinstance(s, tuple): p.t(*R(*s), t, 2.3, 4)
        elif s == 'r': p.t(*R(c-.45, d-.4), t, 2.3, 4)
        elif s == 'l': e = p.t(*R(a+.45, b-.4), t, 2.1 if t[0] == '2' else 2.3, 4); e['x0'] -= B.rechts(e)-e['x0']
        elif b == d: x, y = R((a+c)/2, b); p.mitte(x, y-1, t, 2.4, 6)
        else: x, y = R(a, (b+d)/2); p.t(0, 0, t, 2.4, 6, dreh=(x-1, y+len(t)*.95, -90))
    for n, (x, y) in {**RUND4, **KLEIN4}.items():
        if n in SEITE4: p.t(*R(*SEITE4[n]), n, 2.2, 4); continue
        p.mitte(*(lambda a: (a[0], a[1]+(1 if n in RUND4 else -1.9)))(R(x, y)), n.split('~')[0], 2.2, 4)
    for n, (x, o, u) in NETZ4.items():
        if n in SEITE4:
            s = SEITE4[n]; a = R(*s[:2]); p.t(0, 0, n, 2.5, 6, dreh=(a[0]+2.6, a[1]+3, -90)) if len(s) == 3 else p.t(*a, n, 2.4, 4)
            continue
        a = R(x, (o+u)/2); p.t(0, 0, n, 2.6, 6, dreh=(a[0]-1.7, a[1]+3, -90))
    p.t(*R(3.4, 35), 'C9', 2.5); p.t(*K_('03', 790, 427), 'C8', 2.5);
def tabellen(p):
    x0, xm, x1 = r1(124, 700)[0], r1(441, 700)[0], r1(598, 700)[0]; o, k = r1(300, 53)[1], r1(300, 87)[1]
    g = {}
    for q, d in IC4.items():
        if q != '7b': g.setdefault(d['typ'], []).append(q)
    g['B3170V'] = [4, 5]; Z = [(','.join(map(str, sorted(v))), re.sub(r'^(DL|DS|UA|UB|MH|MB|U|B)(?=\d)', r'\1 ', t)) for t, v in sorted(g.items(), key=lambda z: z[0])]; Z.append((','.join(map(str, LEER)), 'leer'))
    Z = [z for a, b in Z for z in ([(a, b)] if len(a) < 31 else [(a[:a.index(',', 17)+1], b), (a[a.index(',', 17)+1:], '"')])]
    st = 5.05; u = k+st*len(Z); p.rechteck(x0, o, x1, u, .3); p.v_(xm, o, u, .3); p.h_(k, x0, x1, .3); y = r1(190, 76)[1]
    p.t(r1(190, 76)[0], y, 'Platz - Nr.', 2.8, 16); p.t(r1(472, 76)[0], y, 'Typ', 2.8, 14)
    for i, (a, b) in enumerate(Z):
        y = k+st*(i+1)
        if i < len(Z)-1: p.h_(y, x0, x1, DUENN)
        eng = len(a) > 30; q = p.t(x0+2.2, y-1.2, a, 2.3 if eng else 2.7, 0 if eng else 8); assert B.rechts(q) < xm-.3, (a, B.rechts(q), xm)
        p.t(xm+2.6, y-1.2, b, 2.5, 20, form='Aufrecht')
    print('Tabelle bis y =', round(u, 1), len(Z), 'Zeilen')
def hinweise(p, Z, x=130, y=334, st=4.6):
    p.t(x, y, 'Hinweise', 3.4, 14); p.h_(y+1.2, x, x+22, .35)
    for i, t in enumerate(Z): p.t(x, y+7+st*i, t, 2.6, 5)
def zeichne():
    p = LP('LP4_01', 594, 420, 'P 8000/16.4 Leiterplatte, bestückt (Index 4) - Rekonstruktion nach Fotos, Bl. 1')
    B.rahmen_a2(p); B.raster(p); kopf(p, 1, 'Leiterplatte, bestückt'); grund(p); teile(p); namen(p); B.achsen(p, False); tabellen(p)
    hinweise(p, ['1. Lage der Bauteile aus den Fotos abgelesen, Genauigkeit etwa 1 Raster (2,54 mm), am linken Rand 2.', '2. Bezeichnungen aus den Stromlaufplänen P 8000/16.4. "?" = nicht eindeutig zuzuordnen.',
        '3. C3: Stützkondensatoren, laufende Nummern nicht bekannt. Der über Platz 55 ist nur auf Foto 2 zu sehen.', '4. Plätze 31, 63, 80, 81 und 89 sind nicht mit Schaltkreisen bestückt.', '5. Platz 8: 7406PC (D44, Stand 1989). Stand 1988: DL 004 (1D6).',
        '6. Typ = Typ laut Stromlaufplan, auf den Fotos teils gleichwertige Typen anderer Hersteller.', '7. Platz 62: Aufdruck auf den Fotos nicht lesbar.', '8. Unter Steckern oder Bauteilen Verdecktes ist nicht erfaßt.', '9. Taktteil (Bl. 6): nur ein Zweig R12-R14, C7, VT2 zu sehen, offen ob Zweig 1 oder 2. C1?: 1C1/2C1, nur ein Teil sichtbar.'])
    from lp_frei import frei; frei(p); return p

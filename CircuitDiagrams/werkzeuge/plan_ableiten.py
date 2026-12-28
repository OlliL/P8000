"""Leitet ein Index-1-Blatt aus dem fertigen Index-4-Blatt ab: Zeichnung holen, Stempel/Korrektur/Kopf von Index 4 weg, Kopf Index 1 hinein.
Danach im Blattskript: p.weg(x0,y0,x1,y1) loescht alles ganz im Kasten, p.wegl((x,y)) die Linie durch den Punkt, p.neu(alt,(x,y),neu) tauscht einen Text."""
import importlib
from plan_zeichnen import rechts
HEYER = [[(22,0),(0,46)], [(9,26),(39,18)], [(55,0),(37,40),(43,46),(67,30),(73,20),(63,18),(55,36),(65,46),(83,24),(79,40),(91,40),(103,24),(85,68),(73,72),(81,56),(113,34),(119,22),(109,22),(103,38),(115,46),(137,30),(141,22),(149,30),(143,44),(159,32),(177,22),(199,20)]]
def _kasten(e):
    if e['t'] == 'l': P = e['p']
    elif e['t'] == 'r': P = [e['p'][:2], e['p'][2:]]
    elif e['t'] == 'k': P = [e['p']]
    elif e.get('dreh'): P = [e['dreh'][:2]]
    else: P = [(e['x0'], e['y']), (rechts(e), e['y'])]
    return min(q[0] for q in P), min(q[1] for q in P), max(q[0] for q in P), max(q[1] for q in P)
def ableiten(ref, name, bl, bearb, ers='c'):
    p = importlib.import_module('blatt_'+ref).zeichne()
    if type(p).__name__ == 'Plan':   # altes Blattskript ohne Helferklasse; Texte stehen danach fest
        from plan_teile import Blatt
        p.__class__ = Blatt; [e.update(fix=True, nurx=False) for e in p.el if e['t'] == 't' and e['e'] == 'Plan']
    p.name = name; a2 = p.b > 500
    p.titel = f'P 8000/16.1 Stromlaufplan, Ms 889 255-{2 if a2 else 3}, Bl. {bl} von 14 (Index 1)'
    p.el = [e for e in p.el if e['e'] in ('Rahmen', 'Plan')]
    def weg(*K, ebene='Plan', nur='lrkt'):
        n = len(p.el); p.el = [e for e in p.el if not (e['e'] == ebene and e['t'] in nur and any(b[0] >= k[0] and b[1] >= k[1] and b[2] <= k[2] and b[3] <= k[3] for b in (_kasten(e),) for k in K))]
        assert len(p.el) < n, K; return n-len(p.el)
    def wegl(*Q):
        for x, y in Q:
            T = []
            for e in p.el:
                if e['e'] != 'Plan' or e['t'] != 'l': continue
                for (a, b), (c, d) in zip(e['p'], e['p'][1:]):
                    l = (c-a)**2+(d-b)**2; u = max(0, min(1, ((x-a)*(c-a)+(y-b)*(d-b))/l)) if l else 0
                    if (a+u*(c-a)-x)**2+(b+u*(d-b)-y)**2 < .09: T.append(e); break
            assert len(T) == 1, ('Linie', x, y, len(T), [t['p'] for t in T]); p.el = [e for e in p.el if e is not T[0]]
    def such(s, x, y):
        T = [e for e in p.el if e['t'] == 't' and e['e'] == 'Plan' and e['s'].replace('^', '') == s.replace('^', '')]; f = lambda e: (e['dreh'][:2] if e.get('dreh') else (e['x0'], e['y']))
        T.sort(key=lambda e: abs(f(e)[0]-x)+abs(f(e)[1]-y)); assert T and abs(f(T[0])[0]-x)+abs(f(T[0])[1]-y) < 6, ('Text', s, x, y, [f(e) for e in T]); return T[0]
    def neu(alt, ort, s, **k): e = such(alt, *ort); e['s'] = s; e.update(k); return e
    def wegt(s, *ort): e = such(s, *ort); p.el = [q for q in p.el if q is not e]
    p.weg, p.wegl, p.neu, p.wegt, p.such = weg, wegl, neu, wegt, such; p.ebene = 'Plan'
    e = lambda x0, x1, y, h, t: p.text(x0, y, h, t, 'Schrift', .3, x1, fix=True)
    def heyer(x, y, f): [p.linie([(x+a*f/20, y+b*f/20) for a, b in q], .3) for q in HEYER]
    if a2:
        weg((292, 396, 334.9, 411.2)) if any(q['s'].startswith('28.12') for q in p.el if q['t'] == 't') else 0
        weg((335, 355, 405, 366)); weg((386, 381, 404, 387.5), nur='l'); neu('P 8000 / 16.4', (445.5, 361.7), 'P 8000 / 16.1'); neu('88', (342, 379.7), '86'); wegt('01.07.', 359.5, 386.2); neu('gl.Nr.(1)', (423.3, 403.4), f'gl.Nr.({ers})')
        p.text(359.5, 386.2, 2.5, bearb, sp=10, fix=True); p.text(359.2, 392, 2.3, '4.11.87', sp=10, fix=True); heyer(384, 389.3, .75)
        for y, n, nr, d in ((364.6, '0', '317273', '4.11.87'), (357.6, '1', '317274', '9.11.87')): [p.text(x, y, 2.5, s, sp=10, fix=True) for x, s in ((340.5, n), (350, 'ÄM '+nr), (377.2, d))]; heyer(392.6, y-2.6, .58)
        _z(p, 385.5, 382.5)
    else:
        K = [q for q in p.el if q['t'] == 't' and q['s'][:3] in ('27.', '28.') and q['s'][5:].startswith('.2026') or q['t'] == 't' and '.12.2026:' in q['s']]
        if K: weg((184.6, 263.3, 227.3, 277.8))
        weg((228, 274, 274.6, 279.4)); weg((300, 265, 318, 271), nur='l')
        t = [q for q in p.el if q['t'] == 't' and (q['s'] == '/16.4' or q['s'] == '4' and q['h'] > 4 and q['y'] > 260)]; assert len(t) == 1; t[0]['s'] = t[0]['s'].replace('4', '1'); T = [q for q in p.el if q['t'] == 't' and q['e'] == 'Plan' and q['y'] > 260 and q['x0'] > 275 and (q['s'] in ('88', '8') or q['s'].startswith('01.0'))]
        p.el = [q for q in p.el if not any(q is z for z in T)]; e(277.9, 282.3, 265.4, 2.6, '86'); e(287.5, 295.5, 269.9, 2.2, bearb); e(286.7, 296.5, 274.2, 2.2, '4.11.87'); heyer(302.8, 271.8, .85); _z(p, 305, 266, True)
        for y, n, nr, d in ((278.6, '0', '317273', '4.11.87'), (274.3, '1', '317274', '9.11.87')): e(230.5, 232.2, y, 2.3, n); e(237, 253.5, y, 2.3, 'ÄM'+nr); e(255.8, 264.2, y, 2.2, d); heyer(265.7, y-2.5, .7)
        G = [q for q in p.el if q['t'] == 't' and 'gl.Nr.(1)' in q['s']]; p.el = [q for q in p.el if not any(q is z for z in G) and not (q['t'] == 't' and q['e'] == 'Rahmen' and q['s'] == 'Ersatz für')]
        if ers == 'd':   # von Hand im Feld rechts
            p.el = [q for q in p.el if not (q['e'] == 'Rahmen' and q['t'] == 't' and q['s'] in ('VP', 'Nr.') and q['x0'] > 401 and q['y'] < 287.5)]; e(403, 411, 283.4, 2, 'Ers. für'); e(402.8, 413.3, 286.6, 2, 'gl.Nr.(d)')
        else: p.ebene = 'Rahmen'; p.text(321, 294.9, 2.1, 'Ersatz für', 'Vordruck', 2.1*.19, 335.2, 0, fix=True); p.ebene = 'Plan'; p.text(337.8, 294.8, 2.3, f'gl.Nr.({ers})', sp=10, fix=True)
    return p
def _z(p, ox, oy, a3=False):   # Namenszug wie auf allen Blaettern
    f = 1
    for q in ([(250,115),(215,195),(178,290),(155,400),(155,445),(215,440),(265,400)], [(425,240),(350,310),(295,375),(310,410),(345,435),(385,415),(425,385),(480,365),(478,440),(530,430),(590,395),(600,440),(680,410),(685,470),(710,480)],
            [(680,270),(715,250),(755,278)], [(885,268),(830,295),(798,345),(808,410),(850,445),(890,400),(915,320),(955,240)], [(915,320),(895,400),(895,450),(920,480)]): p.linie([(ox+x/120*f, oy+y/120*f) for x, y in q], .3)
def bruecke(p, a, b, fest=True):
    """Wickelbruecke zwischen zwei Stiften"""
    p.linie([a, b], .9); p.kreis(*a, 1); p.kreis(*b, 1)
def ableiten_gle(ref, name, bl, bearb, aend, nfd, datum):
    """Kopf der aelteren Fassung P 8000/16 (Ordner GLE): keine AeM-Nummern, kein Konstr., Stempel vom Juli 1987, Bleistift "d" und "GLE" """
    from plan_rahmen import stempel_nfd
    p = ableiten(ref, name, bl, bearb); p.titel = f'P 8000/16 Stromlaufplan, Ms 889 255-2, Bl. {bl} von 14 (GLE)'
    p.weg((335, 350, 405.4, 366)); p.weg((356, 388, 405.4, 393)); p.neu('P 8000 / 16.1', (445.5, 361.7), 'P 8000 / 16'); p.wegt('gl.Nr.(c)', 423.3, 403.4)
    for i, (n, d) in enumerate(aend):
        y = 364.6-7*i; p.text(341.5, y, 2.5, n, sp=10, fix=True); p.text(376.6, y, 2.4, d, sp=6, fix=True); f = .029; [p.linie([(392.6+a*f, y-2.6+b*f) for a, b in q], .3) for q in HEYER]
    stempel_nfd(p, *nfd); alt, p.ebene = p.ebene, 'Stempel'; x, y, w = datum; p.text(0, .4, 3, '13. Juli 1987', 'Stempel', .42, sp=8, dreh=(x, y, w), farbe=.35, fix=True)
    p.text(499.5, 28.5, 7, 'd', sp=0, fix=True, farbe=.35); p.text(572, 317, 4.6, 'GLE', sp=16, fix=True, farbe=.35); p.ebene = alt
    return p

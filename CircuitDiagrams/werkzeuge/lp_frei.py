"""Rueckt Texte auf der Platine um den kleinstmoeglichen Betrag (hoechstens weit mm) von Linien, Punkten und anderen Texten frei."""
import math
from shapely.geometry import LineString, MultiLineString, Point, box
from shapely.affinity import translate, rotate
from shapely.strtree import STRtree
from shapely.ops import unary_union
from plan_zeichnen import striche
def form(e):
    g = MultiLineString([l for l in striche(e) if len(l) > 1])
    if e.get('dreh'): cx, cy, w = e['dreh']; g = translate(rotate(g, w, origin=(0, 0)), cx, cy)
    return g
def frei(p, kasten=(118, 15, 511, 285), abst=.32, weit=3.):
    H = []
    for e in p.el:
        if e['e'] != 'Plan' or e['t'] == 't': continue
        if e['t'] == 'l': H.append(LineString(e['p']).buffer(e['w']/2))
        elif e['t'] == 'r': H.append(box(*e['p']).exterior.buffer(e['w']/2))
        else: k = Point(e['p']).buffer(e['r']+e['w']/2); H.append(k if e['r'] < 1.2 or e['voll'] else k.exterior.buffer(e['w']))
    B = box(*kasten); T = [e for e in p.el if e['t'] == 't' and e['e'] == 'Plan']; F = [form(e) for e in T]
    bew = [(e, f) for e, f in zip(T, F) if B.contains(f)]
    baum = STRtree(H); n = round(weit/.25); off = sorted(((i*.25, j*.25) for i in range(-n, n+1) for j in range(-n, n+1) if i*i+j*j <= n*n), key=lambda q: math.hypot(q[0], q[1]*1.05))
    lage = [f for _, f in bew]; rest = []; weg = 0
    for lauf in range(2):   # zweiter Lauf: Texte, die einem spaeter verschobenen im Weg stehen
        rest = []
        for i, (e, _) in enumerate(bew):
            if e.get('fest'): continue
            f = lage[i]; um = f.envelope.buffer(weit+1); h = [H[k] for k in baum.query(um) if H[k].intersects(um)]
            tx = [box(*(q.bounds)).buffer(.1) for k, q in enumerate(lage) if k != i and q.bounds[0] < um.bounds[2] and q.bounds[2] > um.bounds[0] and q.bounds[1] < um.bounds[3] and q.bounds[3] > um.bounds[1]]
            h = unary_union(h+tx) if h or tx else None
            if h is None: continue
            best = None
            for dx, dy in off:
                d = translate(f, dx, dy).distance(h)-e['w']/2
                if best is None or d > best[0]+.02: best = (d, dx, dy)
                if d >= abst: break
            d, dx, dy = best
            if dx or dy:
                lage[i] = translate(f, dx, dy); weg += 1
                if e.get('dreh'): a, b, w = e['dreh']; e['dreh'] = (a+dx, b+dy, w)
                else: e['x0'] += dx; e['y'] += dy
            if d < abst: rest.append((round(d, 2), e['s'], round(f.centroid.x), round(f.centroid.y)))
    print(weg, 'Verschiebungen; noch eng:', sorted(rest))

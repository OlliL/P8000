"""Pinpruefung WDC: alle Gatter (WB.g) und Bausteine (WB.ic) der Blaetter gegen Datenblatt-Pinbelegung; doppelte Ausgaenge. cross_pins.py W1 1-8"""
import sys, re, importlib, collections, w_teile as W
pre = sys.argv[1]; A = []; I = []
g0, i0 = W.WB.g, W.WB.ic
def num(l): return [(q.split()[1].lstrip('o'), q.split()[1][0] == 'o', (q.split()+['-'])[2]) for q in l.split(';') if q.strip()]
def g(s, x0, y0, x1, y1, typ, name, li, re_, *a, **k): A.append((BL, typ, name, num(li), num(re_), round(x0), round(y0))); return g0(s, x0, y0, x1, y1, typ, name, li, re_, *a, **k)
def ic(s, x0, y0, x1, y1, xa, xb, li, re_, mitte=(), *a, **k): I.append((BL, [str(m[2]) if len(m) > 2 else m for m in mitte], num(li)+num(re_), round(x0), round(y0))); return i0(s, x0, y0, x1, y1, xa, xb, li, re_, mitte, *a, **k)
W.WB.g, W.WB.ic = g, ic
for BL in map(int, sys.argv[2].split(',')): importlib.import_module(f'blatt_{pre}_0{BL}').zeichne()
Q = lambda s: {int(z.split('>')[1]): sorted(map(int, z.split('>')[0].split(','))) for z in s.split()}
A00 = Q('1,2>3 4,5>6 9,10>8 12,13>11'); A02 = Q('2,3>1 5,6>4 8,9>10 11,12>13'); A04 = Q('1>2 3>4 5>6 9>8 11>10 13>12'); A10 = Q('1,2,13>12 3,4,5>6 9,10,11>8')
G = {'000': A00, '008': A00, '032': A00, '086': A00, '7438': A00, 'K.531': A00, '002': A02, '004': A04, '7406': A04, '010': A10, '011': A10}
aus = collections.defaultdict(list)
for b, t, n, l, r, x, y in A:
    k = next((v for q, v in G.items() if q in t.replace('Ø', '0')), None); li = sorted(int(q[0]) for q in l if q[0].isdigit()); re_ = [int(q[0]) for q in r if q[0].isdigit()]
    if k is None: print('Typ?', b, t, n, li, re_); continue
    for o in re_:
        aus[n.lower(), o].append((b, x, y))
        if k.get(o) != li: print('PIN', f'Bl.{b}', t, n, li, '->', o, 'soll', k.get(o), (x, y))
        neg = any(q[1] for q in r); soll = not ({'008', '032', '086', '011'} & {q for q in G if q in t} or t[:2] == 'K.')
        if neg != soll: print('NEGATION', f'Bl.{b}', t, n, o, neg, (x, y))
    if not re_: print('ohne Ausgangspin', b, t, n, li)
for k, v in aus.items(): 
    if len(v) > 1: print('DOPPELT', k, v)
print(len(A), 'Gatter,', len(I), 'Bausteine')
T = {'074': '1R 2D 3T 4S 5Q 6{Q} 13R 12D 11T 10S 9Q 8{Q}', '193': '15A 1B 10C 9D 3QA 2QB 6QC 7QD 5TV 4TR 11L 14MR 12ÜV 13ÜR', '195': '2A 3B 4C 5D 13QA 12QB 11QC 10QD 9TV 8TR 6MC 1ES', '253': '6 5 4 3 10 11 12 13 7 9 1 15 14S0 2S1', '112': '1T 2K 3J 4S 5Q 6{Q} 15R 13T 12K 11J 10S 9Q 7{Q} 14R'}
for b, m, pp, x, y in I: print(b, ' '.join(m), (x, y), '|', ' '.join(p+('°' if o else '')+q for p, o, q in pp))

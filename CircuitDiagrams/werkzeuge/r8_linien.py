"""Liest aus dem entzerrten Scan Linien (waagerecht/senkrecht), Knotenpunkte und Negatorkreise in mm. Schreibt r8_geo_<Name>.json und _arbeit/<Name>_geo.png.
Linien: [y|x, von, bis, Dicke]. Enden rasten auf querende Linien ein, benachbarte Linien gleicher Lage werden zusammengefasst. Aufruf: r8_linien.py R8_01"""
import sys, json, cv2, numpy as np
from plan_basis import *
n = sys.argv[1]; im = cv2.imread(f'{ARBEIT}/{n}_entzerrt.png', 0); b = (cv2.GaussianBlur(im, (3, 3), 0) < 140).astype('uint8'); b[im == 128] = 0
dt = cv2.distanceTransform(b, cv2.DIST_L2, 5)
# Knotenpunkte: volle Scheiben 1,1..2 mm
k = cv2.morphologyEx(b, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (10, 10))); _, _, st, ce = cv2.connectedComponentsWithStats(k)
punkte = [[round(c[0]/10, 1), round(c[1]/10, 1)] for s, c in zip(st[1:], ce[1:]) if 9 <= s[2] <= 24 and 9 <= s[3] <= 24 and s[4] > .6*s[2]*s[3]]
# Kreise: weisses Loch 0,8..1,6 mm, rund
_, _, st, ce = cv2.connectedComponentsWithStats(1-b, connectivity=4)
kreise = [[round(c[0]/10, 1), round(c[1]/10, 1)] for s, c in zip(st[1:], ce[1:]) if 7 <= s[2] <= 17 and 7 <= s[3] <= 17 and abs(s[2]-s[3]) <= 4 and .68*s[2]*s[3] < s[4] < .9*s[2]*s[3]]
def linien(a, L=22):
    a2 = cv2.morphologyEx(a, cv2.MORPH_CLOSE, np.ones((1, 5), 'uint8')); k = cv2.morphologyEx(a2, cv2.MORPH_OPEN, np.ones((1, L), 'uint8')); _, lab, st, _ = cv2.connectedComponentsWithStats(k); S = []
    for i, (x, y, w, h, f) in enumerate(st[1:], 1):
        if f/w > 30: continue
        t = lab[y:y+h, x:x+w] == i; S.append([y+float((t*np.arange(h)[:, None]).sum()/t.sum()), x, x+w, f/w])
    S.sort(); o = []
    for s in S:   # Teilstuecke derselben Geraden verbinden
        for q in o[::-1]:
            if s[0]-q[0] > 6: continue
            if abs(s[0]-q[0]) <= 4 and s[1] < q[2]+9 and s[2] > q[1]-9 and abs(s[3]-q[3]) < 4:
                l0, l1 = q[2]-q[1], s[2]-s[1]; q[0] = (q[0]*l0+s[0]*l1)/(l0+l1); q[3] = (q[3]*l0+s[3]*l1)/(l0+l1); q[1] = min(q[1], s[1]); q[2] = max(q[2], s[2]); break
        else: o.append(s)
    return o
H, V = linien(b), linien(b.T.copy())
def rasten(A, B):
    for s in A:
        for e in (1, 2):
            c = [q[0] for q in B if abs(q[0]-s[e]) < 8 and q[1]-8 < s[0] < q[2]+8]
            if c: s[e] = min(c, key=lambda z: abs(z-s[e]))
rasten(H, V); rasten(V, H); r = lambda A: [[round(s[0]/10, 1), round(s[1]/10, 1), round(s[2]/10, 1), round(s[3]/10, 2)] for s in A if s[2]-s[1] > 22]
H, V = r(H), r(V); json.dump(dict(h=H, v=V, punkte=punkte, kreise=kreise), open(f'r8_geo_{n}.json', 'w')); print(n, len(H), len(V), len(punkte), len(kreise))
o = cv2.cvtColor(np.maximum(im, 150), cv2.COLOR_GRAY2BGR)
for y, x0, x1, w in H: cv2.line(o, (int(x0*10), int(y*10)), (int(x1*10), int(y*10)), (0, 0, 255), 2+2*(w > .7))
for x, y0, y1, w in V: cv2.line(o, (int(x*10), int(y0*10)), (int(x*10), int(y1*10)), (255, 0, 0), 2+2*(w > .7))
for x, y in punkte: cv2.circle(o, (int(x*10), int(y*10)), 9, (0, 160, 0), -1)
for x, y in kreise: cv2.circle(o, (int(x*10), int(y*10)), 9, (200, 0, 200), 3)
cv2.imwrite(f'{ARBEIT}/{n}_geo.png', o)

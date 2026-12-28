"""Prueft, ob Schrift zu dicht an Linien, Kaesten oder Kreisen sitzt. Aufruf: plan_abstand.py I4_06 [mm, Vorgabe .25]"""
import sys, importlib, math
import numpy as np
from plan_zeichnen import striche
p = importlib.import_module('blatt_'+sys.argv[1]).zeichne(); g = float(sys.argv[2]) if len(sys.argv) > 2 else .25
A, B, W, C = [], [], [], []
for e in p.el:
    if e['e'] in ('Stempel', 'Raster', 'Grundplan_Bl1'): continue
    if e['t'] == 'l': q = list(zip(e['p'], e['p'][1:]))
    elif e['t'] == 'r': a, b, x, y = e['p']; q = [((a, b), (x, b)), ((x, b), (x, y)), ((x, y), (a, y)), ((a, y), (a, b))]
    elif e['t'] == 'k': C.append((*e['p'], e['r']+e['w']/2, e['voll'])); continue
    else: continue
    for u, v in q: A.append(u); B.append(v); W.append(e['w']/2)
A, B, W = map(np.array, (A, B, W)); D = B-A; LL = np.maximum((D**2).sum(1), 1e-9); o = []; A0, B0, D0, W0, L0 = A, B, D, W, LL
for e in p.el:
    if e['t'] != 't' or e['e'] != 'Plan' or e.get('st') == 'Vordruck': continue
    q = np.array([(u[0]+(v[0]-u[0])*k/6, u[1]+(v[1]-u[1])*k/6) for l in striche(e) for u, v in zip(l, l[1:]) for k in range(7)])
    if e.get('dreh'): cx, cy, w = e['dreh']; w = math.radians(w); q = np.stack([cx+q[:, 0]*math.cos(w)-q[:, 1]*math.sin(w), cy+q[:, 0]*math.sin(w)+q[:, 1]*math.cos(w)], 1)
    elif e['rot']: continue
    lo, hi = q.min(0)-5, q.max(0)+5; n_ = ((np.minimum(A0, B0) < hi) & (np.maximum(A0, B0) > lo)).all(1)
    if not n_.any(): continue
    A, D, W, LL = A0[n_], D0[n_], W0[n_], L0[n_]
    t = np.clip(((q[:, None]-A)*D).sum(2)/LL, 0, 1); d = np.hypot(*np.moveaxis(q[:, None]-(A+t[..., None]*D), 2, 0))-W-e['w']/2
    m = d.min(); i = np.unravel_index(d.argmin(), d.shape); ort = q[i[0]]
    for x, y, r, voll in C:
        c = np.hypot(q[:, 0]-x, q[:, 1]-y); f = (abs(c-r) if r > 1.2 else c-r)-e['w']/2
        if f.min() < m: m = f.min(); ort = q[f.argmin()]
    if m < g: o.append((m, e['s'], *ort))
for m, s, x, y in sorted(o, key=lambda z: z[0]): print(f'{m:6.2f} mm  {s!r:22} bei {x:.1f},{y:.1f}')
print(sys.argv[1], len(o), 'zu dicht')

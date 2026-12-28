"""Passpunkte eines A2-Blatts (tif) selbst suchen: Schriftfeld als Ganzes grob finden, dann Rahmenkreuze einzeln. Schreibt _arbeit/a2/pp_<Name>.json. Aufruf: plan_passpunkte_a2.py I4_01"""
import sys, json, cv2, numpy as np
from scipy.interpolate import RBFInterpolator
from plan_basis import *
from blatt_LP1_01 import LP, rahmen_a2, schriftfeld
n = sys.argv[1]; im = 255-cv2.imread(os.path.join(ROOT, BLAETTER[n]['scan']), 0); im = cv2.GaussianBlur(im, (0, 0), 1.5).astype('float32')
p = LP('r', 594, 420, 'r'); rahmen_a2(p); schriftfeld(p, True); k = 5; mod = np.zeros((420*k, 594*k), np.uint8)
for e in p.el:
    if e['t'] == 'l': cv2.polylines(mod, [np.int32(np.array(e['p'])*k)], False, 255, max(2, round(e['w']*k)))
mod = cv2.GaussianBlur(mod, (0, 0), 1.3).astype('float32')
xs = sorted({round(e['p'][0][0], 1) for e in p.el if e['t'] == 'l' and e['p'][0][0] == e['p'][-1][0] and e['p'][0][0] > 320 and e['p'][0][1] > 300}); ys = sorted({round(e['p'][0][1], 1) for e in p.el if e['t'] == 'l' and len(e['p']) == 2 and e['p'][0][1] == e['p'][1][1] and e['p'][0][1] > 300 and e['p'][0][0] > 320})
# grob: Schriftfeld ueber Massstab und Lage
best = (-1,)
kl = cv2.resize(im, None, fx=.25, fy=.25, interpolation=cv2.INTER_AREA); x0, y0, x1, y1 = xs[0]-2, ys[0]-2, xs[-1]+1 if xs[-1] < 590 else 592, 408
for sx in np.arange(5.4, 6.05, .05):
    for sy in np.arange(5.5, 6.05, .05):
        t = cv2.resize(mod[int(y0*k):int(y1*k), int(x0*k):int(x1*k)], (int((x1-x0)*sx/4), int((y1-y0)*sy/4)), interpolation=cv2.INTER_AREA)
        a_, b_ = (max(0, int(q/4)) for q in (x0*sx-90, y0*sy-110)); aus = kl[b_:b_+t.shape[0]+45, a_:a_+t.shape[1]+40]   # Blatt liegt immer fast gleich: Versatz nur -90..70 / -110..70 px
        if aus.shape[0] < t.shape[0] or aus.shape[1] < t.shape[1]: continue
        _, v, _, o = cv2.minMaxLoc(cv2.matchTemplate(aus, t, cv2.TM_CCOEFF_NORMED)); o = (o[0]+a_, o[1]+b_)
        if v > best[0]: best = (v, sx, sy, o[0]*4-x0*sx, o[1]*4-y0*sy)
v, sx, sy, ox, oy = best; print(n, 'Schriftfeld', round(v, 2), [round(float(q), 2) for q in best[1:]])
karte = lambda q: np.float64(q)*[sx, sy]+[ox, oy]
KP = [(x, y) for x in xs for y in ys]+[(x, y) for x in (22.2,) for y in [52.1+51.8*i for i in range(7)]]+[(x, 7) for x in range(80, 580, 40)]+[(592, y) for y in range(40, 300, 40)]
def treffer(x, y, S):   # Kreuz nur werten, wenn das Modell dort Linien in beiden Richtungen hat
    R = 7; u = np.arange(-R-S, R+S+.01, 1/k); gx, gy = np.meshgrid(x+u, y+u); q = karte(np.c_[gx.ravel(), gy.ravel()]).astype('float32').reshape(gx.shape+(2,)); c = cv2.remap(im, q[..., 0], q[..., 1], cv2.INTER_LINEAR, borderValue=0)
    r = int(R*k); g = cv2.copyMakeBorder(mod, r, r, r, r, cv2.BORDER_CONSTANT)[int(round(y*k)):int(round(y*k))+2*r+1, int(round(x*k)):int(round(x*k))+2*r+1]
    m = cv2.matchTemplate(c, g, cv2.TM_CCOEFF_NORMED); _, v, _, (a, b) = cv2.minMaxLoc(m); return v, a/k-S, b/k-S
for S in (6, 3, 1.5):
    gut = []
    for x, y in KP:
        if y == 7 or x == 592:   # nur eine Richtung bestimmbar: gemeinsame Linie, laengs = Karte
            if S > 3: continue
        v, a, b = treffer(x, y, S)
        if y == 7: a = 0
        if x == 592: b = 0
        if v > .5 and abs(a) < S*.98 and abs(b) < S*.98: gut.append(((x, y), karte([(x+a, y+b)])[0], v))
    while True:
        D = np.array([g[0] for g in gut], float); Z = np.array([g[1] for g in gut]); X = D/300; A = np.c_[np.ones(len(D)), X, X**2, X[:, :1]*X[:, 1:]]
        r = np.linalg.norm(Z-A@np.linalg.lstsq(A, Z, rcond=None)[0], axis=1); i = r.argmax()
        if r[i] < 8 or len(gut) < 14: break
        gut.pop(i)
    f = RBFInterpolator(D, Z, kernel='thin_plate_spline', smoothing=20); karte = lambda q, f=f: f(np.float64(q))
json.dump([[list(map(float, g[0])), [round(float(v), 1) for v in g[1]]] for g in gut], open(f'{ARBEIT}/a2/pp_{n}.json', 'w')); print(n, len(gut), 'Punkte, oben', sum(g[0][1] == 7 for g in gut), 'links', sum(g[0][0] < 30 for g in gut), 'rechts', sum(g[0][0] == 592 for g in gut), 'Rest', round(r.max(), 1))

"""Liest waagerechte/senkrechte Linien (mm) aus dem entzerrten Scan: 'H y x0 x1' / 'V x y0 y1', dick = Breite in mm. Aufruf: plan_linien.py I4_06"""
import sys, cv2, numpy as np
from plan_basis import *
def linien(n, lmin=2.2):
    b = (cv2.GaussianBlur(cv2.imread(f'{ARBEIT}/{n}_entzerrt.png', 0), (3, 3), 0) < 150).astype(np.uint8)
    out = []
    for quer in (0, 1):
        a = b.T.copy() if quer else b.copy()
        a = cv2.morphologyEx(a, cv2.MORPH_CLOSE, np.ones((1, 9), np.uint8))
        k = int(lmin*K); o = cv2.morphologyEx(cv2.dilate(a, np.ones((3, 1), np.uint8)), cv2.MORPH_OPEN, np.ones((1, k), np.uint8))
        o = cv2.dilate(o, np.ones((3, 7), np.uint8)); m, lab, st, _ = cv2.connectedComponentsWithStats(o, connectivity=8)
        S = []
        for i in range(1, m):
            x, y, w, h, f = st[i]
            if w < k or h > 60: continue
            t = (lab[y:y+h, x:x+w] == i)&(a[y:y+h, x:x+w] > 0); c = t.sum(0); q = c > 0
            if q.sum() < k: continue
            ym = (t*np.arange(h)[:, None]).sum(0)[q]/c[q]+y; xs = np.where(q)[0]+x
            S.append([float(np.median(ym))/K, xs[0]/K, xs[-1]/K, float(np.median(c[q]))/K, float(ym[:15].mean())/K, float(ym[-15:].mean())/K])
        S.sort(key=lambda s: s[1]); T = []
        for s in S:
            for t in T:
                if abs(t[5]-s[4]) < .35 and -.5 < s[1]-t[2] < 1.6: t[0] = (t[0]*(t[2]-t[1])+s[0]*(s[2]-s[1]))/(t[2]-t[1]+s[2]-s[1]); t[2] = max(t[2], s[2]); t[5] = s[5]; break
            else: T.append(s)
        out.append(sorted(T))
    return out
if __name__ == '__main__':
    for z, L in zip('HV', linien(sys.argv[1])):
        print(z); r = []
        for m, a, b, d, *_ in L:
            if z == 'H' and (m < 5.5 or m > 291 or (m > 243 and a > 226)) or z == 'V' and (m < 16 or m > 414 or (a > 243 and m > 226)): continue
            r.append(f'{m:.1f}:{a:.1f}-{b:.1f}'+(f'*{d:.1f}' if d > .5 else ''))
        print('  '.join(r))

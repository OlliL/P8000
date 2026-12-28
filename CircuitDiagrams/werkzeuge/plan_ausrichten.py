"""Richtet einen Scan an einem schon entzerrten Schwesterblatt aus (Index 1 -> Index 4): SIFT grob, dann Kachelabgleich, dann entzerren.
Schreibt _arbeit/<Name>_entzerrt.png. Aufruf: plan_ausrichten.py I1_12 I4_12"""
import sys, os, cv2, numpy as np
from scipy.interpolate import RBFInterpolator
from plan_basis import *
n, ref = sys.argv[1:3]; im = cv2.imread(os.path.join(ROOT, BLAETTER[n]['scan']), 0); R = cv2.imread(f'{ARBEIT}/{ref}_entzerrt.png', 0); H_, W_ = R.shape
s = 2; r = cv2.resize(R, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA)
sift = cv2.SIFT_create(20000, contrastThreshold=.06); g = lambda i: cv2.GaussianBlur(i, (0, 0), 1.6)
ka, da = sift.detectAndCompute(g(im), None); kb, db = sift.detectAndCompute(g(r), None)
m = [a for a, b in cv2.FlannBasedMatcher(dict(algorithm=1, trees=5), dict(checks=80)).knnMatch(db, da, k=2) if a.distance < .8*b.distance]
A = np.float32([kb[q.queryIdx].pt for q in m]); B = np.float32([ka[q.trainIdx].pt for q in m]); M, ok = cv2.findHomography(A, B, cv2.RANSAC, 12)
print(n, 'SIFT', len(m), 'davon passend', int(ok.sum()))
karte = lambda q: cv2.perspectiveTransform(np.float64(q).reshape(-1, 1, 2), M).reshape(-1, 2)
inv = lambda i: cv2.GaussianBlur(255-i, (0, 0), 1.5).astype('float32')
X = inv(cv2.medianBlur(im, 3)); Y = inv(cv2.medianBlur(r, 3)); h, w = r.shape
def warp(f, st=8):
    gx, gy = np.meshgrid(np.arange(0, w+st, st), np.arange(0, h+st, st)); q = f(np.c_[gx.ravel(), gy.ravel()].astype(float)).reshape(gx.shape+(2,)).astype('float32')
    U, V = np.meshgrid(np.arange(w, dtype='float32')/st, np.arange(h, dtype='float32')/st); return [cv2.remap(q[..., i], U, V, cv2.INTER_LINEAR) for i in (0, 1)]
for T, S in ((90, 45), (70, 20), (60, 10)):
    mx, my = warp(karte); C = cv2.remap(X, mx, my, cv2.INTER_LINEAR, borderValue=0); P = []
    for y in range(T, h-T, T):
        for x in range(T, w-T, T):
            t = Y[y-T:y+T, x-T:x+T]
            if t.std() < 14: continue
            a, b = max(0, y-T-S), max(0, x-T-S); c = C[a:y+T+S, b:x+T+S]; e = cv2.matchTemplate(c, t, cv2.TM_CCOEFF_NORMED); _, v, _, o = cv2.minMaxLoc(e)
            # nur Kacheln mit Struktur in beiden Richtungen
            nah = e[max(0, o[1]-12):o[1]+13, max(0, o[0]-12):o[0]+13]
            if v > .45 and min(v-nah[:, [0, -1]].max(), v-nah[[0, -1]].max()) > .06: P.append((x, y, b+o[0]-(x-T), a+o[1]-(y-T), v))
    P = np.array(P); d = P[:, :2]; q = d+P[:, 2:4]
    for _ in range(6):   # Ausreisser gegen Nachbarn
        D = np.linalg.norm(d[:, None]-d[None], axis=2); I = np.argsort(D, 1)[:, 1:9]; med = np.median(P[:, 2:4][I], axis=1); ok = np.linalg.norm(P[:, 2:4]-med, axis=1) < (9 if T == 90 else 5)
        if ok.all(): break
        P, d, q = P[ok], d[ok], q[ok]
    z = karte(q); karte = RBFInterpolator(d, z, kernel='thin_plate_spline', smoothing=5, neighbors=60)
    print('  Kacheln', len(P), 'mittlere Restverschiebung mm', np.round(np.linalg.norm(P[:, 2:4], axis=1).mean()/5, 2))
mx, my = warp(karte); mx, my = (cv2.resize(i, (W_, H_), interpolation=cv2.INTER_LINEAR) for i in (mx, my))
cv2.imwrite(f'{ARBEIT}/{n}_entzerrt.png', cv2.remap(im, mx, my, cv2.INTER_LINEAR, borderValue=128))

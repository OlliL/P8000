"""8-Bit-Rechner: Scan entzerren. Lange Linien der Zeichnung werden waagerecht/senkrecht gerechnet (Polynom 3. Grades), Lage und Massstab
kommen aus dem Schriftfeld (plan_passpunkte_a2.py, 0,75fach) bzw. bei Blatt 3 aus festen Punkten. Aufruf: r8_entzerren.py R8_01"""
import sys, json, cv2, numpy as np
from plan_basis import *
n = sys.argv[1]; im = cv2.imread(BLAETTER[n]['scan'].replace('_klein', ''), 0); h, w = im.shape
if n == 'R8_03': D, Z = np.float64([[593.4, 419.6]]), np.float64([[4640, 3275]])   # Aussenkante unten rechts
elif n in ANKER: D, Z = (np.float64([q[i] for q in ANKER[n]]) for i in (0, 1))   # A3: feste Punkte (mm, Pixel im aufrechten Scan)
else:
    PP = [q for q in json.load(open(f'{ARBEIT}/a2/pp_{n}.json')) if q[0][1] > 300 and q[0][0] < 590 and q[0][0] > 330]; D = np.float64([q[0] for q in PP]); Z = np.float64([q[1] for q in PP])/.75
# Liniensegmente
b = 255-cv2.GaussianBlur(im, (3, 3), 0); S = []
for hor in (1, 0):
    a = b if hor else b.T; k = cv2.morphologyEx((a > 90).astype('uint8'), cv2.MORPH_OPEN, np.ones((1, 45), 'uint8')); _, lab, st, _ = cv2.connectedComponentsWithStats(k)
    for i, (x, y, bw, bh, fl) in enumerate(st[1:], 1):
        if bw < 260 or bh > 8+.03*bw or fl/bw > 12: continue
        t = lab[y:y+bh, x:x+bw] == i; yy = np.arange(bh)[:, None]; m = lambda c: float((t[:, c]*yy).sum()/t[:, c].sum())+y; y0, y1 = m(slice(5, 45)), m(slice(bw-45, bw-5))
        S.append((x+25, y0, x+bw-25, y1, 1) if hor else (y0, x+25, y1, x+bw-25, 0))
S = np.float64(S); E = [(i, j) for i in range(4) for j in range(4) if 0 < i+j <= 3]
B = lambda x, y: np.stack([(x/w-.5)**i*(y/h-.5)**j for i, j in E], -1); s = 7.874; m = len(E)
# Unbekannte: Korrektur u(x,y), v(x,y) in Pixel
def loese(teil, U, W):
    T = S[S[:, 4] == U]; A = B(T[:, 2], T[:, 3])-B(T[:, 0], T[:, 1]); r = -(T[:, 3]-T[:, 1] if U else T[:, 2]-T[:, 0]); g = np.minimum(np.hypot(T[:, 2]-T[:, 0], T[:, 3]-T[:, 1]), 1500)**.5/16
    Q = B(Z[:, 0], Z[:, 1]); Qm = Q-Q.mean(0); o = D[:, 1 if U else 0]*s-Z[:, 1 if U else 0]; o = o-o.mean(); wq = np.full(len(Z), .5/len(Z)**.5*6)
    # reine Dehnung entlang der gemessenen Achse ist aus den Linien nicht bestimmbar: klein halten
    reg = np.diag([.03 if ((i == 0) if U else (j == 0)) else .003 for i, j in E]); c = np.zeros(m); gw = g.copy()
    for _ in range(25):
        M = np.r_[A*gw[:, None], Qm*wq[:, None], reg]; c = np.linalg.lstsq(M, np.r_[r*gw, o*wq, np.zeros(m)], rcond=None)[0]; f = np.abs(A@c-r); gw = g/np.maximum(1, f/1.)**1
    return c, np.median(f), len(T)
cv, fv, nv = loese(S, 1, 1); cu, fu, nu = loese(S, 0, 1)
vor = lambda q: np.stack([q[:, 0]+B(q[:, 0], q[:, 1])@cu, q[:, 1]+B(q[:, 0], q[:, 1])@cv], -1)/s   # Pixel -> mm (bis auf Versatz)
off = np.median(D-vor(Z), 0); r = np.linalg.norm(vor(Z)+off-D, axis=1); print(n, 'Linien w/s', nv, nu, 'Rest px', round(fv, 2), round(fu, 2), 'Schriftfeld mm', np.round(np.sort(r)[[len(r)//2, int(len(r)*.85)]], 2), 'Versatz', off.round(1))
W_, H_ = BLAETTER[n]['format']; gx, gy = np.meshgrid(np.arange(0, W_+2, 4.) if W_ == 594 else np.arange(0, W_+5, 4.), np.arange(0, H_+5, 4.)); t = np.c_[gx.ravel(), gy.ravel()]; q = (t-off)*s
for _ in range(30): q = q-(vor(q)+off-t)*s
g = q.reshape(gx.shape+(2,)).astype('float32'); X, Y = np.meshgrid(np.arange(W_*K, dtype='float32')/K/4, np.arange(H_*K, dtype='float32')/K/4)
mx, my = (cv2.remap(g[..., i], X, Y, cv2.INTER_CUBIC) for i in (0, 1)); cv2.imwrite(f'{ARBEIT}/{n}_entzerrt.png', cv2.remap(im, mx, my, cv2.INTER_LINEAR, borderValue=128))

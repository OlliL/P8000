"""foto_w3.py NN: Foto WDC Index 3 auf die Lage des entzerrten Index-1-Blattes bringen -> _arbeit/W3_NN_entzerrt.png
Homographie aus Merkmalspaaren, danach glatte Restverschiebung (Polynom 3. Grades). Nur Entzerrung, keine Linienuebernahme."""
import cv2, sys, numpy as np
from plan_basis import BLAETTER
n = sys.argv[1]; a = cv2.imread(f'Winchester-Disk-Controller/Index_3/Stromlaufplan_WDC_Index_3_Seite_{n}.jpg', 0); z = cv2.imread(f'_arbeit/W1_{n}_entzerrt.png', 0)
def glatt(i, s):
    i = i.astype('float32'); h = cv2.GaussianBlur(i, (0, 0), s); return np.clip(200+(i-h)*2.5, 0, 255).astype('uint8')
f = 3300/z.shape[1]; zk = cv2.GaussianBlur(cv2.resize(z, None, fx=f, fy=f, interpolation=cv2.INTER_AREA), (0, 0), 1.2); A = glatt(a, 25); Z = glatt(zk, 25)
S = cv2.SIFT_create(30000, contrastThreshold=.02); ka, da = S.detectAndCompute(A, None); kz, dz = S.detectAndCompute(Z, None)
m = [p for p, q in cv2.BFMatcher().knnMatch(da, dz, k=2) if p.distance < .75*q.distance]
p = np.float32([ka[i.queryIdx].pt for i in m]); q = np.float32([kz[i.trainIdx].pt for i in m])
H, ok = cv2.findHomography(q, p, cv2.RANSAC, 25); ok = ok.ravel() > 0; p, q = p[ok], q[ok]
w, h = zk.shape[1], zk.shape[0]
def B(x, y): x = x/w*2-1; y = y/h*2-1; return np.stack([x**i*y**j for i in range(4) for j in range(4-i)], -1)
def pr(x, y): d = H[2, 0]*x+H[2, 1]*y+H[2, 2]; return np.stack([(H[0, 0]*x+H[0, 1]*y+H[0, 2])/d, (H[1, 0]*x+H[1, 1]*y+H[1, 2])/d], -1)
k = np.ones(len(p), bool)
for _ in range(8):
    r = p-pr(q[:, 0], q[:, 1]); c = np.linalg.lstsq(B(q[k, 0], q[k, 1]), r[k], rcond=None)[0]; e = np.linalg.norm(r-B(q[:, 0], q[:, 1])@c, axis=1); k = e < max(3, 2.5*np.median(e[k]))
print(n, 'Paare', len(m), 'gut', ok.sum(), k.sum(), 'Rest px (12/mm im Bild ca. 8)', round(float(np.median(e[k])), 2), 'Lage x/y', q[k].min(0).round(), q[k].max(0).round(), 'von', w, h)
W, Hh = z.shape[1], z.shape[0]; y, x = np.mgrid[0:Hh, 0:W].astype('float32'); x *= f; y *= f; g = pr(x, y)+B(x, y)@c
o = cv2.remap(a, g[..., 0].astype('float32'), g[..., 1].astype('float32'), cv2.INTER_CUBIC, borderValue=255)
o = o.astype('float32'); hg = cv2.GaussianBlur(o, (0, 0), 60); o = np.clip(235+(o-hg)*2.2, 0, 255).astype('uint8'); cv2.imwrite(f'_arbeit/W3_{n}_entzerrt.png', o)
u = cv2.merge([cv2.resize(z, (2200, int(Hh*2200/W)), interpolation=cv2.INTER_AREA)]*3); v = cv2.resize(o, (u.shape[1], u.shape[0]), interpolation=cv2.INTER_AREA); u[..., 1] = v; u[..., 0] = v; cv2.imwrite(f'_arbeit/k_W3_{n}.png', u)

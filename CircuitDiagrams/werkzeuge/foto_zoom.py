"""foto_zoom.py NAME Ziel.png f x0 y0 x1 y1 [x0 y0 x1 y1 ...]: unverfaelschte Vergroesserung(en) aus dem Originalfoto, Lage in Blatt-mm (nach foto_e.py)"""
import cv2, sys, numpy as np
from plan_basis import NB
def holen(n, x0, y0, x1, y1, f):
    i = cv2.imread(NB[n][0]); m = np.load(f'_arbeit/{n}_mx.npy', mmap_mode='r'); s = np.s_[int(y0*10):int(y1*10), int(x0*10):int(x1*10)]; a, b = m[0][s], m[1][s]
    c = i[max(0, int(b.min())):int(b.max()), max(0, int(a.min())):int(a.max())].astype(np.float32); c = np.clip((c-c.min())/(np.percentile(c, 98)-c.min())*255, 0, 255).astype(np.uint8); return cv2.resize(c, None, fx=f, fy=f, interpolation=cv2.INTER_CUBIC)
if __name__ == '__main__':
    n, z, f = sys.argv[1:4]; q = list(map(float, sys.argv[4:])); B = [holen(n, *q[i:i+4], float(f)) for i in range(0, len(q), 4)]; w = max(b.shape[1] for b in B)
    cv2.imwrite(z, np.vstack([np.pad(b, ((0, 8), (0, w-b.shape[1]), (0, 0))) for b in B]))

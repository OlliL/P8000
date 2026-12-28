"""Entzerrt einen Scan auf mm-Massstab (10 px/mm). Aufruf: plan_entzerren.py I4_09"""
import sys, os, cv2, numpy as np
from scipy.interpolate import RBFInterpolator
from plan_basis import *
n = sys.argv[1]; b = BLAETTER[n]; W, H = b['format']
im = cv2.imread(os.path.join(ROOT, b['scan']), 0)
d = np.array([p[0] for p in b['punkte']], float); s = np.array([p[1] for p in b['punkte']], float)
f = RBFInterpolator(d, s, kernel='thin_plate_spline', smoothing=5)
gx, gy = np.meshgrid(np.arange(0, W+2, 2.), np.arange(0, H+2, 2.))
m = f(np.c_[gx.ravel(), gy.ravel()]).reshape(gx.shape+(2,)).astype(np.float32)
X, Y = np.meshgrid(np.arange(W*K, dtype=np.float32)/K/2, np.arange(H*K, dtype=np.float32)/K/2)
mx, my = (cv2.remap(m[..., i], X, Y, cv2.INTER_LINEAR) for i in (0, 1))
o = f'{ARBEIT}/{n}_entzerrt.png'
cv2.imwrite(o, cv2.remap(im, mx, my, cv2.INTER_LINEAR, borderValue=128)); print(o)

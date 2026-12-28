"""Scan I1 gegen Zeichnung: orange = nur Scan, blau = nur Zeichnung. Aufruf: plan_diff.py I1_12 I4_12 [x0 y0 x1 y1 [Breite px]] -> _arbeit/d_<Name>[_x_y].png"""
import sys, cv2, numpy as np
from plan_basis import ARBEIT, K
n, m = sys.argv[1:3]; a = cv2.imread(f'{ARBEIT}/{n}_entzerrt.png', 0); b = cv2.imread(f'{ARBEIT}/{m}_neu.png', 0); z = list(map(float, sys.argv[3:7])) or [0, 0, a.shape[1]/K, a.shape[0]/K]; W = int(sys.argv[7]) if len(sys.argv) > 7 else 2000
c = lambda i: i[int(z[1]*K):int(z[3]*K), int(z[0]*K):int(z[2]*K)]; a, b = c(a), c(b); v = cv2.merge([a, np.maximum(a, b)//2+np.minimum(a, b)//2, b])
o = f'{ARBEIT}/d_{n}'+(f'_{int(z[0])}_{int(z[1])}' if len(sys.argv) > 3 else '')+'.png'; cv2.imwrite(o, cv2.resize(v, (W, int(W*v.shape[0]/v.shape[1])), interpolation=cv2.INTER_AREA if v.shape[1] > W else cv2.INTER_CUBIC)); print(o)

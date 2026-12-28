"""zwei.py NAME x0 y0 x1 y1: Scan (oben/links) und Zeichnung nebeneinander -> _arbeit/zw.png"""
import cv2, sys, numpy as np
n = sys.argv[1]; R = n[-1] == 'R'; n = n.rstrip('R'); x0, y0, x1, y1 = map(int, sys.argv[2:6]); z = cv2.imread(f'_arbeit/{n}_neu.png', 0); s = cv2.imread(f'_arbeit/{n}_entzerrt.png', 0); f = s.shape[1]/z.shape[1]*10
if R: z = cv2.rotate(z, cv2.ROTATE_90_CLOCKWISE); s = cv2.rotate(s, cv2.ROTATE_90_CLOCKWISE)  # NAMER: gedreht lesen (rot.py)
a = cv2.GaussianBlur(s, (0, 0), 1)[int(y0*f):int(y1*f), int(x0*f):int(x1*f)]; b = z[y0*10:y1*10, x0*10:x1*10]; q = x1-x0 > (y1-y0)*1.2
if q: a, b = (cv2.resize(i, (1700, int(i.shape[0]*1700/i.shape[1])), interpolation=cv2.INTER_AREA) for i in (a, b))
else: a, b = (cv2.resize(i, (int(i.shape[1]*1500/i.shape[0]), 1500), interpolation=cv2.INTER_AREA) for i in (a, b))
cv2.imwrite(sys.argv[6] if len(sys.argv) > 6 else '_arbeit/zw.png', (np.vstack if q else np.hstack)([a, b]))

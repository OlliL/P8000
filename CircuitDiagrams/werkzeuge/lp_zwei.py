"""Vergleich Scan (oben/links) und Zeichnung im Raster der Leiterplatte: lp_zwei.py NAME xl xr yo yu Ziel [px je Raster]. Vorher lp_raster.py; nur LPW1_*."""
import cv2, sys, numpy as np
n = sys.argv[1]; xl, xr, yo, yu = map(float, sys.argv[2:6]); S = 24; F = float(sys.argv[7]) if len(sys.argv) > 7 else 32
a = cv2.GaussianBlur(cv2.imread(f'_arbeit/lr_{n}.png', 0), (0, 0), 1); b = cv2.imread(f'_arbeit/{n}_neu.png', 0); k = b.shape[1]/594; X0, Y0 = (522.9-5.8, 278.2-.1)
a = a[int((101.4-yo)*S):int((101.4-yu)*S), int((152.5-xl)*S):int((152.5-xr)*S)]; f = lambda x, y: (int((X0-x*2.54)*k), int((Y0-y*2.54)*k)); p, q = f(xl, yo), f(xr, yu); b = b[p[1]:q[1], p[0]:q[0]]
w, h = int((xl-xr)*F), int((yo-yu)*F); a, b = (cv2.resize(i, (w, h), interpolation=cv2.INTER_AREA) for i in (a, b)); cv2.imwrite(sys.argv[6], np.hstack([a, np.zeros((h, 6), 'uint8'), b]) if w < h*1.35 else np.vstack([a, np.zeros((6, w), 'uint8'), b]))

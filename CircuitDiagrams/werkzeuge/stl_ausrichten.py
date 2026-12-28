"""Richtet Scan-Blatt n (1-7) auf die Zeichnung aus (ECC) -> lage_<n>.json, Kontrollbild k<n>.png (rot = Scan, blau = Zeichnung)"""
import sys, json, cv2, numpy as np, pymupdf
n = int(sys.argv[1]); D = 150; f = D/25.4
m = pymupdf.open('_arbeit/stl/ohne.pdf')[n-1].get_pixmap(dpi=D, colorspace='gray'); z = np.frombuffer(m.samples, np.uint8).reshape(m.h, m.stride)[:, :m.w]
q = cv2.imread(f'_arbeit/stl/q{16+n}.png', 0); k = cv2.resize(q, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA)
bl = cv2.GaussianBlur(k, (0, 0), 15).astype('float32'); s = np.clip(bl-cv2.GaussianBlur(k, (3, 3), 0), 0, 60); s[bl < 120] = 0; g = 60*(255-z.astype('float32'))/255
x, y = {1: (36, 97), 2: (30, 90), 3: (29, 91), 4: (41, 86), 5: (46, 76), 6: (33, 88), 7: (34, 81)}[n]
W = np.float32([[1, 0, x*1.159-3.62*f], [0, 1, y*1.159-18.29*f]])
for b in (6, 2.5, 1.2): c, W = cv2.findTransformECC(cv2.GaussianBlur(g, (0, 0), b), cv2.GaussianBlur(s, (0, 0), b), W, cv2.MOTION_AFFINE, (3, 150, 1e-6), None, 1)
A = np.vstack([W, [0, 0, 1]]); V = np.diag([2, 2, 1.])@A@np.diag([f, f, 1]); json.dump(V.tolist(), open(f'_arbeit/stl/lage_{n}.json', 'w'))   # Blatt-mm -> Pixel im 300-dpi-Scan
al = cv2.warpAffine(q, (np.diag([2, 2, 1.])@A)[:2], (m.w, m.h), flags=cv2.INTER_AREA | cv2.WARP_INVERSE_MAP, borderValue=255)
cv2.imwrite(f'_arbeit/stl/k{n}.png', cv2.merge([al, np.minimum(al, z), np.where(z < 128, 0, 255).astype('uint8')])); cv2.imwrite(f'_arbeit/stl/al{n}.png', al)
print(n, 'Guete', round(float(c), 3))

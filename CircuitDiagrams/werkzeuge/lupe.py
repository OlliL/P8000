"""lupe.py BLATT x0 y0 x1 y1 [x0 ...]: bis zu 6 kleine Ausschnitte (mm, Dezimal erlaubt) stark vergroessert auf ein Bild, mit 1-mm-Teilung -> _arbeit/lupe.png"""
import cv2, sys, numpy as np
n = sys.argv[1]; k = list(map(float, sys.argv[2:])); a = cv2.imread(f'_arbeit/{n}_entzerrt.png', 0); o = []
q0 = a.shape[1]/cv2.imread(f'_arbeit/{n}_entzerrt.png', 0).shape[1]; K = 10
for j in range(0, len(k), 4):
    x0, y0, x1, y1 = k[j:j+4]; f = min(850/(x1-x0), 420/(y1-y0)); i = a[int(y0*K):int(y1*K), int(x0*K):int(x1*K)]
    i = cv2.cvtColor(cv2.resize(i, (int((x1-x0)*f), int((y1-y0)*f)), interpolation=cv2.INTER_CUBIC), cv2.COLOR_GRAY2BGR); s = 1 if x1-x0 < 40 else 5
    for x in np.arange(np.ceil(x0), x1): 
        g = x % 5 == 0; cv2.line(i, (int((x-x0)*f), 0), (int((x-x0)*f), 14 if g else 6), (0, 0, 255), 1); g and cv2.putText(i, str(int(x)), (int((x-x0)*f)+2, 13), 0, .4, (0, 0, 255), 1)
    for y in np.arange(np.ceil(y0), y1):
        g = y % 5 == 0; cv2.line(i, (0, int((y-y0)*f)), (14 if g else 6, int((y-y0)*f)), (0, 0, 255), 1); g and cv2.putText(i, str(int(y)), (15, int((y-y0)*f)+4), 0, .4, (0, 0, 255), 1)
    p = np.full((425, 855, 3), 200, 'uint8'); p[:i.shape[0], :i.shape[1]] = i; o.append(p)
if len(o) % 2: o.append(np.full_like(o[0], 200))
cv2.imwrite('_arbeit/lupe.png', np.vstack([np.hstack(o[i:i+2]) for i in range(0, len(o), 2)]))

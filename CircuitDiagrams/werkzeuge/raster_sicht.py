"""raster_sicht.py NAME x0 y0 x1 y1 Ziel [f]: Ausschnitt aus NAME_entzerrt.png mit mm-Netz (5 mm fein, 10 mm beschriftet) zum Ablesen"""
import cv2, sys, numpy as np
n = sys.argv[1]; x0, y0, x1, y1 = map(int, sys.argv[2:6]); s = cv2.imread(f'_arbeit/{n}_entzerrt.png', 0); k = 10 if s.shape[1] in (5940, 4200) else s.shape[1]/420
f = float(sys.argv[7]) if len(sys.argv) > 7 else 2
a = cv2.cvtColor(cv2.resize(s[int(y0*k):int(y1*k), int(x0*k):int(x1*k)], None, fx=f*10/k, fy=f*10/k, interpolation=cv2.INTER_CUBIC), cv2.COLOR_GRAY2BGR)
for x in range(x0, x1+1, 5): c = int((x-x0)*10*f); cv2.line(a, (c, 0), (c, a.shape[0]), (60, 60, 255) if x%10 == 0 else (170, 200, 255), 1); x%10 or cv2.putText(a, str(x), (c+2, 12), 0, .45, (0, 0, 255), 1)
for y in range(y0, y1+1, 5): c = int((y-y0)*10*f); cv2.line(a, (0, c), (a.shape[1], c), (60, 60, 255) if y%10 == 0 else (170, 200, 255), 1); y%10 or cv2.putText(a, str(y), (2, c-2), 0, .45, (0, 0, 255), 1)
cv2.imwrite(sys.argv[6], a)

"""plan_rand.py <Name>: linker Streifen (28-94) und rechter Streifen (516-592) mit mm-Lineal -> _arbeit/a2/w1.png, w2.png; weitere: x0 y0 x1 y1 Faktor -> w3.png"""
import sys, cv2, numpy as np
q = cv2.imread(f'_arbeit/{sys.argv[1]}_entzerrt.png', 0)
def lin(x0, y0, x1, y1, f=1):
    i = cv2.cvtColor(cv2.resize(q[int(y0*10):int(y1*10), int(x0*10):int(x1*10)], None, fx=f, fy=f, interpolation=cv2.INTER_CUBIC), cv2.COLOR_GRAY2BGR); d = 10*f; s = 10 if f < 3 else 2
    for k in range(int(-(-y0//s)*s), int(y1), s): v = int((k-y0)*d); cv2.putText(i, str(k), (2, v+10), 0, .5, (0, 0, 255), 1); cv2.line(i, (0, v), (12, v), (0, 0, 255), 1)
    for k in range(int(-(-x0//s)*s), int(x1), s): v = int((k-x0)*d); cv2.putText(i, str(k), (v, 12), 0, .5, (0, 0, 255), 1); cv2.line(i, (v, 0), (v, 10), (0, 0, 255), 1)
    return i
if len(sys.argv) > 3: a = list(map(float, sys.argv[2:])); cv2.imwrite('_arbeit/a2/w3.png', lin(*a))
else:
    cv2.imwrite('_arbeit/a2/w1.png', np.hstack([lin(28, 14, 94, 184), lin(28, 184, 94, 354)])); cv2.imwrite('_arbeit/a2/w2.png', np.hstack([lin(516, 14, 592, 170), lin(516, 170, 592, 326)]))

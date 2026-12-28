"""plan_ausschnitt.py BLATT x0 y0 x1 y1 [weitere vier ...]: Ausschnitte aus _arbeit/BLATT_entzerrt.png mit mm-Skala -> _arbeit/aus_BLATT_<n>.png"""
import cv2, sys
n = sys.argv[1]; k = list(map(int, sys.argv[2:])); a = cv2.GaussianBlur(cv2.imread(f'_arbeit/{n}_entzerrt.png', 0), (0, 0), 1); W = 1700
for j in range(0, len(k), 4):
    x0, y0, x1, y1 = k[j:j+4]; i = a[y0*10:y1*10, x0*10:x1*10]; w = min(W, int(1300*(x1-x0)/(y1-y0))); f = w/(x1-x0)
    i = cv2.cvtColor(cv2.resize(i, (w, int(f*(y1-y0))), interpolation=cv2.INTER_AREA if f < 10 else cv2.INTER_CUBIC), cv2.COLOR_GRAY2BGR)
    for x in range((x0+9)//10*10, x1, 10): cv2.line(i, (int((x-x0)*f), 0), (int((x-x0)*f), 12), (0, 0, 255), 2); cv2.putText(i, str(x), (int((x-x0)*f)+3, 12), 0, .45, (0, 0, 255), 1)
    for y in range((y0+9)//10*10, y1, 10): cv2.line(i, (0, int((y-y0)*f)), (12, int((y-y0)*f)), (0, 0, 255), 2); cv2.putText(i, str(y), (14, int((y-y0)*f)+5), 0, .45, (0, 0, 255), 1)
    cv2.imwrite(f'_arbeit/aus_{n}_{j//4+1}.png', i)

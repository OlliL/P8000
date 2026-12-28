"""Vorbereitung eines A2-Blatts: Linienliste (mm) ausgeben und Ausschnitte _arbeit/a2/<Name>_1..6.png (2 Zeilen x 3 Spalten, mit mm-Teilung am Rand) schreiben. Aufruf: plan_lesen_a2.py I4_03 [x0 y0 x1 y1]"""
import sys, cv2
from plan_basis import *; from plan_linien import linien
n = sys.argv[1]; F = list(map(float, sys.argv[2:6])) or [27, 9, 588, 408]
for z, L in zip('HV', linien(n, 3)):
    r = []
    for m, a, b, d, *_ in L:
        if (z == 'H' and (m < 9 or m > 407 or (m > 316 and a > 330))) or (z == 'V' and (m < 27 or m > 586 or (a > 312 and m > 330))): continue
        r.append(f'{m:.1f}:{a:.1f}-{b:.1f}'+(f'*{d:.1f}' if d > .6 else ''))
    print(z, ' '.join(r))
q = cv2.imread(f'{ARBEIT}/{n}_entzerrt.png'); k = 0; f = .82
for j in range(2):
    for i in range(3):
        w, h = (F[2]-F[0])/3, (F[3]-F[1])/2; x, y = max(0, F[0]+i*w-4), max(0, F[1]+j*h-4); w += 8; h += 8; k += 1
        a = cv2.resize(q[int(y*10):int((y+h)*10), int(x*10):int((x+w)*10)], None, fx=f, fy=f, interpolation=cv2.INTER_AREA)
        for v in range(int(x)+1, int(x+w)):
            if v % 10 == 0: c = int((v-x)*10*f); cv2.line(a, (c, 0), (c, 12), (0, 0, 255), 1); cv2.putText(a, str(v), (c+2, 12), 0, .42, (0, 0, 255), 1)
        for v in range(int(y)+1, int(y+h)):
            if v % 10 == 0: c = int((v-y)*10*f); cv2.line(a, (0, c), (12, c), (0, 0, 255), 1); cv2.putText(a, str(v), (0, c-2), 0, .42, (0, 0, 255), 1)
        cv2.imwrite(f'{ARBEIT}/a2/{n}_{k}.png', a)

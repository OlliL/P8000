"""Bestueckungsplan im 2,54-Raster aufziehen: lp_raster.py NAME BREITE HOEHE(Raster) x y x y x y x y (Ecken OL OR UR UL in Pixeln von _arbeit/nb/NAME.png)
-> _arbeit/lr_NAME.png (24 px je Raster), dazu Kacheln _arbeit/lr_NAME_<i>.png mit Rasterzahlen (x vom 0-Punkt nach links, y nach oben), Aufteilung n x m = letzte Angabe 'KxL'"""
import cv2, sys, numpy as np
n = sys.argv[1]; B, H = float(sys.argv[2]), float(sys.argv[3]); q = np.float32(sys.argv[4:12]).reshape(4, 2); K, L = map(int, sys.argv[12].split('x')); S = 24; R = 3
a = cv2.imread(f'_arbeit/nb/{n}.png', 0); w, h = int((B+2*R)*S), int((H+2*R)*S)
z = np.float32([[R*S, R*S], [(R+B)*S, R*S], [(R+B)*S, (R+H)*S], [R*S, (R+H)*S]]); o = cv2.warpPerspective(a, cv2.getPerspectiveTransform(q, z), (w, h), flags=cv2.INTER_CUBIC, borderValue=255); cv2.imwrite(f'_arbeit/lr_{n}.png', o)
F = 2; k = 0
for j in range(L):
    for i in range(K):
        k += 1; x0, x1 = int(i*w/K)-(i > 0)*S*2, int((i+1)*w/K)+(i < K-1)*S*2; y0, y1 = int(j*h/L)-(j > 0)*S*2, int((j+1)*h/L)+(j < L-1)*S*2; x0, y0 = max(x0, 0), max(y0, 0)
        c = cv2.cvtColor(cv2.resize(cv2.GaussianBlur(o, (0, 0), 1.2)[y0:y1, x0:x1], None, fx=F, fy=F, interpolation=cv2.INTER_CUBIC), cv2.COLOR_GRAY2BGR); c = cv2.copyMakeBorder(c, 34, 0, 46, 0, cv2.BORDER_CONSTANT, value=(255, 255, 255))
        for r in range(-3, int(B)+4):
            X = ((R+B-r)*S-x0)*F+46
            if 46 <= X < c.shape[1]:
                cv2.line(c, (int(X), 26), (int(X), c.shape[0]), (0, 0, 255) if r % 5 == 0 else (255, 200, 120), 1); r % 5 == 0 and cv2.putText(c, str(r), (int(X)-10, 20), 0, .6, (0, 0, 255), 2)
        for r in range(-3, int(H)+4):
            Y = ((R+H-r)*S-y0)*F+34
            if 34 <= Y < c.shape[0]:
                cv2.line(c, (38, int(Y)), (c.shape[1], int(Y)), (0, 0, 255) if r % 5 == 0 else (255, 200, 120), 1); r % 5 == 0 and cv2.putText(c, str(r), (4, int(Y)+6), 0, .6, (0, 0, 255), 2)
        cv2.imwrite(f'_arbeit/lr_{n}_{k}.png', c); print(k, c.shape)

"""Zeigt die Passpunkte eines Blatts vergroessert (roter Kreis = Passpunkt). Aufruf: plan_passpunkte.py I4_09"""
import sys, os, cv2, numpy as np
from plan_basis import *
n = sys.argv[1]; b = BLAETTER[n]
im = cv2.imread(os.path.join(ROOT, b['scan']), 0)
g = cv2.copyMakeBorder(im, 80, 80, 80, 80, cv2.BORDER_CONSTANT, value=128)
T = []
for (mm, (x, y)) in b['punkte']:
    x, y = int(x), int(y)
    c = cv2.cvtColor(cv2.resize(g[y+30:y+130, x+30:x+130], (300, 300), interpolation=cv2.INTER_NEAREST), cv2.COLOR_GRAY2BGR)
    cv2.circle(c, (150, 150), 6, (0, 0, 255), 1); cv2.putText(c, str(mm), (8, 26), 0, .7, (255, 0, 0), 2)
    cv2.rectangle(c, (0, 0), (299, 299), (0, 180, 0), 1); T.append(c)
while len(T) % 6: T.append(np.zeros((300, 300, 3), np.uint8))
f = f'{ARBEIT}/{n}_passpunkte.png'
cv2.imwrite(f, np.vstack([np.hstack(T[i:i+6]) for i in range(0, len(T), 6)])); print(f)

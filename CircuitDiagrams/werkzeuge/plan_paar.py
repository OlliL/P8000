"""Scan (links) und Neuzeichnung (rechts) nebeneinander. Aufruf: plan_paar.py I4_06 x y breite hoehe [zoom] -> _arbeit/paar.png"""
import sys, cv2, numpy as np
from plan_basis import ARBEIT, K
n = sys.argv[1]; x, y, w, h = map(float, sys.argv[2:6]); z = float(sys.argv[6]) if len(sys.argv) > 6 else 1.5
f = lambda a: cv2.resize(cv2.imread(f'{ARBEIT}/{n}_{a}.png')[int(y*K):int((y+h)*K), int(x*K):int((x+w)*K)], None, fx=z, fy=z, interpolation=cv2.INTER_AREA if z < 1 else cv2.INTER_CUBIC)
a, b = f('entzerrt'), f('neu'); cv2.imwrite(f'{ARBEIT}/paar.png', np.hstack([a, np.full((a.shape[0], 8, 3), (0, 0, 255), np.uint8), b]))

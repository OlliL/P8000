"""Ergaenzt/ersetzt Passpunkte: abgelesene Abweichung (mm) eines Rahmenkreuzes im bisher entzerrten Bild.
Aufruf aus Python: ergaenzen('I4_06', {(65,5):(0,0), ...}, weg=[(215,5)])"""
import json, os, numpy as np
from scipy.interpolate import RBFInterpolator
from plan_basis import ROOT, BLAETTER
def ergaenzen(n, neu, weg=()):
    alt = BLAETTER[n]['punkte']; d = np.array([p[0] for p in alt], float); s = np.array([p[1] for p in alt], float)
    f = RBFInterpolator(d, s, kernel='thin_plate_spline', smoothing=5)
    pk = {tuple(p[0]): p[1] for p in alt if tuple(p[0]) not in weg}
    for (x, y), (dx, dy) in neu.items(): pk[x, y] = [round(float(v), 1) for v in f([[x+dx, y+dy]])[0]]
    j = os.path.join(ROOT, 'passpunkte.json'); J = json.load(open(j)); J[n] = [[list(k), v] for k, v in pk.items()]; json.dump(J, open(j, 'w'))

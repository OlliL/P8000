"""Ergaenzt die Passpunkte eines A2-Blatts um oberen und rechten Rahmenrand (Innenkante der dunklen Linie) und entzerrt. Aufruf: plan_rand_a2.py I4_01"""
import sys, json, cv2, numpy as np
from scipy.interpolate import RBFInterpolator
from plan_basis import *
n = sys.argv[1]; im = cv2.imread(os.path.join(ROOT, BLAETTER[n]['scan']), 0); b = (cv2.GaussianBlur(im, (5, 5), 0) < 140).astype('float32'); PP = json.load(open(f'{ARBEIT}/a2/pp_{n}.json')); h, w = im.shape
def fit():
    D = np.array([q[0] for q in PP], float); Z = np.array([q[1] for q in PP], float); return RBFInterpolator(D, Z, kernel='thin_plate_spline', smoothing=30)
f = fit(); neu = []
for x in range(110, 530, 30):   # oberer Rand: unterste durchgehend dunkle Zeile
    px = f(np.array([[x, 7.]]))[0]; c = int(px[0]); z = b[:90, c-45:c+45].mean(1); i = np.where(z > .62)[0]
    if len(i): neu.append([[x, 7.], [round(float(px[0]), 1), float(i.max()-3)]])
y_ = [q[1][1] for q in neu]; neu = [q for i, q in enumerate(neu) if abs(q[1][1]-np.median(y_[max(0, i-2):i+3])) < 5]; no = len(neu)
for y in range(60, 300, 30):
    px = f(np.array([[592.8, y]]))[0]; r = int(px[1]); z = b[r-45:r+45, w-170:].mean(0); i = np.where(z > .8)[0]
    if len(i): neu.append([[592.8, float(y)], [float(w-170+i.min()), round(float(px[1]), 1)]])
x_ = [q[1][0] for q in neu[no:]]; neu = neu[:no]+[q for q in neu[no:] if abs(q[1][0]-np.median(x_)) < 25]
PP += neu; f = fit(); print(n, 'oben', [q[1][1] for q in neu[:no]], 'rechts', [q[1][0] for q in neu[no:]])
j = os.path.join(ROOT, 'passpunkte.json'); json.dump(PP, open(f'{ARBEIT}/a2/pf_{n}.json', 'w'))
gx, gy = np.meshgrid(np.arange(0, 596, 4.), np.arange(0, 422, 4.)); m = f(np.c_[gx.ravel(), gy.ravel()]).reshape(gx.shape+(2,)).astype('float32')
X, Y = np.meshgrid(np.arange(594*K, dtype='float32')/K/4, np.arange(420*K, dtype='float32')/K/4); mx, my = (cv2.remap(m[..., i], X, Y, cv2.INTER_CUBIC) for i in (0, 1))
o = cv2.remap(im, mx, my, cv2.INTER_LINEAR, borderValue=128); cv2.imwrite(f'{ARBEIT}/{n}_entzerrt.png', o)

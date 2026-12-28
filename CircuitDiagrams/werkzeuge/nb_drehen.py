"""Scans der uebrigen Baugruppen aufrecht nach _arbeit/nb/<Name>.png kopieren (und 0,75fach als _klein.png). Aufruf: nb_drehen.py [Name ...]"""
import sys, os, numpy as np, cv2
from PIL import Image
from plan_basis import NB
Image.MAX_IMAGE_PIXELS = None; os.makedirs('_arbeit/nb', exist_ok=True)
for n in sys.argv[1:] or NB:
    f, fmt, dreh = NB[n]; i = Image.open(f).convert('L'); i = i.transpose({90: Image.ROTATE_90, 180: Image.ROTATE_180, 270: Image.ROTATE_270}[dreh]) if dreh else i; a = np.array(i)
    if fmt == (594, 420): s = (a[:700, 1500:3500] < 128).mean(1); a = a[max(0, int(np.argmax(s > .5))-15):]
    cv2.imwrite(f'_arbeit/nb/{n}.png', a); cv2.imwrite(f'_arbeit/nb/{n}_klein.png', cv2.resize(a, None, fx=.75, fy=.75, interpolation=cv2.INTER_AREA)); print(n, a.shape)

"""Scans des 8-Bit-Rechners (200 dpi, um 90 Grad gedreht) aufrecht nach _arbeit/r8/*.png kopieren, oben auf die Blattkante beschnitten."""
import os, numpy as np, cv2
from PIL import Image
from plan_basis import quelle
Image.MAX_IMAGE_PIXELS = None; os.makedirs('_arbeit/r8', exist_ok=True)
for f in ('Stromlaufplan_01', 'Stromlaufplan_02', 'Stromlaufplan_03', 'Stromlaufplan_04', 'Leiterplatte'):
    a = np.array(Image.open(quelle(f'8-Bit-Rechner/{f}.tiff')).convert('L')); a = np.rot90(a) if a.shape[0] > a.shape[1] else a; s = (a[:700, 1500:3500] < 128).mean(1); o = int(np.argmax(s > .5)); o = max(0, o-15); cv2.imwrite(f'_arbeit/r8/{f}.png', a[o:]); print(f, a.shape, 'oben ab', o)
    cv2.imwrite(f'_arbeit/r8/{f}_klein.png', cv2.resize(a[o:], None, fx=.75, fy=.75, interpolation=cv2.INTER_AREA))

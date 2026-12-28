"""Stuecklisten-Scan (300 dpi) aufrecht drehen: stl_auf.py KUERZEL NR... -> _arbeit/stl/auf_<Kuerzel>_<n>.png (voll) und Ansichten a_..._o/u.png (obere/untere Haelfte)"""
import cv2, sys, glob, os
k = sys.argv[1]
for i, n in enumerate(sys.argv[2:], 1):
    a = cv2.imread(glob.glob(os.environ.get('P8000_SCANS', 'scans')+f'/P8000_0{n}*')[0], 0); a = cv2.rotate(a, cv2.ROTATE_90_CLOCKWISE); cv2.imwrite(f'_arbeit/stl/auf_{k}_{i}.png', a); h, w = a.shape; print(k, i, a.shape)
    for t, (u, v) in (('o', (0, .58)), ('u', (.52, 1))): cv2.imwrite(f'_arbeit/stl/a_{k}_{i}_{t}.png', cv2.resize(a[int(u*h):int(v*h)], None, fx=.55, fy=.55, interpolation=cv2.INTER_AREA))

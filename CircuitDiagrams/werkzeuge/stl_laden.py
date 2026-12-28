"""Laedt die grossen Stuecklisten-Scans (nur lesen), dreht sie ins Querformat -> _arbeit/stl/q<n>.png, Uebersicht u<n>.png"""
import sys, cv2, os
n = int(sys.argv[1]); i = cv2.imread(os.environ.get('P8000_SCANS', 'scans')+f'/P8000_02{n}.tiff', 0); print(n, i.shape)
if i.shape[0] > i.shape[1]: i = cv2.rotate(i, cv2.ROTATE_90_CLOCKWISE if len(sys.argv) < 3 else cv2.ROTATE_90_COUNTERCLOCKWISE)
cv2.imwrite(f'_arbeit/stl/q{n}.png', i); s = 1500/i.shape[1]; cv2.imwrite(f'_arbeit/stl/u{n}.png', cv2.resize(i, None, fx=s, fy=s, interpolation=cv2.INTER_AREA))

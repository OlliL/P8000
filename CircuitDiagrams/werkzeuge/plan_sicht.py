"""Kontrollbilder: viertelt Neuzeichnung oder Vergleich. Aufruf: plan_sicht.py I4_06 neu|vergleich -> _arbeit/I4_06_<art>_1..4.png"""
import sys, cv2
from plan_basis import ARBEIT
n, a = sys.argv[1:3]; i = cv2.imread(f'{ARBEIT}/{n}_{a}.png'); k = 0
for y in (0, 1450):
    for x in (100, 2050): k += 1; cv2.imwrite(f'{ARBEIT}/{n}_{a}_{k}.png', cv2.resize(i[y:y+1520, x:x+2150], None, fx=.9, fy=.9, interpolation=cv2.INTER_AREA))

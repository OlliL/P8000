"""Kontrollausschnitte aus der fertigen PDF: lp_sicht.py LP1_01 x0,y0,x1,y1[,px/mm] ... -> _arbeit/lp/s0.png ... (Angaben in mm)"""
import sys, importlib, os, pymupdf
from plan_basis import *; from ablage import einzel
n = sys.argv[1]; z = einzel(importlib.import_module('blatt_'+n).ZIEL); s = pymupdf.open(z)[0]; k = 72/25.4
for i, q in enumerate(sys.argv[2:]):
    a = list(map(float, q.split(','))); f = a[4] if len(a) > 4 else 11
    s.get_pixmap(matrix=pymupdf.Matrix(f/k, f/k), clip=pymupdf.Rect(*[v*k for v in a[:4]])).save(f'{ARBEIT}/lp/s{i}.png')

"""Gesamt-PDFs gegen die Einzelblaetter in _arbeit/pdf: Bild, Text, Ebenen (abschaltbar), Lesezeichen. Aufruf: ablage_pruefen.py [k/n] (Teil k von n)"""
import sys, glob, pymupdf, numpy as np
from ablage import *
k, m = map(int, (sys.argv[1] if len(sys.argv) > 1 else '1/1').split('/')); i = 0; ok = 0
bild = lambda s: np.frombuffer(s.get_pixmap(dpi=72, colorspace='gray').samples, np.uint8).astype(int)
for o in KENNUNG:
    for a in sorted({art(f) for f in glob.glob(f'{ZIEL}/{o}/svg/*.svg')}):
        Q = sorted((f for f in glob.glob(f'{ARBEIT}/pdf/{o}/*.pdf') if art(f) == a), key=lambda f: ('_vollst' in f, f)); z = pymupdf.open(gesamt(o, a)); n = 0; toc = z.get_toc()
        for f in Q:
            for s in pymupdf.open(f):
                t = z[n]; n += 1; i += 1
                if i % m != k-1: continue
                d = abs(bild(s)-bild(t)).max(); gleich = s.get_text() == t.get_text(); ok += d == 0 and gleich
                if d or not gleich or len(z) > 1 and not toc[n-1][1]: print('ABWEICHUNG', f, n, d, gleich)
        if n != len(z): print('SEITENZAHL', o, a, n, len(z))
        if k == 1:
            L = {c['name']: x for x, c in z.get_ocgs().items()}; v = bild(z[0]).sum(); q = pymupdf.open(gesamt(o, a)); q.set_layer(-1, off=list(L.values())); w = np.frombuffer(pymupdf.open('pdf', q.tobytes())[0].get_pixmap(dpi=72, colorspace='gray').samples, np.uint8); w.min() == 255 or print('EBENEN schalten nicht', o, a, w.min())
print(sys.argv[1:], ok, 'Seiten gleich')

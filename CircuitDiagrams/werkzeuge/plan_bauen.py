"""Erzeugt SVG + PDF im Zielordner und ein Kontrollbild (rot = nur Scan, blau = nur Neuzeichnung). Aufruf: plan_bauen.py I4_09"""
import sys, os, json, importlib, cv2, numpy as np, pymupdf
from plan_basis import *; import plan_zeichnen as Z, ablage as AB
n = sys.argv[1] if len(sys.argv) > 1 else 'I4_09'
mod = importlib.import_module('blatt_'+n); p = mod.zeichne(); j = f'{ROOT}/blatt_{n}_texte.json'
if os.path.exists(j):
    T = [e for e in p.el if e['t'] == 't' and not e['fix']]; A = json.load(open(j))
    if [a['s'] for a in A] != [e['s'] for e in T]: sys.exit('Texte geaendert: zuerst plan_abgleich.py laufen lassen')
    for e, a in zip(T, A):
        if a['g'] >= .5: e['x0'], e['y'] = a['v']
KX = [e for e in p.el if e['t'] == 't' and e['e'] == 'Plan' and not e['rot'] and not e.get('dreh')]  # Ueberlappende Texte melden
R = [(e['x0'], e['y']-e['h'], Z.rechts(e), e['y'], e['s']) for e in KX]
for i, a in enumerate(R):
    for b in R[i+1:]:
        if a[0] < b[2]+.15 and b[0] < a[2]+.15 and a[1] < b[3] and b[1] < a[3]: print('Ueberlappung:', a[4], '/', b[4], round(a[0]), round(a[3]))
z = AB.svg(mod.ZIEL); q = AB.einzel(mod.ZIEL)
Z.svg(p, z+'.svg'); Z.pdf(p, q)
if 'einzeln' in sys.argv: sys.exit()   # Sammelbau: ohne Kontrollbild und Gesamt-PDF
s = pymupdf.open(q)[0]; pm = s.get_pixmap(dpi=254, colorspace='gray')
neu = np.frombuffer(pm.samples, np.uint8).reshape(pm.h, pm.stride)[:, :pm.w]; neu = cv2.warpAffine(cv2.resize(neu, (p.b*K, p.h*K)), np.float32([[1, 0, -p.versatz[0]*K], [0, 1, -p.versatz[1]*K]]), (p.b*K, p.h*K), borderValue=255);   # zurueck in Scan-mm
cv2.imwrite(f'{ARBEIT}/{n}_neu.png', neu)
alt = cv2.imread(f'{ARBEIT}/{n}_entzerrt.png', 0) if os.path.exists(f'{ARBEIT}/{n}_entzerrt.png') else None   # Rekonstruktionen haben keinen Scan
if alt is not None: cv2.imwrite(f'{ARBEIT}/{n}_vergleich.png', cv2.merge([alt, np.maximum(alt, neu)//2+np.minimum(alt, neu)//2, neu]))
print(z+'.svg', q, len(s.get_text()), 'Zeichen Text')
print('Gesamt-PDF:', AB.zusammen(mod.ZIEL.split('/svg/')[0], AB.art(mod.ZIEL)))

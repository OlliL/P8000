"""Zieht jeden Text (ausser fix=True) auf seine Lage im entzerrten Scan. Schreibt <blatt>_texte.json. Aufruf: plan_abgleich.py I4_09"""
import sys, json, importlib, cv2, numpy as np
from concurrent.futures import ProcessPoolExecutor
from plan_basis import *; from plan_zeichnen import striche, rechts
n = sys.argv[1] if len(sys.argv) > 1 else 'I4_09'
p = importlib.import_module('blatt_'+n).zeichne()
scan = 255-cv2.imread(f'{ARBEIT}/{n}_entzerrt.png', 0)
nl, lab, st, _ = cv2.connectedComponentsWithStats((scan > 128).astype(np.uint8), connectivity=8)
scan[np.isin(lab, np.where(st[:, 4] < 5)[0])] = 0
maske = np.zeros_like(scan)
P = lambda l: np.int32(np.round(np.array(l)*K*8))
for e in p.el:
    w = max(1, round((e.get('w', 0)+.35)*K))
    if e['t'] == 'l': cv2.polylines(maske, [P(e['p'])], False, 255, w, shift=3)
    elif e['t'] == 'r': a, b, c, d = e['p']; cv2.polylines(maske, [P([(a,b),(c,b),(c,d),(a,d)])], True, 255, w, shift=3)
    elif e['t'] == 'k': cv2.circle(maske, tuple(int(v) for v in P(e['p'])), int((e['r']+.25)*K*8), 255, -1, shift=3)
def einer(e):
    """verschiebt nur; Hoehe, Breite und Stift bleiben unangetastet"""
    m = 1.6; a, b, c, d = (int(v*K) for v in (e['x0']-m, e['y']-e['h']-m, rechts(e)+m, e['y']+m*.8)); ms = maske[b:d, a:c] == 0
    B = lambda i: cv2.GaussianBlur(i, (0, 0), 1.6)*ms
    q = scan[b:d, a:c].astype(np.float32); q[~ms] = 0; q = B(q); best = (-1, 0, 0); S_ = striche(e)
    for dy in ([0] if e['nurx'] else np.arange(-.6, .61, .1)):
        for dx in np.arange(-1, 1.01, .1):
            i = np.zeros((d-b, c-a), np.uint8)
            for l in S_: cv2.polylines(i, [np.int32(np.round((np.array(l)*K+(dx*K-a, dy*K-b))*8))], False, 255, 3, cv2.LINE_AA, 3)
            i = B(i.astype(np.float32)); g = float((i*q).sum()/(np.linalg.norm(i)*np.linalg.norm(q)+1e-6))
            if g > best[0]: best = (g, dx, dy)
    return dict(s=e['s'], g=round(best[0], 3), v=[round(e['x0']+best[1], 2), round(e['y']+best[2], 2)])
if __name__ == '__main__':
    T = [e for e in p.el if e['t'] == 't' and not e['fix']]
    with ProcessPoolExecutor(6) as ex: erg = list(ex.map(einer, T))
    json.dump(erg, open(f'{ROOT}/blatt_{n}_texte.json', 'w'), ensure_ascii=False, indent=0)
    print(len(erg), 'Texte, mittlere Guete', round(float(np.mean([r['g'] for r in erg])), 3))
    for r, e in zip(erg, T):
        if r['g'] < .6: print(r['g'], r['s'], round(e['x0'], 1), e['y'])

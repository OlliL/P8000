"""Druckerlisten auf koernigem Papier: Schrift sperren, alles andere weiss. Der Drucker schrieb in festem Raster; welche Zeichen wo stehen, liefert unsere gezeichnete Stueckliste (PDF),
Kopf und Schriftfeld sind immer gleich. liste_saeubern.py PDF SEITE EIN.png AUS.png [KONTROLLE.png = Geloeschtes rot]"""
import sys, numpy as np, cv2, pymupdf
from PIL import Image
CW, LH = 29.76, 37.92   # Zeichen- und Zeilenabstand im Scan (300 dpi)
KOPF = [(-4, 1, '-'*107), (-3, 13, 'Stueckzahl'), (-3, 40, 'Benennung'), (-3, 63, 'Pos'), (-3, 70, 'Stoff-Nr'), (-3, 84, 'Kat EV'), (-3, 94, 'Bemerkungen'), (-2, 2, '8! 7! 6! 5! 4! 3! 2! 1! 0!'), (-2, 44, '1'), (-2, 62, '! 2 !'), (-2, 74, '3'), (-2, 83, '! 4 ! 5!'), (-2, 99, '6'), (-.9, 1, '-'*107)]
FUSS = [(48, 1, '-'*107), (49, 2, '1988'), (49, 8, '! Tag ! Name !'), (49, 24, 'Datum'), (49, 32, '!Benennung'), (49, 102, '#'*8), (50, 102, '#'*8), *[(z, 107, '###') for z in (-4, -.9, 48, 51, 54)], (50, 2, 'Bearb.!'), (50, 8, '!     !      !'), (50, 23, '########'), (50, 32, '#'*40), (51, 2, 'Gepr. !'), (51, 21, '-'*87), (52, 21, '!Erf.durch !'),
        (52, 38, '#'*72), (53, 38, '#'*72), (53, 2, 'St.ge.!'), (53, 21, '!herm/00   !'), (53, 34, 'EAW !'), (54, 1, '-'*107)]   # '#' = nur sperren, nicht pruefen
HAND = [(1.6, 48.6, 5.4, 49.6), (8.6, 50.2, 21.2, 53.9), (-1.6, 52.6, 2.3, 56.4)]   # Jahr, Datum und Unterschriften, Bildnummer: (Spalte, Zeile) bis (Spalte, Zeile)
def texte(pdf, seite):
    """Zeichen der gezeichneten Liste -> (Zeile, Spalte, Text)"""
    Z = {}; L = []; N = []
    for b in pymupdf.open(pdf)[seite].get_text('rawdict')['blocks']:
        for l in b.get('lines', []):
            for s in l['spans']:
                if 'Schreibmaschine' in s['font']:
                    for c in s['chars']: Z.setdefault(round(c['bbox'][1], 0), []).append((c['bbox'][0], c['c']))
    for y, z in Z.items():
        z.sort(); n = (y-69)/18; text = ''.join(c for _, c in z)
        if y > 495:   # Schriftfeld
            for x0, x1, zeile, sp in ((300, 470, 50, 33), (470, 530, 53, 57), (610, 635, 53, 80), (640, 665, 53, 86), (670, 830, 53, 90)):
                t = ''.join(c for x, c in z if x0 <= x < x1).strip()
                if t and (zeile == 50) == (y < 515): L.append((zeile, sp, t))
            continue
        zeile = 2*round(n)
        if z[0][0] < 185 and len(text) > 12: N.append((zeile, round((z[-1][0]-z[0][0])/7.2)+4)); continue   # Fussnote
        for x0, x1, bx, sp in ((207, 472, 212, 28), (472, 505, 478, 64), (505, 640, 528, 70), (640, 670, 645, 85), (680, 840, 686, 91)):
            for x, c in z:
                if x0 <= x < x1 and c.strip(): L.append((zeile, sp+round((x-bx)/7.2), c))
        if any(185 <= x < 207 for x, _ in z): L += [(zeile, 25, '#'), (zeile, 26, '#')]   # Stueckzahl steht linksbuendig
        if any(472 <= x < 505 for x, _ in z): L += [(zeile, k, '!') for k in range(3, 28, 3)]
    for z, _ in N:   # Zeichnung setzt die Fussnote mitunter eine Zeile tiefer als der Scan
        for y in (z, z-2):
            if y == z or not any(q == y for q, _, _ in L): L.append((y, 1, '#'*(1+max(n for _, n in N))))
    return L+[(k, 0, '!') for k in range(0, 48, 2)]+[(k, 0, '#') for k in (-4, -3, -2, -1, *range(47, 55))]
def saeubern(v, L):
    """v = 0..1 (1 = weiss) -> gesperrte Flaeche, Treffer je Zeichen"""
    H, W = v.shape; d = (1-v).astype(np.float32); d[d < .45] = 0
    B = [(z, s+i, c) for z, s, t in KOPF+FUSS+L for i, c in enumerate(t) if c != ' ']
    P = np.array([(s*CW, z*LH) for z, s, _ in B], np.float32)
    kern = cv2.GaussianBlur(d, (0, 0), 3)
    M = np.zeros((H, W), np.float32)
    for x, y in P: cv2.rectangle(M, (int(x)+5, int(y)+4), (int(x)+24, int(y)+31), 1, -1) if y+31 < H and x >= 0 and y >= 0 else None
    # Lage: erst Verschiebung ueber das ganze Blatt, dann eine Abbildung aus den Verschiebungen einzelner Felder
    best = (-1, 0, 0, 0)
    for a in np.linspace(-.012, .012, 9):
        N = cv2.warpAffine(M, np.float32([[1, -a, 0], [a, 1, 0]]), (W, H))
        F = np.fft.irfft2(np.fft.rfft2(kern[::2, ::2])*np.conj(np.fft.rfft2(N[::2, ::2]))); F = np.roll(F, (200, 200), (0, 1))[:500, :500]; j = np.unravel_index(F.argmax(), F.shape)
        if F.max() > best[0]: best = (F.max(), a, 2*(j[1]-200), 2*(j[0]-200))
    _, a, dx, dy = best; A = np.array([[1, -a, dx], [a, 1, dy]], np.float64)
    I = cv2.integral(kern)
    def summe(x0, y0, x1, y1): x0, x1 = np.clip([x0, x1], 0, W).astype(int); y0, y1 = np.clip([y0, y1], 0, H).astype(int); return I[y1, x1]-I[y0, x1]-I[y1, x0]+I[y0, x0]
    P1 = np.c_[P, np.ones(len(P))]
    for r in (14, 8, 6):
        Q = P1@A.T; ziel = []; quelle = []
        for gx in range(0, W, 300):
            for gy in range(0, H, 200):
                k = np.where((P[:, 0]//300 == gx//300) & (P[:, 1]//200 == gy//200))[0]
                if len(k) < 6: continue
                S = {(i, j): sum(summe(Q[q, 0]+5+i, Q[q, 1]+4+j, Q[q, 0]+24+i, Q[q, 1]+31+j) for q in k) for i in range(-r, r+1, 2) for j in range(-r, r+1, 2)}; m = max(S, key=S.get)
                if abs(m[0]) < r and abs(m[1]) < r: quelle.append(P1[k].mean(0)); ziel.append(Q[k].mean(0)+m)
        X, Y = np.array(quelle), np.array(ziel)
        for _ in range(3): A = np.linalg.lstsq(X, Y, rcond=None)[0].T; f = np.abs(X@A.T-Y).max(1); g = f <= max(2.5*np.median(f), 3); X, Y = X[g], Y[g]
    Q = P1@A.T; m = np.zeros((H, W), np.uint8); T = []
    for (z, s, c), (x, y) in zip(B, Q):
        x, y = int(round(x)), int(round(y)); cv2.rectangle(m, (x-5, y-5), (x+34, y+42), 1, -1); T.append((z, s, c, float((1-v[max(y-3, 0):y+40, max(x, 0):x+30]).max(initial=0))))
    for x0, y0, x1, y1 in HAND:
        E = np.array([[x*CW, y*LH, 1] for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))])@A.T; cv2.fillPoly(m, [np.round(E).astype(np.int32)], 1)
    m = m > 0; n, l, st, _ = cv2.connectedComponentsWithStats((m & (v < .97)).astype(np.uint8), connectivity=8)   # in der Sperrflaeche: Flecken ohne jeden dunklen Kern sind Papier
    tief = np.ones(n); np.minimum.at(tief, l.ravel(), v.ravel()); m &= ~((tief > .6)[l] & (l > 0))
    return m, T, A, len(X)
def datei(pdf, seite, ein, aus, kontrolle=None):
    i = Image.open(ein); v = np.array(i.convert('L'))/255.; m, T, A, n = saeubern(v, texte(pdf, int(seite)-1))
    from scan_grau import png16
    o = np.where(m, v, 1.); png16(o, aus, 300); leer = [t for t in T if t[3] < .4 and t[2] not in '-#']
    print(aus.split('/')[-1], 'Lage', np.round(A, 4).tolist(), 'Felder', n, 'Zeichen', len(T), 'ohne Schrift darunter:', len(leer), leer[:12])
    if kontrolle:
        g = (v*255).astype(np.uint8); r = np.dstack([g]*3); w = ~m & (v < .97); r[w] = np.stack([np.full(w.sum(), 255), g[w]*.8, g[w]*.8], 1).astype(np.uint8); r[m & (v >= .97)] = (225, 240, 255); Image.fromarray(r).resize((1738, 1246), Image.LANCZOS).save(kontrolle)
if __name__ == '__main__': datei(*sys.argv[1:6])

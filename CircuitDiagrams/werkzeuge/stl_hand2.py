"""Zieht aus den ausgerichteten Scans je Handschrift-Element den saubersten Zug nach (Vordrucklinien entfernt).
ohne Argument: Auswahlbild h2.png (Zeilen = Blaetter); mit 'n87 nT1 nN nT2 nU': Blattnummern -> hand.json"""
import sys, json, cv2, numpy as np, pymupdf
F = 4; H = 300/25.4*F; BOX = {'87': (8.4, 176.9, 12.6, 179.9), 'T1': (14, 181.6, 21.5, 186.6), 'N': (24, 181.2, 36, 187.8), 'T2': (14, 188.6, 22.2, 193.1), 'U': (24.5, 188.2, 39.6, 193.1)}
W = json.load(open('_arbeit/stl/lagen.json'))
def zug(n, k, schw):
    x0, y0, x1, y1 = BOX[k]; w, h = int((x1-x0)*H), int((y1-y0)*H); q = cv2.imread(f'_arbeit/stl/q{16+n}.png', 0)
    M = np.array(W[str(n)])@np.array([[1/H, 0, x0], [0, 1/H, y0], [0, 0, 1]]); r = cv2.warpAffine(q, M[:2].astype('float32'), (w, h), flags=cv2.INTER_CUBIC | cv2.WARP_INVERSE_MAP)
    r = cv2.GaussianBlur(r, (0, 0), 3.4); b = (r < schw).astype('uint8')
    li = cv2.morphologyEx(b, cv2.MORPH_OPEN, np.ones((1, int(1.9*H)), 'uint8')); li = cv2.dilate(li, np.ones((9, 25), 'uint8')) & b   # Vordrucklinien ...
    dick = cv2.morphologyEx(b, cv2.MORPH_OPEN, np.ones((int(.42*H), 1), 'uint8')); b[(li > 0) & (dick == 0)] = 0   # ... aber nicht, wo ein Strich kreuzt
    b = cv2.morphologyEx(b, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (11, 11)))
    a, l, st, _ = cv2.connectedComponentsWithStats(b)
    for i in range(1, a):
        if st[i, 4] < 170 or r[l == i].min() > schw-22 or (st[i, 2] > 2.6*st[i, 3] and st[i, 3] < .5*H): b[l == i] = 0
    return b
if len(sys.argv) == 1:
    o = []
    for n in range(1, 8):
        for s in (128, 145): o.append(np.hstack([cv2.copyMakeBorder(cv2.resize((1-zug(n, k, s))*255, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA), 0, 170-round(int((v[3]-v[1])*H)*.5), 0, 12, cv2.BORDER_CONSTANT, value=255) for k, v in BOX.items()]))
        o[-2:] = [np.hstack(o[-2:])]
    cv2.imwrite('_arbeit/stl/h2.png', np.vstack(o))
else:
    e = []
    for a, k in zip(sys.argv[1:], BOX):   # benutzt: 2:128 6:128 3:128 3:128 6:128
        n, s = map(int, a.split(':')); x0, y0 = BOX[k][:2]
        for c in cv2.findContours(zug(n, k, s), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)[0]:
            if len(c) > 12: e.append([[round(x0+u/H+4, 3), round(y0+v/H, 3)] for u, v in cv2.approxPolyDP(c, 1., True)[:, 0]])
    json.dump(e, open('_arbeit/stl/hand.json', 'w')); print(len(e), 'Konturen')

"""Zeichnet die Stueckliste P 8000/8.1. Bl. 8 (im Original Drucker-Vordruck) im Layout der Bl. 1-7. Handschrift Bl. 1-7 aus hand.json, Bl. 8 aus q43.png nachgezogen."""
import cv2, json, numpy as np, os
import stl_zeichnen as Z
from stl_daten8 import *
def hand8():
    """Boxen in Pixeln des 2,2-fach vergroesserten Ausschnitts (Ursprung 60, 2090) -> Ziel in Blatt-mm"""
    dat = f'{Z.HIER}/daten/stl_hand8.json'
    if os.path.exists(dat): return json.load(open(dat))   # einmal nachgezogen, danach fest
    q = cv2.imread(f'{Z.HIER}/_arbeit/stl/q43.png', 0); F = 4; e = []
    for (x0, y0, x1, y1), (u, v), sw in (((448, 66, 560, 152), (12.4, 176.9), 128), ((800, 264, 1015, 336), (18, 181.5), 128), ((1190, 250, 1535, 398), (28, 181.3), 122), ((752, 434, 1005, 522), (17.2, 188.9), 122), ((1180, 402, 1548, 532), (28, 188.1), 122)):
        a = [60+x0/2.2, 2090+y0/2.2, 60+x1/2.2, 2090+y1/2.2]; j = q[int(a[1]):int(a[3]), int(a[0]):int(a[2])]; r = cv2.GaussianBlur(cv2.resize(j, None, fx=F, fy=F, interpolation=cv2.INTER_CUBIC), (0, 0), 3); H = 300/25.4*F
        b = (r < sw).astype('uint8'); li = cv2.morphologyEx(b, cv2.MORPH_OPEN, np.ones((1, int(2.2*H)), 'uint8')); li = cv2.dilate(li, np.ones((9, 25), 'uint8')) & b; dick = cv2.morphologyEx(b, cv2.MORPH_OPEN, np.ones((int(.42*H), 1), 'uint8')); b[(li > 0) & (dick == 0)] = 0
        n, l, st, _ = cv2.connectedComponentsWithStats(b)
        for i in range(1, n):
            if st[i, 4] < 150 or (st[i, 2] > 2.6*st[i, 3] and st[i, 3] < .5*H): b[l == i] = 0
        for c in cv2.findContours(b, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)[0]:
            if len(c) > 12: e.append([[round(u+x/H, 3), round(v+y/H, 3)] for x, y in cv2.approxPolyDP(c, 1., True)[:, 0]])
    json.dump(e, open(dat, 'w')); return e
def pruefe():
    from stl_zeichnen4 import namen
    L = {}
    for z in '\n'.join(BLATT8).split('\n'):
        if z[0] != '>':
            m, n, l, s, k, r = z.split('|'); q = namen(r.split(' ')[0])
        else: q = namen(z.split('|')[1].split(' ')[0])
        if m != '*' and q and len(q) != int(m): print('Menge ungleich Namen:', l, n, m, q)
        for x in q: L.setdefault(x, []).append((l, n))
    print(len(L), 'Namen; mehrfach:', {k: [a for a, _ in v] for k, v in L.items() if len(v) > 1}); return L
if __name__ == '__main__':
    pruefe(); T = 'P 8000/8.1 bestückt, Stückliste Ms st 889211-211-4'; z = '8-Bit-Rechner/svg/Stueckliste'; B = []
    for n, t in enumerate(BLATT8, 1):
        b = Z.Blatt(); Z.vordruck(b); k = KOPF8_8 if n == 8 else KOPF8; Z.fuellen(b, t, n, k, AUSG8[n-1])
        if n == 8: b.zelle(18, 188.4, 'lt. aen 317274'); b.el.append(('hand', 'Handschrift', [[(x-Z.DX, y) for x, y in q] for q in hand8()]))
        else: Z.hand(b)
        B.append(b); Z.svg(b, Z.AB.svg(f'{z}_{n:02d}.svg'), f'{T}, Bl. {n}')
    Z.fertig(B, z, T)

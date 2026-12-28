"""Scan oder Foto -> 16 Graustufen (4-Bit-PNG) mit weissem Grund. scan_grau.py EIN AUS [Drehung 0/90/180/270 im Uhrzeigersinn] [rand = schwarzen Scanrand entfernen] [foto = Foto mit flauem Kontrast] [fleckig = koerniges Druckerpapier]
Grund abziehen, Koernung messen und danach entrauschen, Flaechen ohne Strich ganz weiss; schwache Striche bleiben als Grau erhalten."""
import sys, numpy as np, cv2
from PIL import Image
def scanrand(a):
    """schwarzer Scanrand: nur breite dunkle Flaechen, die am Bildrand haengen"""
    d = cv2.morphologyEx((cv2.medianBlur(a, 9) < 110).astype(np.uint8), cv2.MORPH_OPEN, np.ones((13, 13), np.uint8)); n, lab, st, _ = cv2.connectedComponentsWithStats(d, connectivity=8)
    H, W = a.shape; r = np.zeros((H, W), np.uint8)
    for j in range(1, n):
        x, y, w, h, _f = st[j]
        if (x <= 6 or x+w >= W-6) and h > 150 and w < 260 or (y <= 6 or y+h >= H-6) and w > 150 and h < 260 or (min(x, y) <= 6 or x+w >= W-6 or y+h >= H-6) and max(w, h) > 600: r[lab == j] = 1
    return cv2.dilate(r, np.ones((5, 5), np.uint8)) > 0
def weiss(a, rand=False, foto=False, fleckig=False, misch=None):
    """a = 8-Bit-Grau -> 0..1 (1 = weiss). misch = Anteil des nur schwach geglaetteten Bildes, haelt duenne Linien zusammen"""
    H, W = a.shape; r = scanrand(a) if rand else None
    kl = cv2.resize(a, (W//4, H//4), interpolation=cv2.INTER_AREA)
    if rand:   # unter dem Rand den Grund der Umgebung fortsetzen, sonst wird das Blatt daneben fleckig
        w = 1-cv2.dilate(cv2.resize(r.astype(np.uint8), (W//4, H//4), interpolation=cv2.INTER_AREA), np.ones((5, 5), np.uint8)).astype(np.float32); u = kl.astype(np.float32); f = np.full_like(u, float(np.median(kl[w > 0])))
        for z in (60, 15): b = cv2.GaussianBlur(w, (0, 0), z); f = np.where(b > .02, cv2.GaussianBlur(u*w, (0, 0), z)/np.maximum(b, .02), f)
        kl = np.where(w > 0, kl, f).astype(np.uint8)
    bg = cv2.resize(cv2.GaussianBlur(cv2.medianBlur(kl, 61), (0, 0), 8), (W, H)).astype(np.float32)
    t = 1-np.clip(a/np.maximum(bg, 25), 0, 1.25)
    if rand: t[r] = 0
    R = float(np.median(np.abs(t-cv2.GaussianBlur(t, (0, 0), 6))))   # Koernung
    koernig = fleckig and not foto; um = 3 if foto or koernig else 7; misch = (0. if foto or koernig else .2) if misch is None else misch
    gf = cv2.GaussianBlur(t, (0, 0), .6); u = cv2.fastNlMeansDenoising(np.clip((gf+.25)*204, 0, 255).astype(np.uint8), None, float(np.clip(R*204*1.6, 4, 16)), 7, 21)
    t = (1-misch)*(u/204.-.25)+misch*cv2.GaussianBlur(t, (0, 0), .9)
    g = cv2.GaussianBlur(t, (0, 0), 1.4)
    if foto:   # wenig Koernung, aber flaue Ecken: Schwellen nach der Koernung, Schwarz nach der oertlich groessten Tiefe
        lo, hi, s0 = max(.014, 1.*R), max(.032, 2.*R), max(.014, .9*R)
    elif koernig: lo, hi, s0 = 1.7*R, 3.4*R, 1.3*R   # Papierflecken von schwacher Druckerschrift trennen
    else: lo, hi, s0 = max(.05, 1.*R), max(.12, 2.4*R), max(.045, .85*R)
    k = cv2.dilate(cv2.resize(g, (W//8, H//8), interpolation=cv2.INTER_AREA), np.ones((25, 25), np.uint8)); s1 = np.clip(cv2.resize(cv2.GaussianBlur(k, (0, 0), 12), (W, H))*.8, .11 if foto else .45 if koernig else .34, .6)
    n, l, st, _ = cv2.connectedComponentsWithStats((g > lo).astype(np.uint8), connectivity=8)
    ok = np.zeros(n, bool); ok[np.unique(l[g > hi])] = True; ok &= st[:, 4] >= (45 if koernig else 20); ok[0] = False
    m = cv2.GaussianBlur(cv2.dilate(ok[l].astype(np.uint8), np.ones((um, um), np.uint8)).astype(np.float32), (0, 0), .8)
    v = 1-np.clip((t*m-s0)/(s1-s0), 0, 1)
    if rand: v[r] = 1
    return v
def png16(v, aus, dpi):
    p = Image.fromarray(np.round(v*15).astype(np.uint8), 'P'); p.putpalette(sum([[k*17]*3 for k in range(16)], [])); p.save(aus, bits=4, optimize=True, dpi=(dpi, dpi))
def wandle(ein, aus, dreh=0, rand=False, foto=False, fleckig=False):
    i = Image.open(ein); a = np.array(i.convert('L')); a = np.rot90(a, -dreh//90).copy() if dreh else a; png16(weiss(a, rand, foto, fleckig), aus, round(float(i.info.get('dpi', (300, 300))[0])))
if __name__ == '__main__': wandle(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 0, 'rand' in sys.argv, 'foto' in sys.argv, 'fleckig' in sys.argv)

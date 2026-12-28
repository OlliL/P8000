"""Fotos mit Rahmen E entzerren (Uhr, WDOS): Homographie + Verzeichnung aus Rahmen- und Schriftfeldlinien. foto_e.py NAME -> _arbeit/NAME_entzerrt.png (10 px/mm)
Punkte: (px, py, mm x oder None, mm y oder None); Geraden W/S = Punkte gleicher Hoehe / gleicher Lage"""
import cv2, sys, numpy as np
from scipy.optimize import least_squares
from plan_basis import NB
f5 = 1/.55; N = None
A = {
'UH_01': dict(p=[(73,200,25.6,N),(70,1250,25.6,N),(90,2100,25.6,N),(103,2370,25.6,N),(30,100,20,N),(25,1250,20,N),(43,2080,20,N),(57,2400,20,N),(100,38,N,9.7),(1700,18,N,9.7),(110,2422,N,287.2),(1000,2429,N,287.2),(1865,2047,231.2,240),(2282,2044,277.1,240),(2663,2185,319,256.4),(3352,2180,397.9,256.4),(1867,2340,231.2,274),(3350,2323,397.9,274.6),(1870,2405,N,282.2),(3502,100,416.2,N),(3497,2074,416.2,N),(3485,2324,416.2,N)],
  w=[[(441,67),(1577,66)],[(721,1048),(1278,1048)],[(998,118),(1155,119)],[(1000,997),(1157,996)]], s=[[(1577,66),(1580,996)],[(998,118),(1000,997)],[(1155,119),(1157,996)],[(1401,124),(1402,1040)]]),
'LPUH_01': dict(p=[(55,20,20,N),(48,350,20,N),(40,1300,20,N),(42,1950,20,N),(55,2330,20,N),(97,300,25.6,N),(1830,2012,231.2,240),(2237,2013,277.1,240),(2602,2154,319,256.4),(3274,2152,397.9,256.4),(2610,2298,319,274.6),(3274,2294,397.9,274.6),(3329,2012,N,240),(3419,1982,416.2,N),(3404,2332,416.2,N),(100,37,N,9.7),(450,35,N,9.7)],
  w=[[(345,197),(680,198),(1021,199)],[(345,860),(1021,863)],[(604,252),(912,254)],[(604,455),(914,455)]], s=[[(1021,199),(1020,862)],[(604,252),(604,455)],[(912,254),(914,455)]], h=[((1021,199),(1020,862),140)]),
'LPWD_01': dict(p=[(75,50,20,N),(76,400,20,N),(80,1050,20,N),(87,1400,20,N),(98,1950,20,N),(112,2250,20,N),(118,300,25.6,N),(128,1400,25.6,N),(1868,1968,231.2,240),(2272,1967,277.1,240),(2640,2106,319,256.4),(3318,2107,397.9,256.4),(2640,2248,319,274.6),(3318,2249,397.9,274.6),(3438,1964,N,240),(3430,1071,412.1,N),(3425,250,412.1,N),(130,28,N,9.7),(450,18,N,9.7)],
  w=[[(505,286),(1181,281)],[(510,948),(1183,951)]], s=[[(1181,281),(1183,951)]], h=[((1181,281),(1183,951),140)]),
'AZ_01': dict(p=[(12,100,20,N),(14,300,20,N),(24,1950,20,N),(33,2230,20,N),(150,42,N,9.7),(1000,25,N,9.7),(435,20,73.9,N),(825,20,122.3,N),(838,2270,122.3,N),(200,2257,N,287.2),(900,2266,N,287.2),(1710,1905,231.2,240),(2098,1905,277.1,240),(3200,1899,N,240),(2098,2004,277.1,252.3),(3200,1998,N,252.3),(2450,2040,319,256.4),(3100,2032,397.9,256.4),(2450,2177,319,274.6),(3100,2171,397.9,274.6),(3196,500,412.1,N),(3196,1000,412.1,N),(3194,1500,412.1,N),(3192,1800,412.1,N)],
  w=[[(x/f5,y/f5) for x,y in q] for q in (((107,92),(1000,73),(1681,64)),((118,2138),(1000,2154),(1675,2158)),((1681,337),(2911,337)),((1680,1530),(2911,1528)))], s=[[(x/f5,y/f5) for x,y in q] for q in (((107,92),(104,300),(110,1700),(118,2138)),((1681,67),(1675,2158)),((2911,337),(2911,1528)))])}
def entz(n, z):
    h, W = z
def lauf(n):
    i = cv2.imread(NB[n][0]); H0, W0 = i.shape[:2]; a = A[n]; c = np.array([W0/2, H0/2])
    def ab(z, q):
        q = (np.atleast_2d(np.array(q, float))-c)/1000; q = q*(1+z[8]*(q**2).sum(1, keepdims=True)); h = np.append(z[:8], 1).reshape(3, 3); q = np.c_[q, np.ones(len(q))]@h.T; return q[:, :2]/q[:, 2:]*100+[210, 148]
    P = np.array([q[:2] for q in a['p']]); X = [(k, q[2]) for k, q in enumerate(a['p']) if q[2] is not None]; Y = [(k, q[3]) for k, q in enumerate(a['p']) if q[3] is not None]
    def rest(z):
        m = ab(z, P); r = [m[k, 0]-v for k, v in X]+[m[k, 1]-v for k, v in Y]
        for l, j in ((a['w'], 1), (a['s'], 0)):
            for q in l: u = ab(z, np.array(q)*f5)[:, j]; r += list((u-u.mean())*2)
        for u, v, l in a.get('h', ()): d = ab(z, np.array((u, v))*f5); r.append((d[1, 1]-d[0, 1]-l)*2)
        return np.array(r)
    e = least_squares(rest, [1.17, 0, 0, 0, 1.17, 0, 0, 0, 0], loss='soft_l1'); np.set_printoptions(precision=2, suppress=True, linewidth=180); print(n, 'k', e.x[8], '\n', rest(e.x))
    # Umkehrabbildung numerisch: Gitter in mm -> Pixel
    gx, gy = np.meshgrid(np.arange(0, 421, 10.), np.arange(0, 298, 9.9)); h = np.append(e.x[:8], 1).reshape(3, 3); hi = np.linalg.inv(h); q = np.c_[(gx.ravel()-210)/100, (gy.ravel()-148)/100, np.ones(gx.size)]@hi.T; q = q[:, :2]/q[:, 2:]; u = q.copy()
    for _ in range(30): u = q/(1+e.x[8]*(u**2).sum(1, keepdims=True))
    u = u*1000+c; mx, my = (cv2.resize(u[:, j].reshape(gx.shape).astype(np.float32), (4210, 2981), interpolation=cv2.INTER_LINEAR) for j in (0, 1))
    X_, Y_ = np.meshgrid(np.arange(4200, dtype=np.float32)/100+.0, np.arange(2970, dtype=np.float32)/99); mx, my = (cv2.remap(u[:, j].reshape(gx.shape).astype(np.float32), X_, Y_, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE) for j in (0, 1))
    g = cv2.cvtColor(i, cv2.COLOR_BGR2GRAY).astype(np.float32); bg = cv2.GaussianBlur(cv2.dilate(g, np.ones((25, 25))), (0, 0), 25); g = np.clip((g/bg*255-95)*1.65, 0, 255).astype(np.uint8)
    cv2.imwrite(f'_arbeit/{n}_entzerrt.png', cv2.remap(g, mx, my, cv2.INTER_CUBIC, borderValue=255)); np.save(f'_arbeit/{n}_mx.npy', np.stack([mx, my]))
if __name__ == '__main__': [lauf(n) for n in sys.argv[1:]]

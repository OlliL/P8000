"""Sucht die Passpunkte eines A3-Blatts selbst: grobe Punkte (von Hand, Pixel im 1900 px breiten Uebersichtsbild) -> Homographie,
dann Abgleich jedes Rahmenkreuzes mit der Rahmenvorlage. Schreibt passpunkte.json. Aufruf: plan_passpunkte_auto.py I4_06"""
import sys, os, json, cv2, numpy as np
from scipy.interpolate import RBFInterpolator
from plan_basis import *
from plan_zeichnen import Plan
from plan_rahmen import rahmen_b
def sf(x, y): return [((a, b), (x[i], y[j][i] if isinstance(y[j], tuple) else y[j])) for j, b in enumerate((245.2, 279.4)) for i, a in enumerate((227.2, 274.7, 319, 401.6))]
def li(x, *ys): return [((15, b), (x, y)) for b, y in zip((55, 105, 155, 205, 292), ys)]
def pm(x, x2, y, y2): return [((30, 12.1), (x, y)), ((45.1, 12.1), (x2, y)), ((30, 19.3), (x, y2))]
GROB = {
 'I4_06': (3204, pm(106, 174, 52, 83)+sf((1003, 1218, 1417, 1784), ((1107, 1107, 1109, 1111), 1267))+li(39, 242, 469, 695, 921, 1315)),
 'I4_07': (3150, pm(105, 173, 61, 92)+sf((1007, 1224, 1428, 1808), ((1132, 1133, 1137, 1141), (1290, 1292, 1295, 1299)))+li(37, 255, 485, 714, 942, 1345)),
 'I4_10': (3125, pm(110, 179, 71, 103)+sf((1017, 1236, 1437, 1810), ((1141, 1143, 1145, 1148), (1302, 1302, 1303, 1307)))+li(44, 262, 491, 721, 951, 1355)),
 'I4_12': (3275, sf((1027, 1247, 1449, 1824), ((1152, 1153, 1154, 1156), (1313, 1313, 1314, 1317)))+li(40, 260, 494, 727, 962, 1360)+[((65+50*i, 5), (268+230*i, 33)) for i in range(7)]),
 'I4_13': (3200, pm(109, 176, 56, 87)+sf((1002, 1218, 1421, 1795), ((1107, 1110, 1112, 1116), (1265, 1266, 1268, 1272)))+li(42, 244, 468, 692, 916, 1308)),
}
n = sys.argv[1]; b = BLAETTER[n]; br, gr = GROB[n]; im = 255-cv2.imread(os.path.join(ROOT, b['scan']), 0)
im = cv2.GaussianBlur(im, (0, 0), 1.2)
p = Plan('r', 420, 297, 'r'); rahmen_b(p, n != 'I4_12'); mod = np.zeros((2970, 4200), np.uint8)
for e in p.el:
    w = max(2, round(e.get('w', .3)*K))
    if e['t'] == 'l': cv2.polylines(mod, [np.int32(np.array(e['p'])*K)], False, 255, w)
mod = cv2.GaussianBlur(mod, (0, 0), 2)
KP = [(65+50*i, 5) for i in range(7)]+[(65+50*i, 292) for i in range(4)]+[(15, 5), (15, 292), (415, 5)]+[(15, 55+50*i) for i in range(5)]+[(415, 55+50*i) for i in range(4)]
KP += [(30, 12.1), (45.1, 12.1), (30, 19.3), (45.1, 19.3)] if n != 'I4_12' else []
KP += [(x, y) for x in (227.2, 274.7, 319, 401.6) for y in (245.2, 279.4)]+[(274.7, 261.9), (319, 261.9), (401.6, 261.9), (235.8, 279.5), (264.7, 279.5), (255.1, 287.7)]
d = np.array([q[0] for q in gr], float); s = np.array([q[1] for q in gr], float)*br/1900
H, _ = cv2.findHomography(d, s, 0); karte = lambda q: cv2.perspectiveTransform(np.float64(q).reshape(-1, 1, 2), H).reshape(-1, 2)
R = 4.5
for runde, such in enumerate((3., 1.5, .8)):
    erg = []
    for (x, y) in KP:
        S = R+such; u = np.arange(-S, S+.01, .1); gx, gy = np.meshgrid(x+u, y+u); q = karte(np.c_[gx.ravel(), gy.ravel()]).astype(np.float32).reshape(gx.shape+(2,))
        c = cv2.GaussianBlur(cv2.remap(im, q[..., 0], q[..., 1], cv2.INTER_LINEAR, borderValue=0), (0, 0), 2)
        X, Y = int(x*K), int(y*K); r = int(R*K); g = cv2.copyMakeBorder(mod, r, r, r, r, cv2.BORDER_CONSTANT)[Y:Y+2*r+1, X:X+2*r+1]
        if y in (5, 292) or x in (15, 415):  # Aussenrand (Schatten) ausblenden
            c = c.copy()
        m = cv2.matchTemplate(c, g, cv2.TM_CCOEFF_NORMED); _, v, _, (a, o) = cv2.minMaxLoc(m); a -= such*K; o -= such*K
        z = karte([(x+a/K, y+o/K)])[0]; erg.append(((x, y), tuple(z), v, a/K, o/K))
    gut = [e for e in erg if e[2] > (.5 if runde else .45)]
    while True:   # Ausreisser gegen glatte Karte entfernen
        D = np.array([e[0] for e in gut], float); Z = np.array([e[1] for e in gut])
        A = np.c_[np.ones(len(D)), D/100, (D/100)**2, D[:, :1]*D[:, 1:]/1e4, (D[:, :1]/100)**2*D[:, 1:]/100, D[:, :1]/100*(D[:, 1:]/100)**2]
        res = np.linalg.norm(Z-A@np.linalg.lstsq(A, Z, rcond=None)[0], axis=1); i = res.argmax()
        if res[i] < 9 or len(gut) < 16: break
        gut.pop(i)
    f = RBFInterpolator(D, Z, kernel='thin_plate_spline', smoothing=3); karte = lambda q, f=f: f(np.float64(q))
j = os.path.join(ROOT, 'passpunkte.json'); J = json.load(open(j)) if os.path.exists(j) else {}
J[n] = [[list(e[0]), [round(float(v), 1) for v in e[1]]] for e in gut]; json.dump(J, open(j, 'w'))
weg = [e[0] for e in erg if e[0] not in [g[0] for g in gut]]
print(n, len(gut), 'Punkte, Rest max', round(res.max(), 1), 'px; verworfen', weg)

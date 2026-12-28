"""Leiterplatte Index 4, Blatt 2: Draehte laut Platinenfotos ueber dem grauen Grundplan."""
import blatt_LP4_01 as V
from blatt_LP1_02 import Grau
from blatt_LP1_01 import R, LP, rahmen_a2
from lp_daten4 import DRAHT4, IC4
from lp_frei import frei
ZIEL = '16-Bit-Rechner/Index_4/svg/Leiterplatte_02'
def weich(q, n=8):
    z = []; P = [q[0]]+q+[q[-1]]
    for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
        for i in range(n): t = i/n; z.append(tuple(.5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in (0, 1)))
    return z+[q[-1]]
def zeichne():
    p = LP('LP4_02', 594, 420, 'P 8000/16.4 Leiterplatte, bestückt, Drähte (Index 4) - Rekonstruktion nach Fotos, Bl. 2')
    rahmen_a2(p); g = Grau(p); V.grund(g); V.teile(g); g.fertig('Grundplan_Bl1', .87); V.kopf(p, 2, 'Leiterplatte, Drähte')
    for i, (f, q) in enumerate(DRAHT4):
        p.L(*[R(*a) for a in weich(q)], w=.5); p.dot(*R(*q[0]), .95); p.dot(*R(*q[-1]), .95)
        x, y = R(*((38, 17), (22, 41), (104, 53))[i]); p.t(x, y, f'Draht {i+1}', 2.7, 8)
    for k in (29, 32, 64, 39, 68, 30, 69): d = IC4[k]; p.t(*R(d['x']+1.2, d['y']+1), d['name'], 2.3, 4); p.t(*R(d['x']+2.6, d['y']-2.1), str(k), 2.7)
    V.hinweise(p, ['1. Draht 1 (rot, beide Fotos): D31 (Platz 29) nach 1D7 (Platz 32).', '2. Draht 2 (rot, beide Fotos): 1D7 (Platz 32) nach 4D6 (Platz 64).', '3. Draht 3 (weiß, nur Foto 1): vom Bereich zwischen 2D25 und 2D21 (Platz 68/69) nach 2D26 (Platz 39).',
        '4. Verlauf nach Foto. Die Anschlüsse sind aus der Lage abgelesen und an einer Platine nachzuprüfen.', '5. Drähte auf der Leiterseite sind auf den Fotos nicht zu sehen.'])
    frei(p); return p

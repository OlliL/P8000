"""Zeigt alle Rahmenkreuze der entzerrten Blaetter (10 x 10 mm, Soll = rote Marken). Aufruf: plan_kreuze.py AUS.png I4_06 ..."""
import sys, cv2, numpy as np
from plan_basis import ARBEIT
def zelle(i, x, y, g=150):
    a = cv2.copyMakeBorder(i, 80, 80, 80, 80, cv2.BORDER_CONSTANT, value=128); X, Y = int(x*10)+80, int(y*10)+80
    c = cv2.cvtColor(cv2.resize(cv2.GaussianBlur(a[Y-50:Y+50, X-50:X+50], (3, 3), 0), (g, g)), cv2.COLOR_GRAY2BGR); m = g//2
    for p, q in (((m, 0), (m, 12)), ((0, m), (12, m)), ((g-12, m), (g, m)), ((m, g-12), (m, g))): cv2.line(c, p, q, (0, 0, 255), 2)
    cv2.rectangle(c, (0, 0), (g-1, g-1), (0, 160, 0), 1); return c
Z = []
for n in sys.argv[2:]:
    i = cv2.imread(f'{ARBEIT}/{n}_entzerrt.png', 0)
    for pk in ([(65+50*k, 5) for k in range(7)]+[(415, 55+50*k) for k in range(4)]+[(15, 155)], [(65+50*k, 292) for k in range(4)]+[(15, 55), (15, 205), (227.2, 245.2), (274.7, 261.9), (319, 279.4), (401.6, 245.2), (401.6, 279.4), (45.1, 12.1)]):
        c = np.hstack([zelle(i, *q) for q in pk]); cv2.putText(c, n[-2:], (15, 45), 0, 1.2, (255, 0, 0), 3); Z.append(c)
cv2.imwrite(sys.argv[1], np.vstack(Z))

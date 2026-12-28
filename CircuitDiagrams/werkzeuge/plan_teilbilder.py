"""plan_teilbilder.py <Name> [x0 y0 x1 y1 [Faktor]]: verkleinerte Ueberlagerung (_arbeit/a2/v0.png) und Reinzeichnungs-Ausschnitte v1..v4.png."""
import sys, cv2
n = sys.argv[1]; k = cv2.INTER_AREA
i = cv2.imread(f'_arbeit/{n}_vergleich.png'); j = cv2.imread(f'_arbeit/{n}_neu.png'); s = lambda im, f: cv2.resize(im, None, fx=f, fy=f, interpolation=k)
if len(sys.argv) > 2:
    x0, y0, x1, y1 = (int(float(a)*10) for a in sys.argv[2:6]); f = float(sys.argv[6]) if len(sys.argv) > 6 else .8
    cv2.imwrite('_arbeit/a2/v5.png', s(i[y0:y1, x0:x1], f)); cv2.imwrite('_arbeit/a2/v6.png', s(j[y0:y1, x0:x1], f))
else:
    i is not None and cv2.imwrite('_arbeit/a2/v0.png', s(i, .33))
    for m, (x, y) in enumerate(((400, 150), (2100, 150), (3800, 150), (400, 1850), (2100, 1850), (3800, 1850))): cv2.imwrite(f'_arbeit/a2/v{m+1}.png', s(j[y:y+1800, x:x+2050], .75))

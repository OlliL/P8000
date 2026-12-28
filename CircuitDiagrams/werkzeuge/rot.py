"""rot.py NAME: entzerrtes Blatt und Masstabelle um 90 Grad im Uhrzeigersinn gedreht als NAMER ablegen (Blaetter, deren Inhalt von unten nach oben zu lesen ist). u = 297-y (nach rechts), v = x (nach unten)"""
import cv2, json, sys
n = sys.argv[1]; a = cv2.imread(f'_arbeit/{n}_entzerrt.png', 0); print(a.shape); cv2.imwrite(f'_arbeit/{n}R_entzerrt.png', cv2.rotate(a[:2970, :4200], cv2.ROTATE_90_CLOCKWISE))
g = json.load(open(f'r8_geo_{n}.json')); r = lambda q: round(297-q, 2)
json.dump(dict(h=[[x, r(b), r(a_), *w] for x, a_, b, *w in g['v']], v=[[r(y), a_, b, *w] for y, a_, b, *w in g['h']], punkte=[[r(y), x] for x, y in g['punkte']], kreise=[[r(y), x] for x, y in g['kreise']]), open(f'r8_geo_{n}R.json', 'w'))

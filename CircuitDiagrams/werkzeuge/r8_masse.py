"""Masstabelle eines Blattes: r8_masse.py R8_02 -> waagerechte und senkrechte Linien (mm) ausserhalb von Rahmen/Schriftfeld, dazu Knoten."""
import json, sys
g = json.load(open(f'r8_geo_{sys.argv[1]}.json')); X, Y = (map(float, sys.argv[2:4]) if len(sys.argv) > 3 else (332, 316))
f = lambda o, c, p, q: not ((o == 'h' and (q < 30 or c < 10 or c > 405 or (c > Y and p > X-14))) or (o == 'v' and (c < 30 or c > 585 or (c > X and p > Y))))
print('H', ' '.join('%.1f:%.1f-%.1f' % (c, p, q) for c, p, q, w in g['h'] if q-p > 9 and f('h', c, p, q)))
print('V', ' '.join('%.1f:%.1f-%.1f' % (c, p, q) for c, p, q, w in g['v'] if q-p > 6.5 and f('v', c, p, q)))

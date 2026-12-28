"""geo.py NAME [x0 y0 x1 y1]: Masstabelle r8_geo_NAME.json kompakt ausgeben (H: y: x0-x1[*dick]; V: x: y0-y1; P Knoten; K Kreise)"""
import json, sys
n = sys.argv[1]; g = json.load(open(f'r8_geo_{n}.json')); x0, y0, x1, y1 = map(float, sys.argv[2:6]) if len(sys.argv) > 5 else (0, 0, 999, 999)
m = float(sys.argv[6]) if len(sys.argv) > 6 else 5
def aus(L, quer):
    d = {}
    for q in L:
        a, b, c = q[:3]; w = q[3] if len(q) > 3 else 0
        ok = (y0 <= a <= y1 and c > x0 and b < x1) if quer else (x0 <= a <= x1 and c > y0 and b < y1)
        if ok and c-b >= m: d.setdefault(round(a, 1), []).append(f'{b:.1f}-{c:.1f}'+('*' if w > 5.5 else ''))
    return ' | '.join(f'{a:g}: '+' '.join(d[a]) for a in sorted(d))
k = list(g); H, V, P, K = (g[i] for i in k) if isinstance(g, dict) else g
i = lambda L: ' '.join(f'({a:g},{b:g})' for a, b in L if x0 <= a <= x1 and y0 <= b <= y1)
print(k if isinstance(g, dict) else ''); print('H', aus(H, 1)); print('V', aus(V, 0)); len(sys.argv) > 7 and print('P', i(P), 'K', i(K))

"""Cross-Check Werte R/C/X im Stromlaufplan WDC Index 1: zu jedem Namen die naechsten Texte"""
import re, math, importlib
for i in (1, 2, 3, 4, 6, 7, 8):
    p = importlib.import_module(f'blatt_W1_0{i}').zeichne(); tx = [(e['s'], *(e['dreh'][:2] if e.get('dreh') else (e['x0'], e['y']))) for e in p.el if e['t'] == 't']
    for t, x, y in tx:
        if re.search(r'(?<![A-Za-z0-9])\d*([rc]\d+|x1[0-9Ø]+)\b', t.replace('Ø', '0')): print(i, t, (round(x), round(y)), [s for d, s in sorted((math.hypot(x-a, y-b), s) for s, a, b in tx if (a, b) != (x, y) and math.hypot(x-a, y-b) < 9 and re.search(r'\d', s))[:4]])

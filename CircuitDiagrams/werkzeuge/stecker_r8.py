"""8-Bit-Rechner Bl. 1-4: jeder Steckeranschluss mit den Texten derselben Zeile (Hilfe fuer den Vergleich mit dem Hardwarehandbuch)"""
import re, importlib
for b in range(1, 5):
    p = importlib.import_module(f'blatt_R8_0{b}').zeichne(); T = [(e['x0'], e['y'], e['s'].replace('^', '')) for e in p.el if e['t'] == 't' and e['e'] == 'Plan' and not e.get('dreh')]
    for x, y, s in sorted(T, key=lambda t: (t[0]//40, t[1])):
        if re.match(r'^[xX]\d+ ?:|^[ABC]\d+(,|$)', s): print(b, round(x), round(y), s, '<->', ' | '.join(f'{t}' for a, c, t in sorted(T) if abs(c-y) < 1.6 and 0 < abs(a-x) < 45 and not re.match(r'^\d+$', t)))

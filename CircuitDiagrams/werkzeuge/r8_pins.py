"""Zeichnet alle Schaltkreissymbole der Blaetter 1-4 mit Anschluessen auf -> _arbeit/r8_pins.json; Aufruf ohne Argument listet je Schaltkreis Platz und Pins"""
import json, collections, importlib, r8_teile as T
C = [v for v in vars(T).values() if isinstance(v, type) and hasattr(v, 'ic8')][-1]; E = []; blatt = 0
def hol(l): return [(q.split()+['-']*5)[:5] for q in l.split(';') if q.strip()]
alt = C.ic8
def ic8(s, name, nx, ny, x0, y0, x1, y1, pos, li='', re='', *a, **k):
    e = dict(b=blatt, n=name.replace('^', ''), x=round((x0+x1)/2), y=round((y0+y1)/2), k=[x0, y0, x1, y1], nr=pos[2] if pos else '', z='', li=hol(li), re=hol(re)); E.append(e); return alt(s, name, nx, ny, x0, y0, x1, y1, pos, li, re, *a, **k)
C.ic8 = ic8
for f in ('g8', 'sg'):
    def neu(s, name, nx, ny, x0, y0, x1, y1, z, nr, *a, _f=getattr(C, f), **k): _f(s, name, nx, ny, x0, y0, x1, y1, z, nr, *a, **k); E[-1].update(z=z, nr=nr)
    setattr(C, f, neu)
for blatt in range(1, 5): importlib.import_module(f'blatt_R8_0{blatt}').zeichne()
json.dump(E, open('_arbeit/r8_pins.json', 'w'))
if __name__ == '__main__':
    import lp_daten8 as D
    G = collections.defaultdict(list); [G[e['n']].append(e) for e in E]
    for n in sorted(G, key=lambda t: (int(t.split('D')[-1]) if 'D' in t and t.split('D')[-1].isdigit() else 99, t)):
        for e in G[n]:
            f = lambda l: ' '.join(f"{q[1]}{'' if q[2] == '-' else ':'+q[2]}" for q in l); print(n, 'Bl', e['b'], (e['x'], e['y']), 'Pl', e['nr'], e['z'], '|', f(e['li']), '>', f(e['re']))

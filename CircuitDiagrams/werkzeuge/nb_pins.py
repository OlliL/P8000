"""Pinliste eines Blattes der uebrigen Baugruppen: nb_pins.py DR_01  -> je Schaltkreis Platz, Eingaenge > Ausgaenge (Pin:Signal)"""
import sys, collections, importlib, r8_teile as T
C = T.R8; E = []
def hol(l): return [(q.split()+['-']*5)[:5] for q in l.split(';') if q.strip()]
alt = C.ic8
def ic8(s, name, nx, ny, x0, y0, x1, y1, pos, li='', re='', *a, **k):
    E.append(dict(n=name.replace('^', ''), x=round((x0+x1)/2), y=round((y0+y1)/2), nr=pos[2] if pos else '', z='', li=hol(li), re=hol(re))); return alt(s, name, nx, ny, x0, y0, x1, y1, pos, li, re, *a, **k)
C.ic8 = ic8
for f in ('g8', 'sg'):
    def neu(s, name, nx, ny, x0, y0, x1, y1, z, nr, *a, _f=getattr(C, f), **k): _f(s, name, nx, ny, x0, y0, x1, y1, z, nr, *a, **k); E[-1].update(z=z, nr=nr)
    setattr(C, f, neu)
for b in sys.argv[1:]: importlib.import_module('blatt_'+b).zeichne()
f = lambda l: ' '.join(f"{q[1]}{'' if q[2] == '-' else ':'+q[2]}" for q in l)
for e in sorted(E, key=lambda e: (int(e['n'].split('D')[-1]) if e['n'].split('D')[-1].isdigit() else 99, e['n'])): print(e['n'], 'Pl', e['nr'], e['z'], '|', f(e['li']), '>', f(e['re']), (e['x'], e['y']))

"""Zeichnet die rekonstruierte Stueckliste Index 4 (Daten stl_daten4.py) auf dem Vordruck von Index 1 und gleicht sie mit Plan und Platte ab.
Aufruf: stl_zeichnen4.py [pruefen]   (pruefen = nur Abgleich)"""
import sys, re, importlib
import stl_zeichnen as Z
from stl_daten4 import _P, ALT, blaetter, KOPF4, HINWEIS
def namen(r):
    m = re.match(r'(\d+)([a-z]+\d+)-(\d+)\2$', r)
    return [f'{i}{m[2]}'.upper() for i in range(int(m[1]), int(m[3])+1)] if m else [r.upper()] if re.fullmatch(r'\d*[a-z]+\d+', r) else []
def pruefe():
    from abgleich_i4 import S88
    from lp_daten4 import IC4
    L = {}
    for z in _P:
        m, n, r = z.split('|')[:3]; q = namen(r); n = ALT[n[1:]][0] if n[0] == '=' else n
        if q and m != '?' and len(q) != int(m): print('Menge ungleich Namen:', z)
        for x in q:
            if x in L: print('doppelt', x)
            L[x] = n
    T = {}
    for b in S88:
        for e in importlib.import_module('blatt_I4_'+b).zeichne().el:
            if e['t'] == 't' and e['e'] == 'Plan':
                for x in re.findall(r'(?<![\w.])\d*(?:D|R|C|VT|VD|N|U|XR|P)\d+(?!\w)', e['s'].replace('^', '')): T.setdefault(x, set()).add(b)
    U = [f'{i}{x}' for x, n in (('C3', 36), ('C4', 12)) for i in range(1, n+1)]
    print(len(L), 'Namen in der Liste')
    print('im Plan, nicht in der Liste:', {k: sorted(v) for k, v in T.items() if k not in L}); print('in der Liste, nicht im Plan:', [x for x in L if x not in T and x not in U])
    zahl = lambda s: re.sub(r'\D', '', re.sub(r'(tgl|sp).*', '', s)); P = {d['name'].strip('?'): d['typ'] for d in IC4.values()}
    print('Typ Platte gegen Liste:', [(k, t, L.get(k)) for k, t in P.items() if zahl(t) != zahl(L.get(k, ''))]); print('nur Liste, nicht Platte:', [x for x in L if re.search(r'D\d|U\d', x) and 'V' not in x and x not in P])
if __name__ == '__main__':
    pruefe()
    if 'pruefen' in sys.argv: sys.exit()
    z = '16-Bit-Rechner/Index_4/svg/Stueckliste'; T = 'P 8000/16.4 bestückt, Stückliste (Rekonstruktion, keine Originalunterlage)'; B = []; S = blaetter()
    for n, t in enumerate(S, 1):
        b = Z.Blatt(); Z.vordruck(b); Z.fuellen(b, t, n, KOPF4, '', str(len(_P)) if n == len(S) else None); b.eb = 'Rekonstruktionsvermerk'
        for i, h in enumerate(HINWEIS): b.t(11.6, 10+4.3*i, h, 'N' if i == 0 else 'V', h=3.3 if i == 0 else 2.9)
        B.append(b); Z.svg(b, Z.AB.svg(f'{z}_{n:02d}.svg'), f'{T}, Bl. {n}')
    Z.fertig(B, z, T)

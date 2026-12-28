"""Namensabgleich je Baugruppe: Stromlaufplan <-> Stueckliste <-> Leiterplatte. abgleich_nb.py BLATT[,BLATT..] LP STL-Kuerzel (stl_neu) ; '-' = fehlt"""
import sys, re, importlib
MU = r'(?<![\w.])(\d*(?:VT|VD|XR|XL|D|R|C|L|T|U|B|N)\d+)(?!\w)'
def aus(blaetter, eb=('Plan',)):
    T = set()
    for b in blaetter:
        for e in importlib.import_module('blatt_'+b).zeichne().el:
            if e['t'] == 't' and e['e'] in eb: T |= set(re.findall(MU, e['s'].replace('^', '')))
    return T
def liste(k):
    import stl_neu; o = {}
    for kopf, a, t in getattr(stl_neu, k)['blatt']:
        q = None
        for z in t.split('\n'):
            if not z or z[0] in '~ ': continue
            if z[0] == '>': r = z.split('|')[-1]
            else: f = z.split('|'); q = f; r = f[-1]
            N = []
            for w in re.split(r'[,\s]+', r):
                m = re.match(r'(\d+)([a-z]+\d+)-(\d+)\2$', w); N += [f'{i}{m[2]}' for i in range(int(m[1]), int(m[3])+1)] if m else [w] if re.fullmatch(r'\d*[a-z]+\d+', w) else []
            if N and q[0].isdigit() and int(q[0]) != len(N): print('Menge', q[0], '!=', len(N), z)
            for x in N: o[x.upper()] = q[1]
    return o
if __name__ == '__main__':
    s = aus(sys.argv[1].split(',')) if sys.argv[1] != '-' else set(); l = aus([sys.argv[2]]) if sys.argv[2] != '-' else set(); k = set(liste(sys.argv[3])) if sys.argv[3] != '-' else set()
    print(len(s), 'Plan', len(k), 'Liste', len(l), 'Platte'); f = lambda a: sorted(a, key=lambda x: (re.sub(r'^\d+', '', x), x))
    if s and k: print('nur Plan, nicht Liste:', f(s-k)); print('nur Liste, nicht Plan:', f(k-s))
    if l and k: print('nur Platte, nicht Liste:', f(l-k)); print('nur Liste, nicht Platte:', f(k-l))
    if l and s: print('nur Platte, nicht Plan:', f(l-s)); print('nur Plan, nicht Platte:', f(s-l))

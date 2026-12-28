"""Abgleich Index 4: Bausteine aus allen Stromlaufplaenen (Name, Platz, Typ, Pins) gegen Leiterplatte (lp_daten4) und Stueckliste Index 1. Aufruf: abgleich_i4.py [88|89]"""
import sys, re, importlib, collections
from plan_zeichnen import rechts
S88 = ['01', '02a', '03', '04a', '05', '06', '07', '08', '09', '10', '11a', '12', '13', '14']; S89 = [{'02a': '02b', '04a': '04b', '11a': '11b'}.get(s, s) for s in S88]
def lesen(blaetter):
    """[(Blatt, Name, Platz, Typ, {Pins}, (x, y))]"""
    erg = []
    for b in blaetter:
        el = importlib.import_module('blatt_I4_'+b).zeichne().el
        T = []
        for e in el:
            if e['t'] == 't' and e['e'] == 'Plan' and not e.get('dreh') and not e.get('rot'): T.append((e['x0'], rechts(e), e['y']-e['h'], e['y'], e['s'].replace('^', '').strip(), e['h']))
        for r in (e for e in el if e['t'] == 'r' and e['w'] >= .4 and e['e'] == 'Plan'):
            x0, y0, x1, y1 = r['p']
            if x1-x0 < 5 or y1-y0 < 6: continue
            mit = lambda t, d: x0-d < (t[0]+t[1])/2 < x1+d and y0-d < (t[2]+t[3])/2 < y1+d
            ab = lambda t: max(x0-(t[0]+t[1])/2, (t[0]+t[1])/2-x1, 0)+max(y0-(t[2]+t[3])/2, (t[2]+t[3])/2-y1, 0)
            ub = lambda t: abs(t[0]-x0-2)*.6+abs(y0-1.4-t[3]) if t[3] <= y0+.5 else 3+ab(t)   # Name steht meist direkt ueber dem Gatter
            n = sorted((ab(t) if y1-y0 > 20 else ub(t), t[4]) for t in T if re.fullmatch(r'\d*D\d+', t[4]) and mit(t, 7) and t[5] > 2)
            pl = sorted((t[2], t[4]) for t in T if re.fullmatch(r'\d{1,3}', t[4]) and mit(t, 0) and t[5] >= 2.1)
            ty = sorted((ab(t)+(0 if t[3] > y1 or y1-y0 > 20 else 3), t[4]) for t in T if re.fullmatch(r'(DL|DS|74|S0|UA|UB|U |MB|B |K|D |U7|U2|MH|75)[ \w./-]*', t[4]) and mit(t, 8) and t[4] != t[4].lower() or (re.fullmatch(r'74\w+|75\d+|8560', t[4]) and mit(t, 8)))
            pins = {int(t[4]) for t in T if re.fullmatch(r'\d{1,2}', t[4]) and t[5] < 2.05 and (x0-6 < t[0] and t[1] < x0+.5 or t[0] > x1-.5 and t[1] < x1+6) and y0-2 < t[3] < y1+1}
            pl = [q for q in pl if q[1] != '1'] or pl
            if n: erg.append((b, n[0][1], pl[0][1] if pl else '', ty[0][1] if ty else '', pins, (round(x0), round(y0))))
    return erg
if __name__ == '__main__':
    from lp_daten4 import IC4; from lp_daten import IC1
    A = lesen(S89 if '89' in sys.argv else S88); G = collections.defaultdict(list)
    for q in A: G[q[1]].append(q)
    key = lambda n: (int(n.split('D')[1]), int(n.split('D')[0] or 0))
    for n in sorted(G, key=key):
        pl = sorted({q[2] for q in G[n]}); ty = sorted({q[3] for q in G[n]}); B = [IC4.get(int(x)) for x in pl if x.isdigit()]
        c = collections.Counter(z for q in G[n] for z in q[4]); m = '' if len(pl) == 1 and B and B[0] and B[0]['name'].strip('?') == n else '  <<< Platte: '+str([b and b['name'] for b in B])
        if '-k' in sys.argv and not m and max(c.values() or [0]) < 2 and len(ty) < 2: continue
        print(f"{n:6} Platz {'/'.join(pl):8} {' | '.join(ty):22} Platte {B[0]['typ'] if B and B[0] else '-':12} Bl. {' '.join(q[0] for q in G[n])}  doppelt: {[z for z, k in sorted(c.items()) if k > 1] or ''}{m}")
    pl = {q[2] for q in A}; print('Plaetze der Platte ohne Stromlaufplan:', [(k, v['name'], v['typ']) for k, v in IC4.items() if str(k) not in pl])

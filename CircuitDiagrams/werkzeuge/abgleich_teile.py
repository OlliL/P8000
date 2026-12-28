"""Passive Bauteile, Dioden, Transistoren, Netzwerke, Bruecken usw. aus allen Stromlaufplaenen Index 4 sammeln: Name -> Blaetter + naechste Werte. Aufruf: abgleich_teile.py 88|89"""
import sys, re, importlib, collections
from abgleich_i4 import S88, S89
from plan_zeichnen import rechts
G = collections.defaultdict(list)
for b in (S89 if '89' in sys.argv else S88):
    T = [(e['x0'], rechts(e), e['y']-e['h'], e['y'], e['s'].replace('^', '').strip()) for e in importlib.import_module('blatt_I4_'+b).zeichne().el if e['t'] == 't' and e['e'] == 'Plan']
    W = [t for t in T if re.search(r'^\d+([,.]\d+)?\s*[kKpnuµM]?[FΩH]?$|MHz|^S[AFSZ]\w* ?\d|MB|^\d+[,.]?\d*[kpnµu]|/\d', t[4]) and not re.fullmatch(r'\d{1,2}', t[4])]
    for t in T:
        for n in re.findall(r'(?<![\w.])\d*(?:R|C|VT|VD|N|U|XR|P|XL)\d+(?![\w])', t[4]):
            d = lambda w: max(t[0]-w[1], w[0]-t[1], 0)+max(t[2]-w[3], w[2]-t[3], 0)
            G[n].append((b, t[4] if t[4] != n else '', [w[4] for w in sorted(W, key=d)[:2] if d(w) < 7]))
k = lambda n: (re.sub(r'\d', '', n), int(re.search(r'\d+$', n)[0]), int((re.match(r'\d*', n)[0] or 0)))
for n in sorted(G, key=k): print(n, '; '.join(f"Bl.{b} {a} {w}" for b, a, w in G[n]))

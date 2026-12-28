"""Cross-Check WDC Index 1: Leiterplatte (lp_daten_w1) - Stueckliste (stl_neu.W1) - Platztabelle - Stromlaufplan (Texte der PDF)."""
import re, sys, subprocess, collections; sys.argv = ['x']
import lp_daten_w1 as D, stl_neu as S
Zt = S.AB.einzel('Winchester-Disk-Controller/Index_1/svg/Stromlaufplan_0%d')
def aus(t):
    r = []
    for q in re.split(r'[,;\s]+', t.upper()):
        m = re.fullmatch(r'(\d*)([A-Z]+\d+)-(\d+)([A-Z]+\d+)', q)
        if m: r += [f'{i}{m[2]}' for i in range(int(m[1]), int(m[3])+1)]
        elif re.fullmatch(r'\d*[A-Z]+\d+', q): r.append(q)
    return r
stl = collections.Counter()
for k, a, t in S.W1['blatt']:
    z = t.split('\n')
    for i, l in enumerate(z):
        p = l.split('|')
        if len(p) > 4 and p[0].isdigit():
            r = aus(p[-1]) if p[1] == 'verbindung' else aus(z[i+1].split('|')[-1]) if i+1 < len(z) and z[i+1][:1] == '>' else []
            stl.update(r)
            if r and len(r) != int(p[0]): print('Stueckzahl', p[0], p[1], r)
lp = collections.Counter(); platz = {}
for z in (D.IC+'\n'+D.ICQ).strip().split('\n'):
    if z.strip(): pl, n = z.split('|')[0].split(); lp[n] += 1; platz[n] = pl
for z in D.ZWEI.strip().split('\n'):
    if z.strip(): lp[z.split('|')[0].strip()] += 1
print('IC', len(platz), 'Leiterplatte gesamt', len(lp))
print('nur Stueckliste:', sorted(set(stl)-set(lp))); print('nur Leiterplatte:', sorted(set(lp)-set(stl))); print('doppelt LP:', [k for k, v in lp.items() if v > 1], 'doppelt STL:', [k for k, v in stl.items() if v > 1])

# Platztabelle gegen Bestueckung
T = {}; typ = {}
for z in D.PLATZ.strip().split('\n'):
    d, p, t = z.split('|'); typ[d] = t
    for q in p.replace('Ergänz.Lp', '').replace('/', ',').split(','):
        q = q.strip()
        if q.isdigit(): T[q] = d
B = {v: re.sub(r'^\d+(?=D)', '', k) for k, v in platz.items()}
print('Platz-Unterschiede:', {q: (T.get(q), B.get(q)) for q in set(T)|set(B) if T.get(q) != B.get(q)})
# Stromlaufplan: Texte je Blatt aus SVG-Bausteinen (Platz steht unter/ueber dem Namen)
import importlib, math
los = collections.defaultdict(set); gez = collections.defaultdict(set)
for i in range(1, 10):
    p = importlib.import_module(f'blatt_W1_0{i}').zeichne(); tx = [(e['s'], *(e['dreh'][:2] if e.get('dreh') else (e['x0'], e['y']))) for e in p.el if e['t'] == 't']
    for t, x, y in tx:
        for q in re.findall(r'(?<![A-Za-z0-9])(\d*[DdRCc]\d+)(?![A-Za-z0-9])', t):
            q = q.upper(); gez[q].add(i)
            if 'D' in q:
                n = sorted((math.hypot(x-a, (y-b)), s) for s, a, b in tx if re.fullmatch(r'\d{1,3}', s) and abs(y-b) < 7.5 and abs(x-a) < 7)
                if platz.get(q) and platz[q] not in [s.lstrip('0') or '0' for _, s in n]+re.findall(r'\d+', t): los[q].add((i, round(x), round(y), t, tuple(s for _, s in n[:4])))
print('Platz im Stromlaufplan nicht daneben:'); [print(' ', k, platz[k], v) for k, v in sorted(los.items())]
print('in Stueckliste, nicht im Stromlaufplan:', sorted(set(stl)-set(gez))); print('im Stromlaufplan, nicht in Stueckliste:', {k: v for k, v in sorted(gez.items()) if k not in stl})
print('--- weites Fenster (30 mm): Platznummer fehlt in der Naehe'); 
for i in range(1, 10):
    p = importlib.import_module(f'blatt_W1_0{i}').zeichne(); tx = [(e['s'], *(e['dreh'][:2] if e.get('dreh') else (e['x0'], e['y'])), e['h']) for e in p.el if e['t'] == 't']
    for t, x, y, h in tx:
        for q in re.findall(r'(?<![A-Za-z0-9])(\d*d\d+)(?![A-Za-z0-9])', t):
            q = q.upper()
            if q not in platz: 
                if i != 5 and q not in ('1D34', '2D34', '1D28', '2D28', '2D20'): print(i, t, 'unbekannt', round(x), round(y)); continue
                continue
            n = sorted((math.hypot(x-a, y-b), s) for s, a, b, k in tx if k > 2.55 and re.fullmatch(r'\d{1,3}(/.*)?', s) and math.hypot(x-a, y-b) < 30)
            if platz[q] not in [s.split('/')[0].lstrip('0') or '0' for d, s in n if d < 14]+re.findall(r'\d+', t): print(i, t, platz[q], round(x), round(y), [(round(d), s) for d, s in n[:5]])

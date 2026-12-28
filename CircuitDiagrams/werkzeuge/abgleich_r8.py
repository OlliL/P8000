"""8-Bit-Rechner: Bauteilnamen Stromlaufplan (Bl. 1-4) gegen Stueckliste gegen Leiterplatte; IC auch Platz-Nummer. -> Ausgabe auf Bildschirm"""
import re, importlib, collections, json, sys
import lp_daten8 as D
N = re.compile(r'^\d{0,3}(?:VD|VT|[DRCUNL])\d{1,2}$'); norm = lambda t: t.replace('^', '').replace('Ø', '0').strip()
S = collections.defaultdict(list)
for b in range(1, 5):
    p = importlib.import_module(f'blatt_R8_0{b}').zeichne()
    for e in p.el:
        if e['t'] != 't' or e['e'] != 'Plan': continue
        for t in re.split(r'[,;\s]+', norm(e['s'])):
            if N.match(t): S[t].append((b, round(e['dreh'][0] if e.get('dreh') else e['x0']), round(e['dreh'][1] if e.get('dreh') else e['y'])))
json.dump(S, open('_arbeit/r8_namen.json', 'w'))
L = {}
for z in (D.IC+'\n'+D.ICQ).split('\n'): a, b = z.split('|')[0].split(); L[b] = a
L |= {'D17': '47', '1D36': '56', '2D36': '57'}
for q in D.REG.split(';'): a = q.split('|'); L[a[0].split()[0]] = a[2].split()[0]
for q in (D.C5+'\n'+D.C5S).replace('\n', ';').split(';'): L[q.split()[0]+'C5'] = ''
for q in (D.SENK+';'+D.WAAG).replace('\n', ';').split(';')+D.ELKO.split(';'): L[q.split()[0]] = ''
for t in 'C1 C2 C15 C16 L1 R21 1N1 2N1 1N2 2N2 3N2 1VD1 2VD1 3VD1 4VD1 5VD1 6VD1 7VD1 1VT1 2VT1 1VT2 2VT2'.split(): L[t] = ''
import stl_zeichnen8 as Z8, io, contextlib
with contextlib.redirect_stdout(io.StringIO()): T = Z8.pruefe() or {}
print('Stromlaufplan', len(S), 'Leiterplatte', len(L), 'Stueckliste', len(T))
k = lambda t: (re.sub(r'^\d+', '', t), int(re.match(r'\d*', t)[0] or 0)); so = lambda m: sorted(m, key=k)
print('nur Plan, nicht Leiterplatte:', [(t, S[t]) for t in so(set(S)-set(L))]); print('nur Leiterplatte, nicht Plan:', so(set(L)-set(S)))
if T: print('Stueckliste, nicht Leiterplatte:', so(set(T)-set(L))); print('Leiterplatte, nicht Stueckliste:', so(set(L)-set(T)))
print('R/C/VD/VT mehrfach im Plan:', {t: S[t] for t in so(S) if len(S[t]) > 1 and not re.search(r'D\d+$', t) or len(S[t]) > 1 and 'VD' in t})

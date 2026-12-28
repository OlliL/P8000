"""Pinbelegung aus der KiCad-Symbolbibliothek (Flatpak, nur lesen). Aufruf: sym_pins.py 74LS20 74LS11 ..."""
import glob, re, sys, os
def lies(t):
    st = [[]]
    for q, a in re.findall(r'("(?:[^"\\]|\\.)*")|([()]|[^\s()"]+)', t):
        if q: st[-1].append(q[1:-1])
        elif a == '(': st.append([])
        elif a == ')': x = st.pop(); st[-1].append(x)
        else: st[-1].append(a)
    return st[0][0]
D = glob.glob('/var/lib/flatpak/runtime/org.kicad.KiCad.Library.Symbols/x86_64/stable/*/files/symbols')[0]
for w in sys.argv[1:]:
    for f in glob.glob(D+'/*.kicad_sym')+glob.glob(os.path.expanduser('~/git/S8000/CircuitDiagrams/S8000.kicad_sym')):
        t = open(f).read(); m = re.search(r'^\t\(symbol "'+re.escape(w)+r'"\n.*?^\t\)', t, re.M | re.S)
        if not m: continue
        s = m[0]; e = re.search(r'\(extends "([^"]+)"', s)
        if e: s = re.search(r'^\t\(symbol "'+re.escape(e[1])+r'"\n.*?^\t\)', t, re.M | re.S)[0]
        print('==', w, '('+f.split('/')[-1]+')', 'Datenblatt:', *re.findall(r'"Datasheet" "([^"]*)"', m[0]))
        for q in lies(s)[1:]:
            if isinstance(q, list) and q[0] == 'symbol':
                p = [(int(re.sub(r'\D', '', next(z[1] for z in x if z[0] == 'number')) or 0), next(z[1] for z in x if z[0] == 'name'), x[1]) for x in q if isinstance(x, list) and x[0] == 'pin']
                if p and not q[1].endswith('_2'): print('  ', q[1], [(a, b, c[:3]) for a, b, c in sorted(p)])

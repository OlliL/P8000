"""Vorlagen -> <Baugruppe>/original/*.png, lesbar gedreht. originale_bauen.py ZIELORDNER [k/n [Namensteil]] (Teil k von n)
1-Bit-Scans verlustfrei, Fotos und Stuecklisten in 16 Graustufen mit weissem Grund (scan_grau.py). Rohscans der Stuecklisten: P8000_SCANS."""
import os, sys, json, numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
import scan_grau, liste_saeubern, plan_basis
HIER = os.path.dirname(os.path.abspath(__file__)); SCANS = os.environ.get('P8000_SCANS', 'scans'); W = 'Winchester-Disk-Controller/Index_1'
STL = {'16-Bit-Rechner/Index_1': range(217, 224), '8-Bit-Rechner': range(236, 244), 'Dynamischer-RAM/Index_1': range(228, 231), 'Stromversorgung-Leistungsteil': range(271, 275), 'Stromversorgung-Steuerteil/P8000': range(264, 269), W: range(254, 260)}
FLECKIG = {230: ('Dynamischer-RAM/Index_1/DRAM_Index_1_Stueckliste.pdf', 3), 243: ('8-Bit-Rechner/8-Bit_Stueckliste.pdf', 8), 258: (W+'/WDC_Index_1_Stueckliste.pdf', 5), 259: (W+'/WDC_Index_1_Stueckliste.pdf', 6),
           268: ('Stromversorgung-Steuerteil/P8000/Steuerteil_P8000_Stueckliste.pdf', 5), 274: ('Stromversorgung-Leistungsteil/Leistungsteil_Stueckliste.pdf', 4)}   # Druckerlisten auf koernigem Papier: unsere Zeichnung sagt, wo Schrift steht (liste_saeubern.py)
def liste():
    o = json.load(open(f'{HIER}/originale.json')); L = [(f'{HIER}/{k}', v, 0) for k, v in o.items()]
    L += [(f'{SCANS}/P8000_0{n}.tiff', f'{d}/original/Stueckliste_{i:02}.png', 90) for d, r in STL.items() for i, n in enumerate(r, 1)]
    return sorted(L+[(f'{SCANS}/P8000_0261.tiff', f'{W}/original/Stueckliste_vollstaendig_01.png', 90), (f'{SCANS}/P8000_0248.tiff', f'{W}/original/Stromlaufplan_05.png', 0)], key=lambda x: x[1])
def bau(x):
    ein, z, dreh = x; aus = f'{sys.argv[1]}/{z}'; os.makedirs(os.path.dirname(aus), exist_ok=True); i = Image.open(ein)
    if i.mode != '1':
        f = [q for n, q in FLECKIG.items() if f'P8000_0{n}.' in ein]; scan_grau.wandle(ein, aus, dreh, rand='P8000_02' in ein, foto=ein.endswith('.jpg'), fleckig=bool(f))
        if f: liste_saeubern.datei(f'{plan_basis.ZIEL}/{f[0][0]}', f[0][1], aus, aus)
        return z, i.size, 'grau'
    b = i.transpose(Image.ROTATE_90) if i.height > i.width else i   # hochkant gescannt: Schriftfeld steht links unten
    d = round(float(i.info.get('dpi', (200, 200))[0])); b.save(aus, optimize=True, dpi=(d, d)); c = Image.open(aus)
    assert c.mode == '1' and (np.array(c.transpose(Image.ROTATE_270) if b is not i else c) == np.array(i)).all(), z
    return z, i.size, '1 Bit, gleich'
if __name__ == '__main__':
    k, n = map(int, (sys.argv[2] if len(sys.argv) > 2 else '1/1').split('/'))
    with ProcessPoolExecutor(2) as e: R = list(e.map(bau, [x for x in liste() if sys.argv[3:4] == [] or sys.argv[3] in x[1]][k-1::n]))
    print(len(R), {a: sum(r[2] == a for r in R) for a in ('grau', '1 Bit, gleich')})

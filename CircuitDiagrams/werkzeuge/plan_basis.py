"""Gemeinsame Pfade und Passpunkte. Alle Koordinaten der Neuzeichnung sind Millimeter ab Blattecke oben links."""
import os
ROOT = os.path.dirname(os.path.abspath(__file__))
_eltern = os.path.dirname(ROOT)   # Skripte liegen im Repo unter CircuitDiagrams/werkzeuge oder ausserhalb (dann P8000_ZIEL)
ZIEL = os.environ.get('P8000_ZIEL') or (_eltern if os.path.basename(_eltern) == 'CircuitDiagrams' else os.path.expanduser('~/git/P8000/CircuitDiagrams'))
ARBEIT = os.environ.get('P8000_ARBEIT', os.path.join(ROOT, '_arbeit'))  # Zwischenbilder, jederzeit neu erzeugbar
os.makedirs(ARBEIT, exist_ok=True)
K = 10  # Pixel pro mm im entzerrten Bild

# je Blatt: Scan, Blattgroesse (mm), Passpunkte ((mm x, mm y), (Scan-Pixel x, y))
BLAETTER = {
 'I4_09': dict(scan='16-Bit-Rechner/Index_4/Stromlaufplan_Index_4_09.tif', format=(420, 297), punkte=[
  ((15,5),(63,45)),((65,5),(438,46)),((115,5),(817,48)),((165,5),(1192,48)),((215,5),(1571,48)),
  ((265,5),(1947,51)),((315,5),(2324,54)),((365,5),(2700,57)),((415,5),(3079,56)),
  ((15,55),(63,421)),((15,105),(63,803)),((15,155),(63,1185)),((15,205),(63,1564)),((15,292),(63,2223)),
  ((415,55),(3079,429)),((415,105),(3075,811)),((415,205),(3055,1573)),((215,292),(1551,2230))]),
}
for _n in ('06', '07', '10', '12', '13'):
    BLAETTER['I4_'+_n] = dict(scan=f'16-Bit-Rechner/Index_4/Stromlaufplan_Index_4_{_n}.tif', format=(420, 297), punkte=[])
import json   # selbst gefundene Passpunkte (plan_passpunkte_auto.py)
if os.path.exists(os.path.join(ROOT, 'passpunkte.json')):
    for _n, _p in json.load(open(os.path.join(ROOT, 'passpunkte.json'))).items():
        if _n in BLAETTER: BLAETTER[_n]["punkte"] = _p
A2 = {'I4_01': '01.tif', 'I4_02a': '02_1988_07_01.tif', 'I4_02b': '02_1989_03_22.jpg', 'I4_03': '03.tif', 'I4_04a': '04_1988_07_01.tif', 'I4_04b': '04_1989_03_22.jpg', 'I4_05': '05.tif', 'I4_08': '08.tif',
      'I4_11a': '11_1988_07_01.tif', 'I4_11b': '11_1989_07_19.jpg', 'I4_14': '14.tif'}   # a = Stand 1988, b = Stand 1989
_j = json.load(open(os.path.join(ROOT, 'passpunkte.json')))
for _n, _f in A2.items(): BLAETTER[_n] = dict(scan=f'16-Bit-Rechner/Index_4/Stromlaufplan_Index_4_{_f}', format=(594, 420), punkte=_j.get(_n, []))
for _n in range(5, 15): BLAETTER[f'I1_{_n:02}'] = dict(scan=f'16-Bit-Rechner/Index_1/Stromlaufplan_Index_1_{_n:02}.tif', format=(594, 420) if _n in (5, 8, 11, 14) else (420, 297), punkte=[])   # plan_ausrichten.py
for _n in ('01', '02'): BLAETTER['GLE_'+_n] = dict(scan=f'16-Bit-Rechner/GLE/Stromlaufplan_GLE_{_n}.jpg', format=(594, 420), punkte=[])   # plan_ausrichten.py GLE_01 I4_01 / GLE_02 I4_02a
for _n, _f in (('R8_01', 'Stromlaufplan_01'), ('R8_02', 'Stromlaufplan_02'), ('R8_03', 'Stromlaufplan_03'), ('R8_04', 'Stromlaufplan_04'), ('LP8_01', 'Leiterplatte')):   # 8-Bit-Rechner; Scans liegen gedreht, aufrechte Kopie macht r8_drehen.py
    BLAETTER[_n] = dict(scan=f'_arbeit/r8/{_f}_klein.png', format=(594, 420), punkte=_j.get(_n, []))
# uebrige Baugruppen: Name -> (Scan, Blattgroesse, Drehung gegen den Uhrzeiger); aufrechte Kopie macht nb_drehen.py
_w = 'Winchester-Disk-Controller/Index_1/'; _a2, _a3 = (594, 420), (420, 297)
NB = {'DR_01': ('Dynamischer-RAM/Stromlaufplan.tiff', _a2, 90), 'LPDR_01': ('Dynamischer-RAM/Leiterplatte.tiff', _a3, 90), 'LPD3_01': ('Dynamischer-RAM/Leiterplatte_Dynamischer_RAM.jpg', _a3, 0),
 'LT_01': ('Stromversorgung-Leistungsteil/Stromlaufplan.tiff', _a3, 90), 'LPLT_01': ('Stromversorgung-Leistungsteil/Leiterplatte.tiff', _a3, 90),
 'ST_01': ('Stromversorgung-Steuerteil/P8000/Stromlaufplan.tiff', _a3, 90), 'LPST_01': ('Stromversorgung-Steuerteil/P8000/Leiterplatte.tiff', _a3, 90),
 'SC_01': ('Stromversorgung-Steuerteil/P8000-Compact/Stromlaufplan_Steuerteil.jpg', _a2, 0), 'LPSC_01': ('Stromversorgung-Steuerteil/P8000-Compact/Leiterplatte_Steuerteil.jpg', _a3, 0),
 'UH_01': ('Uhr/Stromlaufplan_Uhr.jpg', _a3, 0), 'LPUH_01': ('Uhr/Leiterplatte_Uhr.jpg', _a3, 0), 'LPWD_01': ('WDOS/Leiterplatte_WDOS.jpg', _a3, 0),
 'AZ_01': ('Anzeige/Stromlaufplan_Anzeige.jpg', _a3, 0),
 'LPW1_01': (_w+'Leiterplatte.tiff', _a2, 90), 'LPW1_02': (_w+'Leiterplatte_vollstaendig.tiff', _a2, 90), 'W1_05': (_w+'Stromlaufplan_05.jpeg', (210, 297), 0)}
for _n in (1, 2, 4, 7, 8, 9): NB[f'W1_{_n:02}'] = (_w+f'Stromlaufplan_{_n:02}.tiff', _a3, 90); NB[f'W3_{_n:02}'] = (f'Winchester-Disk-Controller/Index_3/Stromlaufplan_WDC_Index_3_Seite_{_n:02}.jpg', _a3, 0)
for _n in (3, 6): NB[f'W1_{_n:02}'] = (_w+f'Stromlaufplan_{_n:02}.tiff', _a2, 90)
for _n, _q in NB.items(): BLAETTER[_n] = dict(scan=f'_arbeit/nb/{_n}_klein.png', format=_q[1], punkte=_j.get(_n, []))
# feste Punkte fuer r8_entzerren.py bei A3-Blaettern: (mm, Pixel in _arbeit/nb/<Name>.png); Massstab ist der des Scanners (200 dpi)
ANKER = {'W1_05': [((70.3, 248), (549, 1944))], 'W1_01': [((230.4, 227.7), (1756, 1858))], 'W1_02': [((230.4, 227.7), (1815, 1881))], 'W1_04': [((230.4, 227.7), (1820, 1888))], 'W1_07': [((230.4, 227.7), (1806, 1886))], 'W1_08': [((230.4, 227.7), (1838, 1890))], 'W1_09': [((231.2, 240.0), (1819, 1984))], 'ST_01': [((230.6, 227.6), (1799, 1917))], 'LPLT_01': [((416.2, 291.3), (3264, 2412))], 'LPST_01': [((416.2, 291.3), (3264, 2412))], 'LT_01': [((230.6, 227.6), (1822, 1874))], 'LPDR_01': [((230.4, 227.7), (1792, 1893))]}
# Scans: neben den Skripten (urspruengliche Namen) oder im Repo unter <Baugruppe>/original (originale.json)
_o = json.load(open(os.path.join(ROOT, 'originale.json')))
def quelle(f): return f if f.startswith('_arbeit') or os.path.exists(os.path.join(ROOT, f)) or f not in _o else os.path.join(ZIEL, _o[f])
for _b in BLAETTER.values(): _b['scan'] = quelle(_b['scan'])
NB = {_n: (quelle(_q[0]), _q[1], 0 if '/original/' in quelle(_q[0]) else _q[2]) for _n, _q in NB.items()}   # die PNG im Repo liegen schon lesbar gedreht

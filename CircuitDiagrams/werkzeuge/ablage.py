"""Ablage je Baugruppe: <Ordner>/svg/<Name>.svg, dazu ein PDF je Unterlage im Ordner selbst (alle Blaetter, Lesezeichen, gemeinsame Ebenen).
Einzelblatt-PDFs sind Zwischenstand in _arbeit/pdf. Aufruf: ablage.py [Ordner ...] fuegt die Gesamt-PDFs neu zusammen (ohne Angabe: alle)."""
import os, re, sys, glob, pymupdf
from plan_basis import ZIEL, ARBEIT
KENNUNG = {'16-Bit-Rechner/GLE': '16-Bit_GLE', '16-Bit-Rechner/Index_1': '16-Bit_Index_1', '16-Bit-Rechner/Index_4': '16-Bit_Index_4', '8-Bit-Rechner': '8-Bit', 'Dynamischer-RAM/Index_1': 'DRAM_Index_1', 'Dynamischer-RAM/Index_3': 'DRAM_Index_3',
 'Stromversorgung-Leistungsteil': 'Leistungsteil', 'Stromversorgung-Steuerteil/P8000': 'Steuerteil_P8000', 'Stromversorgung-Steuerteil/P8000-Compact': 'Steuerteil_P8000-Compact', 'Uhr': 'Uhr', 'Anzeige/P8000-Compact': 'Anzeige_P8000-Compact', 'WDOS': 'WDOS',
 'Winchester-Disk-Controller/Index_1': 'WDC_Index_1', 'Winchester-Disk-Controller/Index_3': 'WDC_Index_3'}
TEIL = re.compile(r'^(.*?)(_vollstaendig)?(?:_(\d\d)(?:_(\d{4})_(\d\d)_(\d\d))?)?$')
def svg(ziel): f = f'{ZIEL}/{ziel}'; os.makedirs(os.path.dirname(f), exist_ok=True); return f      # ohne Endung
def einzel(ziel): f = f'{ARBEIT}/pdf/{ziel.replace("/svg/", "/")}.pdf'; os.makedirs(os.path.dirname(f), exist_ok=True); return f
def art(ziel): return TEIL.match(os.path.basename(ziel)[:-4] if ziel.endswith(('.svg', '.pdf')) else os.path.basename(ziel))[1]
def gesamt(ordner, a): return f'{ZIEL}/{ordner}/{KENNUNG[ordner]}_{a}.pdf'
def zusammen(ordner, a):
    """Einzelblaetter -> Gesamt-PDF; insert_pdf verliert das Ebenenverzeichnis, deshalb neu anlegen und gleiche Namen zusammenlegen"""
    Q = sorted((f for f in glob.glob(glob.escape(f'{ARBEIT}/pdf/{ordner}')+'/*.pdf') if art(f) == a), key=lambda f: ('_vollst' in f, f)); erg = pymupdf.open(); toc = []; n = 0; titel = None
    for f in Q:
        s = pymupdf.open(f); _, voll, nr, *stand = TEIL.match(os.path.basename(f)[:-4]).groups(); t = s.metadata['title']; titel = titel or t
        for i in range(len(s)):
            z = f'Blatt {int(nr) if nr else i+1}' if not voll else 'vollständig'+(f', Blatt {i+1}' if len(s) > 1 else ''); n += 1
            toc.append([1, z+(f' (Stand {stand[2]}.{stand[1]}.{stand[0]})' if stand[0] else '')+(' – Rekonstruktion' if 'Rekonstruktion' in t else ''), n])
        erg.insert_pdf(s)
    soll = sum(len(glob.glob(glob.escape(f'{ZIEL}/{ordner}/svg')+f'/{a}{m}.svg')) for m in ('_[0-9][0-9]*', '_vollstaendig_*'))
    if n != soll: print(f'{ordner} {a}: nur {n} von {soll} Einzelblaettern in {ARBEIT}/pdf - Gesamt-PDF nicht neu geschrieben (zuerst alle Blaetter bauen: bau_alle.sh)'); return None
    alt = {}
    for x in range(1, erg.xref_length()):
        if erg.xref_get_key(x, 'Type') == ('name', '/OCG'): alt[x] = erg.xref_get_key(x, 'Name')[1]
    neu = {k: erg.add_ocg(k, on=True) for k in dict.fromkeys(alt.values())}; ende = max(alt)
    for x in range(1, min(neu.values())):
        if x in alt: continue
        o = erg.xref_object(x, compressed=True); p = re.sub(r'\b(\d+) 0 R\b', lambda m: f'{neu[alt[int(m[1])]]} 0 R' if int(m[1]) in alt else m[0], o)
        if p != o: erg.update_object(x, p)
    if n > 1: erg.set_toc(toc)
    if len(Q) > 1: titel = re.sub(r',? (Bl|Blatt)\.? .*$|, Bestückungsseite.*$', '', titel)
    erg.set_metadata(dict(title=titel, subject='Neuzeichnung nach Scan' if 'Rekonstruktion' not in titel else 'Rekonstruktion')); z = gesamt(ordner, a); erg.save(z, garbage=4, deflate=True, use_objstms=1); return z
if __name__ == '__main__':
    for o in sys.argv[1:] or KENNUNG:
        for a in sorted({art(f) for f in glob.glob(glob.escape(f'{ZIEL}/{o}/svg')+'/*.svg')}):
            z = zusammen(o, a)
            if z: d = pymupdf.open(z); print(f'{os.path.relpath(z, ZIEL):78} {len(d):3} Bl. {os.path.getsize(z)/1e3:6.0f} kB ', d.metadata['title'], '|', [c['name'] for c in d.get_ocgs().values()])

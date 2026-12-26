#!/usr/bin/env python3
"""Vergleicht ein neues PDF mit dem alten: Zeichen, ihre Lage und Unterstreichungen je Seite.

Aufruf: check.py <neu.pdf> <alt.pdf | altes books-Verzeichnis>      Umschlagseiten und Zeichnungen: nur Hinweis, bitte ansehen.
"""
import sys
import tomllib
from pathlib import Path

import pdftrace


def main(new, old):
    cfg = tomllib.loads((Path(new).parent / 'book.toml').read_text(encoding='utf-8'))
    if Path(old).is_dir():
        old = Path(old) / cfg.get('alt', new)
    a, b = pdftrace.read(new, cfg), pdftrace.read(old, cfg)
    fehler = zeichen = 0
    if len(a) != len(b):
        print(f'Seitenzahl: neu {len(a)}, alt {len(b)}')
        fehler += 1
    decke = {n for k, n in (('vorne', 1), ('hinten', len(b))) if k in cfg.get('umschlag', {})}
    if not b[-1].rows:
        decke.add(len(b))
    grafik = []
    for p in a:      # Hinweis auf die Abschrift gibt es im alten PDF nicht
        p.texts = [t for t in p.texts if 'CourierPrime-Italic' not in t[0]]
    for n, (p, q) in enumerate(zip(a, b), 1):
        if n in decke:
            continue
        zeichen += sum(len(r) for r in q.rows.values())
        for z in sorted(p.rows.keys() | q.rows.keys()):
            if p.rows.get(z) != q.rows.get(z):
                print(f'Seite {n}, Zeile {z}\n  neu {p.line(z)!r}\n  alt {q.line(z)!r}')
                fehler += 1
        if p.underline != q.underline:
            print(f'Seite {n}: Unterstreichungen verschieden')
            fehler += 1
        if q.paths or q.texts or q.images or p.paths or p.texts:
            grafik.append(n)
            if (len(p.paths), len(p.texts)) != (len(q.paths), len(q.texts)):
                print(f'Seite {n}: Grafik verschieden, neu {len(p.paths)}/{len(p.texts)}, alt {len(q.paths)}/{len(q.texts)} Pfade/Texte')
                fehler += 1
    innen = [p for n, p in enumerate(a, 1) if n not in decke]
    print(f'{new}: {len(a)} Seiten, {zeichen} Zeichen verglichen, {fehler} Abweichungen, '
          f'groesster Rasterfehler {max(p.offgrid for p in innen):.2f} pt')
    print(f'  bitte ansehen: Umschlag{", Zeichnungen auf Seite " + ", ".join(map(str, grafik)) if grafik else ""}')
    return bool(fehler)


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    sys.exit(main(*sys.argv[1:]))

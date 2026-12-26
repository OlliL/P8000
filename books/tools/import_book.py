#!/usr/bin/env python3
"""Uebernimmt ein Buch aus dem alten CVS-Bestand (TXT + PDF) in das neue Format.

Aufruf: import_book.py <alt.txt> <alt.pdf> <Buchverzeichnis> <Titel> <Ausgabe> <Version> [<vorgabe.toml>]

Die Vorgabe ([umschlag], [satz], [[schrift]] ...) wird unveraendert an book.toml angehaengt.
Der Wortlaut kommt aus dem TXT, Seitenumbruch und Zeilenlage aus dem PDF. Unterstreichungen landen in
book.toml, Zeichnungen als SVG in img/. Jede Abweichung zwischen TXT und PDF wird gemeldet.
"""
import re
import sys
import tomllib
from pathlib import Path
from xml.sax.saxutils import escape

import pdftrace
from pdftrace import ZEILEN, ranges

VORAUS = 40     # so viele nichtleere Zeilen weit wird im TXT nach einer Zeile des PDF gesucht


def norm(s):
    return re.sub(r'\s+', '', s)


def trim(lines):
    while lines and not lines[-1].strip():
        lines.pop()
    return [l.rstrip() for l in lines]


def svg(page, path):
    """Schreibt Pfade und Beschriftung einer Seite als zugeschnittenes SVG; Rueckgabe: Lage in mm."""
    pts = [p for _, _, segs in page.paths for _, ps in segs for p in ps] + [t[2] for t in page.texts]
    pts += [(x + .6 * t[1][0] * len(t[3]), y) for t in page.texts for x, y in [t[2]]]
    x0, y0 = (int(min(p[i] for p in pts)) - 3 for i in (0, 1))
    w, h = (int(max(p[i] for p in pts)) + 4 - o for i, o in ((0, x0), (1, y0)))
    f = lambda v: f'{v:.2f}'.rstrip('0').rstrip('.')
    rgb = lambda s: '#' + ''.join(f'{round(float(v) * 255):02x}' for v in ((s.split() * 3)[:3]))
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}pt" height="{h}pt" viewBox="0 0 {w} {h}">']
    for kind, attrs, segs in page.paths:
        d = ' '.join({'moveto': 'M', 'lineto': 'L', 'curveto': 'C', 'closepath': 'Z'}[c] +
                     ' '.join(f'{f(x - x0)},{f(y - y0)}' for x, y in ps) for c, ps in segs)
        col = rgb(pdftrace._attr(attrs, 'color', '0'))
        if kind == 'fill_path':
            style = f'fill="{col}" fill-rule="evenodd"'
        else:
            join = ['miter', 'round', 'bevel'][int(pdftrace._attr(attrs, 'linejoin', '0'))]
            lw = max(float(pdftrace._attr(attrs, 'linewidth')), .25)     # 0 = Haarlinie
            style = f'fill="none" stroke="{col}" stroke-width="{f(lw)}" stroke-linejoin="{join}"'
        out.append(f'<path {style} d="{d}"/>')
    for font, m, (x, y), text, color in page.texts:
        size = (m[0] ** 2 + m[1] ** 2) ** .5
        a, b, c, d = (v / size for v in m)
        if 'Italic' in font or 'Oblique' in font:       # schraeg gestellt aus dem normalen Schnitt
            c, d = c + .2126 * a, d + .2126 * b
        mat = ' '.join(f(v) for v in (a, -b, -c, d, x - x0, y - y0))
        fam = 'Courier Prime' if pdftrace._mono(font) else 'Liberation Sans'
        bold = ' font-weight="bold"' if 'Bold' in font else ''
        out.append(f'<text transform="matrix({mat})" font-family="{fam}"{bold} font-size="{f(size)}" '
                   f'fill="{rgb(color)}">{escape(text.strip())}</text>')
    path.parent.mkdir(exist_ok=True)
    path.write_text('\n'.join(out + ['</svg>', '']), encoding='utf-8')
    return round(x0 / 72 * 25.4, 2), round(y0 / 72 * 25.4, 2)


def main(txt, pdf, out, titel, ausgabe, version, vorgabe=None):
    vorgabe = Path(vorgabe).read_text(encoding='utf-8') if vorgabe else ''
    cfg = tomllib.loads(vorgabe)
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    src = [l.expandtabs(8) for l in Path(txt).read_bytes().decode('latin-1').split('\n')]
    markiert = sum(len(norm(m)) for m in re.findall('<u>(.*?)</u>', '\n'.join(src), re.S))
    src = [re.sub('</?u>', '', l) for l in src]
    voll = [(i, norm(l)) for i, l in enumerate(src) if l.strip()]     # nichtleere Zeilen
    pages = pdftrace.read(pdf, cfg)
    melden = lambda *a: print(' ', *a)

    # Umschlagseiten: vorn alles vor der ersten Zeile von Seite 2; hinten, was uebrig bleibt
    hinten = not pages[-1].rows
    ab = 2 if 'vorne' in cfg.get('umschlag', {}) or not vorgabe else 1       # erste Innenseite
    innen = pages[ab - 1:-1] if hinten else pages[ab - 1:]
    seite = next(p for p in innen if p.rows)
    first = norm(seite.line(min(seite.rows)))
    pos = next(k for k, (_, t) in enumerate(voll) if t == first)
    result = [trim(src[:voll[pos][0]])] if ab == 2 else []
    for n, p in enumerate(innen, ab):
        if p.konflikte or p.offgrid > 2:
            melden(f'Seite {n}: Raster bis {p.offgrid:.1f} pt verfehlt, {p.konflikte} Zeichen uebereinander')
        lines = [''] * ZEILEN
        for row in sorted(p.rows):
            want = p.line(row)
            hit = next((k for k in range(pos, min(pos + VORAUS, len(voll))) if voll[k][1] == norm(want)), None)
            if hit is None:
                melden(f'Seite {n}, Zeile {row}: nur im PDF: {want.strip()!r}')
                lines[row - 1] = want
                continue
            for i, _ in voll[pos:hit]:
                melden(f'Seite {n}: nur im TXT: {src[i].strip()!r}')
            alt = src[voll[hit][0]].rstrip()
            if alt != want:
                melden(f'Seite {n}, Zeile {row}: andere Abstaende, PDF uebernommen\n     TXT {alt!r}\n     PDF {want!r}')
            lines[row - 1] = want
            pos = hit + 1
        result.append(trim(lines))
    rest = src[voll[pos][0]:] if pos < len(voll) else []
    if hinten:
        result.append(trim(rest))
    elif any(l.strip() for l in rest):
        melden('Rest des TXT nicht im PDF:', [l for l in rest if l.strip()][:5])
    for n, lines in enumerate(result, 1):
        if len(lines) > ZEILEN:
            sys.exit(f'Seite {n} hat {len(lines)} Zeilen')
    (out / 'book.txt').write_text('\f'.join('\n'.join(l) + '\n' for l in result), encoding='utf-8')

    toml = [f'titel   = "{titel}"', f'ausgabe = "{ausgabe}"', f'version = "{version}"',
            'autor   = "VEB Elektro-Apparate-Werke Berlin-Treptow"', f'pdf     = "{out.resolve().parent.name}.pdf"']
    toml += ['', vorgabe.strip()] if vorgabe else []
    under = [(n, p.underline) for n, p in enumerate(innen, ab) if p.underline]
    if under:
        toml += ['', '# Seite = "Zeile:Spalten ..."', '[unterstrichen]']
        toml += [f'{n} = "' + ' '.join(f'{z}:{ranges(u[z])}' for z in sorted(u)) + '"' for n, u in under]
    if markiert:
        gezogen = sum(len(norm(''.join(p.rows.get(z, {}).get(c, '') for c in s))) for p in innen for z, s in p.underline.items())
        melden(f'<u> im TXT: {markiert} Zeichen, im PDF unterstrichen: {gezogen}')
    for n, p in enumerate(innen, ab):
        if p.paths or p.texts:
            x, y = svg(p, out / 'img' / f'seite{n:03}.svg')
            toml += ['', '[[bild]]', f'seite = {n}', f'datei = "img/seite{n:03}.svg"', f'x = {x}      # mm von links', f'y = {y}      # mm von oben']
        if p.images:
            melden(f'Seite {n}: {p.images} Pixelbild(er) nicht uebernommen')
    (out / 'book.toml').write_text('\n'.join(toml) + '\n', encoding='utf-8')
    print(f'{out}: {len(result)} Seiten, {len(under)} mit Unterstreichungen')


if __name__ == '__main__':
    if len(sys.argv) not in (7, 8):
        sys.exit(__doc__)
    main(*sys.argv[1:])

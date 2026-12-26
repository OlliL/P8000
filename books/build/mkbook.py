#!/usr/bin/env python3
"""Setzt ein Buch aus book.txt + book.toml (+ SVG/PNG-Bildern) als PDF.

Aufruf: mkbook <Buchverzeichnis> [<Ausgabe.pdf>]      Format: siehe books/build/README.md
"""
import os
import re
import sys
import tomllib
from dataclasses import dataclass, replace
from pathlib import Path

from reportlab.graphics import renderPDF, shapes
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from svglib import svglib

X0, Y0 = 0.1, 7.25      # Grundlinie von Zeile 1, Spalte 1 (Punkt, von links oben)
DX, DY = 6.0, 9.05      # Spaltenbreite und Zeilenabstand
ZEILEN = 65             # Zeilen pro Seite
BREITE, HOEHE = 419.5, 595.0


@dataclass(frozen=True)
class Satz:
    """Schriftgrad und Raster in Punkt; Abweichungen stehen in book.toml unter [satz] und [[schrift]]."""
    grad: float = 10
    x: float = X0
    y: float = Y0
    spalte: float = DX
    zeile: float = DY
    fett: bool = False


def satz_aus(cfg):
    """Liefert den Satz des Buches und die Ausnahmen {Seite: {Zeile: Satz}}."""
    satz, stile = Satz(**cfg.get('satz', {})), {}
    for s in cfg.get('schrift', []):
        neu = {k: v for k, v in s.items() if k not in ('seite', 'zeilen')}
        neu.setdefault('spalte', neu.get('grad', satz.grad) * .6)
        a, _, b = str(s['zeilen']).partition('-')
        for z in range(int(a), int(b or a) + 1):
            stile.setdefault(s['seite'], {})[z] = replace(satz, **neu)
    return satz, stile


BUILD = Path(__file__).resolve().parent
FONTS = [('Courier Prime', 'courier-prime/CourierPrime-Regular.ttf', 'normal', 'normal'),
         ('Courier Prime', 'courier-prime/CourierPrime-Italic.ttf', 'normal', 'italic'),
         ('Liberation Sans', 'liberation/LiberationSans-Regular.ttf', 'normal', 'normal'),
         ('Liberation Sans', 'liberation/LiberationSans-Bold.ttf', 'bold', 'normal')]
TEXT = 'CourierPrime-Regular'


shapes.STATE_DEFAULTS['fontName'] = TEXT      # sonst traegt reportlab Helvetica ein


class Fehler(Exception):
    pass


def load_fonts():
    for family, file, weight, style in FONTS:
        path = BUILD / 'fonts' / file
        pdfmetrics.registerFont(TTFont(path.stem, str(path)))
        svglib.register_font(family, str(path), weight, style, path.stem)


def read_pages(path, satz, stile, umschlag):
    """Seiten sind durch Formfeed getrennt; geprueft wird, ob sie ins Raster passen."""
    text = path.read_text(encoding='utf-8')
    pages = [p.removesuffix('\n').split('\n') for p in text.split('\f')]
    glyphs = pdfmetrics.getFont(TEXT).face.charToGlyph
    decke = {i for i, k in ((1, 'vorne'), (len(pages), 'hinten')) if k in umschlag}
    for n, lines in enumerate(pages, 1):
        if len(lines) > ZEILEN:
            raise Fehler(f'{path.name}: Seite {n} hat {len(lines)} Zeilen, erlaubt sind {ZEILEN}')
        for z, line in enumerate(lines, 1):
            if '\t' in line:
                raise Fehler(f'{path.name}: Tabulator auf Seite {n}, Zeile {z}')
            st = stile.get(n, {}).get(z, satz)
            if n not in decke and st.x + len(line.rstrip()) * st.spalte > BREITE:
                print(f'Warnung: Seite {n}, Zeile {z} laeuft rechts aus der Seite', file=sys.stderr)
            bad = {c for c in line if ord(c) not in glyphs}
            if bad:
                raise Fehler(f'{path.name}: Zeichen {bad} auf Seite {n}, Zeile {z} fehlt in der Schrift')
    return pages


def draw_svg(c, path, x, y, breite=None, werte=None):
    """Bild mit der linken oberen Ecke bei x/y (Punkt). {{name}} wird aus `werte` ersetzt."""
    src = path.read_text(encoding='utf-8')
    for k, v in (werte or {}).items():
        v = str(v).replace('&', '&amp;').replace('<', '&lt;')
        src = src.replace('{{%s}}' % k, v)
    if m := re.search(r'\{\{[^}]*\}\}', src):
        raise Fehler(f'{path.name}: kein Wert fuer {m[0]}')
    tmp = path.with_name(f'.{path.stem}.{os.getpid()}.tmp.svg')   # neben dem Original wegen relativer Bildpfade
    tmp.write_text(src, encoding='utf-8')
    try:
        d = svglib.svg2rlg(str(tmp))
    finally:
        tmp.unlink()
    if d is None:
        raise Fehler(f'{path} ist nicht lesbar')
    s = breite / d.width if breite else 1
    c.saveState()
    c.translate(x, HOEHE - y - d.height * s)
    c.scale(s, s)
    renderPDF.draw(d, c, 0, 0)
    c.restoreState()


def draw_image(c, path, x, y, breite):
    if path.suffix.lower() == '.svg':
        return draw_svg(c, path, x, y, breite)
    from reportlab.lib.utils import ImageReader
    w, h = ImageReader(str(path)).getSize()
    if not breite:
        raise Fehler(f'{path.name}: Pixelbilder brauchen eine breite')
    c.drawImage(str(path), x, HOEHE - y - breite * h / w, breite, breite * h / w, mask='auto')


def draw_text(c, lines, satz, stile):
    t, alt = c.beginText(), None
    for z, line in enumerate(lines):
        s = line.rstrip()
        st = stile.get(z + 1, satz)
        if st != alt and (s or alt is None):
            t.setFont(TEXT, st.grad)
            t.setCharSpace(st.spalte - pdfmetrics.stringWidth('m', TEXT, st.grad))
            if st.fett or alt and alt.fett:      # fett ohne eigenen Schnitt: Kontur nachgezogen
                t._code.append(f'{st.grad * .04:.2f} w')
                t.setTextRenderMode(2 if st.fett else 0)
            alt = st
        if s:
            col = len(s) - len(s.lstrip())
            t.setTextOrigin(st.x + col * st.spalte, HOEHE - st.y - z * st.zeile)
            t.textOut(s[col:])
    c.drawText(t)


def draw_underlines(c, spec, seite, lines, satz):
    c.setLineWidth(.4)
    for item in spec.split():
        m = re.fullmatch(r'(\d+):([\d,-]+)', item)
        if not m:
            raise Fehler(f'[unterstrichen] Seite {seite}: "{item}" nicht verstanden')
        z = int(m[1])
        line = lines[z - 1] if z <= len(lines) else ''
        for r in m[2].split(','):
            a, _, b = r.partition('-')
            a, b = int(a), int(b or a)
            if not line[a - 1:b].strip():
                print(f'Warnung: Seite {seite}, Zeile {z}, Spalte {r}: Unterstreichung ohne Text', file=sys.stderr)
            y = HOEHE - satz.y - (z - 1) * satz.zeile - .7
            c.line(satz.x + (a - 1) * satz.spalte, y, satz.x + b * satz.spalte, y)


def build(book, out=None):
    cfg = tomllib.loads((book / 'book.toml').read_text(encoding='utf-8'))
    out = out or book / cfg['pdf']
    satz, stile = satz_aus(cfg)
    umschlag = cfg.get('umschlag', {})
    pages = read_pages(book / 'book.txt', satz, stile, umschlag)
    under = {int(k): v for k, v in cfg.get('unterstrichen', {}).items()}
    bilder = {}
    for b in cfg.get('bild', []):
        bilder.setdefault(b['seite'], []).append(b)
    if bad := [n for n in [*under, *bilder] if not 1 <= n <= len(pages)]:
        raise Fehler(f'book.toml: Seiten {bad} gibt es nicht')
    cover = {n: umschlag[k] for k, n in (('vorne', 1), ('hinten', len(pages))) if k in umschlag}

    # Hinweis auf die Abschrift: unten auf der ersten leeren Innenseite oder auf `abschrift_seite`
    hinweis = cfg.get('abschrift', '').format(**{k: v for k, v in cfg.items() if isinstance(v, str)})
    leer = [n for n, l in enumerate(pages, 1) if n > 1 and n not in cover and n not in bilder and not ''.join(l).strip()]
    hinweis_seite = cfg.get('abschrift_seite', leer[0] if leer else None)
    if hinweis and not hinweis_seite:
        raise Fehler('keine leere Seite fuer den Abschrift-Hinweis, bitte abschrift_seite angeben')

    c = canvas.Canvas(str(out), pagesize=(BREITE, HOEHE), invariant=1, pageCompression=1,
                      initialFontName=TEXT)
    c.setTitle(cfg['titel'])
    c.setAuthor(cfg.get('autor', ''))
    c.setSubject(f"Ausgabe {cfg['ausgabe']}, Version {cfg['version']}")
    for n, lines in enumerate(pages, 1):
        if n in cover:
            werte = {k: v for k, v in cfg.items() if isinstance(v, str)} | umschlag
            draw_svg(c, BUILD / 'covers' / cover[n], 0, 0, werte=werte)
        else:
            draw_text(c, lines, satz, stile.get(n, {}))
            if n in under:
                draw_underlines(c, under[n], n, lines, satz)
        for b in bilder.get(n, []):
            draw_image(c, book / b['datei'], b['x'] * mm, b['y'] * mm,
                       b['breite'] * mm if 'breite' in b else None)
        if hinweis and n == hinweis_seite:
            c.setFont('CourierPrime-Italic', 8)
            c.drawString(X0 + 5 * DX, HOEHE - Y0 - 61 * DY, hinweis)
        c.showPage()
    c.save()
    print(f'{out}: {len(pages)} Seiten')


def main():
    if not 2 <= len(sys.argv) <= 3:
        sys.exit(__doc__)
    try:
        load_fonts()
        build(Path(sys.argv[1]), Path(sys.argv[2]) if len(sys.argv) > 2 else None)
    except Fehler as e:
        sys.exit(f'Fehler: {e}')


if __name__ == '__main__':
    main()

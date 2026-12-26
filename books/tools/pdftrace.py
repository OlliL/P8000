"""Liest Text, Unterstreichungen und Grafik einer PDF-Datei ueber `mutool trace`.

Gemeinsame Grundlage von import_book.py und check.py.
"""
import html
import re
import subprocess

X0, Y0 = 0.1, 7.25      # Grundlinie von Zeile 1, Spalte 1 (Punkt, von links oben)
DX, DY = 6.0, 9.05      # Spaltenbreite und Zeilenabstand
ZEILEN = 65             # Zeilen pro Seite

_ELEM = re.compile(r'<fill_text\b([^>]*)>(.*?)</fill_text>'
                   r'|<(fill_path|stroke_path)\b([^>]*)>(.*?)</\3>|<(fill_image)\b', re.S)


def _attr(s, name, default=None):
    m = re.search(r'\b%s="([^"]*)"' % name, s)
    return m[1] if m else default


def _nums(s):
    return [float(v) for v in re.split(r'[ ,]+', s.strip())]


def _apply(m, x, y):
    return m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]


class Page:
    def __init__(self):
        self.rows = {}        # Zeile (ab 1) -> {Spalte (ab 1): Zeichen}, Courier 10 pt
        self.underline = {}   # Zeile -> Menge der Spalten
        self.paths = []       # (Art, Attribute, [(Befehl, Punkte)])
        self.texts = []       # uebriger Text: (Schrift, Groesse, Matrix, Text, Farbe)
        self.images = 0
        self.offgrid = 0.0    # groesste Abweichung vom Raster in Punkt

    def line(self, row):
        r = self.rows.get(row, {})
        return ''.join(r.get(c, ' ') for c in range(1, max(r, default=0) + 1))


def _mono(font):
    return 'Courier' in font or 'LiberationMono' in font


def _text(page, attrs, body):
    m = _nums(_attr(attrs, 'transform'))
    color = _attr(attrs, 'color', '0')
    for sa, sb in re.findall(r'<span ([^>]*)>(.*?)</span>', body, re.S):
        font, trm = _attr(sa, 'font'), _nums(_attr(sa, 'trm'))
        glyphs = [(html.unescape(u), *_apply(m, float(x), float(y))) for u, x, y in
                  re.findall(r'<g unicode="([^"]*)"[^>]*? x="([^"]*)" y="([^"]*)"', sb)]
        if _mono(font) and trm[1] == trm[2] == 0 and abs(trm[0] - 10) < .2:
            for u, x, y in glyphs:
                if not u.strip():
                    continue
                c, r = round((x - X0) / DX), round((y - Y0) / DY)
                page.offgrid = max(page.offgrid, abs(x - X0 - c * DX), abs(y - Y0 - r * DY))
                page.rows.setdefault(r + 1, {})[c + 1] = u
        elif ''.join(g[0] for g in glyphs).strip():
            page.texts.append((font, trm, glyphs[0][1:], ''.join(g[0] for g in glyphs), color))


def _path(page, kind, attrs, body):
    m = _nums(_attr(attrs, 'transform'))
    segs = []
    for cmd, a in re.findall(r'<(moveto|lineto|curveto|closepath)([^>]*)/>', body):
        n = [float(v) for v in re.findall(r'\b[xy]\d?="([^"]*)"', a)]
        segs.append((cmd, [_apply(m, n[i], n[i + 1]) for i in range(0, len(n), 2)]))
    if kind == 'stroke_path' and [s[0] for s in segs] == ['moveto', 'lineto']:
        (x1, y1), (x2, y2) = segs[0][1][0], segs[1][1][0]
        a, b = (x1 - X0) / DX, (x2 - X0) / DX
        r = round((y1 - Y0 - 1) / DY)
        if (y1 == y2 and float(_attr(attrs, 'linewidth')) < 1 and b > a and .2 < y1 - Y0 - r * DY < 2
                and abs(a - round(a)) < .03 and abs(b - round(b)) < .03):
            page.underline.setdefault(r + 1, set()).update(range(round(a) + 1, round(b) + 1))
            return
    page.paths.append((kind, attrs, segs))


def read(pdf):
    out = subprocess.run(['mutool', 'draw', '-F', 'trace', str(pdf)], capture_output=True,
                         text=True, errors='replace', check=True).stdout
    pages = []
    for src in out.split('<page ')[1:]:
        p = Page()
        for m in _ELEM.finditer(src):
            if m[1] is not None:
                _text(p, m[1], m[2])
            elif m[3]:
                _path(p, m[3], m[4], m[5])
            else:
                p.images += 1
        pages.append(p)
    return pages


def ranges(cols):
    """{1,2,3,7} -> '1-3,7'"""
    out, cols = [], sorted(cols)
    for c in cols:
        if out and out[-1][1] == c - 1:
            out[-1][1] = c
        else:
            out.append([c, c])
    return ','.join(f'{a}-{b}' if a != b else str(a) for a, b in out)

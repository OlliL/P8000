"""Liest Text, Unterstreichungen und Grafik einer PDF-Datei ueber `mutool trace`.

Gemeinsame Grundlage von import_book.py und check.py.
"""
import html
import re
import subprocess
from dataclasses import dataclass, replace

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
    def __init__(self, satz=Satz(), stile=None):
        self.satz, self.stile = satz, stile or {}
        self.kandidaten = []  # Text im Schriftgrad des Buches; finish() verteilt ihn
        self.konflikte = 0    # Zeichen, die auf eine schon belegte Stelle fielen
        self.rows = {}        # Zeile (ab 1) -> {Spalte (ab 1): Zeichen}, Courier 10 pt
        self.underline = {}   # Zeile -> Menge der Spalten
        self.paths = []       # (Art, Attribute, [(Befehl, Punkte)])
        self.texts = []       # uebriger Text: (Schrift, Groesse, Matrix, Text, Farbe)
        self.images = 0
        self.offgrid = 0.0    # groesste Abweichung vom Raster in Punkt

    def finish(self):
        """Text neben dem Raster gehoert auf Seiten mit Zeichnung zur Zeichnung, sonst ins naechste Feld."""
        zeichnung = len(self.paths) > 10
        for text, glyphs in self.kandidaten:
            felder, ab = [], 0
            for u, x, y in glyphs:
                if not u.strip():
                    continue
                r = round((y - self.satz.y) / self.satz.zeile)
                st = self.stile.get(r + 1, self.satz)
                c = round((x - st.x) / st.spalte)
                ab = max(ab, abs(x - st.x - c * st.spalte), abs(y - st.y - r * st.zeile))
                felder.append((r + 1, c + 1, u))
            if zeichnung and ab > 1:
                self.texts.append(text)
                continue
            self.offgrid = max(self.offgrid, ab)
            for r, c, u in felder:
                self.konflikte += c in self.rows.setdefault(r, {})
                self.rows[r][c] = u
        for r in [r for r in self.rows if '<u>' in self.line(r)]:      # alte PDFs: Auszeichnung mitgedruckt
            neu, unter = '', False
            for teil in re.split('(</?u>)', self.line(r)):
                if teil in ('<u>', '</u>'):
                    unter = teil == '<u>'
                    continue
                if unter:
                    self.underline.setdefault(r, set()).update(range(len(neu) + 1, len(neu) + len(teil) + 1))
                neu += teil
            self.rows[r] = {c: u for c, u in enumerate(neu, 1) if u.strip()}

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
        if not ''.join(g[0] for g in glyphs).strip():
            continue
        x, y = next(g[1:] for g in glyphs if g[0].strip())
        if not (0 <= x < BREITE and 0 < y < HOEHE):     # neben der Seite, im Druck unsichtbar
            continue
        text = (font, trm, glyphs[0][1:], ''.join(g[0] for g in glyphs), color)
        st = page.stile.get(round((y - page.satz.y) / page.satz.zeile) + 1, page.satz)
        if _mono(font) and not re.search('Oblique|Italic', font) and trm[1] == trm[2] == 0 and abs(trm[0] - st.grad) < .2:
            page.kandidaten.append((text, glyphs))
        else:
            page.texts.append(text)


def _path(page, kind, attrs, body):
    m = _nums(_attr(attrs, 'transform'))
    segs = []
    for cmd, a in re.findall(r'<(moveto|lineto|curveto|closepath)([^>]*)/>', body):
        n = [float(v) for v in re.findall(r'\b[xy]\d?="([^"]*)"', a)]
        segs.append((cmd, [_apply(m, n[i], n[i + 1]) for i in range(0, len(n), 2)]))
    if kind == 'stroke_path' and [s[0] for s in segs] == ['moveto', 'lineto']:
        (x1, y1), (x2, y2) = segs[0][1][0], segs[1][1][0]
        s = page.satz
        a, b = (x1 - s.x) / s.spalte, (x2 - s.x) / s.spalte
        r = round((y1 - s.y - 1) / s.zeile)
        if (y1 == y2 and float(_attr(attrs, 'linewidth')) < 1 and b > a and .2 < y1 - s.y - r * s.zeile < 2
                and abs(a - round(a)) < .03 and abs(b - round(b)) < .03):
            page.underline.setdefault(r + 1, set()).update(range(round(a) + 1, round(b) + 1))
            return
    pts = [p for _, ps in segs for p in ps]
    if pts and max(p[0] for p in pts) >= 0 and min(p[0] for p in pts) <= BREITE \
            and max(p[1] for p in pts) >= 0 and min(p[1] for p in pts) <= HOEHE:
        page.paths.append((kind, attrs, segs))


def read(pdf, cfg=None):
    satz, stile = satz_aus(cfg or {})
    out = subprocess.run(['mutool', 'draw', '-F', 'trace', str(pdf)], capture_output=True,
                         text=True, errors='replace', check=True).stdout
    pages = []
    for n, src in enumerate(out.split('<page ')[1:], 1):
        p = Page(satz, stile.get(n))
        for m in _ELEM.finditer(src):
            if m[1] is not None:
                _text(p, m[1], m[2])
            elif m[3]:
                _path(p, m[3], m[4], m[5])
            else:
                p.images += 1
        p.finish()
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

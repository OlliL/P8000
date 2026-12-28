"""Baut die Planschriften als TTF aus Mittellinien (nach den Originalbuchstaben der Scans).
Box: Versalhoehe 100, y nach oben, ungeneigt; Neigung 15 Grad kommt beim Bauen dazu.
Formen: Schrift (Handbeschriftung), Alt-Zeichen dazu (I mit Balken, D mit Ueberstand, langer Strich,
l mit Bogen), Vordruck, Stempel und Gerade (aufrecht). Die Strichbreite kommt in mm vom Zeichenkern."""
import functools; import re, io, math
from shapely.geometry import LineString, Point
from shapely.ops import unary_union
from shapely.geometry.polygon import orient
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

G = {  # Zeichen: (Breite, Pfad)
'A':(56,'M0 0 L28 100 L56 0 M9 32 L47 32'),
'B':(50,'M0 0 L0 100 L28 100 C42 100 47 90 47 78 C47 64 40 54 26 54 L0 54 M26 54 C43 54 50 42 50 28 C50 12 42 0 26 0 L0 0'),
'C':(48,'M48 82 C45 94 38 100 26 100 C8 100 0 86 0 68 L0 32 C0 14 8 0 26 0 C38 0 45 6 48 18'),
'D':(50,'M0 0 L0 100 L22 100 C42 100 50 84 50 66 L50 34 C50 16 42 0 22 0 L0 0'),
'E':(44,'M44 100 L0 100 L0 0 L44 0 M0 53 L34 53'),
'F':(44,'M44 100 L0 100 L0 0 M0 53 L34 53'),
'G':(50,'M49 82 C46 94 38 100 26 100 C8 100 0 86 0 68 L0 32 C0 14 8 0 26 0 C42 0 50 12 50 28 L50 48 L28 48'),
'H':(50,'M0 0 L0 100 M50 0 L50 100 M0 52 L50 52'),
'I':(0,'M0 0 L0 100'),
'J':(36,'M36 100 L36 26 C36 8 30 0 18 0 C6 0 0 8 0 22'),
'K':(50,'M0 0 L0 100 M48 100 L0 40 M17 61 L50 0'),
'L':(42,'M0 100 L0 0 L42 0'),
'M':(62,'M0 0 L0 100 L31 38 L62 100 L62 0'),
'N':(50,'M0 0 L0 100 L50 0 L50 100'),
'O':(50,'M25 100 C8 100 0 86 0 68 L0 32 C0 14 8 0 25 0 C42 0 50 14 50 32 L50 68 C50 86 42 100 25 100'),
'P':(48,'M0 0 L0 100 L26 100 C41 100 48 88 48 73 C48 58 41 46 26 46 L0 46'),
'Q':(50,'M25 100 C8 100 0 86 0 68 L0 32 C0 14 8 0 25 0 C42 0 50 14 50 32 L50 68 C50 86 42 100 25 100 M27 24 L54 -4'),
'R':(50,'M0 0 L0 100 L26 100 C41 100 48 88 48 74 C48 59 41 48 26 48 L0 48 M24 48 L50 0'),
'S':(48,'M47 84 C44 95 36 100 25 100 C11 100 2 91 2 77 C2 62 12 56 25 51 C39 46 48 40 48 25 C48 9 38 0 24 0 C11 0 3 6 0 18'),
'T':(50,'M0 100 L50 100 M25 100 L25 0'),
'U':(50,'M0 100 L0 30 C0 11 9 0 25 0 C41 0 50 11 50 30 L50 100'),
'V':(52,'M0 100 L26 0 L52 100'),
'W':(74,'M0 100 L15 0 L37 72 L59 0 L74 100'),
'X':(52,'M0 0 L52 100 M0 100 L52 0'),
'Y':(52,'M0 100 L26 46 L52 100 M26 46 L26 0'),
'Z':(48,'M0 100 L48 100 L0 0 L48 0'),
'0':(46,'M23 100 C8 100 0 86 0 68 L0 32 C0 14 8 0 23 0 C38 0 46 14 46 32 L46 68 C46 86 38 100 23 100'),
'1':(20,'M0 74 L20 100 L20 0'),
'2':(46,'M1 78 C2 92 10 100 23 100 C37 100 45 91 45 77 C45 62 36 52 0 0 L46 0'),
'3':(46,'M2 100 L44 100 L20 60 C37 61 46 48 46 31 C46 11 36 0 21 0 C10 0 3 5 0 16'),
'4':(48,'M26 100 L0 26 L48 26 M36 48 L36 0'),
'5':(46,'M43 100 L8 100 L3 56 C9 62 16 64 23 64 C38 64 46 51 46 33 C46 12 36 0 21 0 C10 0 3 5 0 15'),
'6':(46,'M40 99 C20 92 0 66 0 32 C0 11 9 0 23 0 C37 0 46 12 46 30 C46 48 37 60 23 60 C12 60 3 52 0 38'),
'7':(44,'M0 100 L44 100 L12 0'),
'8':(46,'M23 55 C9 55 3 65 3 77 C3 91 10 100 23 100 C36 100 43 91 43 77 C43 65 37 55 23 55 C8 55 0 44 0 28 C0 11 8 0 23 0 C38 0 46 11 46 28 C46 44 38 55 23 55'),
'9':(46,'M6 1 C26 8 46 34 46 68 C46 89 37 100 23 100 C9 100 0 88 0 70 C0 52 9 40 23 40 C34 40 43 48 46 62'),
'Ø':(54,'M27 82 C10 82 4 68 4 54 L4 30 C4 14 12 0 27 0 C42 0 50 14 50 30 L50 54 C50 68 42 82 27 82 M2 -12 L52 98'),
'Φ':(54,'M27 88 C10 88 4 72 4 60 L4 40 C4 26 12 12 27 12 C42 12 50 26 50 40 L50 60 C50 72 42 88 27 88 M27 0 L27 100'),
'&':(74,'M20 48 C10 60 1 70 1 82 C1 94 12 100 26 100 C42 100 55 92 55 80 C55 66 36 52 20 48 C6 40 0 32 0 18 C0 6 10 0 24 0 C40 0 58 18 67 37 M20 48 L48 12 L74 -8'),
'a':(42,'M42 70 L42 0 M42 48 C40 62 32 70 21 70 C7 70 0 58 0 42 L0 28 C0 12 7 0 21 0 C32 0 40 8 42 22'),
'b':(42,'M0 100 L0 0 M0 48 C2 62 10 70 21 70 C35 70 42 58 42 42 L42 28 C42 12 35 0 21 0 C10 0 2 8 0 22'),
'c':(38,'M38 56 C35 65 29 70 20 70 C7 70 0 58 0 42 L0 28 C0 12 7 0 20 0 C29 0 35 5 38 14'),
'd':(42,'M42 100 L42 0 M42 48 C40 62 32 70 21 70 C7 70 0 58 0 42 L0 28 C0 12 7 0 21 0 C32 0 40 8 42 22'),
'e':(42,'M0 36 L42 36 L42 44 C42 60 34 70 21 70 C7 70 0 58 0 42 L0 28 C0 10 8 0 22 0 C32 0 38 4 41 12'),
'f':(30,'M30 100 C17 100 12 93 12 80 L12 0 M0 66 L28 66'),
'g':(42,'M42 70 L42 -8 C42 -22 34 -30 21 -30 C11 -30 5 -26 2 -18 M42 48 C40 62 32 70 21 70 C7 70 0 58 0 42 L0 28 C0 12 7 0 21 0 C32 0 40 8 42 22'),
'h':(40,'M0 100 L0 0 M0 44 C3 60 11 70 22 70 C34 70 40 62 40 48 L40 0'),
'i':(0,'M0 70 L0 0 M0 94 L0 96'),
'k':(38,'M0 100 L0 0 M36 70 L0 28 M12 42 L38 0'),
'l':(0,'M0 100 L0 0'),
'm':(66,'M0 70 L0 0 M0 46 C2 60 8 70 18 70 C28 70 33 63 33 50 L33 0 M33 46 C35 60 41 70 51 70 C61 70 66 63 66 50 L66 0'),
'n':(40,'M0 70 L0 0 M0 44 C3 60 11 70 22 70 C34 70 40 62 40 48 L40 0'),
'o':(42,'M21 70 C7 70 0 58 0 42 L0 28 C0 12 7 0 21 0 C35 0 42 12 42 28 L42 42 C42 58 35 70 21 70'),
'p':(42,'M0 70 L0 -30 M0 48 C2 62 10 70 21 70 C35 70 42 58 42 42 L42 28 C42 12 35 0 21 0 C10 0 2 8 0 22'),
'r':(28,'M0 70 L0 0 M0 42 C3 58 12 70 28 69'),
's':(36,'M35 58 C32 66 27 70 18 70 C8 70 2 64 2 54 C2 43 10 40 18 36 C28 32 36 28 36 17 C36 6 28 0 18 0 C9 0 3 4 0 13'),
't':(28,'M12 96 L12 16 C12 5 17 0 28 0 M0 70 L27 70'),
'u':(40,'M40 70 L40 0 M0 70 L0 22 C0 8 6 0 18 0 C29 0 37 10 40 26'),
'v':(40,'M0 70 L20 0 L40 70'),
'w':(60,'M0 70 L13 0 L30 58 L47 0 L60 70'),
'x':(40,'M0 0 L40 70 M0 70 L40 0'),
'y':(42,'M0 70 L21 6 M42 70 L12 -30'),
'z':(38,'M0 70 L38 70 L0 0 L38 0'),
'ß':(44,'M0 0 L0 72 C0 90 8 100 22 100 C35 100 42 91 42 78 C42 64 34 56 20 56 M20 56 C36 56 44 44 44 28 C44 10 35 0 18 0'),
'(':(18,'M18 110 C4 86 0 64 0 42 C0 22 3 4 10 -14'),
')':(18,'M8 110 C16 92 18 74 18 54 C18 32 14 10 0 -14'),
'.':(0,'M0 0 L0 3'), ',':(6,'M6 4 L0 -18'), ':':(0,'M0 6 L0 9 M0 60 L0 63'),
'-':(34,'M0 48 L34 48'), '/':(40,'M0 -8 L40 108'), '+':(44,'M0 48 L44 48 M22 26 L22 70'), '*':(40,'M20 58 L20 102 M1 69 L39 91 M1 91 L39 69'),
'"':(16,'M2 100 L2 74 M14 100 L14 74'), '!':(0,'M0 100 L0 28 M0 0 L0 3'),
'>':(44,'M0 76 L44 47 L0 18'), '<':(44,'M44 76 L0 47 L44 18'),
'=':(44,'M0 34 L44 34 M0 60 L44 60'), '#':(50,'M10 0 L18 100 M32 0 L40 100 M0 34 L50 34 M0 66 L50 66'),
'μ':(40,'M0 70 L0 -30 M40 70 L40 0 M0 22 C0 8 6 0 18 0 C29 0 37 10 40 26'),
}
G['ä']=(42,G['a'][1]+' M12 94 L12 96 M32 94 L32 96'); G['ö']=(42,G['o'][1]+' M12 94 L12 96 M32 94 L32 96')
G['ü']=(40,G['u'][1]+' M11 94 L11 96 M30 94 L30 96'); G['Ä']=(56,G['A'][1]+' M16 118 L16 120 M40 118 L40 120')
G['µ']=G['μ']; G['?']=(40,'M0 78 C1 92 8 100 20 100 C33 100 40 91 40 78 C40 60 20 56 20 30 M20 0 L20 3')
G.update({'Σ':(46,'M46 100 L0 100 L26 52 L0 0 L46 0'), 'Ω':(56,'M0 0 L16 0 L16 14 C6 24 2 40 2 58 C2 84 12 100 28 100 C44 100 54 84 54 58 C54 40 50 24 40 14 L40 0 L56 0'),
 'q':(42,'M42 70 L42 -30 M42 48 C40 62 32 70 21 70 C7 70 0 58 0 42 L0 28 C0 12 7 0 21 0 C32 0 40 8 42 22'), 'j':(14,'M14 70 L14 -10 C14 -24 8 -30 0 -30 M14 94 L14 96'),
 '°':(22,'M11 100 C4 100 0 95 0 89 C0 83 4 78 11 78 C18 78 22 83 22 89 C22 95 18 100 11 100'), '±':(44,'M0 58 L44 58 M22 36 L22 80 M0 16 L44 16'),
 '%':(64,'M54 100 L10 0 M14 100 C5 100 0 94 0 84 C0 74 5 68 14 68 C23 68 28 74 28 84 C28 94 23 100 14 100 M50 32 C41 32 36 26 36 16 C36 6 41 0 50 0 C59 0 64 6 64 16 C64 26 59 32 50 32'),
 '„':(16,'M6 6 L2 -16 M18 6 L14 -16'), '“':(16,'M2 78 L6 100 M14 78 L18 100'), ';':(6,'M6 4 L0 -18 M6 60 L6 63'), "'":(0,'M0 100 L0 78'), '_':(50,'M0 -8 L50 -8'), '≥':(44,'M0 84 L44 58 L0 32 M0 14 L44 14')})
G['Ö']=(50,G['O'][1]+' M13 118 L13 120 M37 118 L37 120'); G['Ü']=(50,G['U'][1]+' M13 118 L13 120 M37 118 L37 120')
ALT = {'I':(30,'M15 0 L15 100 M0 0 L30 0 M0 100 L30 100'),
 'D':(60,'M12 0 L12 100 M0 100 L32 100 C52 100 60 84 60 66 L60 34 C60 16 52 0 32 0 L0 0'),
 '-':(90,'M0 48 L90 48'), 'l':(16,'M4 100 L0 24 C0 8 6 0 16 2'),
 '1':(26,'M0 72 L22 100 L22 0')}
GERADE = {  # breite, aufrechte Blockschrift von anderer Hand (Blatt 9: 'SYSDS Bl.1,10')
'S':(74,'M74 88 C62 104 20 106 16 82 C14 58 72 64 72 28 C72 8 60 2 44 2 L0 8'),
'Y':(102,'M0 98 L52 48 L102 100 M57 50 L57 0'),
'D':(115,'M43 0 L43 100 M4 100 L55 100 C92 100 115 76 115 50 C115 22 92 0 55 0 L0 2'),
'B':(120,'M42 0 L42 100 M0 97 L74 100 C104 100 106 58 76 54 L44 54 M76 54 C120 52 124 2 82 0 L32 2'),
'1':(33,'M0 62 L33 96 M33 100 L33 0'),
'0':(80,'M40 98 C14 98 0 74 0 50 C0 24 14 2 40 2 C66 2 80 24 80 50 C80 74 66 98 40 98')}
STEMPEL = {  # im Stempel sind f, t und r schmaler als in der Handschrift
'f':(20,'M20 100 C10 100 5 94 5 82 L5 0 M0 66 L18 66'),
't':(20,'M6 96 L6 16 C6 5 10 0 20 0 M0 70 L19 70'),
'r':(24,'M0 70 L0 0 M0 42 C3 58 10 70 24 69')}
FORMEN = {'Schrift':(15,G,1),'SchriftAlt':(15,ALT,1),'Vordruck':(15,G,1),'Stempel':(0,STEMPEL,.8),'Gerade':(0,GERADE,1),
 'Aufrecht':(0,{'-':(64,'M0 48 L64 48')},1),   # normale Schrift ohne Neigung
 'Achse':(15,{',':(-8,'M6 4 L0 -18')},.88)}   # schmale Zahlen der X-Achse, Komma untergeschoben
#  # Neigung, Zeichentabelle (sonst G), Breitenfaktor
CAP, SB, LEER = 7.0, 11, 40   # Einheiten je Boxpunkt, halber Zeichenabstand, Leerzeichenbreite

@functools.lru_cache(None)   # Ergebnis nicht veraendern
def linien(p):
    out, cur = [], None; t = re.findall(r'[MLC]|-?[\d.]+', p); i = 0; c = None
    while i < len(t):
        if t[i] in 'MLC': c = t[i]; i += 1
        n = 6 if c == 'C' else 2; v = list(map(float, t[i:i+n])); i += n
        if c == 'M': cur = [tuple(v)]; out.append(cur); c = 'L'
        elif c == 'L': cur.append(tuple(v))
        else:
            a = cur[-1]; b, d, e = (v[0],v[1]), (v[2],v[3]), (v[4],v[5])
            for k in range(1, 13):
                u = k/12; w = 1-u
                cur.append(tuple(w**3*a[j]+3*w*w*u*b[j]+3*w*u*u*d[j]+u**3*e[j] for j in (0, 1)))
    return out

@functools.lru_cache(None)   # Ergebnis nicht veraendern
def zeichen(ch, schnitt):
    nei, tab, bf = FORMEN[schnitt]
    if ch == ' ': return LEER, []
    w, p = tab.get(ch) or G[ch]; s = 0 if ch == '&' else math.tan(math.radians(nei))  # & steht im Original aufrecht
    return w*bf, [[(x*bf+y*s, y) for x, y in l] for l in linien(p)]
def vorschub(ch, schnitt): return LEER if ch == ' ' else zeichen(ch, schnitt)[0]+2*SB

def ttf(form, r, zeichenvorrat):
    """TTF-Bytes; r = Strichbreite in % der Versalhoehe. So bleibt der Stift bei jeder Schriftgroesse gleich breit."""
    gl = {'.notdef': TTGlyphPen(None).glyph(), 'space': TTGlyphPen(None).glyph()}
    adv = {'.notdef': 500, 'space': int(LEER*CAP)}; cmap = {32: 'space'}
    for ch in sorted(set(zeichenvorrat)-{' '}):
        f = unary_union([LineString(l).buffer(r/2, quad_segs=6) for l in zeichen(ch, form)[1]]).simplify(.12); pen = TTGlyphPen(None)
        for po in (f.geoms if hasattr(f, 'geoms') else [f]):
            po = orient(po, -1)
            for k in [po.exterior, *po.interiors]:
                q = [(round((x+SB)*CAP), round(y*CAP)) for x, y in k.coords[:-1]]
                pen.moveTo(q[0]); [pen.lineTo(a) for a in q[1:]]; pen.closePath()
        n = f'uni{ord(ch):04X}'; gl[n] = pen.glyph(); adv[n] = round(vorschub(ch, form)*CAP); cmap[ord(ch)] = n
    fb = FontBuilder(1000, isTTF=True); fb.setupGlyphOrder(list(gl)); fb.setupCharacterMap(cmap); fb.setupGlyf(gl)
    fb.setupHorizontalMetrics({k: (adv[k], getattr(fb.font['glyf'][k], 'xMin', 0) or 0) for k in gl})
    fb.setupHorizontalHeader(ascent=900, descent=-250); fam = f'P8000 {form} {r:.1f}'
    fb.setupNameTable(dict(familyName=fam, styleName='Regular', uniqueFontIdentifier=fam, fullName=fam, psName=fam.replace(' ', '-'), version='Version 2.0'))
    fb.setupOS2(sTypoAscender=900, sTypoDescender=-250, usWinAscent=900, usWinDescent=250, sCapHeight=700, sxHeight=490, fsType=0)
    fb.setupPost(italicAngle=-FORMEN[form][0]); b = io.BytesIO(); fb.save(b); return b.getvalue()

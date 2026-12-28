"""Zeichnet eine Stueckliste auf dem EAW-Vordruck 4611 (A4 quer) als SVG je Blatt + mehrseitige, durchsuchbare PDF mit Ebenen.
Aufruf: stl_zeichnen.py [ohne] ('ohne' = ohne Handschrift, zum Ausrichten). Koordinaten in Scan-mm (Blatt 17 entdreht), Blatt = Scan - DX."""
import base64, io, os, re, sys, json, pymupdf, ablage as AB
from xml.sax.saxutils import escape
from fontTools.ttLib import TTFont
from fontTools import subset
MM = 72/25.4; DX = 4.; ZE = 2.54; X0 = 78.5; RE = 297.4   # RE: rechter Rand, im Scan abgeschnitten, ergaenzt
OG = '/usr/share/fonts/opentype/urw-base35/'; HIER = os.path.dirname(os.path.abspath(__file__)); SCHR = f'{HIER}/_arbeit/stl/schreibmaschine.ttf'
LOGO = f'{os.path.dirname(AB.ZIEL)}/books/build/covers/logos/eaw.svg'; os.makedirs(f'{HIER}/_arbeit/stl', exist_ok=True)
def schreibmaschine():
    """Courier 10 Pitch (Bitstream, freie X11-Schrift, Type 1) nach TrueType wandeln"""
    from fontTools.t1Lib import T1Font; from fontTools.pens.cu2quPen import Cu2QuPen; from fontTools.pens.ttGlyphPen import TTGlyphPen; from fontTools.fontBuilder import FontBuilder; from fontTools.agl import AGL2UV
    f = T1Font('/usr/share/fonts/X11/Type1/c0419bt_.pfb'); gs = f.getGlyphSet(); g, m, cm = {}, {}, {}
    for n in ['.notdef']+[n for n in gs.keys() if n in AGL2UV and AGL2UV[n] < 0x180]:
        p = TTGlyphPen(None)
        try: gs[n].draw(Cu2QuPen(p, .5, reverse_direction=True)); g[n] = p.glyph(); m[n] = (round(gs[n].width), 0); n in AGL2UV and cm.__setitem__(AGL2UV[n], n)
        except Exception: g.pop(n, None)
    b = FontBuilder(1000, isTTF=True); b.setupGlyphOrder(list(g)); b.setupCharacterMap(cm); b.setupGlyf(g)
    m = {n: (w, b.font['glyf'][n].xMin if hasattr(b.font['glyf'][n], 'xMin') else 0) for n, (w, _) in m.items()}
    b.setupHorizontalMetrics(m); b.setupHorizontalHeader(ascent=800, descent=-250); b.setupNameTable(dict(familyName='P8000 Schreibmaschine', styleName='Regular')); b.setupOS2(); b.setupPost(); b.save(SCHR)
def wandeln(n):
    """OTF (CFF) -> TrueType, damit PDF und SVG dieselben, fehlerfrei teilbaren Schriften nutzen"""
    z = f'{HIER}/_arbeit/stl/{n}.ttf'
    if not os.path.exists(z):
        from fontTools.pens.cu2quPen import Cu2QuPen; from fontTools.pens.ttGlyphPen import TTGlyphPen; from fontTools.fontBuilder import FontBuilder
        f = TTFont(f'{OG}{n}.otf'); gs = f.getGlyphSet(); cm = {k: v for k, v in f.getBestCmap().items() if k < 0x180}; g = {}
        for q in ['.notdef']+sorted(set(cm.values())): p = TTGlyphPen(None); gs[q].draw(Cu2QuPen(p, .5, reverse_direction=True)); g[q] = p.glyph()
        b = FontBuilder(f['head'].unitsPerEm, isTTF=True); b.setupGlyphOrder(list(g)); b.setupCharacterMap(cm); b.setupGlyf(g); b.setupHorizontalMetrics({q: (f['hmtx'][q][0], getattr(b.font['glyf'][q], 'xMin', 0)) for q in g})
        b.setupHorizontalHeader(ascent=900, descent=-250); b.setupNameTable(dict(familyName='P8000 '+n, styleName='Regular')); b.setupOS2(); b.setupPost(); b.save(z)
    return z
if not os.path.exists(SCHR): schreibmaschine()
FONT = {'S': SCHR, 'V': wandeln('URWGothic-Book'), 'D': wandeln('C059-Bold'), 'N': wandeln('URWGothic-Demi')}; PF = {k: pymupdf.Font(fontfile=v) for k, v in FONT.items()}
class Blatt:
    def __init__(s): s.el = []; s.eb = 'Vordruck'
    def l(s, x0, y0, x1, y1, w=.18): s.el.append(('l', s.eb, (x0-DX, y0, x1-DX, y1), w))
    def t(s, x, y, t, f='S', h=None, b=None, w=0, g=0):
        """h = Schriftgrad mm, b = Zielbreite mm (statt h), w = zusaetzliche Strichstaerke, g = Grauwert"""
        if f == 'S': h = ZE/PF['S'].text_length('0', 1)
        if b: h = b/PF[f].text_length(t, 1)
        s.el.append(('t', s.eb, (x-DX, y), t, f, h, w, g))
    def zelle(s, n, y, t, v=0): s.t(X0+v+n*ZE, y, t)
SPALTEN = [7.62+7.74*i for i in range(9)]   # Stuecklistenstufen 8..0
OB, KZ, KU, ST, UN = 18.29, 21.17, 24.3, 6.34, 24.3+24*6.34; FU = 193.4
def vordruck(b):
    b.eb = 'Vordruck'; li = SPALTEN[0]; SP = (77.2, 170.95, 181.35, 226.85, 237.3, 242.5); K = 1.75; v = lambda x, y, t, **k: b.t(x, y, t, 'V', **({'h': K, 'w': .02} | k))
    m = lambda x0, x1, y, t, h=K: v((x0+x1-PF['V'].text_length(t, h))/2, y, t, h=h)
    b.l(li, OB, RE, OB, .4); b.l(li, KZ, RE, KZ); b.l(li, KU, RE, KU, .4); b.l(li, UN, RE, UN, .35)
    b.l(li, OB, li, FU, .4); b.l(RE, OB, RE, FU, .4)
    for x in SP: b.l(x, OB, x, UN, .35)
    for x in SPALTEN[1:]:
        b.l(x, KZ, x, UN, .2)
    G = SPALTEN+[77.2]
    for i in range(1, 24):
        y = KU+ST*i; b.l(li, y, RE, y, .2)
    for (a, c), t, n in zip(((li, 77.2), (77.2, 170.95), (170.95, 181.35), (181.35, 226.85), (226.85, 237.3), (237.3, 242.5), (242.5, RE)), ('Stückliste', 'Benennung', 'Lfd.-Nr.', 'Stoff-Nr.', 'Kat.', 'E/V', 'Bemerkungen'), ' 123456'):
        m(a, c, 20.45, t); n != ' ' and m(a, c, 23.45, n, 1.6)
    for i, (a, c) in enumerate(zip(G, G[1:])): m(a, c, 23.45, str(8-i), 1.6)
    L = lambda x, a=UN, c=FU, w=.22: b.l(x, a, x, c, w)
    b.l(li, FU, RE, FU, .4); MI = 182.65
    for y in (180.95, 184.1, 187.25, 190.3): b.l(li, y, 47.35, y)
    for x in (17.5, 26.85, 47.35, 74.6, 91.45): L(x)
    b.l(47.35, MI, 74.6, MI, .22); b.l(91.45, MI, RE, MI, .22)
    for x in (110, 119.65, 167.2, 188.1, 204.55, 220.15, 229.8, 240.45): L(x, MI)
    L(281.4, UN, MI)
    for x, y, t in ((9.4, 179.5, '19'), (19.6, 179.5, 'Tag'), (35.1, 179.5, 'Name'), (9.4, 183.4, 'Bearb.'), (9.4, 186.5, 'Gepr.'), (9.1, 192.5, 'St. gepr.'), (49.9, 178.6, 'Datum'), (49.9, 192.4, 'Erfaßt durch'), (93.9, 179.2, 'Benennung'), (112.4, 192.4, 'Ausg.'), (122.5, 192.4, 'Ersatz für/durch'),
                    (170, 192.4, 'Nr. ÄM'), (191.3, 192.4, 'gültig bis'), (207.4, 192.4, 'gültig ab'), (231.1, 192.4, 'Ausgabe'), (243.2, 192.4, 'Stücklisten-Nr.'), (288.6, 178.7, 'Bl. Nr.'), (8, 198, 'Datenträger-Nr. BL. 4001')): v(x, y, t)
    v(221, 192.4, 'Anz. d. Pos.', b=8.1); b.l(12, 180, 15.9, 180, .15)
    b.t(8, 202, 'Best.-Nr. 990 005  VL Berlin  Ag 300/77/227  I/21/3', 'D', b=68.2); b.t(270.2, 197.8, 'EAW Nr. 4611', 'N', b=14.1)
    b.el.append(('logo', 'Vordruck', (83.05-DX, 184.75), 14.2))
def fuellen(b, zeilen, nr, kopf, ausg, anz=None):
    b.eb = 'Eintragung'; y = lambda i: KU+ST*(i+1)-2.75; z = zeilen.split('\n'); assert len(z) <= 24, (nr, len(z))
    for i, q in enumerate(z):
        if q[0] == '>': a, c = q[1:].split('|'); a and b.zelle(0, y(i), a); c and b.zelle(66, y(i), c); continue
        m, n, l, s, k, r = q.split('|')
        if m == '*': b.zelle(-3, y(i), m)
        elif m: b.zelle(-1-len(m), y(i), m)
        b.zelle(0, y(i), n); l and b.zelle(37, y(i), l); s and b.zelle(41 if s.startswith('st') else 44, y(i), s); k and b.zelle(60, y(i), k); r and b.zelle(66, y(i), r); assert len(n) < 37 and len(r) < 20, q
    e = lambda n, yy, t: b.zelle(n, yy, t, .8)
    e(-12, 182, kopf['datum']); e(-12, 188.4, kopf['erfasst']); e(14, 181.9, kopf['titel']); e(14, 188.4, kopf['ausg']); e(36, 188.4, kopf['aem']); e(60, 188.4, ausg); e(64, 188.4, kopf['nr']); e(81, 181.7, str(nr))
    if anz: e(56, 188.4, anz)
def logo_pfade():
    return re.findall(r'<path d="([^"]+)"', open(LOGO).read())[1:]   # der erste Pfad ist die quadratische Karte aussen, auf dem Vordruck nicht vorhanden
LK = (2857.8, 646, 456/1.)   # Mitte und Breite der Raute im Logo
def svg(b, datei, titel):
    vor = {}
    for e in b.el:
        if e[0] == 't': vor.setdefault(e[4], set()).update(e[3])
    css = ''
    for k, zs in sorted(vor.items()):
        o = subset.Options(); o.flavor = 'woff2'; o.layout_features = []; f = subset.load_font(FONT[k], o); s = subset.Subsetter(o); s.populate(text=''.join(sorted(zs))); s.subset(f); buf = io.BytesIO(); f.flavor = 'woff2'; f.save(buf)
        css += f"@font-face{{font-family:'P8000 {k}';src:url(data:font/woff2;base64,{base64.b64encode(buf.getvalue()).decode()}) format('woff2')}}"
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" width="297mm" height="210mm" viewBox="0 0 297 210"><title>{escape(titel)}</title><style>{css} text{{white-space:pre}}</style><rect width="297" height="210" fill="#fff"/>']
    for eb in dict.fromkeys(e[1] for e in b.el):
        o.append(f'<g id="{eb}" inkscape:groupmode="layer" inkscape:label="{eb}" fill="#000" stroke="none">')
        for e in (e for e in b.el if e[1] == eb):
            if e[0] == 'l': x, y, u, v = e[2]; o.append(f'<path d="M{x:.2f} {y:.2f}L{u:.2f} {v:.2f}" stroke="#000" stroke-width="{e[3]}" fill="none"/>')
            elif e[0] == 't': c = '#%02x%02x%02x' % ((int(e[7]*255),)*3); o.append(f'<text x="{e[2][0]:.2f}" y="{e[2][1]:.2f}" font-family="\'P8000 {e[4]}\'" font-size="{e[5]:.3f}" fill="{c}">{escape(e[3])}</text>')
            elif e[0] == 'logo': k = e[3]/LK[2]; o.append(f'<g transform="translate({e[2][0]:.2f} {e[2][1]:.2f}) scale({k:.5f}) translate({-LK[0]} {-LK[1]})" fill-rule="evenodd">'+''.join(f'<path d="{p}"/>' for p in logo_pfade())+'</g>')
            elif e[0] == 'hand': o.append('<path fill-rule="evenodd" d="'+''.join('M'+'L'.join(f'{x:.2f} {y:.2f}' for x, y in q)+'Z' for q in e[2])+'"/>')
        o.append('</g>')
    open(datei, 'w').write('\n'.join(o)+'\n</svg>\n')
def pdf(blaetter, datei, titel):
    d = pymupdf.open(); oc = {n: d.add_ocg(n, on=True) for n in dict.fromkeys(e[1] for b in blaetter for e in b.el)}
    r = LK[2]/2*1.03; ls = pymupdf.open('svg', f'<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="{LK[0]-r} {LK[1]-r} {2*r} {2*r}"><g fill="#000" fill-rule="evenodd">{"".join(f"<path d=%s/>" % (chr(34)+p+chr(34)) for p in logo_pfade())}</g></svg>'.encode()); lp = pymupdf.open('pdf', ls.convert_to_pdf())
    for b in blaetter:
        s = d.new_page(width=297*MM, height=210*MM)
        for k, f in FONT.items(): s.insert_font(fontname='P'+k, fontfile=f)
        for e in b.el:
            o = oc[e[1]]
            if e[0] == 'l': x, y, u, v = (q*MM for q in e[2]); s.draw_line((x, y), (u, v), width=e[3]*MM, oc=o)
            elif e[0] == 't': s.insert_text((e[2][0]*MM, e[2][1]*MM), e[3], fontname='P'+e[4], fontsize=e[5]*MM, color=(e[7],)*3, oc=o)
            elif e[0] == 'logo': c = e[2]; q = e[3]/2*1.03; s.show_pdf_page(pymupdf.Rect(*[z*MM for z in (c[0]-q, c[1]-q, c[0]+q, c[1]+q)]), lp, 0, oc=o)
            elif e[0] == 'hand':
                h = s.new_shape()
                for q in e[2]: h.draw_polyline([(x*MM, y*MM) for x, y in q+q[:1]])
                h.finish(color=None, fill=(0, 0, 0), even_odd=True, width=0, oc=o); h.commit()
    d.set_metadata(dict(title=titel, subject='Neuzeichnung nach Scan')); d.subset_fonts(); d.save(datei, garbage=4, deflate=True)
def fertig(B, ziel, titel):
    q = AB.einzel(ziel); pdf(B, q, titel); print(len(B), 'Blatt', AB.zusammen(ziel.split('/svg/')[0], AB.art(ziel)))
def hand(b):
    j = f'{HIER}/daten/stl_hand.json'
    if os.path.exists(j): b.el.append(('hand', 'Handschrift', [[(x-DX, y) for x, y in q] for q in json.load(open(j))]))
if __name__ == '__main__':
    from stl_daten1 import *
    ohne = 'ohne' in sys.argv; z = f'{HIER}/_arbeit/stl/ohne' if ohne else '16-Bit-Rechner/Index_1/svg/Stueckliste'; B = []; T = 'P 8000/16.1 bestückt, Stückliste Ms st 889213-213-4'
    for n, t in enumerate(BLATT1, 1):
        b = Blatt(); vordruck(b); fuellen(b, t, n, KOPF1, AUSG1[n-1], ANZ1.get(n)); ohne or hand(b); B.append(b)
        if not ohne: svg(b, AB.svg(f'{z}_{n:02d}.svg'), f'{T}, Bl. {n}')
    pdf(B, z+'.pdf', T) if ohne else fertig(B, z, T)

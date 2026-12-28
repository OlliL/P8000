"""Zeichenkern: sammelt Linien/Texte in mm und schreibt SVG (Fonts eingebettet) und PDF (Ebenen, durchsuchbar)."""
import base64, io, os, re
from xml.sax.saxutils import escape
import plan_schrift as S
from plan_basis import K
MM = 72/25.4
STIFT = .3  # am Scan gemessen: 0,24-0,31 mm, unabhaengig von der Schrifthoehe
def teile(text):
    """'^X' schaltet nur das Zeichen X auf den Alt-Schnitt"""
    o = []; i = 0
    while i < len(text):
        a = text[i] == '^'; i += a; o.append((text[i], a)); i += 1
    return o
class Plan:
    def __init__(s, name, b, h, titel): s.name, s.b, s.h, s.titel, s.el = name, b, h, titel, []; s.ebene = 'Plan'; s.versatz = (0, 0)   # versatz: Lage der Scan-mm auf dem Blatt, wirkt nur beim Schreiben
    def linie(s, pts, w=.25, farbe=0, weiss=False): s.el.append(dict(t='l', p=pts, w=w, e=s.ebene, f=farbe, weiss=weiss))   # weiss: Flaeche weiss gefuellt (deckt das Raster ab); el['voll']=1: schwarz gefuellt (Pfeilspitze)
    def h_(s, y, x0, x1, w=.25): s.linie([(x0, y), (x1, y)], w)
    def v_(s, x, y0, y1, w=.25): s.linie([(x, y0), (x, y1)], w)
    def rechteck(s, x0, y0, x1, y1, w=.45, r=0): s.el.append(dict(t='r', p=(x0, y0, x1, y1), w=w, e=s.ebene, f=0, r=r))
    def kreis(s, x, y, r=.8, w=.25, voll=False): s.el.append(dict(t='k', p=(x, y), r=r, w=w, voll=voll, e=s.ebene, f=0))
    def punkt(s, x, y): s.kreis(x, y, .7, .1, True)
    def text(s, x0, y, h, text, form='Schrift', stift=STIFT, x1=None, sp=8, rot=0, farbe=0, fix=False, nurx=False, dreh=None):
        """x0: linke Tintenkante, y: Grundlinie, h: Versalhoehe, stift: Strichbreite in mm (haengt NICHT von h ab).
        x1=None: feste Sperrung sp (% von h); sonst auf Breite gesetzt (nur Vordruck/Schriftfeld). rot=90: im Uhrzeigersinn.
        dreh=(cx, cy, Winkel): beliebig gedreht, x0/y gelten dann im gedrehten System.
        fix: kein Abgleich mit dem Scan, nurx: Abgleich verschiebt nur waagerecht"""
        s.el.append(dict(t='t', x0=x0, x1=x1, y=y, h=h, s=text, st=form, w=stift, sp=sp, rot=rot, e=s.ebene, f=farbe, fix=fix, nurx=nurx, dreh=dreh)); return s.el[-1]

def versetzt(plan):
    """Kopie des Plans in Blatt-mm (alle Elemente um plan.versatz verschoben)"""
    import copy
    dx, dy = plan.versatz; q = copy.copy(plan); q.versatz = (0, 0); q.el = []
    if not dx and not dy: q.el = plan.el; return q
    for e in plan.el:
        e = dict(e); q.el.append(e)
        if e['t'] == 'l': e['p'] = [(x+dx, y+dy) for x, y in e['p']]
        elif e['t'] == 'r': a, b, x, y = e['p']; e['p'] = (a+dx, b+dy, x+dx, y+dy)
        elif e['t'] == 'k': e['p'] = (e['p'][0]+dx, e['p'][1]+dy)
        elif e.get('dreh'): cx, cy, w = e['dreh']; e['dreh'] = (cx+dx, cy+dy, w)
        else:
            u, v = (dy, dx) if e['rot'] else (dx, dy); e['x0'] += u; e['y'] += v
            if e['x1'] is not None: e['x1'] += u
    return q

def folge(plan, eb):
    """Elemente einer Ebene in Zeichenreihenfolge: offene kleine Kreise (Negation) decken Leitungen und Kastenkanten ab, Text zuletzt"""
    return sorted((e for e in plan.el if e['e'] == eb), key=lambda e: 2 if e['t'] == 't' else 1 if e['t'] == 'k' and not e['voll'] and e['r'] <= 1.2 else 0)

def satz(e):
    """-> (Startx, Zeichenabstand mm, Breitenfaktor, [(Zeichen, Form)])"""
    z = [(c, e['st']+('Alt' if a else '')) for c, a in teile(e['s'])]; m = e['h']/100; r = e['w']/m/2
    x = 0; lo, hi = 1e9, -1e9; n = 0
    for i, (c, st) in enumerate(z):
        for l in S.zeichen(c, st)[1]:
            for px, _ in l: lo = min(lo, x+S.SB+px-r); hi = max(hi, x+S.SB+px+r); n = i
        x += S.vorschub(c, st)
    if e['x1'] is None: return e['x0']-lo*m, e['sp']*m, 1., z
    ziel = (e['x1']-e['x0'])/m; t = (ziel-(hi-lo))/max(n, 1); g = 1.
    if n == 0: t = 0.
    elif not -9 <= t <= 60: t = min(max(t, -9), 60); g = ziel/((hi-lo)+n*t)
    return e['x0']-lo*m*g, t*m, g, z
def rechts(e):
    """rechte Tintenkante in mm"""
    return max(x for l in striche(e) for x, _ in l)+e['w']/2

def striche(e):
    x, t, g, z = satz(e); m = e['h']/100; o = []; p = 0
    for c, st in z:
        for l in S.zeichen(c, st)[1]: o.append([(x+(p+(S.SB+a)*m)*g, e['y']-b*m) for a, b in l])
        p += S.vorschub(c, st)*m+t
    return o

def svg(plan, datei):
    plan = versetzt(plan)
    fam = lambda e, st: (st, round(e['w']/e['h']*100, 1))
    vorrat = {}
    for e in plan.el:
        if e['t'] == 't':
            for ch, st in satz(e)[3]: vorrat.setdefault(fam(e, st), set()).add(ch)
    from fontTools.ttLib import TTFont
    css = []
    for (st, r), zs in sorted(vorrat.items()):
        f = TTFont(io.BytesIO(S.ttf(st, r, zs))); f.flavor = 'woff2'; b = io.BytesIO(); f.save(b)
        css.append(f"@font-face{{font-family:'P8000 {st} {r}';src:url(data:font/woff2;base64,{base64.b64encode(b.getvalue()).decode()}) format('woff2')}}")
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" width="{plan.b}mm" height="{plan.h}mm" viewBox="0 0 {plan.b} {plan.h}">',
         f'<title>{escape(plan.titel)}</title><style>{"".join(css)} text{{white-space:pre}}</style><rect width="{plan.b}" height="{plan.h}" fill="#fff"/>']
    F = lambda f: '#000' if not f else '#%02x%02x%02x' % ((int(f*255),)*3)
    for eb in dict.fromkeys(e['e'] for e in plan.el):
        o.append(f'<g id="{eb}" inkscape:groupmode="layer" inkscape:label="{eb}" fill="none" stroke="#000" stroke-linecap="round" stroke-linejoin="round">')
        for e in folge(plan, eb):
            c = F(e['f'])
            if e['t'] == 'l': o.append(f'<polyline points="{" ".join(f"{x:.2f},{y:.2f}" for x, y in e["p"])}" stroke-width="{e["w"]}" stroke="{c}"{" fill='#fff'" if e.get("weiss") else f" fill='{c}'" if e.get("voll") else ""}/>')
            elif e['t'] == 'r':
                a, b, x, y = e['p']; o.append(f'<rect x="{a:.2f}" y="{b:.2f}" width="{x-a:.2f}" height="{y-b:.2f}" rx="{e["r"]}" stroke-width="{e["w"]}" stroke="{c}"/>')
            elif e['t'] == 'k': o.append(f'<circle cx="{e["p"][0]:.2f}" cy="{e["p"][1]:.2f}" r="{e["r"]}" stroke-width="{e["w"]}" fill="{c if e["voll"] else "#fff"}" stroke="{c}"/>')
            else:
                x, t, g, z = satz(e); r = f' rotate({e["rot"]})' if e['rot'] else ''
                if e['rot']: tr = f'translate({e["y"]:.2f} {x:.2f}){r} scale({g:.4f} 1)'
                else: tr = f'translate({x:.2f} {e["y"]:.2f}) scale({g:.4f} 1)'
                if e.get('dreh'): cx, cy, w = e['dreh']; tr = f'translate({cx:.2f} {cy:.2f}) rotate({w}) '+tr
                sp = []; 
                for ch, st in z:
                    if sp and sp[-1][0] == st: sp[-1][1] += ch
                    else: sp.append([st, ch])
                o.append(f'<text transform="{tr}" fill="{c}" stroke="none" font-size="{e["h"]/.7:.3f}" letter-spacing="{t:.4f}">'+''.join(f"""<tspan font-family="'P8000 {a} {fam(e, a)[1]}'">{escape(b)}</tspan>""" for a, b in sp)+'</text>')
        o.append('</g>')
    open(datei, 'w').write('\n'.join(o)+'\n</svg>\n')

def rund(m): return ('%.2f' % float(m[0])).rstrip('0').rstrip('.').replace('-0.', '-.') if abs(float(m[0])) >= .005 else '0'
def pdf(plan, datei):
    plan = versetzt(plan)
    import pymupdf
    from reportlab.pdfgen import canvas
    from reportlab.pdfbase import pdfmetrics
    from reportlab.pdfbase.ttfonts import TTFont
    for st in S.FORMEN: pdfmetrics.registerFont(TTFont('P8000-'+st, io.BytesIO(S.ttf(st, 10., S.G))))
    erg = pymupdf.open(); seite = erg.new_page(width=plan.b*MM, height=plan.h*MM)
    for eb in dict.fromkeys(e['e'] for e in plan.el):
        buf = io.BytesIO(); c = canvas.Canvas(buf, pagesize=(plan.b*MM, plan.h*MM)); c.setLineCap(1); c.setLineJoin(1)
        Y = lambda y: (plan.h-y)*MM
        for e in folge(plan, eb):
            c.setStrokeGray(e['f']); c.setFillGray(e['f'])
            if e['t'] != 't': c.setLineWidth(e['w']*MM)
            if e['t'] == 'l':
                p = c.beginPath(); p.moveTo(e['p'][0][0]*MM, Y(e['p'][0][1])); [p.lineTo(x*MM, Y(y)) for x, y in e['p'][1:]]; c.setFillGray(e['f'] if e.get('voll') else 1); c.drawPath(p, fill=1 if e.get('weiss') or e.get('voll') else 0)
            elif e['t'] == 'r':
                a, b, x, y = e['p']
                (c.roundRect(a*MM, Y(y), (x-a)*MM, (y-b)*MM, e['r']*MM) if e['r'] else c.rect(a*MM, Y(y), (x-a)*MM, (y-b)*MM))
            elif e['t'] == 'k':
                c.setFillGray(e['f'] if e['voll'] else 1); c.circle(e['p'][0]*MM, Y(e['p'][1]), e['r']*MM, fill=1)
            else:
                # sichtbar: exakte Striche; darueber unsichtbarer Text mit normalem Zeichenabstand (sonst liest die Suche 'S Y S D S')
                x, t, g, z = satz(e); m = e['h']/100; c.saveState()
                if e.get('dreh'): cx, cy, w = e['dreh']; c.translate(cx*MM, Y(cy)); c.rotate(-w); c.translate(x*MM, -e['y']*MM)
                elif e['rot']: c.translate(e['y']*MM, Y(x)); c.rotate(-e['rot'])
                else: c.translate(x*MM, Y(e['y']))
                c.setLineWidth(e['w']*MM)
                for l in striche(dict(e, y=0)):
                    p = c.beginPath(); p.moveTo((l[0][0]-x)*MM, -l[0][1]*MM); [p.lineTo((u-x)*MM, -v*MM) for u, v in l[1:]]; c.drawPath(p)
                txt = ''.join(ch for ch, _ in z); gr = e['h']/.7*MM; f = 'P8000-'+e['st']
                breit = sum(S.vorschub(ch, st)*m for ch, st in z)+t*(len(z)-1)
                o = c.beginText(0, 0); o.setTextRenderMode(3); o.setFont(f, gr)
                o.setHorizScale(100*breit*g*MM/c.stringWidth(txt, f, gr)); o.textOut(txt); c.drawText(o); c.restoreState()
        c._code = [z if 'BT' in z or z.endswith('cm') else re.sub(r'-?\d*\.\d+', rund, z) for z in c._code]   # Striche auf 0,01 pt (0,004 mm) runden, sonst ist das PDF fast doppelt so gross; Text und Drehungen bleiben
        c.showPage(); c.save()
        seite.show_pdf_page(seite.rect, pymupdf.open('pdf', buf.getvalue()), 0, oc=erg.add_ocg(eb, on=True))
    erg.set_metadata(dict(title=plan.titel, subject='Neuzeichnung nach Scan')); erg.save(datei, garbage=4, deflate=True)

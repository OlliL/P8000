"""Draws the timing diagrams out of the simulation; called by simulate.py --draw. The look is that of the S8000 WDC documents."""
import os
from html import escape

from circuit import AD, CA, CD

HERE = os.path.dirname(os.path.abspath(__file__))
LEFT, RIGHT, ROW, HEAD, WIDTH = 210, 20, 30, 56, 1100
INK, GRID, SOFT, MARK = '#1f2933', '#d9dee4', '#6b7785', '#b4441c'


def value(card, net, t):
    v, z = None, True
    for tt, vv, zz in card.trace[net]:
        if tt > t:
            break
        v, z = vv, zz
    return v, z


def diagram(card, name, title, t0, end, rows, marks=(), spans=(), tick=200):
    h = HEAD + ROW * len(rows) + 34
    x = lambda t: LEFT + (t - t0) / (end - t0) * (WIDTH - LEFT - RIGHT)

    def text(px, y, s, size=12, color=INK, anchor='start', extra=''):
        return f'<text x="{px:.1f}" y="{y:.1f}" font-size="{size}" fill="{color}" text-anchor="{anchor}"{extra}>{escape(s)}</text>'
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{h}" viewBox="0 0 {WIDTH} {h}" font-family="Arial, Helvetica, Liberation Sans, sans-serif">',
         f'<rect width="{WIDTH}" height="{h}" fill="#ffffff"/>', text(12, 20, title, 15, extra=' font-weight="bold"')]
    bottom = HEAD + ROW * len(rows)
    k = 0
    while t0 + k * tick <= end:
        o.append(f'<path d="M{x(t0 + k * tick):.1f} {HEAD - 4}V{bottom + 6}" stroke="{GRID}"/>')
        o.append(text(x(t0 + k * tick), bottom + 20, str(k * tick), 11, SOFT, 'middle'))
        k += 1
    o.append(text(12, bottom + 20, 'time in ns', 11, SOFT))
    at = {}
    for i, (nets, label, where) in enumerate(rows):
        y = HEAD + ROW * i
        hi, lo, mid = y + 6, y + 23, y + 14.5
        at[label] = y
        o += [text(12, y + 19, label), text(LEFT - 10, y + 19, where, 10, SOFT, 'end')]
        if isinstance(nets, str):
            v = value(card, nets, t0)[0]
            v = card.level(nets) if v is None else v
            d = f'M{LEFT} {hi if v else lo}'
            for t, vv, _ in card.trace[nets]:
                if t0 < t < end and vv != v:
                    d += f'H{x(t):.1f}V{hi if vv else lo}'
                    v = vv
            o.append(f'<path d="{d}H{x(end):.1f}" fill="none" stroke="{INK}" stroke-width="1.5"/>')
            continue
        cuts = sorted({t0, end} | {t for n in nets for t, _, _ in card.trace[n] if t0 < t < end})
        parts = []
        for a, b in zip(cuts, cuts[1:]):
            now = [value(card, n, (a + b) / 2) for n in nets]
            driven = [n for n, (_, z) in zip(nets, now) if not z]
            v = f'{sum((q or 0) << j for j, (q, _) in enumerate(now)):04X}' if driven else None
            if v and len(driven) == 8:
                v = v[2:]
            if parts and (parts[-1][2] == v or b - a < 3):
                parts[-1][1] = b
            else:
                parts.append([a, b, v])
        for a, b, v in parts:
            x1, x2 = x(a), x(b)
            if v is None:
                o.append(f'<path d="M{x1:.1f} {mid}H{x2:.1f}" stroke="{SOFT}" stroke-dasharray="2 2"/>')
                continue
            s = min(3, (x2 - x1) / 2)
            o.append(f'<path d="M{x1:.1f} {mid}L{x1 + s:.1f} {hi}H{x2 - s:.1f}L{x2:.1f} {mid}L{x2 - s:.1f} {lo}H{x1 + s:.1f}Z" '
                     f'fill="{"#eef3f8" if b - a > 78 else "#c9ced4"}" stroke="{INK}"/>')
            if b - a > 78 and x2 - x1 > 7 * len(v) + 4:
                o.append(text((x1 + x2) / 2, mid + 4, v, 11, anchor='middle'))
    for t, s in marks:
        o.append(f'<path d="M{x(t):.1f} {HEAD - 8}V{bottom + 4}" stroke="{MARK}" stroke-dasharray="4 3"/>')
        o.append(text(x(t), HEAD - 12, s, 11, MARK, 'middle'))
    for a, b, label, s in spans:
        y = at[label] + 27
        o.append(f'<path d="M{x(a):.1f} {y - 3}v6M{x(a):.1f} {y}H{x(b):.1f}m0 -3v6" fill="none" stroke="{MARK}"/>')
        o.append(f'<rect x="{x(b) + 3:.1f}" y="{y - 5}" width="{len(s) * 5.4:.0f}" height="11" fill="#ffffff" opacity="0.85"/>')
        o.append(text(x(b) + 4, y + 4, s, 10, MARK))
    with open(os.path.join(HERE, name), 'w') as f:
        f.write('\n'.join(o + ['</svg>']) + '\n')
    print(name)


def draw():
    from simulate import Card

    def fresh():
        c = Card(lambda a, b: b)                                # slowest parts
        c.at(c.t + 1, 'MRESET-', 'bus', 1)
        c.drivers['CINT-'] = {'chip': None}
        c.at(c.t + 1, 'CINT-', 'chip', 1)
        c.run(c.t + 400)
        for n in list(c.last):
            c.trace[n].append((c.t, c.last[n], c.floating(n)))
        return c

    def first(c, net, level, after):
        return next(t for t, v, _ in c.trace[net] if t > after and v == level)

    bus = [('AS-', 'AS-', 'X-a10'), ('DS-', 'DS-', 'X-a4'), ('R/W-', 'R/W-', 'X-a3'), (AD, 'AD0-AD15', 'bus')]
    card = [('SEL-', 'card selected', 'U16-3'), ('A1', 'A1 = load or count', 'X-a23'), ('COUNT', 'count clock', 'U15-3'), (CA, 'address of the chip', 'U5-U8')]
    # write
    c = fresh()
    t0 = c.t
    c.cycle(0xFE00, 0x0123)
    c.cycle(0xFE02, 0x4142)
    c.cycle(0xFE02, 0x4344)
    end = c.t
    w = first(c, 'WR', 1, t0)
    e = first(c, 'WR', 0, w)
    n = first(c, 'CA0', 0, e)
    diagram(c, 'write.svg', 'Loading the address 0123h, then writing two words (slowest parts)', t0, end,
            bus + card + [('WR', 'write strobe', 'U13-4'), (CD, 'data at the chip', 'module')],
            [(t0 + 500, 'address port'), (t0 + 1500, 'data port'), (t0 + 2500, 'data port')], [(e, n, 'write strobe', f'{n - e:.0f} ns until the address goes on')])
    # read
    c = fresh()
    c.memory[0x0123:0x0125] = [0x4241, 0x4443]
    c.cycle(0xFE00, 0x0123)
    t0 = c.t
    c.cycle(0xFE02)
    c.cycle(0xFE02)
    ds = first(c, 'DS-', 0, t0)
    ok = max(max([t for t, _, _ in c.trace[n] if ds < t < ds + 300], default=ds) for n in AD)
    print(f'read: data on the bus {ok - ds:.1f} ns after DS-')
    diagram(c, 'read.svg', 'Reading two words (slowest parts)', t0, c.t, bus + card + [('RD', 'read strobe', 'U13-2'), (CD, 'data at the chip', 'module')],
            [], [(ds, ok, 'AD0-AD15', f'{ok - ds:.0f} ns')], 100)
    # interrupt
    c = fresh()
    c.cycle(0xFE05, 0x0101, word=False)
    t0 = c.t
    c.at(t0 + 150, 'CINT-', 'chip', 0)
    c.run(t0 + 500)
    a = c.t
    c.cycle(0x0000, status=7, ds=600)
    b = c.t
    c.cycle(0xFE05, 0x0000, word=False)
    c.run(c.t + 100)
    ds = first(c, 'DS-', 0, a)
    ok = max(max([t for t, _, _ in c.trace[n] if ds < t < ds + 250], default=ds) for n in AD[:8])
    print(f'vector on the bus {ok - ds:.1f} ns after DS-')
    diagram(c, 'interrupt.svg', 'Request, acknowledge and switching off (slowest parts, times between the steps shortened)', t0, c.t,
            [('CINT-', 'INT- of the chip', 'EXT2-22'), ('ENABLE', 'enable flip-flop', 'U17-5'), ('B_IEI', 'B_IEI', 'X-a24'), ('VI-', 'VI-', 'X-a6'), ('B_IEO', 'B_IEO', 'X-c24'),
             ('VIACK-', 'VI acknowledge cycle', 'U1-7')] + bus[1:],
            [(t0 + 150, 'packet has come'), ((a + b) / 2, 'CPU asks for the vector'), (b + 500, 'interrupt routine: 0 to control')])

#!/usr/bin/env python3
"""Draws layout.svg and, mirrored, layout_solder.svg: rough placement of the parts on a Eurocard with hole grid, cut to the width of the DRAM card.

    python3 layout.py

Column/row count the holes of the cut card, 55 x 39, column 1 on the left, row 1 at the bus connector. The look is that of
S8000_WDC_Emulator/ASSEMBLY.pdf in the S8000 repository.
"""
import os

from circuit import BUS, PARTS, PASSIVE, TYPES

HERE = os.path.dirname(os.path.abspath(__file__))
P = 16                                                          # pixels for 2.54 mm
COLS, ROWS, CUT_L, CUT_R = 55, 39, 3, 4                         # a Eurocard has 62 x 39 holes
MARGIN_X, MARGIN_Y = 1.25 / 2.54, 0.47 / 2.54                   # what is left of 160 x 100 mm outside the grid
X0, TOP = 40 + (CUT_L + MARGIN_X) * P, 96
BOTTOM = TOP + (ROWS + 2 * MARGIN_Y) * P
RIGHT = X0 + COLS * P
W, H = RIGHT + (CUT_R + MARGIN_X) * P + 40, BOTTOM + 128
INK, SOFT, RED, NAME = '#1f2933', '#8a949e', '#d40000', '#00008b'
YELLOW, BLUE, GREEN = '#ffffdc', '#e3f1fb', '#e2f3e6'

# reference: (column of pin 1, lowest row); pin 1 is at the top left
ICS = {'U9': (4, 7), 'U10': (10, 7),
       'U11': (19, 6), 'U3': (25, 6), 'U2': (31, 6), 'U1': (37, 8), 'U4': (43, 8), 'U18': (49, 9),
       'U5': (19, 19), 'U6': (25, 19), 'U12': (31, 17), 'U16': (37, 19), 'U13': (43, 19), 'U15': (49, 19),
       'U7': (19, 29), 'U8': (25, 29), 'U14': (31, 30), 'U17': (37, 30)}
# name: (first column, first row, columns, rows, pins as (column, row), text)
SMALL = {'RN1': (17, 20, 1, 9, None, '47k'), 'RN2': (17, 29, 1, 9, None, '47k'), 'RN3': (43, 33, 5, 1, None, '10k'),
         'R1': (43, 31, 5, 1, [(43, 31), (47, 31)], '4k7'), 'R2': (43, 30, 5, 1, [(43, 30), (47, 30)], '4k7'), 'R3': (43, 29, 5, 1, [(43, 29), (47, 29)], '47k'),
         'J1': (43, 35, 1, 2, None, ''), 'J2': (44, 35, 1, 2, None, ''), 'J3': (45, 35, 1, 2, None, ''), 'J4': (46, 35, 1, 2, None, ''),
         'U19': (49, 29, 5, 3, [(50, 29), (51, 29), (52, 29)], '3.3 V'), 'C1': (49, 34, 2, 2, [(49, 34), (50, 34)], '47µ'), 'C2': (52, 34, 2, 2, [(52, 34), (53, 34)], '47µ'),
         'C21': (14, 19, 3, 1, [(14, 19), (16, 19)], '100n'), 'TP': (43, 38, 10, 1, None, '')}
EXT = 3, 25                                                     # column of EXT1 pin 1, row of the pins 1 and 2


def x(col):
    return X0 + (col - 0.5) * P


def y(row):
    return BOTTOM - (row - 0.5 + MARGIN_Y) * P


out, taken, drawn = [], {}, set()
mirror = False


def ic_holes(col, row, half):
    """holes of pin 1, 2, ... of a DIP case"""
    return [(col, row + half - 1 - k) for k in range(half)] + [(col + 3, row + k) for k in range(half)]


def small_holes(col, row, cols, rows, pins):
    return pins or [(c, r) for r in reversed(range(row, row + rows)) for c in range(col, col + cols)]


def holes():
    """pin => hole (column, row), for every pin on the card"""
    at = {}
    for ref, (col, row) in ICS.items():
        half = max(TYPES[PARTS[ref][0]][2]) // 2
        at.update({f'{ref}-{k + 1}': h for k, h in enumerate(ic_holes(col, row, half))})
        at.update({f'C{int(ref[1:]) + 2}-1': (col + 4, row + half - 1), f'C{int(ref[1:]) + 2}-2': (col + 4, row + half - 3)})
    for ref, (*box, _) in SMALL.items():
        at.update({f'{ref}-{k + 1}': h for k, h in enumerate(small_holes(*box))})
        assert len(small_holes(*box)) == len(PASSIVE[ref][1]), ref
    at.update({f'X-{line}{n}': (38 - n, 2 + k) for k, line in enumerate('abc') for n in range(1, 33)})
    at.update({f'EXT{e + 1}-{p}': (EXT[0] + 11 * e + (p - 1) % 2, EXT[1] + (p - 1) // 2) for e in (0, 1) for p in range(1, 27)})
    assert len(set(at.values())) == len(at), 'two pins share a hole'
    return at


def text(px, py, s, size=11, color=INK, anchor='middle', bold=False, turn=False):
    t = f'rotate(-90 {px:.1f} {py:.1f})' if turn else ''
    if mirror:                                                  # the whole card is mirrored, the writing is turned back
        t = f'translate({2 * (px - 0.35 * size * turn):.1f} 0) scale(-1 1) {t}'
        anchor = {'start': 'end', 'end': 'start'}.get(anchor, anchor)
    t = f' transform="{t}"' if t else ''
    b = ' font-weight="bold"' if bold else ''
    out.append(f'<text x="{px:.1f}" y="{py:.1f}" font-size="{size}" fill="{color}" text-anchor="{anchor}"{b}{t}>{s}</text>')


def rect(px, py, w, h, fill, stroke=INK, sw=1.0, extra=''):
    out.append(f'<rect x="{px:.1f}" y="{py:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{extra}/>')


def body(col, row, cols, rows, fill):
    rect(x(col) - 0.45 * P, y(row + rows - 1) - 0.45 * P, (cols - 0.1) * P, (rows - 0.1) * P, fill)


def pin(col, row, first=False, used=True):
    drawn.add((col, row))
    out.append(f'<circle cx="{x(col):.1f}" cy="{y(row):.1f}" r="5" fill="{RED if first else "#1a1a1a" if used else "#b9bdc1"}"/>')


def take(name, cells):
    for c in cells:
        assert 2 <= c[0] <= COLS - 1 and 1 <= c[1] <= ROWS, f'{name} is outside or in the guide rail: {c}'
        assert c not in taken, f'{name} and {taken[c]} share the hole {c}'
        taken[c] = name


def area(col, row, cols, rows):
    return [(c, r) for c in range(col, col + cols) for r in range(row, row + rows)]


def card():
    # what is cut off
    for px, w, n in ((40, X0 - 40, CUT_L), (RIGHT, W - 40 - RIGHT, CUT_R)):
        rect(px, TOP, w, BOTTOM - TOP, '#eceef0', SOFT, 1, ' stroke-dasharray="5 4"')
        text(px + w / 2 + 4, (TOP + BOTTOM) / 2, f'cut off: {n} columns of holes and the edge, {w / P * 2.54:.1f} mm', 12, SOFT, turn=True)
    rect(X0, TOP, RIGHT - X0, BOTTOM - TOP, '#ffffff', INK, 2)
    for col in (1, COLS):
        rect(x(col) - P / 2, TOP, P, BOTTOM - TOP, '#fdf1d8', 'none')
    out.append('<path d="' + ''.join(f'M{x(c) - 0.7:.1f} {y(r):.1f}h1.4' for c in range(1, COLS + 1) for r in range(1, ROWS + 1)) + '" stroke="#b9c2cb" stroke-width="1.4"/>')
    for c in range(5, COLS, 5):
        text(x(c), TOP - 6, str(c), 9, SOFT)
    for r in range(5, ROWS, 5):
        text(X0 - 5, y(r) + 3, str(r), 9, SOFT, 'end')
        text(RIGHT + 5, y(r) + 3, str(r), 9, SOFT, 'start')
    text(X0 + (RIGHT - X0) / 2, TOP - 24, 'outer edge: the network cable leaves here', 12, bold=True)


def connector():
    take('bus connector', area(4, 1, 36, 4))
    rect(x(3.4), y(1) - 0.45 * P, 36.2 * P, BOTTOM - y(1) + 0.45 * P + 34, '#f1f3f5')
    for col in (4, 39):
        out.append(f'<circle cx="{x(col):.1f}" cy="{y(1):.1f}" r="{1.4 / 2.54 * P:.1f}" fill="#ffffff" stroke="{RED}" stroke-width="1.5"/>')
    for k, line in enumerate('abc'):
        for n in range(1, 33):
            pin(38 - n, 2 + k, line == 'a' and n == 1, f'{line}{n}' in BUS)
        text(x(38) + 2, y(2 + k) + 4, line, 11, NAME, bold=True)
    text(x(21.5), BOTTOM + 23, 'X: 96 pins, angled, into X13', 13, NAME, bold=True)
    text(x(6), BOTTOM + 14, '32', 11, NAME)
    text(x(37), BOTTOM + 14, '1', 11, NAME)


def ic(ref, col, row):
    kind = PARTS[ref][0]
    half = max(TYPES[kind][2]) // 2
    take(ref, area(col, row, 5, half))                          # the fifth column is for the capacitor
    body(col, row, 4, half, YELLOW)
    for k, h in enumerate(ic_holes(col, row, half)):
        pin(*h, k == 0)
    text(x(col + 1.1) + 4, y(row + (half - 1) / 2), ref, 14, NAME, bold=True, turn=True)
    text(x(col + 2.1) + 3, y(row + (half - 1) / 2), kind, 9.5, turn=True)
    body(col + 4, row + half - 3, 1, 3, BLUE)
    pin(col + 4, row + half - 1, True)
    pin(col + 4, row + half - 3)
    text(x(col + 4) + 3, y(row + half - 2), f'C{int(ref[1:]) + 2}', 8, NAME, bold=True, turn=True)


def module():
    """Measures of the user manual, page 13, in units of 2.54 mm; seen from above, the pins are on its lower side."""
    c, r = EXT
    left, low = c - 1.25, r + 12 + 2.05 - 18.5
    take('module', [q for q in area(2, 21, 15, 19)])
    rect(x(left), y(low + 18.5), 14.5 * P, 18.5 * P, GREEN, INK, 1.5)
    for first, second, name in ((c, c + 1, 'EXT1'), (c + 11, c + 12, 'EXT2')):
        for k in range(13):
            pin(first, r + k, k == 0)
            pin(second, r + k)
        text(x((first + second) / 2), y(r) + 20, name, 11, NAME, bold=True)
    mid = c + 6
    rect(x(mid - 3.6), y(low + 18.5 + 1.8), 7.2 * P, 8.6 * P, '#dfe3e7', INK, 1.3)
    text(x(mid), y(r + 10), 'RJ45', 14, NAME, bold=True)
    rect(x(mid - 3.8), y(low + 3.7), 7.6 * P, 3.4 * P, '#c9ced4', INK, 1)
    text(x(mid), y(low + 2) + 4, 'UEXT (free)', 10)
    text(x(mid), y(r + 4.6), 'MOD-', 12, NAME, bold=True)
    text(x(mid), y(r + 3.6), 'ENC624J600', 12, NAME, bold=True)
    text(x(mid), y(r + 2.3), 'in sockets,', 10)
    text(x(mid), y(r + 1.5), 'pins below', 10)


def small(name, col, row, cols, rows, pins, value):
    take(name, area(col, row, cols, rows))
    body(col, row, cols, rows, YELLOW if name == 'U19' else BLUE)
    for k, (c, r) in enumerate(small_holes(col, row, cols, rows, pins)):
        pin(c, r, k == 0)
    if name == 'U19':
        text(x(51), y(30.4), 'U19 3.3 V', 11, NAME, bold=True)
    elif name[:2] == 'RN' and rows > 1:
        text(x(col) + 17, y(row + rows / 2 - 0.5), f'{name} {value}', 9.5, NAME, bold=True, turn=True)
    elif name[0] == 'J':
        text(x(col), y(row) + 18, name, 9.5, NAME, bold=True)
    elif name == 'TP':
        text(x(col + cols - 1) + 11, y(row) + 4, 'TP', 9.5, NAME, 'start', True)
    elif name == 'C21':
        text(x(col + 1), y(row) + 4, name, 9, NAME, bold=True)
    elif name[0] == 'C':
        text(x(col + 0.5), y(row + 1) + 5, f'{name} {value}', 9, NAME, bold=True)
    elif name == 'RN3':
        text(x(col + cols) - 4, y(row) + 4, f'{name} {value}', 9.5, NAME, 'start', True)
    else:
        text(x(col + 2), y(row) + 4, f'{name} {value}', 9.5, NAME, bold=True)


def draw(name, solder):
    global mirror
    mirror = solder
    for store in (out, taken, drawn):
        store.clear()
    card()
    connector()
    assert set(ICS) == set(PARTS), 'an IC is missing'
    for ref, (c, r) in ICS.items():
        ic(ref, c, r)
    module()
    for ref, data in SMALL.items():
        small(ref, *data)
    assert drawn == set(holes().values()), 'the picture and the list of holes differ'
    body_ = '\n'.join(out)
    out.clear()
    mirror = False
    text(40, 28, f'P8000 Ethernet card: {"SOLDER SIDE, mirrored" if solder else "COMPONENT SIDE"} (bus connector at the bottom)', 17, anchor='start', bold=True)
    text(40, 48, 'Eurocard with hole grid 2.54 mm, cut from 160 to 140 mm. Holes are named column/row, as in WIRING.md. Pin 1 is red.', 12, anchor='start')
    for k, s in enumerate(('C3 to C20 = 100 nF, one for each IC; C21 = 100 nF at 3.3 V. RN1, RN2, R3: 47k to ground; RN3: 10k for the jumpers J1 to J4; R1, R2: strobes; TP: test points.',
                           'Yellow strips on the left and right: guide rails, no parts and no solder there. Red circles: drill to 2.8 mm. Grey pins of the connector stay free.',
                           'Bus connector: pin 32 is 14 mm from the edge beside it, pin 1 is 47 mm from the other. Hold the DRAM card against it before sawing.')):
        text(40, BOTTOM + 62 + 18 * k, s, 12, anchor='start')
    group = f'<g transform="translate({W:.1f} 0) scale(-1 1)">\n{body_}\n</g>' if solder else body_
    with open(os.path.join(HERE, name), 'w') as f:
        f.write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W:.0f}" height="{H:.0f}" viewBox="0 0 {W:.0f} {H:.0f}" '
                'font-family="Arial, Helvetica, Liberation Sans, sans-serif">\n<rect width="100%" height="100%" fill="#ffffff"/>\n' + group + '\n' + '\n'.join(out) + '\n</svg>\n')


if __name__ == '__main__':
    draw('layout.svg', False)
    draw('layout_solder.svg', True)
    print(f'layout.svg, layout_solder.svg: {len(ICS)} ICs, no hole used twice; card {(RIGHT - X0) / P * 2.54:.1f} x {(BOTTOM - TOP) / P * 2.54:.1f} mm')

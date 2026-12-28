#!/usr/bin/env python3
"""Draws the block, state and sequence diagrams of ../HARDWARE.md (based on SysML).

    python3 figures.py          the timing diagrams come from simulate.py --draw

The class Svg and the look are taken from the S8000 repository, CircuitDiagrams/S8000_WDC/theory/figures.py.
"""
import os
import re
from html import escape

HERE = os.path.dirname(os.path.abspath(__file__))
INK, SOFT, DATA, ADDR = '#1f2933', '#5f6b78', '#1f6fb2', '#c0392b'
BUS, CARD, CHIP, OUT = '#e3eefa', '#fdf1d8', '#e2f3e6', '#f1f3f5'


class Svg:
    def __init__(self, w, h, title):
        self.behind = None                              # where the text backgrounds go, if not in place
        self.o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" '
                  'font-family="Arial, Helvetica, Liberation Sans, sans-serif">', f'<rect width="{w}" height="{h}" fill="#ffffff"/>']
        self.text(20, 28, title, 16, bold=True)

    def text(self, x, y, s, size=12, color=INK, anchor='start', bold=False, back=False):
        if back:                                        # white background, so that lines do not cross the text
            w = len(s) * size * 0.56
            x0 = {'start': x, 'middle': x - w / 2, 'end': x - w}[anchor]
            (self.o if self.behind is None else self.behind).append(f'<rect x="{x0 - 2:.1f}" y="{y - size + 1:.1f}" width="{w + 4:.1f}" height="{size + 1}" fill="#ffffff"/>')
        weight = ' font-weight="bold"' if bold else ''
        s = re.sub(r'[*]{2}(.+?)[*]{2}', rf'<tspan font-weight="bold" fill="{INK}">\1</tspan>', escape(s))
        self.o.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" text-anchor="{anchor}"{weight}>{s}</text>')

    def label(self, x, y, *s, color=INK, anchor='middle', back=False):
        for k, a in enumerate(s):
            self.text(x, y + 14 * k, a, 11, color, anchor, bold=color != INK, back=back)

    def rect(self, x, y, w, h, fill, stroke=INK, sw=1.3, r=0, dash=''):
        d = f' stroke-dasharray="{dash}"' if dash else ''
        self.o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')

    def head(self, x, y, d, color, s):
        a = {'r': ((-2 * s, -s), (-2 * s, s)), 'l': ((2 * s, -s), (2 * s, s)), 'd': ((-s, -2 * s), (s, -2 * s)), 'u': ((-s, 2 * s), (s, 2 * s))}[d]
        self.o.append(f'<path d="M{x} {y}L{x + a[0][0]} {y + a[0][1]}L{x + a[1][0]} {y + a[1][1]}Z" fill="{color}"/>')

    def line(self, pts, data=False, start=False, end=True, dash='', color=None, halo=False):
        """Orthogonal connection; data = wide line, halo = passes over another line."""
        c, w, s = (DATA, 5, 7) if data else (INK, 1.5, 4)
        color = color or c

        def dirn(a, b):
            return ('r' if b[0] > a[0] else 'l') if a[1] == b[1] else ('d' if b[1] > a[1] else 'u')
        p = [list(q) for q in pts]
        step = {'r': (1, 0), 'l': (-1, 0), 'd': (0, 1), 'u': (0, -1)}
        d1, d2 = dirn(pts[1], pts[0]), dirn(pts[-2], pts[-1])
        if start:
            p[0] = [p[0][k] - step[d1][k] * 2 * s for k in (0, 1)]
        if end:
            p[-1] = [p[-1][k] - step[d2][k] * 2 * s for k in (0, 1)]
        d = f' stroke-dasharray="{dash}"' if dash else ''
        path = 'L'.join(f'{a} {b}' for a, b in p)
        if halo:
            self.o.append(f'<path d="M{path}" fill="none" stroke="#ffffff" stroke-width="{w + 8}"/>')
        self.o.append(f'<path d="M{path}" fill="none" stroke="{color}" stroke-width="{w}"{d}/>')
        if start:
            self.head(*pts[0], d1, color, s)
        if end:
            self.head(*pts[-1], d2, color, s)

    def block(self, x, y, w, h, fill, name, lines, parts=''):
        self.rect(x, y, w, h, fill, r=4)
        ty = y + h / 2 - (len(lines) + bool(parts)) * 8 + 4
        self.text(x + w / 2, ty, name, 13.5, anchor='middle', bold=True)
        for k, s in enumerate(lines):
            self.text(x + w / 2, ty + 18 + 16 * k, s, 11.5, anchor='middle')
        if parts:
            self.text(x + w / 2, ty + 20 + 16 * len(lines), parts, 10, SOFT, 'middle')

    def port(self, x, y):
        self.rect(x - 6, y - 6, 12, 12, '#ffffff')

    def dot(self, x, y):
        self.o.append(f'<circle cx="{x}" cy="{y}" r="3.5" fill="{INK}"/>')

    def save(self, name):
        if self.behind is not None:
            k = self.o.index('<!-- behind -->')
            self.o[k:k + 1] = self.behind
        with open(os.path.join(HERE, name), 'w') as f:
            f.write('\n'.join(self.o + ['</svg>']) + '\n')
        print(name)


def system():
    g = Svg(1180, 560, 'The Ethernet card in the P8000')
    g.rect(30, 50, 860, 440, 'none', SOFT, 1.5, dash='7 4')
    g.text(42, 70, 'P8000', 13, SOFT, bold=True)
    g.block(60, 90, 190, 100, OUT, '16 bit board', ['Z8001, 4 MHz', 'WEGA with the driver'])
    g.rect(60, 250, 800, 34, '#ffffff', INK, 1.5)
    g.text(590, 272, 'memory bus of the 16 bit board, connectors X9 to X13', 13, anchor='middle', bold=True)
    g.line([(110, 190), (110, 250)], True, True)
    g.label(124, 224, 'addresses, data', color=DATA, anchor='start')
    # slots
    for x, w, name, lines, fill in ((60, 330, 'X13: Ethernet card', [], CARD), (410, 130, 'X12: clock card', ['short, ends before', 'the module'], OUT), (550, 80, 'X11', ['DRAM'], OUT), (640, 80, 'X10', ['empty'], '#ffffff')):
        if lines:
            g.block(x, 330, w, 100, fill, name, lines)
    g.rect(60, 330, 330, 140, CARD, r=4)
    g.text(75, 351, 'X13: Ethernet card', 13.5, bold=True)
    g.label(75, 370, 'three ports, counters,', 'interrupt, 3.3 V', anchor='start')
    g.block(225, 362, 150, 94, CHIP, 'Module', ['MOD-ENC624J600', 'controller, 24 KB,', 'PHY, RJ45'])
    g.rect(730, 330, 130, 100, '#ffffff', SOFT, 1.3, r=4, dash='5 4')
    g.text(795, 372, 'X9: keep free', 13, anchor='middle', bold=True)
    g.label(795, 392, 'c24 = TESTDATA-')
    for x in (130, 475, 590):
        g.line([(x, 284), (x, 330)], True, True)
    g.label(144, 314, 'words, crossed', color=DATA, anchor='start')
    # chain
    g.line([(300, 190), (300, 330)], halo=True)
    g.line([(250, 140), (300, 140), (300, 190)], end=False)
    g.label(310, 160, 'IEI: priority chain, comes from the devices of the board', '(serial lines and others), which go first; the Ethernet card is the last on VI', anchor='start')
    # outside
    g.block(960, 362, 190, 94, OUT, 'Ethernet switch', ['10 Mbit/s,', 'full duplex'])
    g.line([(375, 446), (405, 446), (405, 470), (930, 470), (930, 409), (960, 409)], True, False)
    g.line([(405, 470), (930, 470)], True, end=False)
    g.head(375, 446, 'l', DATA, 7)
    g.label(660, 460, 'network cable', color=DATA)
    y = 530
    g.line([(60, y), (120, y)], True, True)
    g.text(130, y + 4, 'data', 11)
    g.line([(190, y), (250, y)])
    g.text(260, y + 4, 'signal', 11)
    for x, c, s in ((330, CARD, 'to be built'), (440, CHIP, 'bought, ready'), (560, OUT, 'is there already')):
        g.rect(x, y - 8, 20, 15, c)
        g.text(x + 27, y + 4, s, 11)
    g.save('system.svg')


def board():
    g = Svg(1420, 900, 'Ethernet card: internal block diagram')
    g.rect(190, 50, 960, 780, 'none', SOFT, 1.5, dash='7 4')
    g.text(202, 70, 'Ethernet card', 13, SOFT, bold=True)
    # data
    g.line([(130, 160), (480, 160)], True, True)
    g.label(300, 149, 'AD0-AD15', color=DATA)
    g.line([(690, 160), (1210, 160)], True, True)
    g.label(950, 149, 'D0-D15, bytes crossed', color=DATA)
    g.line([(240, 160), (240, 320), (480, 320)], True, color=ADDR)
    g.label(360, 309, 'AD0-AD13: start address', color=ADDR)
    g.line([(690, 320), (1210, 320)], True, color=ADDR)
    g.label(1067, 309, 'A0-A13: chip address', color=ADDR)
    # addresses to the decoder
    g.line([(130, 480), (480, 480)], True, color=ADDR)
    g.label(300, 469, 'A0-A15', color=ADDR)
    g.line([(130, 515), (480, 515)])
    g.label(300, 508, 'ST0-ST3, R/W-, B/W-')
    # decoder -> ports
    g.line([(690, 485), (790, 485)])
    g.label(740, 478, 'selected')
    g.line([(130, 560), (860, 560), (860, 540)])
    g.label(300, 553, 'DS-')
    # strobes
    g.line([(930, 470), (1210, 470)])
    g.label(1066, 463, 'read strobe, write strobe')
    g.line([(840, 440), (840, 225), (585, 225), (585, 210)], halo=True)
    g.label(760, 218, 'enable')
    g.line([(890, 440), (890, 400), (585, 400), (585, 370)], halo=True)
    g.label(745, 393, 'count clock: after each access')
    # interrupt
    g.line([(830, 540), (830, 600), (585, 600), (585, 640)], halo=True)
    g.label(700, 593, 'write control port')
    g.line([(130, 665), (480, 665)])
    g.label(300, 658, 'MRESET-: off')
    g.line([(240, 330), (240, 685), (480, 685)], halo=True)
    g.label(300, 700, 'AD0: on, off')
    g.line([(690, 675), (790, 675)])
    g.label(740, 668, 'enabled')
    g.line([(1210, 660), (930, 660)])
    g.label(1035, 653, 'INT-: something happened')
    g.line([(860, 710), (860, 740), (130, 740)], halo=True)
    g.label(300, 733, 'VI-: request')
    g.line([(130, 775), (900, 775), (900, 710)], halo=True)
    g.label(300, 768, 'B_IEI')
    g.line([(915, 710), (915, 805), (130, 805)], halo=True)
    g.label(300, 798, 'B_IEO')
    # vector
    g.line([(960, 560), (960, 250), (210, 250), (210, 168)], True, color=DATA, halo=True)
    g.label(975, 545, 'vector, status', color=DATA, anchor='start')
    # power
    g.line([(130, 860), (1040, 860), (1040, 800)], halo=True)
    g.label(300, 853, '+5 V')
    g.line([(1120, 770), (1210, 770)])
    g.label(1180, 763, '3.3 V')
    # blocks
    g.block(20, 90, 110, 790, OUT, 'Bus', ['connector', 'X13'])
    g.block(1210, 90, 190, 740, CHIP, 'Module', ['MOD-ENC624J600', '', 'packet memory,', 'registers, MAC, PHY,', 'crystal, RJ45'], 'EXT1, EXT2')
    g.block(480, 110, 210, 100, BUS, 'Data transceivers', ['first byte to D0-D7,', 'second to D8-D15'], 'U9, U10')
    g.block(480, 270, 210, 100, CARD, 'Address counters', ['A1 = 0: load', 'A1 = 1: count'], 'U5-U8')
    g.block(480, 440, 210, 100, BUS, 'Address comparison', ['base FE00 or FE40,', 'standard I/O only'], 'U1-U3, U16, J1')
    g.block(790, 440, 140, 100, BUS, 'Ports', ['makes the', 'strobes'], 'U4, U13-U16')
    g.block(480, 640, 210, 70, CARD, 'Enable flip-flop', ['bit 0 of the control port'], 'U17')
    g.block(790, 640, 140, 70, CARD, 'Request, chain', [], 'U13-U15, U18')
    g.block(945, 560, 150, 70, CARD, 'Vector, status', ['two bus drivers'], 'U11, U12, J2-J4')
    g.block(960, 740, 160, 60, CARD, 'Regulator', ['3.3 V'], 'U19')
    for y in (160, 480, 515, 560, 665, 740, 775, 805, 860):
        if y < 830:
            g.port(190, y)
    for y in (160, 320, 470, 660, 770):
        g.port(1150, y)
    y = 885
    for x, w, c, s in ((560, True, DATA, 'data'), (680, True, ADDR, 'address'), (820, False, INK, 'control')):
        g.line([(x, y), (x + 50, y)], w, color=c)
        g.text(x + 58, y + 4, s, 11)
    for x, c, s in ((940, BUS, 'bus side'), (1030, CARD, 'own logic'), (1125, CHIP, 'module')):
        g.rect(x, y - 8, 20, 14, c)
        g.text(x + 26, y + 4, s, 11)
    g.save('board.svg')


def states():
    g = Svg(1240, 400, 'Interrupt of the card: state diagram')

    def state(x, y, w, h, name, lines, fill):
        g.rect(x, y, w, h, fill, r=16)
        y += (h - 18 * len(lines)) / 2 + 2
        g.text(x + w / 2, y, name, 14, INK, 'middle', bold=True)
        for k, a in enumerate(lines):
            g.text(x + w / 2, y + 20 + 16 * k, a, 11.5, INK, 'middle')
    g.rect(420, 60, 780, 190, '#f6f9fb', SOFT, 1, r=6)
    g.text(432, 81, 'Enabled', 13, bold=True)
    g.text(495, 81, 'flip-flop = 1', 11, SOFT)
    g.o.append(f'<circle cx="26" cy="175" r="7" fill="{INK}"/>')
    g.line([(33, 175), (60, 175)])
    state(60, 130, 230, 90, 'Off', ['VI- high, whatever the chip does', 'netproc empties the chip'], OUT)
    state(450, 130, 230, 90, 'Waiting', ['VI- high, IEO follows IEI', 'no packet, nothing to report'], CARD)
    state(930, 130, 240, 90, 'Requesting', ['VI- low while IEI is high', 'IEO low'], CARD)
    g.line([(290, 160), (450, 160)])
    g.label(370, 124, '**Driver:** writes 1', 'to the control port')
    g.line([(680, 160), (930, 160)])
    g.label(805, 124, '**Chip:** INT- goes low,', 'a packet has come or is sent')
    g.line([(930, 195), (680, 195)])
    g.label(805, 212, '**Chip:** cause is gone')
    g.line([(1050, 220), (1050, 300), (175, 300), (175, 220)])
    g.label(620, 292, '**Interrupt routine:** has got the vector, writes 0 to the control port and wakes netproc')
    g.text(60, 330, 'BUS MRESET- leads from every state to "Off", also at power on.', 11.5)
    y = 370
    g.o.append(f'<circle cx="67" cy="{y}" r="7" fill="{INK}"/>')
    g.text(84, y + 4, 'after a reset', 11)
    g.rect(190, y - 11, 40, 22, CARD, r=8)
    g.text(240, y + 4, 'state', 11)
    g.line([(300, y), (350, y)])
    g.text(360, y + 4, 'change of state, with the one who causes it', 11)
    g.save('interrupt_states.svg')


def receive():
    names = [('Interrupt', 'routine', OUT), ('netproc', '', OUT), ('Main', 'memory', OUT), ('Flip-flop,', 'request', CARD), ('Counters', '', CARD), ('ENC624J600', '', CHIP), ('Network', '', OUT)]
    X = [190 + 165 * k for k in range(7)]
    ISR, NET, MEM, REQ, CNT, ENC, LAN = X
    H = 860
    g = Svg(1270, H, 'A packet comes in: sequence diagram')
    for x, (a, b, c) in zip(X, names):
        g.rect(x - 54, 48, 108, 42, c, r=4)
        for k, s in enumerate((a, b) if b else (a,)):
            g.text(x, (66 if b else 74) + 16 * k, s, 12.5, anchor='middle', bold=True)
        g.o.append(f'<path d="M{x} 90V{H - 50}" stroke="#9aa5b1" stroke-dasharray="5 4"/>')
    g.o.append('<!-- behind -->')
    g.behind = []

    def active(x, a, b, fill):
        g.rect(x - 5, a, 10, b - a, fill, sw=1)

    def msg(a, b, y, t, data=False, reply=False, dx=0):
        s = 5 if a < b else -5
        g.line([(a + s, y), (b - s, y)], data, dash='6 4' if reply else '')
        g.text((a + b) / 2 + dx, y - (9 if data else 6), t, 11, DATA if data else INK, 'middle', back=True)

    def phase(y, n, *t):
        g.o.append(f'<path d="M20 {y}H1250" stroke="#d9dee4"/>')
        g.text(20, y + 22, n, 13, bold=True)
        for k, s in enumerate(t):
            g.text(20, y + 38 + 14 * k, s, 10.5, SOFT)

    def frame(y1, y2, t, kind, x1=NET - 40, x2=ENC + 45):
        g.rect(x1, y1, x2 - x1, y2 - y1, 'none', SOFT, 1.2)
        g.o.append(f'<path d="M{x1} {y1}h46v12l-8 8h-38Z" fill="#ffffff" stroke="{SOFT}"/>')
        g.text(x1 + 8, y1 + 14, kind, 11, bold=True)
        g.text(x1 + 54, y1 + 14, t, 11, SOFT, back=True)
    phase(105, 'Report', 'a few', 'instructions')
    phase(320, 'Fetch', 'as soon as netproc', 'gets the CPU')
    phase(700, 'Ready again')
    for x, c, spans in ((ISR, OUT, ((172, 296),)), (NET, OUT, ((288, 760),)), (REQ, CARD, ((158, 256), (735, 752))),
                        (CNT, CARD, ((372, 388), (437, 453), (468, 540), (577, 593), (612, 628))), (ENC, CHIP, ((118, 165), (398, 412), (478, 540), (612, 660))), (MEM, OUT, ((486, 540),))):
        for a, b in spans:
            active(x, a, b, c)
    msg(LAN, ENC, 130, 'packet, 1.2 ms', True)
    msg(ENC, REQ, 160, 'INT- low')
    msg(REQ, ISR, 184, 'VI-, then the vector F0 in the acknowledge cycle')
    msg(ISR, REQ, 248, '0 to the control port: request ends', dx=-20)
    msg(ISR, NET, 290, 'wakes it')
    msg(NET, CNT, 380, 'address port: register', dx=-80)
    msg(ENC, NET, 408, 'data port: which causes, how many packets', reply=True, dx=-60)
    frame(330 + 92, 668, 'for each packet', 'loop')
    msg(NET, CNT, 446, 'address port: start of the packet', dx=-60)
    msg(CNT, ENC, 484, 'address + 1 per word', dx=0)
    msg(ENC, MEM, 516, 'data port with inir: head, then the packet, 1.9 ms', True, dx=20)
    frame(546, 600, '[packet crosses the end of the ring]', 'opt', NET - 25, ENC + 30)
    msg(NET, CNT, 586, 'address port: start of the ring, then the rest with a second inir', dx=60)
    msg(NET, CNT, 620, 'address port: register', dx=-80)
    msg(NET, ENC, 652, 'data port: room is free again, one packet less', dx=-60)
    msg(NET, REQ, 744, '1 to the control port: next request allowed')
    g.text(REQ + 14, 742, 'Has another packet come meanwhile, INT- is still low', 11)
    g.text(REQ + 14, 757, 'and the card requests again at once: nothing gets lost.', 11)
    y = H - 22
    for x, k, s in ((190, {}, 'command or signal'), (400, {'dash': '6 4'}, 'answer'), (550, {'data': True}, 'data')):
        g.line([(x, y), (x + 60, y)], **k)
        g.text(x + 68, y + 4, s, 11)
    g.text(680, y + 4, 'bar on a line: this part is active', 11)
    g.save('receive.svg')


if __name__ == '__main__':
    system()
    board()
    states()
    receive()

#!/usr/bin/env python3
"""Runs the circuit of circuit.py: does it do what REQUIREMENTS.md asks for, at every speed of the parts?

    python3 simulate.py [runs]      checks, default 200 runs with random delays
    python3 simulate.py --draw      also draws the timing diagrams

Delays are between the smallest and the largest value of the data sheets (Texas Instruments, 4.5 V, -40 to 85 degrees), chosen anew
for every output in every run. The bus follows the Z8001 with 4 MHz; the chip is a model of its data sheet (PSP mode 3). Times in ns.
"""
import collections
import heapq
import multiprocessing
import os
import random
import sys

from circuit import AD, BUS, CA, CD, EXT2, PARTS, PULL, check, pins

HERE = os.path.dirname(os.path.abspath(__file__))
# (from, to) in ns
DELAY = {'74AHCT138': (1, 13), '74HCT688': (2, 42), '74HCT163': (2, 53), '74AHCT245': (1, 17.5), '74AHCT541': (1, 12),
         '74AHCT04': (1, 8.5), '74AHCT02': (1, 8.5), '74AHCT08': (1, 9), '74AHCT32': (1, 9), '74HCT74': (2, 44), '74LS38': (2, 28)}
SETUP = {'74HCT163': (16, 5), '74HCT74': (15, 3)}               # setup, hold before and after the clock
CHIP = dict(read=75, off=3, address=1, setup=3.5, hold=1, width=6.5, pause=40)
# the bus: Z8001, I/O cycle with its built-in wait state; 0 = start of T1
T = dict(status=110, as_low=80, as_high=160, address_off=230, ds_low=495, ds_high=905, data_on=330, data_off=75, cycle=1000)
BUDGET = 250                                                    # data on the bus this long after DS-, see HARDWARE.md 5.1


def logic(kind, v):
    """Outputs of a part without memory; None = not driven."""
    if kind == '74AHCT138':
        k = v['A'] + 2 * v['B'] + 4 * v['C'] if v['G1'] and not v['G2A-'] and not v['G2B-'] else 8
        return {f'Y{n}-': int(n != k) for n in range(8)}
    if kind == '74HCT688':
        return {'EQ-': int(v['G-'] or any(v[f'P{k}'] != v[f'Q{k}'] for k in range(8)))}
    if kind == '74AHCT541':
        on = not v['OE1-'] and not v['OE2-']
        return {f'Y{k}': v[f'A{k}'] if on else None for k in range(1, 9)}
    f = {'74AHCT04': lambda a, b: 1 - a, '74AHCT08': lambda a, b: a & b, '74AHCT32': lambda a, b: a | b, '74AHCT02': lambda a, b: 1 - (a | b),
         '74LS38': lambda a, b: 0 if a & b else None}[kind]
    n = 6 if kind == '74AHCT04' else 4
    return {f'{k}Y': f(v[f'{k}A'], v.get(f'{k}B')) for k in range(1, n + 1)}


class Card:
    def __init__(self, pick, base=1):
        self.t, self.queue, self.n = 0.0, [], 0
        self.drivers = collections.defaultdict(dict)
        self.trace = collections.defaultdict(list)
        self.faults = []
        self.listen = collections.defaultdict(set)
        self.count = {r: 0 for r in PARTS}
        self.ff = 1                                             # worst case: comes up set
        self.changed = collections.defaultdict(lambda: -1e9)
        self.last = {}
        self.pick = {}
        self.fight = 0.0                                        # longest time with two drivers against each other
        self.fight_since = {}
        self.memory = [0] * 0x4000
        self.accesses = 0
        self.lastclock = {}
        self.loading = False
        self.straps = {n: v for n, (v, _) in PULL.items()}
        self.straps.update({'BASE': 1 - base, 'V1': 0, 'V2': 0, 'V3': 0, 'VI-': 1, '+5V': 1, 'GND': 0, '+3V3': 1})
        for ref, (kind, _, use) in PARTS.items():
            for _, p in pins(kind)[0]:
                self.listen[use[p]].add(ref)
            for _, p in pins(kind)[1]:
                self.pick[ref, p] = pick(*DELAY[kind])
            if kind == '74AHCT245':
                for n in [use[f'{s}{k}'] for s in 'AB' for k in range(1, 9)]:
                    self.listen[n].add(ref)
        self.chip = {'t': pick(1, CHIP['read']), 'off': pick(0, CHIP['off']), 'rd': 0, 'wr': 0, 'rise': -1e9, 'end': -1e9}
        for n, v in dict(EXTRA_IDLE).items():
            self.drivers[n]['bus'] = v
        for n in list(self.listen):
            self.last[n] = self.level(n)
        for ref in PARTS:
            self.evaluate(ref)
        self.run(500)
        self.faults, self.accesses, self.fight, self.fight_since = [], 0, 0.0, {}      # the first moment is not real: everything starts from 0
        self.memory = [0] * 0x4000
        for n in CD:
            self.drivers[n].pop('chip', None)
            self.last[n] = self.level(n)

    # nets
    def level(self, n):
        got = [v for v in self.drivers[n].values() if v is not None]
        if not got:
            return self.straps.get(n, self.last.get(n, 0))
        return min(got)

    def floating(self, n):
        return all(v is None for v in self.drivers[n].values())

    def at(self, t, net, source, value):
        self.n += 1
        heapq.heappush(self.queue, (t, self.n, net, source, value))

    def run(self, until):
        while self.queue and self.queue[0][0] <= until:
            self.t, _, net, source, value = heapq.heappop(self.queue)
            if net is None:
                source()
                continue
            if self.drivers[net].get(source, 'new') == value:
                continue
            self.drivers[net][source] = value
            got = {v for v in self.drivers[net].values() if v is not None}
            if len(got) == 2:
                self.fight_since.setdefault(net, self.t)
            elif net in self.fight_since:
                self.fight = max(self.fight, self.t - self.fight_since.pop(net))        # AD0-AD15 or CD0-CD15
            new, old = self.level(net), self.last.get(net)
            self.last[net] = new
            self.trace[net].append((self.t, new, self.floating(net)))
            if new == old:
                continue
            self.changed[net] = self.t
            for ref, (tc, hold) in self.lastclock.items():
                if self.t - tc < hold and net in self.watched(ref):
                    self.faults.append(f'{ref}: {net} changes {self.t - tc:.1f} ns after the clock')
            for ref in self.listen[net]:
                self.evaluate(ref, net, old, new)
            if net in ('RD', 'WR') or net in CA or net in CD:
                self.enc(net)
        self.t = until

    def watched(self, ref):
        use = PARTS[ref][2]
        if ref == 'U17':
            return (use['1D'],)
        return (use['LOAD-'],) + (tuple(use[f'D{k}'] for k in range(4)) if self.loading else ())

    def evaluate(self, ref, net=None, old=None, new=None):
        kind, _, use = PARTS[ref]
        v = {p: self.last.get(use[p], self.level(use[p])) for _, p in pins(kind)[0]}
        if kind == '74HCT163':
            if net == use['CLK'] and old == 0 and new == 1:
                self.loading = not v['LOAD-']
                self.clocked(ref, kind)
                self.count[ref] = sum(v[f'D{k}'] << k for k in range(4)) if self.loading else (self.count[ref] + (v['ENP'] & v['ENT'])) % 16
            c = self.count[ref]
            out = {**{f'Q{k}': c >> k & 1 for k in range(4)}, 'RCO': int(c == 15 and v['ENT'])}
        elif kind == '74HCT74':
            if not v['1CLR-']:
                self.ff = 0
            elif net == use['1CLK'] and old == 0 and new == 1:
                self.clocked(ref, kind)
                self.ff = v['1D']
            out = {'1Q': self.ff, '1Q-': 1 - self.ff}
        elif kind == '74AHCT245':
            out = {}
            for k in range(1, 9):
                a, b = use[f'A{k}'], use[f'B{k}']
                src, dst, pin = (a, b, f'B{k}') if v['DIR'] else (b, a, f'A{k}')
                other = f'A{k}' if v['DIR'] else f'B{k}'
                out[pin] = self.last.get(src, 0) if not v['OE-'] else None
                out[other] = None
        else:
            out = logic(kind, v)
        for p, x in out.items():
            if p in use:
                self.at(self.t + self.pick[ref, p] if self.t else 0, use[p], ref, x)

    def clocked(self, ref, kind):
        setup, hold = SETUP[kind]
        for n in self.watched(ref):
            if self.t - self.changed[n] < setup:
                self.faults.append(f'{ref}: {n} only {self.t - self.changed[n]:.1f} ns before the clock')
        self.lastclock[ref] = (self.t, hold)

    # the ENC624J600
    def enc(self, net):
        c, now = self.chip, self.t
        a = sum(self.last.get(n, 0) << k for k, n in enumerate(CA))
        if net in CA and now > 500:
            if c['rd'] or c['wr']:
                self.faults.append('address changes during an access of the chip')
            if now - c['end'] < CHIP['hold']:
                self.faults.append(f'address changes {now - c["end"]:.1f} ns after an access')
        if net in CD and now - c['end'] < CHIP['hold'] and c.get('kind') == 'WR':
            self.faults.append('write data end too early')
        if net not in ('RD', 'WR'):
            return
        v = self.last[net]
        if v:
            if now - max(self.changed[n] for n in CA) < CHIP['setup']:
                self.faults.append('address too late')
            if now - c['end'] < CHIP['pause']:
                self.faults.append('pause between accesses too short')
            if self.last.get('RD') and self.last.get('WR'):
                self.faults.append('read and write together')
            c['rise'] = now
            c[net.lower()] = 1
            if net == 'RD':
                for k, n in enumerate(CD):
                    self.at(now + 0.5, n, 'chip', 1 - (self.memory[a] >> k & 1))      # not valid yet
                    self.at(now + c['t'], n, 'chip', self.memory[a] >> k & 1)
        elif c[net.lower()]:
            c[net.lower()] = 0
            c['end'], c['kind'] = now, net
            self.accesses += 1
            if net == 'RD':
                for n in CD:
                    self.at(now + c['off'], n, 'chip', None)
            else:
                if now - c['rise'] < CHIP['width'] or now - max(self.changed[n] for n in CD) < CHIP['setup']:
                    self.faults.append('write strobe or data too short')
                self.memory[a] = sum(self.last[n] << k for k, n in enumerate(CD))

    # cycles of the bus
    def cycle(self, address, write=None, status=2, word=True, skew=lambda: 0, ds=None):
        t0 = self.t
        t = {k: t0 + x + skew() for k, x in T.items()}
        t['cycle'] = t0 + T['cycle']
        low = ds or T['ds_low']
        down, up = t0 + low + skew(), t0 + T['ds_high'] + skew()
        for k in range(4):
            self.at(t['status'], f'ST{k}', 'bus', status >> k & 1)
        self.at(t['status'], 'R/W-', 'bus', int(write is None))
        self.at(t['status'], 'B/W-', 'bus', int(not word))
        for k in range(16):
            self.at(t['status'] + 20, f'A{k}', 'bus', address >> k & 1)
            self.at(t['status'], AD[k], 'bus', address >> k & 1)
            if write is None:
                self.at(t['address_off'] if ds is None else t0 + 200, AD[k], 'bus', None)
            else:
                self.at(t['data_on'], AD[k], 'bus', write >> k & 1)
                self.at(up + T['data_off'], AD[k], 'bus', None)
        self.at(t['as_low'], 'AS-', 'bus', 0)
        self.at(t['as_high'], 'AS-', 'bus', 1)
        self.at(down, 'DS-', 'bus', 0)
        self.at(up, 'DS-', 'bus', 1)
        self.run(down + BUDGET)
        early = [None if self.floating(n) else self.last[n] for n in AD]
        self.run(up - 1)
        got = [None if self.floating(n) else self.last[n] for n in AD]
        if write is None and early != got:
            self.faults.append(f'data later than {BUDGET} ns after DS-')
        self.run(t['cycle'])
        self.answered = [k for k, b in enumerate(got) if b is not None] if write is None else []
        return sum((b or 0) << k for k, b in enumerate(got))


EXTRA_IDLE = {**{n: 0 for n in BUS.values() if n[0] == 'A' and n[1:].isdigit()}, **{f'ST{k}': 0 for k in range(4)}, 'AS-': 1, 'DS-': 1, 'R/W-': 1, 'B/W-': 0,
              'MRESET-': 0, 'B_IEI': 1, 'CINT-': 0, **{n: None for n in AD}}


def swap(w):
    return (w & 255) << 8 | w >> 8


def program(seed, corner=None):
    """What the driver and the bus do; returns the card, faults inside."""
    r = random.Random(seed)
    pick = {None: r.uniform, 'slow': lambda a, b: b, 'fast': lambda a, b: a}[corner]
    skew = (lambda: r.uniform(0, 15)) if corner is None else (lambda: 0)
    c = Card(pick)
    need = []

    def expect(what, got, want):
        if got != want:
            need.append(f'{what}: {got} instead of {want}')

    def io(a, w=None, **k):
        return c.cycle(a, w, skew=skew, **k)

    # power on: the interrupt line of the chip looks like a request, the flip-flop may come up set
    expect('VI- in reset', c.level('VI-'), 1)
    c.at(c.t + 1, 'MRESET-', 'bus', 1)
    c.at(c.t + 1, 'CINT-', 'chip', 0)
    c.drivers['CINT-'].pop('bus')
    c.run(c.t + 500)
    expect('VI- after reset', c.level('VI-'), 1)
    c.at(c.t, 'CINT-', 'chip', 1)
    c.run(c.t + 100)
    # load the address, write a block, read it back
    for start in (0x0000, 0x0FFE, 0x2FF0, 0x3F00):
        data = [r.getrandbits(16) for _ in range(18)]
        io(0xFE00, start)
        for w in data:
            io(0xFE02, w)
        expect('chip memory', c.memory[start:start + 18], [swap(w) for w in data])
        io(0xFE00, start)
        expect('read back', [io(0xFE02) for _ in data], data)
    # interrupts in the middle of a copy
    io(0xFE00, 0x0FFE)
    io(0xFE02, 0x1122)
    expect('flip-flop reads', (io(0xFE05, word=False) & 255, c.answered), (0x14, list(range(8))))
    io(0xFE05, 0x0101, word=False)
    expect('VI- without a cause', c.level('VI-'), 1)
    c.at(c.t, 'CINT-', 'chip', 0)
    c.run(c.t + 300)
    expect('request', (c.level('VI-'), c.level('B_IEO')), (0, 0))
    expect('control port with a request', io(0xFE05, word=False) & 255, 0x17)
    c.at(c.t, 'B_IEI', 'bus', 0)
    c.run(c.t + 300)
    expect('request while IEI is low', (c.level('VI-'), c.level('B_IEO')), (1, 0))
    expect('control port while IEI is low', io(0xFE05, word=False) & 255, 0x13)
    io(0x1234, status=7)
    expect('acknowledge of another device', c.answered, [])
    c.at(c.t, 'B_IEI', 'bus', 1)
    c.run(c.t + 300)
    expect('vector', (io(0x1234, status=7) & 255, c.answered), (0xF0, list(range(8))))
    c.at(c.t, 'CINT-', 'chip', 1)
    c.run(c.t + 300)
    expect('vector, cause gone', io(0x1234, status=7) & 255, 0xF0)
    c.at(c.t, 'CINT-', 'chip', 0)
    c.run(c.t + 300)
    io(0xFE05, 0x0000, word=False)
    expect('switched off', c.level('VI-'), 1)
    io(0xFE02, 0x3344)
    expect('copy goes on after the interrupt', c.memory[0x0FFE:0x1000], [0x2211, 0x4433])
    io(0xFE05, 0x0101, word=False)
    expect('switched on, cause still there', c.level('VI-'), 0)
    c.at(c.t, 'MRESET-', 'bus', 0)
    c.at(c.t + 1000, 'MRESET-', 'bus', 1)
    c.run(c.t + 1500)
    expect('after a reset', c.level('VI-'), 1)
    # cycles that are not for the card
    before, count, flip = c.accesses, [c.count[f'U{k}'] for k in range(5, 9)], c.ff
    foreign = []
    for bit in range(3, 16):
        for port, word in ((0xFE00, True), (0xFE02, True), (0xFE05, False)):
            foreign.append((port ^ 1 << bit, 2, word))
    foreign += [(p, 2, w) for p, w in ((0xFE00, False), (0xFE01, False), (0xFE02, False), (0xFE03, False), (0xFE04, True), (0xFE05, True), (0xFE06, True), (0xFE07, False))]
    foreign += [(p, s, w) for s in range(16) if s not in (2, 7) for p, w in ((0xFE00, True), (0xFE02, True), (0xFE05, False))]
    for a, s, w in foreign:
        for data in (None, 0xFFFF):
            c.cycle(a, data, status=s, word=w, skew=skew, ds=330 if s >= 8 else None)
            if data is None and c.answered:
                need.append(f'answers at {a:04X}, status {s}')
    expect('foreign cycles', (c.accesses, [c.count[f'U{k}'] for k in range(5, 9)], c.ff), (before, count, flip))
    c.faults += need
    return c


def edges(c, net):
    out, old = [], None
    for t, v, _ in c.trace[net]:
        if v != old:
            out.append((t, v))
        old = v
    return out


def result(k):
    c = program(k if isinstance(k, int) else 0, k if isinstance(k, str) else None)
    return c.faults, c.fight


if __name__ == '__main__':
    check()
    numbers = [a for a in sys.argv[1:] if a.isdigit()]
    runs = int(numbers[0]) if numbers else 200
    bad, fight = collections.Counter(), 0
    with multiprocessing.Pool(max(1, min(8, (os.cpu_count() or 2) // 2))) as pool:
        for faults, f in pool.imap_unordered(result, ['slow', 'fast'] + list(range(runs))):
            fight = max(fight, f)
            bad.update(set(faults))
    for f, n in bad.most_common(20):
        print(f'{n:5} x {f}')
    print(f'{runs + 2} runs, {sum(bad.values())} faults; longest time with two drivers against each other: {fight:.0f} ns')
    if '--draw' in sys.argv:
        import timing
        timing.draw()
    sys.exit(bool(bad))

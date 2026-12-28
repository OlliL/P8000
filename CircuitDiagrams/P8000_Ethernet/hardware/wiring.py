#!/usr/bin/env python3
"""Writes ../WIRING.md: every wire from hole to hole, from circuit.py (connections) and layout.py (holes).

    python3 wiring.py

Afterwards the written file is read again, and the wires in it must give exactly the nets of the circuit.
"""
import math
import os
import re

from circuit import AD, BUS, CA, CD, PARTS, PASSIVE, POWER, all_pins
from layout import holes

FILE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'WIRING.md')
SECTIONS = (
    ('2 Address, decoder, selection', [f'A{k}' for k in range(16)] + ['ST0', 'ST1', 'ST2', 'ST3', 'R/W-', 'B/W-', 'DS-', 'BASE', 'HIGH-', 'ADR-', 'IO-', 'SEL-', 'DSEL-', 'WSEL-']),
    ('3 Strobes and address counters', ['LOAD-', 'DWR-', 'DRD-', 'CWR-', 'CRD-', 'RD', 'WR', 'QUIET', 'COUNT', 'CARRY1', 'CARRY2', 'CARRY3', 'DOE-'] + CA),
    ('4 Data of the bus', AD),
    ('5 Data of the module', CD),
    ('6 Interrupt, status, chain', ['MRESET-', 'CINT-', 'CREQ', 'ENABLE', 'ENABLE-', 'IRQ', 'IRQ-', 'VI-', 'B_IEI', 'IEI-', 'B_IEO', 'VIACK-', 'VOE-', 'V1', 'V2', 'V3']))
NETS, AT = all_pins(), holes()


def spot(pin):
    return f'{pin} ({AT[pin][0]}/{AT[pin][1]})'


def length(a, b):
    return math.dist(AT[a], AT[b]) * 2.54


def order(pin):
    ref, no = pin.split('-')
    kind, num = re.fullmatch(r'([A-Z]+)(\d*)', ref).groups()
    return kind, int(num or 0), no[0] if no[0].isalpha() else '', int(no.lstrip('abc'))


def chain(pins):
    """The shortest way through all pins; it begins at the bus connector if the net has a pin there."""
    bus = [p for p in pins if p[0] == 'X']
    best = {(frozenset([p]), p): (0, (p,)) for p in (bus or pins)}
    for _ in pins[1:]:
        new = {}
        for (seen, last), (d, way) in best.items():
            for p in pins:
                if p not in seen:
                    key, cand = (seen | {p}, p), (d + length(last, p), way + (p,))
                    if key not in new or cand < new[key]:
                        new[key] = cand
        best = new
    return min(best.values())[1]


def main():
    assert sorted(n for _, s in SECTIONS for n in s) == sorted(set(NETS) - set(POWER)), 'a net is missing or twice'
    assert all(p in AT for pins in NETS.values() for p in pins)
    wires = {n: list(zip(w, w[1:])) for n in NETS if n not in POWER for w in [chain(NETS[n])]}
    count = sum(map(len, wires.values()))
    metres = sum(length(*w) for ws in wires.values() for w in ws) / 1000
    o = [f'''# Wiring list of the Ethernet card

**{count} signal wires**, about {metres:.0f} m in total as the crow flies; plan for about twice that including waste.

Made by [hardware/wiring.py](hardware/wiring.py) from the connections in [hardware/circuit.py](hardware/circuit.py) and the places in [hardware/layout.py](hardware/layout.py); do not edit it by hand. Nothing of it is built yet.

**Hole coordinates** are column/row. Seen from the **component side** with the bus connector at the bottom, hole 1/1 is at the bottom left. `U1-3 ({AT['U1-3'][0]}/{AT['U1-3'][1]})` means: part U1, pin 3, column {AT['U1-3'][0]}, row {AT['U1-3'][1]}.
On the solder side everything is mirrored, as in the second picture. X is the bus connector, EXT1 and EXT2 are the sockets of the module.

**Order:** first the supply, then measure without ICs and without the module, then section by section. One line is one wire from pin to pin. Chapter 7 lists the same by part and pin, for checking with the meter.

![Component side](hardware/layout.svg)

![Solder side](hardware/layout_solder.svg)

## Before you start

- **Bus connector:** a1 must sit in hole {'/'.join(map(str, AT['X-a1']))}, c32 in hole {'/'.join(map(str, AT['X-c32']))}; compare the marking on the connector. Drill holes 4/1 and 39/1 to 2.8 mm. They are close to the edge of the card, only about 0.3 mm stays: drill slowly, in steps
- **Module:** pin 1 of EXT1 and EXT2 is at the bottom, on the side away from the RJ45. Compare with the marking on the module before soldering the sockets
- **RN1, RN2, RN3:** pin 1 (marked) is the common pin. **C1, C2:** pin 1 is plus. **U19:** the lettering points to the bus connector, pin 1 is on the left
- All ICs in sockets

## 1 Supply

Not a chain of wiring wire but **thick wire** (at least 0.5 mm) as a track, preferably as a grid. Each 100 nF capacitor goes to +5V and GND of its IC by the shortest way (C3 belongs to U1, C4 to U2 and so on up to C20 to U18).
Inputs that are not used are in these tables too: they are tied to +5V or GND.
''']
    for n in ('+5V', '+3V3', 'GND'):
        o.append(f'**{n}**, {len(NETS[n])} pins\n\n| ☐ | Part | Pins (hole) |\n|---|---|---|')
        by = {}
        for p in sorted(NETS[n], key=order):
            by.setdefault(p.split('-')[0], []).append(spot(p))
        o += [f'| ☐ | {ref} | {", ".join(ps)} |' for ref, ps in by.items()] + ['']
    o.append('**Measure before any IC and the module are inserted:** no short between +5V, +3V3 and GND. Then apply 5 V: 5 V at the supply pins of every socket, 3.3 V at pins 1 and 3 of EXT1 and EXT2.\n')
    for title, names in SECTIONS:
        o.append(f'## {title}\n\n{sum(len(wires[n]) for n in names)} wires\n\n| ☐ | Signal | from | to |\n|---|---|---|---|')
        o += [f'| ☐ | `{n}` | {spot(a)} | {spot(b)} |' for n in names for a, b in wires[n]] + ['']
    o.append('## 7 Check by part and pin\n\nEvery pin that has a connection, with its signal. Pins that are not listed stay open.\n')
    net = {p: n for n, ps in NETS.items() for p in ps}
    text = {**{r: f'{k}, {t}' for r, (k, t, _) in PARTS.items()}, **{r: v for r, (v, _) in PASSIVE.items()}, 'X': 'bus connector', 'EXT1': 'module', 'EXT2': 'module'}
    refs = {}
    for p in sorted(net, key=order):
        refs.setdefault(p.split('-')[0], []).append(p)
    big = [r for r in refs if r in PARTS or r in ('U19', 'X', 'EXT1', 'EXT2', 'RN1', 'RN2', 'RN3', 'TP')]
    for r in big:
        o.append(f'**{r}** ({text[r]})\n\n| Pin | Hole | Signal |\n|---|---|---|')
        o += [f'| {p.split("-")[1]} | {AT[p][0]}/{AT[p][1]} | `{net[p]}` |' for p in refs[r]] + ['']
    o.append('**Small parts**\n\n| Part | Value | Pin 1 | Pin 2 |\n|---|---|---|---|')
    o += [f'| {r} | {text[r]} | ' + ' | '.join(f'{AT[p][0]}/{AT[p][1]} `{net[p]}`' for p in refs[r]) + ' |' for r in refs if r not in big]
    with open(FILE, 'w') as f:
        f.write('\n'.join(o) + '\n')
    verify()
    print(f'WIRING.md: {count} wires, {metres:.1f} m; read back, the wires give exactly the {len(NETS)} nets of the circuit')


def verify():
    """Reads WIRING.md and joins the holes as a person with a soldering iron would."""
    text = open(FILE).read()
    build, table = text.split('## 7 Check')
    hole = {h: p for p, h in AT.items()}
    group = {p: {p} for p in AT}

    def join(a, b):
        if group[a] is not group[b]:
            group[a] |= group[b]
            for p in group[b]:
                group[p] = group[a]

    def read(s):
        found = re.findall(r'([A-Z]+\d*-[abc]?\d+) \((\d+)/(\d+)\)', s)
        for p, c, r in found:
            assert hole[int(c), int(r)] == p, p
        return [p for p, _, _ in found]

    for block in re.findall(r'\*\*(?:\+5V|\+3V3|GND)\*\*, \d+ pins\n\n((?:\|.*\n)+)', build):
        ps = read(block)
        for p in ps[1:]:
            join(ps[0], p)
    for a, b in re.findall(r'\| ☐ \| `[^`]+` \| (.*?) \| (.*?) \|', build):
        join(*read(a), *read(b))
    assert {frozenset(g) for g in group.values() if len(g) > 1} == {frozenset(ps) for ps in NETS.values()}
    listed = {(int(c), int(r)): n for c, r, n in re.findall(r'(\d+)/(\d+)(?: \|)? `([^`]+)`', table)}
    assert listed == {AT[p]: n for n, ps in NETS.items() for p in ps}
    assert set(p[2:] for p in AT if p[0] == 'X' and len(group[p]) > 1) == set(BUS)


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""The circuit of the card: every part, every pin, every net. The only place where the connections are written down.

    python3 circuit.py          checks the connections and writes netlist.csv
"""
import collections
import csv
import os

HERE = os.path.dirname(os.path.abspath(__file__))
POWER = {'GND': 0, '+5V': 1, '+3V3': 1}

# type => (function, inputs, outputs, supply); pins as "number name"
TYPES = {
    '74AHCT138': ('1 A,2 B,3 C,4 G2A-,5 G2B-,6 G1', '15 Y0-,14 Y1-,13 Y2-,12 Y3-,11 Y4-,10 Y5-,9 Y6-,7 Y7-', (8, 16)),
    '74HCT688': ('1 G-,2 P0,3 Q0,4 P1,5 Q1,6 P2,7 Q2,8 P3,9 Q3,11 P4,12 Q4,13 P5,14 Q5,15 P6,16 Q6,17 P7,18 Q7', '19 EQ-', (10, 20)),
    '74HCT163': ('1 CLR-,2 CLK,3 D0,4 D1,5 D2,6 D3,7 ENP,9 LOAD-,10 ENT', '14 Q0,13 Q1,12 Q2,11 Q3,15 RCO', (8, 16)),
    '74AHCT245': ('1 DIR,19 OE-', '2 A1,3 A2,4 A3,5 A4,6 A5,7 A6,8 A7,9 A8,18 B1,17 B2,16 B3,15 B4,14 B5,13 B6,12 B7,11 B8', (10, 20)),
    '74AHCT541': ('1 OE1-,19 OE2-,2 A1,3 A2,4 A3,5 A4,6 A5,7 A6,8 A7,9 A8', '18 Y1,17 Y2,16 Y3,15 Y4,14 Y5,13 Y6,12 Y7,11 Y8', (10, 20)),
    '74AHCT04': ('1 1A,3 2A,5 3A,9 4A,11 5A,13 6A', '2 1Y,4 2Y,6 3Y,8 4Y,10 5Y,12 6Y', (7, 14)),
    '74AHCT08': ('1 1A,2 1B,4 2A,5 2B,9 3A,10 3B,12 4A,13 4B', '3 1Y,6 2Y,8 3Y,11 4Y', (7, 14)),
    '74AHCT32': ('1 1A,2 1B,4 2A,5 2B,9 3A,10 3B,12 4A,13 4B', '3 1Y,6 2Y,8 3Y,11 4Y', (7, 14)),
    '74AHCT02': ('2 1A,3 1B,5 2A,6 2B,8 3A,9 3B,11 4A,12 4B', '1 1Y,4 2Y,10 3Y,13 4Y', (7, 14)),
    '74HCT74': ('1 1CLR-,2 1D,3 1CLK,4 1PRE-,13 2CLR-,12 2D,11 2CLK,10 2PRE-', '5 1Q,6 1Q-,9 2Q,8 2Q-', (7, 14)),
    '74LS38': ('1 1A,2 1B,4 2A,5 2B,9 3A,10 3B,12 4A,13 4B', '3 1Y,6 2Y,8 3Y,11 4Y', (7, 14)),
}

PARTS = collections.OrderedDict()       # reference => (type, task, {pin name: net})


def part(ref, kind, task, **nets):
    """Pin names in Python spelling: a trailing _ stands for the minus of an active low pin, a leading _ for a digit."""
    PARTS[ref] = (kind, task, {k.lstrip('_')[:-1] + '-' if k.endswith('_') else k.lstrip('_'): v for k, v in nets.items()})


def row(prefix, first, nets):
    return {f'{prefix}{first + k}': n for k, n in enumerate(nets)}


AD, CD, CA = ([f'{p}{k}' for k in range(n)] for p, n in (('AD', 16), ('CD', 16), ('CA', 14)))
VCC, GND = '+5V', 'GND'

part('U1', '74AHCT138', 'kind of the bus cycle', A='ST0', B='ST1', C='ST2', G2A_='ST3', G2B_=GND, G1=VCC, Y2_='IO-', Y7_='VIACK-')
part('U2', '74HCT688', 'address, upper half', G_=GND, P0='A8', Q0=GND, EQ_='HIGH-',
     **{f'P{k}': f'A{8 + k}' for k in range(1, 8)}, **{f'Q{k}': VCC for k in range(1, 8)})
part('U3', '74HCT688', 'address, lower half, and width', G_='HIGH-', P0='A7', Q0=GND, P1='A6', Q1='BASE', P2='A5', Q2=GND, P3='A4', Q3=GND,
     P4='A3', Q4=GND, P5='A0', Q5='A2', P6='B/W-', Q6='A2', P7=GND, Q7=GND, EQ_='ADR-')
part('U4', '74AHCT138', 'ports and strobes', A='R/W-', B='A1', C='A2', G2A_='SEL-', G2B_='DS-', G1=VCC,
     Y0_='LOAD-', Y2_='DWR-', Y3_='DRD-', Y4_='CWR-', Y5_='CRD-')
for i in range(4):
    part(f'U{5 + i}', '74HCT163', f'counter, address bits {4 * i} to {min(4 * i + 3, 13)}', CLR_=VCC, CLK='COUNT', LOAD_='A1', ENP=VCC,
         ENT=VCC if i == 0 else f'CARRY{i}', **({'RCO': f'CARRY{i + 1}'} if i < 3 else {}),
         **row('D', 0, (AD[:14] + [GND, GND])[4 * i:4 * i + 4]), **row('Q', 0, CA[4 * i:4 * i + 4]))
part('U9', '74AHCT245', 'data, first byte (even address)', DIR='R/W-', OE_='DOE-', **row('A', 1, CD[:8]), **row('B', 1, AD[8:]))
part('U10', '74AHCT245', 'data, second byte (odd address)', DIR='R/W-', OE_='DOE-', **row('A', 1, CD[8:]), **row('B', 1, AD[:8]))
part('U11', '74AHCT541', 'interrupt vector', OE1_='VOE-', OE2_='IEI-', **row('A', 1, [GND, 'V1', 'V2', 'V3', VCC, VCC, VCC, VCC]), **row('Y', 1, AD[:8]))
part('U12', '74AHCT541', 'status when reading the control port', OE1_='CRD-', OE2_=GND, **row('A', 1, ['ENABLE', 'CREQ', 'B_IEI', GND, VCC, GND, GND, GND]), **row('Y', 1, AD[:8]))
part('U13', '74AHCT04', 'inverters', _1A='DRD-', _1Y='RD', _2A='DWR-', _2Y='WR', _3A='B_IEI', _3Y='IEI-', _4A='CINT-', _4Y='CREQ', _5A='IRQ', _5Y='IRQ-', _6A=GND)
part('U14', '74AHCT02', 'end of an access; request', _1A='RD', _1B='WR', _1Y='QUIET', _2A='CINT-', _2B='ENABLE-', _2Y='IRQ', _3A=GND, _3B=GND, _4A=GND, _4B=GND)
part('U15', '74AHCT08', 'count clock, enable of the data, chain', _1A='QUIET', _1B='LOAD-', _1Y='COUNT', _2A='WSEL-', _2B='DRD-', _2Y='DOE-',
     _3A='B_IEI', _3B='IRQ-', _3Y='B_IEO', _4A=GND, _4B=GND)
part('U16', '74AHCT32', 'selection', _1A='ADR-', _1B='IO-', _1Y='SEL-', _2A='DSEL-', _2B='R/W-', _2Y='WSEL-', _3A='VIACK-', _3B='DS-', _3Y='VOE-', _4A='SEL-', _4B='A2', _4Y='DSEL-')
part('U17', '74HCT74', 'enable flip-flop', _1CLR_='MRESET-', _1D='AD0', _1CLK='CWR-', _1PRE_=VCC, _1Q='ENABLE', _1Q_='ENABLE-', _2CLR_=GND, _2D=GND, _2CLK=GND, _2PRE_=VCC)
part('U18', '74LS38', 'request on the bus, open collector', _1A='IRQ', _1B='B_IEI', _1Y='VI-', _2A=GND, _2B=GND, _3A=GND, _3B=GND, _4A=GND, _4B=GND)

# bus connector X10 to X13 (table 3.6-7 of the hardware manual); signals the card uses
BUS = {'a1': 'ST0', 'c1': 'ST1', 'a2': 'ST2', 'c2': 'ST3', 'a3': 'R/W-', 'c3': 'B/W-', 'a4': 'DS-', 'a6': 'VI-', 'c7': 'MRESET-', 'a24': 'B_IEI', 'c24': 'B_IEO',
       **{f'{"a" if k % 2 else "c"}{23 - k // 2}': f'A{k}' for k in range(16)}, **{f'{"a" if k % 2 else "c"}{32 - k // 2}': f'AD{k}' for k in range(16)},
       **{f'b{k}': '+5V' for k in range(1, 6)}, **{f'b{k}': 'GND' for k in range(25, 32)}}
# connectors of the module (user manual of the MOD-ENC624J600)
EXT1 = {**{k: '+3V3' for k in (1, 3, 25)}, **{k: 'GND' for k in (2, 4, 26)}, **{5 + k: f'CA{k}' for k in range(14)}}
EXT2 = {1: '+3V3', 3: '+3V3', 2: 'GND', 4: 'GND', **{5 + k: f'CD{k}' for k in range(16)}, 21: 'WR', 22: 'CINT-', 23: '+3V3', 25: 'RD', 26: 'WR'}
# resistors: net => (level when nobody drives it, how)
PULL = {'BASE': (1, '10k to +5V, jumper J1 to GND'), 'V1': (1, '10k to +5V, jumper J2 to GND'), 'V2': (1, '10k to +5V, jumper J3 to GND'), 'V3': (1, '10k to +5V, jumper J4 to GND'),
        'RD': (0, '4k7 to GND'), 'WR': (0, '4k7 to GND'), 'B_IEI': (0, '47k to GND'), **{n: (0, '47k to GND') for n in CD}}
JUMPERS = {'J1': 'BASE', 'J2': 'V1', 'J3': 'V2', 'J4': 'V3'}
# everything that is no logic, pin by pin: reference => (value, [net of pin 1, 2, ...])
PASSIVE = {
    'RN1': ('8 x 47k', [GND] + CD[7::-1]), 'RN2': ('8 x 47k', [GND] + CD[15:7:-1]), 'RN3': ('4 x 10k', [VCC, 'BASE', 'V1', 'V2', 'V3']),
    'R1': ('4k7', ['RD', GND]), 'R2': ('4k7', ['WR', GND]), 'R3': ('47k', ['B_IEI', GND]), **{j: ('jumper', [n, GND]) for j, n in JUMPERS.items()},
    'U19': ('LD1117V33', [GND, '+3V3', VCC]), 'C1': ('47 µF', [VCC, GND]), 'C2': ('47 µF', ['+3V3', GND]), 'C21': ('100 nF', ['+3V3', GND]),
    **{f'C{k + 2}': ('100 nF', [VCC, GND]) for k in range(1, 19)},
    'TP': ('test points', ['SEL-', 'COUNT', 'RD', 'WR', 'CINT-', 'ENABLE', 'VI-', 'B_IEI', 'B_IEO', GND])}


def pins(kind):
    i, o, supply = TYPES[kind]
    return [p.split() for p in i.split(',')], [p.split() for p in o.split(',')], supply


def connections():
    """net => [(place, direction)], direction i, o, b (both ways), oc, r"""
    nets = collections.defaultdict(list)
    for ref, (kind, _, use) in PARTS.items():
        ins, outs, (gnd, vcc) = pins(kind)
        names = {n for _, n in ins + outs}
        assert set(use) <= names, (ref, set(use) - names)
        for no, n in ins:
            assert n in use, f'{ref} input {n} is open'
            nets[use[n]].append((f'{ref}-{no}', 'i'))
        for no, n in outs:
            if n in use:
                nets[use[n]].append((f'{ref}-{no}', 'b' if '245' in kind else 't' if '541' in kind else 'oc' if kind == '74LS38' else 'o'))
        nets['GND'].append((f'{ref}-{gnd}', 'i'))
        nets['+5V'].append((f'{ref}-{vcc}', 'i'))
    for p, n in BUS.items():
        nets[n].append((f'X-{p}', 'i' if n in ('VI-', 'B_IEO') else 'b' if n.startswith('AD') else 'o'))
    for name, table in (('EXT1', EXT1), ('EXT2', EXT2)):
        for p, n in table.items():
            nets[n].append((f'{name}-{p}', 'b' if n.startswith('CD') else 'o' if n == 'CINT-' else 'i'))
    for n in PULL:
        nets[n].append(('R', 'r'))
    for j, n in JUMPERS.items():
        nets[n].append((j, 'r'))
    return nets


def check():
    nets = connections()
    for n, places in nets.items():
        kinds = [d for _, d in places]
        if n in POWER:
            continue
        hard = kinds.count('o')
        assert hard <= 1, (n, places)
        assert not (hard and ('b' in kinds or 't' in kinds)), (n, places)
        assert hard or any(k in kinds for k in ('b', 't', 'oc', 'r')), f'{n} has no driver'
        assert len(places) > 1, f'{n} goes nowhere'
    return nets


def all_pins():
    """net => [pin], with the parts that are no logic"""
    nets = {n: [p for p, _ in places if p != 'R' and p not in JUMPERS] for n, places in check().items()}
    for ref, (_, use) in PASSIVE.items():
        for k, n in enumerate(use):
            nets[n].append(f'{ref}-{k + 1}')
    for n, (level, _) in PULL.items():                          # the resistors must do what PULL says
        ends = [use[1 - k] if ref[:2] != 'RN' else use[0] for ref, (_, use) in PASSIVE.items() if ref[0] == 'R' for k, m in enumerate(use) if m == n]
        assert ends == [VCC if level else GND], (n, ends)
    return nets


if __name__ == '__main__':
    nets = all_pins()
    with open(os.path.join(HERE, 'netlist.csv'), 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['Net', 'Pins'])
        for n in sorted(nets):
            w.writerow([n, ' '.join(nets[n]) + (f' ({PULL[n][1]})' if n in PULL else '')])
    print(f'{len(PARTS)} ICs, {len(nets)} nets, no pin forgotten, no two drivers on one net')

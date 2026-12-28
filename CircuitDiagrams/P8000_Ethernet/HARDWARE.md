# P8000 Ethernet card: hardware

How the card is built that [REQUIREMENTS.md](REQUIREMENTS.md) asks for: the circuit, why it is so, its timing, parts and connectors. "D-1", "I-5" and so on are the numbers used there.
What the ports mean for the driver is only in that document, chapter 5.

State: draft, 2026-12-27. The logic is designed down to the pin and simulated; nothing is built or measured yet, and there is no schematic and no board layout.

| File | What |
|---|---|
| this file | The circuit and the reasons |
| [hardware/circuit.py](hardware/circuit.py) | **All connections**, pin by pin; the only place where they are written down |
| [hardware/netlist.csv](hardware/netlist.csv) | The same as a list of nets, made by the script |
| [hardware/simulate.py](hardware/simulate.py) | Simulation of the circuit on the bus: checks and timing diagrams |
| [hardware/layout.py](hardware/layout.py) | Places of the parts; draws the component side and the solder side (8.1) |
| [WIRING.md](WIRING.md) | **Wiring list** for the first card, hole by hole; made by [hardware/wiring.py](hardware/wiring.py) from the two scripts above |
| [hardware/figures.py](hardware/figures.py) | Draws the other pictures |

**Sources:** [DS] data sheet of the ENC624J600, [MOD] schematic and manual of the module, [HW] hardware manual of the P8000, as in REQUIREMENTS.md. [TI] data sheets of the 74xx parts by Texas Instruments.
A minus at the end of a name means active low.

## Contents

- [1. Overview](#1-overview)
- [2. The way of the data](#2-the-way-of-the-data)
- [3. Selection and strobes](#3-selection-and-strobes)
- [4. Interrupt](#4-interrupt)
- [5. Timing](#5-timing)
- [6. Module, supply and reset](#6-module-supply-and-reset)
- [7. Connectors and jumpers](#7-connectors-and-jumpers)
- [8. Parts](#8-parts)
- [9. What the simulation checks](#9-what-the-simulation-checks)
- [10. Building it, and open points](#10-building-it-and-open-points)

## 1. Overview

![The card in the P8000](hardware/system.svg)

The card carries the ready module **Olimex MOD-ENC624J600**, which has everything of the network: controller, 24 KB of packet memory, PHY, crystal and RJ45. The card itself only fits it to the bus: 18 ICs of the
74 series, all in DIP cases, no programmable part and nothing with fine pins to solder. The 16 bit board stays as it is.

![Block diagram](hardware/board.svg)

Three ideas explain the circuit:

- **The address of the chip comes from counters.** The CPU loads them once and then only reads or writes the data port. So `inir` works with 16 bits, although the chip has no such port itself.
- **Everything goes this way,** registers and packets. There is one path for the data and one source for the address, and nothing has to be switched over.
- **The chip never gets a direct line to the CPU's interrupt.** An enable flip-flop on the card stands between them, as the chip has no reset pin.

| Item | Value |
|---|---|
| Ports | `FE00` address, `FE02` data, `FE05` control; with J1 open `FE40`, `FE42`, `FE45` |
| Data on the bus | 114 ns after DS- with the slowest parts; about 250 ns are allowed |
| Interrupt | VI, vector `F0` to `FA`, last in the chain |
| Supply | +5 V from the bus, estimated below 0.3 A; 3.3 V for the module is made on the card |

## 2. The way of the data

### 2.1 Data transceivers (U9, U10)

Two 74AHCT245 connect the bus to the chip, with the bytes crossed (D-1): AD8-AD15 to D0-D7 (U9), AD0-AD7 to D8-D15 (U10). `R/W-` gives the direction. They are on

- **when reading** only while the read strobe is there, as the 16 bit board drives the bus itself until DS- goes low;
- **when writing** as long as the port is selected, from before DS- until after it. So the data at the chip are still stable when the write strobe ends.

Their inputs have TTL levels: 2.0 V are a "1", and the chip gives 2.4 V at least [DS].

### 2.2 Address counters (U5-U8)

Four 74HCT163, 14 bits used. They get one clock for each access to the address port and to the data port, and **the address line `A1` decides what it does**: 0 (address port, `FE00`) loads AD0-AD13, 1 (data port, `FE02`) counts on.

The clock is made from the strobes at the chip itself: `COUNT` = no read strobe AND no write strobe AND no load strobe. It rises when the access is **over**, so the address can never change during an access (D-6), however fast or slow
the single parts are. Taking the clock straight from the port decoder looks the same and saves a gate, but then two paths would race each other; the simulation shows errors with it.

![Loading and writing](hardware/write.svg)

The word `4142` ("AB") arrives at the chip as `4241`: the first byte is on D0-D7, where the chip wants it.

## 3. Selection and strobes

| Part | Does |
|---|---|
| U1, 74AHCT138 | Kind of the cycle from ST0-ST3: `IO-` at `0010` (standard I/O), `VIACK-` at `0111` |
| U2, 74HCT688 | A8-A15 = `FE` |
| U3, 74HCT688 | A7 = 0, A6 = jumper J1, A5-A3 = 0; also the width, see below |
| U16, 74AHCT32 | `SEL-` = address fits AND standard I/O |
| U4, 74AHCT138 | One strobe per port and direction, from A2, A1, R/W-; only while `SEL-` and DS- are low |

**Width.** The two word ports have A2 = 0, A0 = 0 and B/W- = 0 (word), the control port has A2 = 1, A0 = 1 and B/W- = 1 (byte). So it is enough to compare A0 with A2 and B/W- with A2, two free places of U3.
A byte access to the data port, or a word access to the control port, does nothing (D-4, A-5).

The address is checked first and the status last, right before U4. An I/O cycle is so forgotten quickly, before DS- of the next memory cycle comes.

| Output of U4 | Access | Effect |
|---|---|---|
| `LOAD-` | write `FE00` | clock for the counters, which load |
| `DWR-` | write `FE02` | write strobe of the chip, afterwards count |
| `DRD-` | read `FE02` | read strobe of the chip, afterwards count |
| `CWR-` | write `FE05` | at its end the flip-flop takes AD0 |
| `CRD-` | read `FE05` | U12 puts the status on AD0-AD7 |

The chip wants its strobes active **high**. U13 turns them round, and 4.7 kΩ to ground hold them low as long as the logic has no supply (T-6).

Status when reading `FE05`; reading changes nothing:

| Bit | Meaning |
|---|---|
| 0 | the enable flip-flop |
| 1 | 1 = the chip requests (INT- is low), whatever the flip-flop says |
| 2 | `B_IEI`. 0 for a short time is normal: a device before the card is being served. **Always 0** means that the priority chain does not reach the card, and it can never request |
| 3 | 0 |
| 7-4 | revision of the card, here `0001` |

So a card at rest with a working chain reads `14`, and `15` when it is enabled.

![Reading](hardware/read.svg)

The grey pieces are the time in which the chip already drives the bus but the data are not valid yet.

## 4. Interrupt

![States](hardware/interrupt_states.svg)

| Signal | Is | Part |
|---|---|---|
| `IRQ` | INT- of the chip is low AND flip-flop = 1 | U14 |
| `VI-` | low when `IRQ` AND `B_IEI` (I-1) | U18, open collector |
| `B_IEO` | `B_IEI` AND NOT `IRQ` | U15 |
| vector on AD0-AD7 | in the acknowledge cycle of VI, while DS- is low AND `B_IEI` is high; **not** dependent on `IRQ` (I-5) | U11, U16 |
| flip-flop | U17; loaded by the control port, cleared by `BUS MRESET-` (I-6) | U17 |

**Why the vector does not ask for `IRQ`.** The cause could go away between the request and the acknowledge cycle. If the card then stayed silent, the CPU would read a random vector, and the kernel would panic.
The price: no device behind this card may use VI (I-8).

![Request and acknowledge](hardware/interrupt.svg)

What happens when a packet comes in:

![A packet comes in](hardware/receive.svg)

After a reset of the 16 bit board alone, the chip goes on as before and may hold INT- low. The flip-flop is cleared then, so nothing gets out. It is the same at power on: `PSP_E` holds the line low until the chip has started,
and MRESET- is active for about one second [HW, 6.2.2].

## 5. Timing

### 5.1 Reading, slowest parts

| Step | Part | ns |
|---|---|---|
| DS- to `DRD-` | U4 | 13 |
| to the read strobe | U13 | 8.5 |
| to valid data at the chip | module [DS] | 75 |
| through to the bus | U9, U10 | 17.5 |
| **Sum** | | **114** |

The CPU needs the data 330 ns after DS- (T-2). From this the drivers of the 16 bit board take their part on the way out (DS-) and back (data); about **250 ns** are left at the bus connector. This number is calculated from the
schematic of the board, not measured. So there are more than 130 ns to spare, and BUS WAIT- is not needed (T-1, Q-3). The vector is there after 21 ns.

### 5.2 The critical points

| Point | Needed | There is, at worst |
|---|---|---|
| Address stable after the strobe of the chip | 1 ns | guaranteed by the circuit (2.2): at least three delays in a row |
| Write data stable after the end of the write strobe | 1 ns | strobe ends at most 21.5 ns after DS-, the CPU holds the data some 75 ns |
| Address word stable after the clock of the counters | 5 ns | clock at most 22 ns after DS-, data again some 75 ns |
| Pause between two accesses of the chip | 40 ns | more than 500 ns |
| Card leaves the bus after reading | - | at most 40 ns after DS- |

The 75 ns are those of the data sheet formula of the CPU at 4 MHz, before the drivers of the board. Their difference in delay between DS- and the data goes off from it; that is why U4, U9, U10 and U13 to U16 are of the fast **AHCT**
series. With HCT the margin would be used up in the worst case.

## 6. Module, supply and reset

**Mode.** The module is delivered with `CFG2` = 1 and `CFG1` = `CFG3` = `CFG4` = 0; that is PSP mode 3: 16 bits, address and data apart [MOD]. Only the solder bridge **`PSP_E` has to be closed**.

**`CS` must be tied to 3.3 V on the card** (EXT2 pin 23). On the module there is only a resistor of 33 kΩ to 3.3 V, and in this mode the chip pulls the pin down itself with 28 to 112 µA [DS]. With the typical 56 µA some 1.5 V are left,
but the chip needs 2.0 V for a "1".

**INT-** (EXT2 pin 22) also tells the chip at power on which interface to use, and has to be low then; `PSP_E` does that. So the card must not have a pull-up there. The inputs of U13 and U14 are CMOS and do not pull.

**Supply.** U19 (LD1117V33) makes 3.3 V. The chip takes 103 mA at most at 10 Mbit/s and its transformer 80 mA [DS]; with the LEDs that stays below 0.25 A, so the regulator has to burn some 0.4 W: a small heat sink or a copper area.

**5 V at the chip before 3.3 V is there (Q-7).** All digital pins may have up to 6.0 V against ground as an absolute limit, and this value does not depend on the supply of the chip (unlike the pins of the crystal, whose limit is
"VDD + 0.3 V") [DS]. 3.3 V follows 5 V by a short moment only. On paper this is fine; the data sheet says nothing expressly about a chip without supply.

**Data lines of the chip.** Nobody drives them between the accesses; 47 kΩ to ground hold them.

## 7. Connectors and jumpers

### 7.1 Bus: X10 to X13, 96 pins

The card belongs into **X13**, the lowest slot, never into X9 (REQUIREMENTS.md 3.4). **Only a short card fits into X12 above it**: the slots are 22.86 mm apart (drawing of the 16 bit board, Ms 889213), which leaves about 18 mm above the card,
and the module in its sockets needs some 24 to 26 mm (estimate). The clock card (P8000 Echtzeituhr v1.2) is 106.7 x 40.6 mm; the module begins 51 mm from the bus edge (8.1), so about 11 mm stay free between them.

| X13 | X12 | X11 | X10 | X9 |
|---|---|---|---|---|
| Ethernet | clock | DRAM | empty | empty |

The chain ends at the clock card, which does not connect `a24` and `c24`. That does no harm, as neither the clock card nor the DRAM card uses VI. The clock answers at FDE1 to FDFF, the Ethernet card at FE00 to FE05.

Alternative: DRAM in X13, Ethernet in X12, clock in X11. It has two conditions:

- The DRAM card must hand the chain on. The card "P8000 16 MB RAM-Board" does: `a24` and `c24` are joined in its schematic and by a track in its layout. The original DRAM cards probably do not.
- The DRAM card must be low, as the wired side of the Ethernet card lies above its SIMMs: up to about 15 mm above its board is fine, more than 18 mm is too high (estimate; the height is not measured yet).

All signals used are on X10 to X13 of index 1 and of index 4 (T-4).

| Pin | Signal | Pin | Signal |
|---|---|---|---|
| a1, c1, a2, c2 | BUS ST0, ST1, ST2, ST3 | a24 | B_IEI |
| a3 | BUS R/W- | c24 | B_IEO |
| c3 | BUS B/W- | a23 ... a16 | BUS A1, A3 ... A15 |
| a4 | BUS DS- | c23 ... c16 | BUS A0, A2 ... A14 |
| a6 | BUS VI- | a32 ... a25 | BUS AD1, AD3 ... AD15 |
| c7 | BUS MRESET- | c32 ... c25 | BUS AD0, AD2 ... AD14 |
| b1-b5 | +5 V | b25-b31 | GND |

All other pins stay open.

### 7.2 Module

| EXT1 | Signal | EXT2 | Signal |
|---|---|---|---|
| 1, 3, 25 | +3.3 V | 1, 3 | +3.3 V |
| 2, 4, 26 | GND | 2, 4 | GND |
| 5-18 | A0-A13 from the counters | 5-20 | D0-D15 |
| 19-24 | open (settings, clock, LEDs) | 21 and 26 | write strobe (`WRH`, `WRL`) |
| | | 22 | INT- |
| | | 23 | +3.3 V (`CS`) |
| | | 24 | open (setting) |
| | | 25 | read strobe (`MOSI` = `RD`) |

The connector UEXT stays free: it is wired in parallel to INT-, CS and the strobes.

### 7.3 Jumpers

| Jumper | Fitted | Open |
|---|---|---|
| J1 | base `FE00` | base `FE40` |

| Vector | J4 | J3 | J2 |
|---|---|---|---|
| `F0` | fitted | fitted | fitted |
| `F2` | fitted | fitted | open |
| `F4` | fitted | open | fitted |
| `F6` | fitted | open | open |
| `F8` | open | fitted | fitted |
| `FA` | open | fitted | open |

The two other settings give `FC` and `FE`. **They must not be used:** they are not free for the user (I-3).

### 7.4 Test points

A row of pins for the logic analyser: `SEL-`, `COUNT`, `RD`, `WR`, `INT-`, `ENABLE`, `VI-`, `B_IEI`, `B_IEO`, GND.

## 8. Parts

| Ref. | Part | Task |
|---|---|---|
| U1, U4 | SN74AHCT138N | kind of the cycle; ports and strobes |
| U2, U3 | CD74HCT688E | address comparison |
| U5-U8 | CD74HCT163E | address counters |
| U9, U10 | SN74AHCT245N | data transceivers |
| U11, U12 | SN74AHCT541N | vector; status |
| U13 | SN74AHCT04N | inverters |
| U14 | SN74AHCT02N | end of an access; `IRQ` |
| U15 | SN74AHCT08N | count clock, enable of the data, `B_IEO` |
| U16 | SN74AHCT32N | selection, vector on |
| U17 | SN74HCT74N | enable flip-flop |
| U18 | SN74LS38N | request on VI-, open collector |
| U19 | LD1117V33, TO-220 | 3.3 V |
| - | Olimex MOD-ENC624J600 | the network |
| R | 4 x 10 kΩ, 2 x 4.7 kΩ, 17 x 47 kΩ (arrays for the data lines) | jumpers; strobes; data lines and `B_IEI` |
| C1-C21 | 47 µF at +5 V (C1) and at 3.3 V (C2), 100 nF at each IC (C3-C20) and at 3.3 V (C21) | |
| J1-J4 | pins with jumpers | 7.3 |
| X | plug, DIN 41612, 96 pins, as on the DRAM card | bus |
| - | 2 double rows of 13 for EXT1 and EXT2 | module |

Looked at on 2026-12-27: distributors have all ICs in stock in the DIP case, for about 1 to 1.50 euro each; the SN74HCT74N showed no stock at that place, the CD74HCT74E is an equivalent part.
U12 always belongs to the card: the driver looks for the card with it, and it shows a broken chain.

Take the families as given: the AHCT parts for the timing (5.2), TTL levels everywhere because the bus and the chip give no full 5 V.

### 8.1 Rough placement

![Rough placement](hardware/layout.svg)

For the first try: a Eurocard with hole grid, used crosswise and cut from 160 to 140 mm, the width of the DRAM card (140 x 150 mm). So it runs in the same guide rails and ends 50 mm before the outer edge of the DRAM card.
The picture is true to scale; the place of the bus connector is taken from the drawing of the DRAM card (Ms 889215), the measures of the module from its manual. Details follow after the first try with real hardware. [WIRING.md](WIRING.md) lists every wire for this placement and shows the solder side.

## 9. What the simulation checks

`python3 hardware/simulate.py` builds the circuit from `circuit.py` and puts it on a model of the bus with a model of the chip. In each run every output gets another delay between the smallest and the largest value of [TI], and the signals
of the bus are shifted against each other by up to 15 ns. **302 runs, among them all parts slowest and all fastest: no fault**
(`simulate.py 300`; without a number it makes 202). Checked are:

- load, write, read back in packet memory and registers, bytes crossed, carry through all counters; data on the bus within 250 ns;
- setup and hold times of counters, flip-flop and chip, strobes never together, pause between accesses;
- status, request, vector, chain, a cause that has gone, switching off in the middle of a copy, reset, power on;
- no reaction to other addresses (each bit of the address wrong once), wrong width, and all other kinds of cycles.

Does it notice faults at all? Four were built in on purpose: count clock straight from the decoder, width not checked, VI- without IEI, flip-flop without reset. All four were found.

**What it cannot say:** whether data sheets and manual were read correctly, the true shape of the signals on this bus, reflections and supply noise. The bus model is made from the data sheet of the CPU, not from measurements.

## 10. Building it, and open points

First a wired board (REQUIREMENTS.md, chapter 7, step 1) by [WIRING.md](WIRING.md), then the layout. In this order:

1. Without the module: 3.3 V at the sockets, strobes low, the flip-flop can be set and cleared, `FE05` shows it in bit 0, the chain in bit 2 and `1` in the upper half. Bit 1 means nothing yet: INT- is open without the module.
2. With the module (`PSP_E` closed): `EIDLED` at word address `3F3A` gives `21` in its low byte, which the CPU sees in the upper half of the word.
3. Write and read back the memory with `otir` and `inir`; then the interrupt.

| No. | Open | For whom |
|---|---|---|
| H-1 | Height of the module in its sockets. The rest is known from its manual: EXT1 and EXT2 are 27.94 mm apart, all pins in the grid of 2.54 mm, on the lower side | owner, when it is here |
| H-2 | The size of the card is settled (8.1). Left: how the network cable gets out of the case, past the bracket that holds the cards, and its strain relief; the bracket does not reach the short card | owner |
| H-3 | How long the board holds data after DS-, at the connector (5.2). A look with the logic analyser would replace the calculation | hardware |
| H-4 | Value of the pull-up at VI- on the 16 bit board; U18 can take 24 mA | hardware |
| H-5 | Is B_IEI really driven in X13 of this machine? Without it the card stays silent (47 kΩ to ground); bit 2 of `FE05` shows it | hardware |
| H-6 | Schematic in KiCad from `circuit.py`, then the layout | hardware |

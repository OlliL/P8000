# P8000 Ethernet card: requirements of the software

What the kernel of WEGA 4.0 (WEGA with the network of 2.11BSD) needs from an Ethernet card for the P8000, so that the driver stays small and the machine stays usable
under load. Written from the side of the kernel; how the card fulfils it is the matter of the hardware design. Where a requirement cannot be met or costs too much, say so:
most can be traded, the column "Why" and "If not" say for what.

State: draft, 2026-12-27. The controller is the ENC624J600 of Microchip on a ready module; looked at before: RTL8019AS (needs BUS WAIT-, so a CPLD) and AX88796B (hardly to be had; its draft is kept in [REQUIREMENTS_AX88796B.md](REQUIREMENTS_AX88796B.md)). No card and no driver exist yet.
For the P8000 only; no card for the S8000 is planned.

**Marks:** *must*: without it the driver does not work or the machine is in danger. *should*: costs speed or comfort when missing. *open*: to be decided together.
**Sources:** [HW] P8000-Hardwarehandbuch 06/88 (`books/P8000_Hardwarehandbuch`), [SYS] WEGA-Systemhandbuch 01/89, chapter 8, [CPU] data sheet of the Z8001, column 4 MHz,
[K] the source of the kernel (github.com/OlliL/ZEUS-WEGA). [DS] data sheet of the ENC424J600/624J600, DS39935C
(https://ww1.microchip.com/downloads/en/DeviceDoc/39935c.pdf), [ER] its errata, DS80477A of 2009 (https://ww1.microchip.com/downloads/en/DeviceDoc/80477a.pdf; a version B of 2019 exists, not read yet),
[MOD] schematic of the module (https://www.olimex.com/Products/Modules/Ethernet/MOD-ENC624J600/resources/MOD-ENC624J600-schematic.pdf).

## 1 In short

- A card for the memory bus of the 16 bit board, X9 to X13, that carries the module **Olimex MOD-ENC624J600**: controller, PHY, crystal and RJ45.
- It is spoken to by **I/O instructions only**, through **three ports**: address, data, control (chapter 5).
- **Counters on the card** give the chip its address and count on after each word, so a packet goes into memory with one `inir`. Registers and packet memory of the chip are both reached this way.
- The two **bytes of the data port are crossed**.
- **24 KB** of packet memory in the chip.
- **Vectored interrupt** on VI with a vector the kernel has free. An **enable flip-flop on the card** keeps it silent after a reset, as the chip has no reset pin. The card is the **last one on VI** in the chain (I-8).
- No DMA into the main memory, no BUS WAIT-.

## 2 How the driver will work

This is what the requirements come from.

1. A packet arrives. The card puts it into its own memory and requests an interrupt.
2. The interrupt routine is short: it clears the enable flip-flop of the card (control port) and wakes `netproc`, a process of the kernel. It copies nothing, as a long copy there would lose characters of the serial lines,
   and it **never touches the address or data port**: a copy may just be going on there.
3. `netproc` runs when the kernel gives it the CPU, reads the causes, takes all packets out of the card and sets the flip-flop again.
4. Sending is done by the process that sends, or by `netproc`: copy the packet into the card, start it. The "sent" interrupt leads to the next one.

Loading the address and copying belong together, and only processes in the kernel do it; they do not interrupt each other. So the counters need no lock.

So two things count: the card must hold what arrives **until `netproc` has its turn**, and the copy through the data port must be **fast**, as the CPU does it.

## 3 Requirements

### 3.1 Controller

| No. | | Requirement | Why | If not |
|---|---|---|---|---|
| C-1 | must | The ENC624J600 with its 16 bit parallel interface, PSP mode 3: address and data apart, one strobe to read, two to write [DS]. On the module: `CFG2` = 1, `CFG3` = `CFG4` = 0 (so it is delivered), the bridge `PSP_E` closed [MOD] | All registers and the whole memory can be reached with 16 bits | Modes with 8 bits: about twice the time for each copy |
| C-2 | must | All 14 address lines of the chip come from the counters | The own data window of the chip is only 8 bits wide, whatever the mode [DS] | See C-1 |
| C-3 | - | 24 KB of packet memory are in the chip. Planned: 3 KB to send, 21 KB to receive, 13 packets of the largest size; at 10 Mbit/s they arrive within some 17 ms; so long may `netproc` be late | | |
| C-4 | - | When the memory is full, the chip drops the new packet and keeps those it has [DS] | A flood then costs the CPU nothing | - |
| C-5 | - | The Ethernet address is in the chip from the factory and stands in its registers after each reset [DS]; no EEPROM is needed | | |
| C-6 | - | 10 Mbit/s are enough. The chip can do 100 too; the **driver** has it offer only 10 | The CPU is slower than the line by far (chapter 4). At 100 Mbit/s the memory is full in a tenth of the time | - |

The errata [ER] hold nothing that stops us: the AES unit computes wrongly (not used), one bit for the cryptography can be set in one way only (not used), small deviations of the signals on the line, and at 10 Mbit/s half duplex a packet
is rarely lost after a collision. On a switch, with full duplex, there are none.

### 3.2 Data path

The Z8000 has the first byte of a word (the even address) on AD8 to AD15, the chip has it on its D0 to D7.

| No. | | Requirement | Why | If not |
|---|---|---|---|---|
| D-1 | must | The data port is a 16 bit port with the **bytes crossed**: AD8-AD15 to D0-D7 of the chip, AD0-AD7 to D8-D15 | A packet is then in memory in the order of the net, with one `inir` or `otir` (10 clocks for 2 bytes [CPU]) | The CPU turns each word itself: about four times as long (estimate) |
| D-2 | - | The registers go the same way, so their bytes come crossed too. The driver knows it and has its constants the other way round: two 74x245 are enough | Saves a second way for the data | - |
| D-3 | must | The data port keeps up with `inir` and `otir`: one word every 10 clocks, 2.5 µs, without the driver asking in between | Otherwise a loop with a test for each word | - |
| D-4 | must | Only whole words are transferred: `WRL` and `WRH` of the chip together | The driver writes no single bytes | - |
| D-5 | must | The address port is **not** crossed: AD0-AD13 to the counters | The address is a number, not a part of a packet | The driver can turn it, if the board gets easier |
| D-6 | must | The counters go on by one **after the end** of each access to the data port, reading and writing, never during it; no spikes on the strobes | Otherwise the address changes while the data are being taken | - |

The chip drives 3.3 V only: the 74x245 need inputs with TTL levels (such as HCT). Its own inputs bear 5 V [DS].

### 3.3 Addresses

| No. | | Requirement | Why |
|---|---|---|---|
| A-1 | must | Only standard I/O (status `ST3-ST0` = `0010` [CPU]). Not special I/O, not memory, not the acknowledge cycles | Special I/O belongs to the MMUs |
| A-2 | must | The upper address bits (A6-A15) are all decoded | Other devices lie close by (below) |
| A-3 | should | A block whose base is chosen by jumpers, at least two choices. Proposal: `FE00`, other choice `FE40`. The three ports need 8 addresses; a larger block that repeats them is fine up to 64 | Free, see the table below |
| A-4 | should | The map of chapter 5 | Driver, card and model in MAME can be made at the same time |
| A-5 | must | No access may hang the machine or disturb others, also in a wrong order or before the chip is ready | The kernel looks for the card at every start |

**Taken addresses of the standard I/O.** Searched 2026-12-27: all drivers of the WEGA kernel, its boot and standalone programs (`sa.*`, diagnosis), the 16 bit monitor, `contrib` with the clock driver `sa.timer`,
the hardware manual, the model in MAME and the schematics of the tape and clock cards.

| Addresses | Device | Used by | Source |
|---|---|---|---|
| `D000`-`D0FF`, odd | DMA card of the tape; `D001` segment, `D003` start | `mt.c` | The card decodes only A8-A15 and A0-A3, so it answers in the whole block (schematic "Tapeinterface") |
| `FDE1`-`FDFF`, odd | Clock card with the RTC 72421 ("P8000 Echtzeituhr") | `sa.timer`, `timer.c` of `contrib` (`rtc72421.h`) | All address bits decoded (schematic) |
| `FEF1`-`FEFF`, odd | Clock module U130 | `timer.c`, `hwprobe.c`, `sa.timer` | `u130.h`, schematic |
| `FF1F` | Card of the second CPU (U80601, WDOS) | `cpu2.c` | Its decoding is not known: keep away from `FF00`-`FF7F` |
| `FF81`-`FF8F`, odd | SIO0, SIO1 (`tty4` to `tty7`) | `siok.c` | [HW] |
| `FF91`-`FF9F`, odd | PIO0, PIO1: coupling to the 8 bit board | `koppel.s` | [HW] |
| `FFA1`-`FFA7`, odd | PIO2: hard disk controller | `disk.s` | [HW] |
| `FFA9`-`FFB7`, odd | CTC0, CTC1: baud rates, single step, tape, clock | `siok.c`, `event.s`, `mt.c` | [HW] |
| `FFB9`, `FFD9` | RUN lamp off, on; on index 1 `FFD9` is the segment violation register | `mch.s` | [HW] |
| `FFC1`, `FFC9`, `FFD1` | Configuration, system break, normal break | `bmch.s`, `mch.s` | [HW] |
| `FFE1` | RETI | all interrupt routines of Z80 devices | [HW] |
| `FFE9` | Soft reset (index 4) | - | [HW] |
| `FFF1`, `FFF9` | Trap low byte, first word of the instruction | `mch.s` | [HW] |

Not on this bus: the addresses `08` to `2F` for `tty0` to `tty3` in `sioconst.h` are ports of the Z80 on the 8 bit board. The MMUs (`F6`, `FA`, `FC` with the command in the upper byte) are special I/O, see A-1.

**Free**, so far as this search shows: all from `FE00` to `FEEF`, and nearly all below `FDE0` but for the block of the tape card. So `FE00`-`FE3F` and `FE40`-`FE7F` are free.
Reading an address without a device does not hang: the kernel does so at each start, looking for the clock [K].

### 3.4 Interrupt

| No. | | Requirement | Why | If not |
|---|---|---|---|---|
| I-1 | must | Request on **BUS VI-**, open collector, as long as a cause is there that the driver has not turned off, **and only while IEI is active** | Nothing gets lost when several causes come together. A request while a device before it is still served would lead to an acknowledge that nobody answers: a random vector, panic | - |
| I-2 | must | In the acknowledge cycle of VI the card puts its **vector on AD0-AD7** | The controller has only a line, the CPU wants a number. All others on VI do the same | NVI, below |
| I-3 | must | The vector is one of `F0`, `F2`, `F4`, `F6`, `F8`, `FA`, by jumpers; proposal `F0`. Always even | WEGA has kept these six for devices of the user [SYS]; any other ends in a panic | - |
| I-4 | must | The card takes part in the priority chain: it answers only when IEI is active | The chain goes on from the 16 bit board over X13, X12 ... X9 [HW]; without it two devices answer at once and the vector is wrong | - |
| I-5 | must | With IEI active the card answers **every** acknowledge cycle of VI, even when its cause has just gone. No memory of the request is needed | An unanswered cycle gives a random vector: panic. An interrupt without a cause does no harm: `netproc` is woken, finds nothing and sleeps again | - |
| I-6 | must | **An enable flip-flop on the card**, bit 0 of the control port. BUS MRESET- **and power on** clear it; only the driver sets it. Cleared, the card requests nothing | The chip has no reset pin [DS]: after a reset of the 16 bit board it may go on requesting. At power on `PSP_E` pulls its interrupt line low, which looks like a request. A kernel without the driver panics at the first interrupt of the card: the machine would not start | - |
| I-7 | should | No state of its own for "in service", no need for `RETI` | The driver turns the causes off itself. The bytes `ED 4D` that the kernel writes to `FFE1` for the other devices must do no harm | The driver can send them, it costs little |
| I-8 | must | **No device behind the card in the chain uses VI**; to be said clearly in the manual of the card | It follows from I-5: the card answers for all behind it. The clock and the DRAM card do not use VI (their schematics, checked by the hardware side) | The card must remember its request and block those behind it |

The place at the end of the chain is right: the serial lines go first, the card can wait.
The line of the chip is active low and stays low as long as a cause is there [DS]; it is not an open collector, so the card makes the request on BUS VI- from line, flip-flop and IEI.
When the driver sets the flip-flop while a cause is still there, the card requests again at once: nothing gets lost.
I-1, I-4 and I-5 can be done with some 74 logic, without a CPLD or GAL.
The chain on the bus: X13 is the first slot. The DRAM card in the machine ("P8000 RAM 16 MB") joins `a24` and `c24` (its schematic), so the chain goes on through it. The original DRAM cards name no such pins [HW] and probably interrupt it.
The Ethernet card in X13 depends on neither.

**Not in X9:** on index 1 its pin `c24` is not B_IEO but `TESTDATA-` [HW]; low there turns off the data drivers of the 16 bit board (schematic Ms 889255, sheet 8). The Ethernet card must not sit there, as it drives B_IEO,
and neither should a DRAM card that joins the two pins: it would hand the chain on to `TESTDATA-`. Best: Ethernet in X13, the short clock card in X12, as the module on the
Ethernet card is higher than one slot (HARDWARE.md 7.1), DRAM in X11.

Should another card with VI come one day, it must sit before the Ethernet card in the chain (I-8).

**Other way, if I-2 and I-4 are too much:** BUS NVI-, without vector and chain. The kernel locks NVI and VI together, so it would work. But NVI is used by the card of the second CPU [K], both could not be in one machine,
and the kernel has to be changed in one place more. Only second choice.

### 3.5 Timing and bus

| No. | | Requirement | Why |
|---|---|---|---|
| T-1 | must | All accesses work **without BUS WAIT-** | The card is for the 16 bit board of **index 1**, which nearly all machines have (owner, 2026-12-27); there BUS WAIT- cannot be used [HW]. Index 4 (P8000 compact) is rare, but the card should run there too |
| T-2 | must | At 4 MHz [CPU]: data valid 330 ns after DS- goes low (I/O), DS- is low for 410 ns; vector valid 455 ns after DS- in the acknowledge cycle. These are values at the CPU; the drivers of the board take their part | The CPU has one wait state built into I/O, no more without BUS WAIT- |
| T-3 | must | BUS MRESET- clears the enable flip-flop (I-6). The chip itself is reset by the driver (5.3) and by power on | It has no reset pin |
| T-4 | must | The signals used are on all of X10 to X13, of index 1 and of index 4 | Some signals of row b are only on X9, and index 4 has some there that index 1 has not [HW] |
| T-5 | must | The card is quiet when it is not addressed, also during refresh and memory cycles | It shares the bus with the main memory |
| T-6 | must | The strobes of the chip are active **high**: the card keeps them low when idle and at power on. Never read and write at once [DS] | An access nobody meant could write into the chip |

T-1 and T-2 are met by the chip on paper [DS]; in brackets what the CPU gives:

- Read: data valid 75 ns after the strobe (330 ns, less decoder and drivers; some 250 ns are left, says the hardware side); the address 1 ns before it.
- Write: strobe 6.5 ns, address and data 3.5 ns before it and 1 ns after its end.

Left for the design: the sum with decoder, drivers and counters, above all the hold time when writing.

### 3.6 Status

| No. | | Requirement | Why | If not |
|---|---|---|---|---|
| S-1 | must | The control port can be read: flip-flop, request of the chip, `B_IEI`, revision of the card (5.1). Reading changes nothing | The driver looks for the card without writing anything; `netproc` sees at once whether the chip still wants something; a broken priority chain, which keeps the card silent, can be seen | The driver finds the card only by writing, and a broken chain looks like a dead card |

### 3.7 Not needed

- **DMA into the main memory**: the buffers of the network lie scattered in small pieces, and the CPU has to read every byte for the checksum anyway.
- **The packet memory in the address space of the CPU**: a copy from memory takes 9 clocks a word instead of 10, and it would need a segment of the MMU.
- Multicast filters, boot ROM, full duplex, 100 Mbit/s, BNC.

### 3.8 Nice to have

- LEDs for link and activity: the first question at any fault.
- A place to measure at: request, IEI, IEO, select.

## 4 What speed to expect

At 4 MHz, for one packet with 1460 bytes of data; computed from the clocks of the instructions, not measured:

| Step | Time |
|---|---|
| On the line, 10 Mbit/s | 1.2 ms |
| Out of the card, 16 bits with counters | 1.9 ms |
| Checksum by the CPU (assembler) | 1.9 ms |
| Copy to the program | 1.6 ms |
| TCP, IP, system calls, change of process | unknown |

So the copy and the checksum alone limit it to some 270 KB/s; with the rest 50 to 150 KB/s are a rough guess. To or from the disk it will be less. The line is never the limit, the CPU is. That is why D-1 is the most valuable point of this list.

The chip can compute the checksum itself, some 15 µs for a full packet [DS]. The three steps of the CPU together, for one full packet:

| | Checksum by the CPU | Checksum by the chip |
|---|---|---|
| 8 bits, without counters | 7.2 ms | 5.3 ms |
| 16 bits with counters | 5.4 ms | 3.5 ms |

First the CPU does it: the checksum of the chip changes the part of 2.11BSD, and it does not see a fault on the way from the chip into memory. A later step of the software only; the card needs nothing for it.

## 5 Ports and how to use them

### 5.1 Ports

Offsets from the base (A-3).

| Offset | Width | Direction | What |
|---|---|---|---|
| `00` | word | write | **Address:** AD0-AD13 are loaded into the counters. It is an address of the chip in words: byte address / 2 |
| `02` | word, crossed (D-1) | read, write | **Data:** the word at that address; afterwards the counters go on by one |
| `05` | byte, AD0-AD7 | write | **Control:** bit 0 = 1: interrupt on, 0: off. The other bits: 0 |
| `05` | byte, AD0-AD7 | read | **Status** (S-1): bit 0 the flip-flop, bit 1 = 1: the chip requests, bit 2 = `B_IEI`, bit 3 always 0, bits 7-4 the revision of the card, now 1. At rest with a whole chain it reads `14`, switched on `15` |
| others | | | No effect |

### 5.2 Addresses in the chip (in words)

| Address | What |
|---|---|
| `0000`-`2FFF` | Packet memory, 24 KB |
| `3F00`-`3F4F` | Registers |
| `3F80`-`3FFF` | The same registers to set or clear single bits |

### 5.3 What the driver has to do

- **Only processes use address and data port**, the interrupt routine only the control port (chapter 2).
- **End of the ring:** the counters do not go back to its start. A packet that crosses the end, and also its head of 8 bytes, is read in two parts:
one `inir` to the end, the address of the start into the address port, a second `inir` for the rest; both with 16 bits.
- **Look for the card and start it:** read the status first: bit 3 is 0 and bits 7-4 are a known revision, or there is no card. This alone is no proof, as a port without a device may read as anything. Then [DS, 8.1]: write `1234` to `EUDAST` and read it back, with a limit of time; the device number in `EIDLED` (bits 7-5 = `001`; the whole low byte is `21` in revision A2); wait for `CLKRDY`; reset the chip
  by `ETHRST`; wait 25 µs; `EUDAST` must be 0 again; wait 256 µs more before the PHY is touched.
- **Offer only 10 Mbit/s** (C-6), then start the negotiation again.
- **Duplex:** when the link comes up or changes, set the MAC to what the PHY negotiated; the chip does not do it by itself.
- **Clear causes** only through the registers that clear single bits, or one that has just come gets lost.
- **An interrupt without a cause** is no fault (I-5). It can come **before the network is set up**, even with the flip-flop cleared: another device takes its request back just before the acknowledge cycle, and the card answers for it.
  So the interrupt routine must be safe from the start of the kernel on: clear the flip-flop, and wake `netproc` only when it is there.
- **`B_IEI` (bit 2) may be 0 for a short time:** a device further up in the chain is being served. Only when it stays 0 over many readings, spread over some time, the chain is broken; then the driver says so once.

## 6 Open questions

| No. | Question | For whom |
|---|---|---|
| Q-1 | Answered (owner, 2026-12-27): index 1, so T-1 is a must | - |
| Q-2 | Answered (owner, 2026-12-27): one DRAM card and the clock card are in the machine, so three of the five slots X9 to X13 are free. The cards can be moved so that X13 is free for the Ethernet card (I-4). Not every slot will do: X9 is to be avoided (3.4) | hardware |
| Q-3 | Answered on paper (2026-12-27): the ENC624J600 meets T-2 without BUS WAIT- (3.5). Left: the sum with decoder, drivers and counters | hardware |
| Q-4 | Answered (2026-12-27): `FE00`-`FE7F` is free, table in 3.3. The 16 bit board itself decodes only odd addresses from `FF81` on (A0 and A7-A15 all 1; schematic Ms 889255, sheet 7) | hardware |
| Q-5 | Answered (2026-12-27): the DRAM card in the machine is no gap, it joins B_IEI and B_IEO (its schematic). For the clock card it does not matter: in X13 the Ethernet card does not depend on it, and neither of the two uses VI (I-8). But see X9 in 3.4 | - |
| Q-6 | Buy the module, best two of them: one for the first try, one for the card. Price and stock as the hardware side found them: 12 euro at Olimex, orders from January 4 | owner |
| Q-7 | The supply of 3.3 V for the module, and whether signals of 5 V may reach the chip before it has its supply | hardware |
| Q-8 | Version B of the errata (DS80000477B, 2019): is there anything new in it? | software |

## 7 How it is tested

1. **The real module early**, on a breadboard card: load the address, write and read back the packet memory with `otir` and `inir`, read the registers, one interrupt with the right vector, a reset of the 16 bit board while the chip requests.
   A small program for that, without the kernel of the network.
2. A model of the card in MAME with the ports of chapter 5; the driver `if_enc.c` runs with it: ARP, `ping`, telnet, ftp to Linux. MAME has no model of this chip, it is written from the data sheet.
   So a point misread there would be wrong in the model and in the driver alike, and the test would not see it. Against that: the driver of Linux for this chip (`encx24j600.c`; it uses SPI, but the same registers and steps) as a
   second source, and step 1. The model proves the logic, not the timing.
3. The kernel with the driver on the real card; long transfers in both directions while the serial lines and the disk are busy.
4. A flood of packets from the net: the machine stays usable, no panic.

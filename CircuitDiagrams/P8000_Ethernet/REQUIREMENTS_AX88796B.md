> **Superseded draft, kept as a fallback.** This is the design for the **AX88796B** of ASIX as it stood on 2026-12-27. It was given up because the chip is hardly to be had.
> The card is planned with the ENC624J600 instead: [REQUIREMENTS.md](REQUIREMENTS.md). Nothing here is kept up to date; numbers such as "D-1" or "I-5" are those of this draft.

# P8000 Ethernet card: requirements of the software

What the kernel of WEGA 4.0 (WEGA with the network of 2.11BSD) needs from an Ethernet card for the P8000, so that the driver stays small and the machine stays usable
under load. Written from the side of the kernel; how the card fulfils it is the matter of the hardware design. Where a requirement cannot be met or costs too much, say so:
most can be traded, the column "Why" and "If not" say for what.

State: draft, 2026-12-27; the controller is the AX88796B since the same day (before: RTL8019AS). No card and no driver exist yet. For the P8000 only; no card for the S8000 is planned.

**Marks:** *must*: without it the driver does not work or the machine is in danger. *should*: costs speed or comfort when missing. *open*: to be decided together.
**Sources:** [HW] P8000-Hardwarehandbuch 06/88 (`books/P8000_Hardwarehandbuch`), [SYS] WEGA-Systemhandbuch 01/89, chapter 8, [CPU] data sheet of the Z8001, column 4 MHz,
[K] the source of the kernel (github.com/OlliL/ZEUS-WEGA). [AX] data sheet of the AX88796B, version 1.15 of 2012-01-13
(https://www.asix.com.tw/en/support/download/file/427). *(NE)*: general knowledge on the NE2000 and the DP8390, to be checked.

## 1 In short

- A card compatible with the **NE2000** for the memory bus of the 16 bit board, X9 to X13.
- Controller: the **AX88796B** of ASIX: the registers of the NE2000, 16 KB of memory and the PHY in one chip, and it never needs a wait: data after 35 ns at most [AX].
  The RTL8019AS, the first choice, may ask for a wait, which the board of index 1 does not hear; it would need a CPLD around it (found by the hardware side).
- It is spoken to by **I/O instructions only**: byte registers at odd addresses, one 16 bit data port.
- The two **bytes of the data port are crossed**, so that a packet goes into memory with one `inir`.
- **16 KB** of packet memory on the card.
- **Vectored interrupt** on VI with a vector the kernel has free; silent after a reset. The card is the **last one on VI** in the chain (I-8).
- No DMA into the main memory.
- For the 16 bit board of **index 1**: the card cannot make the CPU wait (T-1).

## 2 How the driver will work

This is what the requirements come from.

1. A packet arrives. The card puts it into its own memory and requests an interrupt.
2. The interrupt routine is short: it reads the cause, turns the interrupts of the card off and wakes `netproc`, a process of the kernel. It copies nothing, as a long copy there would lose characters of the serial lines.
3. `netproc` runs when the kernel gives it the CPU, takes all packets out of the card and turns its interrupts on again.
4. Sending is done by the process that sends, or by `netproc`: copy the packet into the card, start it. The "sent" interrupt starts the next one.

So two things count: the card must hold what arrives **until `netproc` has its turn**, and the copy through the data port must be **fast**, as the CPU does it.

## 3 Requirements

### 3.1 Controller

| No. | | Requirement | Why | If not |
|---|---|---|---|---|
| C-1 | must | The registers of the DP8390 and the way of the NE2000 to the packet memory (remote DMA through a data port) | Known, documented, a model of it is in MAME, so the driver can be written before the card exists | Another controller: another driver, and no model to test with |
| C-2 | must | 16 bit wide access to the packet memory | See D-1 | 8 bit: about twice the time for each copy |
| C-3 | should | 16 KB of packet memory | About 13 KB are left for receiving, 8 packets of the largest size. At 10 Mbit/s they arrive within some 10 ms; so long may `netproc` be late | 8 KB works with lower speed: more packets are lost and sent again |
| C-4 | must | When the memory is full, the card drops packets and keeps those it has; it says so in a register | A flood then costs the CPU nothing | - |
| C-5 | must | The Ethernet address (6 bytes) can be read by the driver, as in the PROM of the NE2000; every card has another one. Here: a serial EEPROM 93C46, 16 bit wide, loaded by the chip after a reset [AX] | The driver has no other place to take it from | A jumper or a constant in the kernel: two machines with the same address on one net do not work |
| C-6 | should | The mark of the NE2000 for a 16 bit card (`57 57` behind the address): the bit `NE2000_PROM` in the EEPROM [AX], see 5.2 | A second sign that the right card is there, see A-5 | The driver does not rely on it: a card with an empty EEPROM has none |
| C-7 | must | 10 Mbit/s, half duplex is enough. The chip can do 100 too: **the EEPROM limits it to 10BASE-T** (5.2) | The CPU is slower than the line by far (chapter 4). At 100 Mbit/s the memory is full after 1 ms instead of 10 ms, so more is lost | - |
| C-8 | must | After a reset the controller stands at a fixed address, without Plug and Play. The AX88796B has none; it takes the bus of the ISA kind (no pull-up at `EECS` and `EECK` [AX]) | The driver knows only the registers of the NE2000 | - |
| C-9 | must | The EEPROM can be written on the P8000, through the register of offset `29` | A new card has an empty one. The software side makes a small program for it | The EEPROM must be written before it is soldered |

The driver uses only few of the registers the chip has beyond the NE2000: the ready bit and the EEPROM (chapter 5). Duplex needs no care: with its own PHY the chip follows what was negotiated [AX].

### 3.2 Data path

The Z8000 has the first byte of a word (the even address) on AD8 to AD15, the NE2000 has it on D0 to D7.

| No. | | Requirement | Why | If not |
|---|---|---|---|---|
| D-1 | must | The data port is a 16 bit port with the **bytes crossed**: AD8-AD15 to D0-D7 of the controller, AD0-AD7 to D8-D15 | A packet is then in memory in the order of the net, with one `inir` or `otir` (10 clocks for 2 bytes [CPU]) | The CPU turns each word itself: about four times as long (estimate), some 7 instead of 2 ms for a full packet |
| D-2 | must | The registers are byte ports on **AD0-AD7**, not crossed | Byte ports of the standard I/O have odd addresses and use the lower half of the bus [CPU] | - |
| D-3 | must | The data port keeps up with `inir` and `otir`: one word every 10 clocks, 2.5 µs, without the driver asking in between | Otherwise a loop with a test for each word | See T-1 |

D-1 and D-2 together mean two ways between bus and controller, chosen by the address: three 74x245, two crossed for the data port and one straight for the registers, as the chip has all registers, even and odd, on
SD0-SD7 [AX]. They need inputs with TTL levels (such as HCT), as the chip drives 3.3 V only; its own inputs bear 5 V.
The chip cannot cross the bytes itself: its "big-endian register" exchanges whole words, not bytes. It stays 0.

### 3.3 Addresses

| No. | | Requirement | Why |
|---|---|---|---|
| A-1 | must | Only standard I/O (status `ST3-ST0` = `0010` [CPU]). Not special I/O, not memory, not the acknowledge cycles | Special I/O belongs to the MMUs |
| A-2 | must | The upper address bits (A6-A15) are all decoded | Other devices lie close by (below) |
| A-3 | should | A block of 64 bytes, the base chosen by jumpers, at least two choices. Proposal: `FE00`, other choice `FE40` | Free, see the table below |
| A-4 | should | The map of chapter 5 | Driver, card and model in MAME can be made at the same time |
| A-5 | must | No access may hang the machine or disturb others, also in a wrong order or when the controller is in reset | The kernel looks for the card at every start |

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
| I-5 | must | With IEI active the card answers **every** acknowledge cycle of VI, even when its cause has just gone. No memory of the request is needed | An unanswered cycle gives a random vector: panic. An interrupt without a cause does no harm: the driver reads the status, finds nothing and returns | - |
| I-6 | must | **After a reset and after power on no request**, until the driver has turned the interrupts on | A kernel without the driver panics at the first interrupt of the card: the machine would not start | - |
| I-7 | should | No state of its own for "in service", no need for `RETI` | The driver turns the causes off itself. The bytes `ED 4D` that the kernel writes to `FFE1` for the other devices must do no harm | The driver can send them, it costs little |
| I-8 | must | **No device behind the card in the chain uses VI**; to be said clearly in the manual of the card | It follows from I-5: the card answers for all behind it. The clock and the DRAM card do not use VI (their schematics, checked by the hardware side) | The card must remember its request and block those behind it |

The place at the end of the chain is right: the serial lines go first, the card can wait.
The line of the chip is active low and open drain after a reset [AX], on the NE2000 active high. The card takes care of it, and the driver leaves the register for it (offset `2B`) alone.
I-1, I-4 and I-5 can be done with some 74 logic, without a CPLD or GAL.
The chain on the bus: X13 is the first slot. The DRAM card in the machine ("P8000 RAM 16 MB") joins `a24` and `c24` (its schematic), so the chain goes on through it. The original DRAM cards name no such pins [HW] and probably interrupt it.
The Ethernet card in X13 depends on neither.

**Not in X9:** on index 1 its pin `c24` is not B_IEO but `TESTDATA-` [HW]; low there turns off the data drivers of the 16 bit board (schematic Ms 889255, sheet 8). The Ethernet card must not sit there, as it drives B_IEO,
and neither should a DRAM card that joins the two pins: it would hand the chain on to `TESTDATA-`. Best: Ethernet in X13, DRAM in X12.

Should another card with VI come one day, it must sit before the Ethernet card in the chain (I-8).

**Other way, if I-2 and I-4 are too much:** BUS NVI-, without vector and chain. The kernel locks NVI and VI together, so it would work. But NVI is used by the card of the second CPU [K], both could not be in one machine,
and the kernel has to be changed in one place more. Only second choice.

### 3.5 Timing and bus

| No. | | Requirement | Why |
|---|---|---|---|
| T-1 | must | All accesses work **without BUS WAIT-** | The card is for the 16 bit board of **index 1**, which nearly all machines have (owner, 2026-12-27); there BUS WAIT- cannot be used [HW]. Index 4 (P8000 compact) is rare, but the card should run there too |
| T-2 | must | At 4 MHz [CPU]: data valid 330 ns after DS- goes low (I/O), DS- is low for 410 ns; vector valid 455 ns after DS- in the acknowledge cycle. These are values at the CPU; the drivers of the board take their part | The CPU has one wait state built into I/O, no more without BUS WAIT- |
| T-3 | must | BUS MRESET- resets the card. The reset pin of the chip needs 200 µs at least, at power on also the start of the crystal (typically 1 ms) [AX]: a reset circuit on the card. A reset by the driver is possible too (chapter 5) | The 16 bit board is reset without power off |
| T-4 | must | The signals used are on all of X10 to X13, of index 1 and of index 4 | Some signals of row b are only on X9, and index 4 has some there that index 1 has not [HW] |
| T-5 | must | The card is quiet when it is not addressed, also during refresh and memory cycles | It shares the bus with the main memory |

T-1 and T-2 are met by the AX88796B on paper [AX]; in brackets what the CPU gives:

- Read: data valid 35 ns after `RDn` (330 ns, less decoder and drivers). Write: `WRn` 35 ns (about 400 ns), data stable 15 ns before its end, hold time 0.
- From one access to the next 48 ns (2.5 µs with `inir`).
- After the command for a read the data port needs up to 60 ns until its first word is ready: the driver has nothing to ask.

Left for the design: the sum with decoder and bus drivers, above all the hold time when writing (`WRn` must end before the data go), and strobes without spikes: each one at the data port moves its pointer on.

### 3.6 Not needed

- **DMA into the main memory**: the buffers of the network lie scattered in small pieces, and the CPU has to read every byte for the checksum anyway.
- **The packet memory in the address space of the CPU**: a copy from memory takes 9 clocks a word instead of 10, and it would need a segment of the MMU.
- Checksums by hardware, multicast filters, boot ROM, full duplex, 100 Mbit/s, BNC.

### 3.7 Nice to have

- LEDs for link and activity: the first question at any fault.
- A register or jumper the driver can read that tells the revision of the card.
- A place to measure at: request, IEI, IEO, select.

## 4 What speed to expect

At 4 MHz, for one packet with 1460 bytes of data; computed from the clocks of the instructions, not measured:

| Step | Time |
|---|---|
| On the line, 10 Mbit/s | 1.2 ms |
| Out of the card, D-1 fulfilled | 1.9 ms |
| Checksum (assembler) | 1.9 ms |
| Copy to the program | 1.6 ms |
| TCP, IP, system calls, change of process | unknown |

So the copy and the checksum alone limit it to some 270 KB/s; with the rest 50 to 150 KB/s are a rough guess. To or from the disk it will be less. The line is never the limit, the CPU is. That is why D-1 is the most valuable point of this list.

## 5 Map of the ports

### 5.1 Registers

Offsets from the base. The registers are those of the chip, moved two apart to odd addresses: offset = 2 * register + 1, so A1 to A5 go to SA0 to SA4.

| Offset | Register | Width | What |
|---|---|---|---|
| `01`, `03` ... `1F` | `00`-`0F` | byte, AD0-AD7 | Registers of the DP8390 |
| `20` | `10` | word, crossed (D-1) | Data port |
| `21`, `23` | (`10`, `11`) | - | **Not decoded, no effect.** In the chip they belong to the data port: a byte access that got through would move its pointer on |
| `29` | `14` | byte | EEPROM (and MII): the P8000 can write its EEPROM through it |
| `2B` | `15` | byte | Kind and polarity of the interrupt line: not touched by the driver |
| `2F` | `17` | byte, read | Status: bit 4 = the chip is ready |
| `3D` | `1E` | byte, write | "Big-endian register": stays 0 |
| `3F` | `1F` | byte | Reset of the chip by the driver, **only by reading**. Writing wakes it from a power saving mode |
| `25`, `27`, `2D`, `31`-`3B` | | byte | Other registers of the chip, not used |

What the driver has to do with it:

- **Look for the card** by writing registers and reading them back, not by the mark `57 57` alone (an empty EEPROM has none). `3F` is read only when the card has been found.
- **After a reset** wait for bit 4 of `2F`, with a limit of time. Without a card the bit may read as 1, so it is no proof of a card.
- **Ethernet address:** the chip does not take it over by itself. The driver reads it through the data port from address 0 of the card and writes it to `PAR0`-`PAR5`, as on the NE2000. Each byte comes twice, in both halves
  of the word [AX], so the crossing does not matter; the mark is at the addresses `1C` to `1F`.
- **An interrupt without a cause** is no fault (I-5).

### 5.2 EEPROM

93C46, words of 16 bits [AX]. Without `5AA5` in word 0 the chip loads nothing: no address and no mark.

| Word | Value | What |
|---|---|---|
| 0 | `5AA5` | Mark: the EEPROM has been written |
| 1 | `0006` | Number of words |
| 2 | `0204` | Bits 10-8 = `010`: negotiate 10BASE-T only, half and full duplex; bits 5 and 4 = 0: interrupt line open drain, active low; bit 2 = 1 (`NE2000_PROM`): mark `57 57` |
| 3, 4, 5 | | Ethernet address, two bytes each, the first one in the low half: `10-32-54-76-98-BA` is `3210`, `7654`, `BA98` |

## 6 Open questions

| No. | Question | For whom |
|---|---|---|
| Q-1 | Answered (owner, 2026-12-27): index 1, so T-1 is a must | - |
| Q-2 | Answered (owner, 2026-12-27): one DRAM card and the clock card are in the machine, so three of the five slots X9 to X13 are free. The cards can be moved so that X13 is free for the Ethernet card (I-4). Not every slot will do: X9 is to be avoided (3.4) | hardware |
| Q-3 | Answered (2026-12-27): the RTL8019AS does not without a CPLD; the AX88796B does, by its data sheet (3.5). Left: the sum with decoder and bus drivers | hardware |
| Q-4 | Answered (2026-12-27): `FE00`-`FE7F` is free, table in 3.3. The 16 bit board itself decodes only odd addresses from `FF81` on (A0 and A7-A15 all 1; schematic Ms 889255, sheet 7) | hardware |
| Q-5 | Answered (2026-12-27): the DRAM card in the machine is no gap, it joins B_IEI and B_IEO (its schematic). For the clock card it does not matter: in X13 the Ethernet card does not depend on it, and neither of the two uses VI (I-8). But see X9 in 3.4 | - |
| Q-6 | Where to buy the chip? ASIX lists the AX88796A as going out of production, the B without such a note. Looked at 2026-12-27, stock as the dealers state it: LCSC and JLCPCB none (about 2.60 USD); NAC Semi some 255 of the AX88796BLI (same chip, wider range of temperature, about 6.25 USD); free dealers from 3 to 15 EUR (Weyland, YIC, Win Source, Classic Components). Not at the usual shops for hobbyists. Buy some before the layout begins | owner |
| Q-7 | How does the chip come on the board: LQFP64, 7 x 7 mm, pins 0.4 mm apart [AX]. Proposal of the hardware side: let the maker of the board place it | owner, hardware |

## 7 How it is tested

1. A model of the card in MAME (on the base of its NE2000) with the map of chapter 5, the ready bit, the vector and the crossed data port; the driver `if_ne.c` runs with it: ARP, `ping`, telnet, ftp to Linux. It proves the logic, not the timing.
2. The real card first alone: write the EEPROM, read the registers, write and read back the packet memory with `otir` and `inir`, one interrupt with the right vector. A small program for that, before the kernel of the network.
3. The kernel with the driver; long transfers in both directions while the serial lines and the disk are busy.
4. A flood of packets from the net: the machine stays usable, no panic.

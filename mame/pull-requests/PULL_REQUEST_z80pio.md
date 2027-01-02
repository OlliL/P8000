# machine/z80pio: port A has priority over port B, mode 3 request dropped after RETI

While implementing the P8K port, I found this bug in the Z80-PIO implementation. P8K works without the fix so I chose to open a seperate PR for this one.

## What changed

Two changes in the interrupt logic, both from the Z80 PIO Technical Manual and
the U855 D technical description.

Priority inside the chip: a port under service blocked the other port in both
directions. The manual says "Within a PIO port A interrupts have higher priority
than those of Port B" and "Higher priority devices may interrupt the servicing
of lower priority devices" (2.0, p. 4). So port B in service must not hide a
request of port A; only port A in service blocks port B.
`z80daisy_irq_state()` and `check_interrupts()` now stop at the first port under
service and let the ports in front of it through.

Mode 3 after RETI: a request that arrives while the channel is in service is
stored, except in mode 3, where it is only passed on if the logic condition is
still met after RETI (U855 D description, 5.3, p. 16 and 7.1, p. 25).
`z80daisy_irq_reti()` now drops a pending request when the mode 3 condition is
no longer true.

## Side effects

`Z80PIO` is used by many drivers, so this needs a careful look. It only matters if both ports of one PIO interrupt, or for mode 3 requests that come in during the service.

## Tested

- P8000: a complete native build of the WEGA operating system, more than 24 hours of compiling. The two boards are coupled through interrupt driven PIOs
- VCS 80: an own test program lets port A interrupt 500 times a second while the longer service routine of port B is running (https://github.com/OlliL/P8000/blob/master/mame/tools/z80pio_nested.lua). In 60 seconds port A is served 17913 times without this change and 30009 times with it, 30000 are expected. Port B never interrupts port A
- VCS 80: data entry, running a program and all pairs of its special keys, same behaviour before and after
- Poly-880, LC 80, LLC 1 and C 80: their monitors do not use the interrupt of the PIO, nothing changes

AI disclosure: this change was made with the help of Claude Sonnet 5.5 and Claude Opus 5.6.

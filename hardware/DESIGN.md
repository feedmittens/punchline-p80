# P-80 desktop punch and reader

> **Status: designed, not built.** See [README.md](README.md) for what is
> working code and what is still a plan.

The P-80 is the computer-driven model. Plug it into anything with USB, drop
a file on the `PUNCH` drive, and it punches a deck. Feed it a deck and it reads
it back as keystrokes and as a file.

## How the host sees it

| Function | How the host sees it | Why |
|---|---|---|
| Punch | USB Mass Storage drive named `PUNCH` | Every OS can copy a file to a drive. No driver |
| Read | USB HID keyboard, plus a `DECKS/` folder on the same drive | Every OS accepts a keyboard. Cards "type" into any app |
| Status | USB CDC serial (optional, for `punchctl`) | Scriptable control and diagnostics |

**Known limitation:** HID keyboards send key positions, not characters. The
reader assumes a US layout. For other layouts, read from `DECKS/` or the serial port.

## Built from

| Module | Doc |
|---|---|
| Card path with lockstep transport | [modules/card-path.md](modules/card-path.md) |
| PM-12 punch module | [modules/punch-module.md](modules/punch-module.md) |
| RM-12 read module | [modules/read-module.md](modules/read-module.md) |
| Electronics | [electronics/mainboard.md](electronics/mainboard.md) |
| Printed parts | [printed/](printed) |
| Enclosure | [enclosure/p80.scad](enclosure/p80.scad), look in [styling/RETRO.md](styling/RETRO.md) |

## What happens when you punch a file

1. The file lands on `PUNCH`. Text files punch as Hollerith, 80 characters a
   card. Anything else punches as column-binary (12 bits a column, 120 bytes a card).
2. The picker feeds a card. S2 sees its leading edge and the transport puts column 1 under the punches.
3. The bail cycles at 10 strokes a second. For each used column the firmware
   sets the interposers, the bail punches, and the card advances. Blank columns
   are skipped during the dwell.
4. After column 80 the card moves one card pitch to the read station, and the
   next card starts at the punch. The finished card is read back **while** the
   next one is punched.
5. A mismatch sends the card to the reject pocket and re-queues its data.

## Front panel

- Amber 4-digit 7-segment display (an HT16K33 backpack) behind smoked acrylic: column number while
  punching, card count while reading, short codes when something needs you.
- Four lamps: READY, CHECK, HOPPER, CHAD.
- Four chrome toggles: FEED, REL (release), START, STOP.

## Performance targets

These are the numbers the design is built around. They replace the earlier
placeholder figures.

| | Target |
|---|---|
| Punch | Up to 10 columns/s; about 10 text cards a minute |
| Read only | About 100 cards a minute |
| Hopper / stacker | 250 cards in, 250 out, reject pocket for 20 |
| Chad drawer | 1.6 L, about 20,000 typical text cards |
| Power | USB-C PD charger, 15 V at 45 W or more; read-only on 5 V. Separate USB port for data |
| Size | About 420 × 230 × 150 mm |

## Firmware status

| Layer | Location | State |
|---|---|---|
| Hollerith encode/decode | `firmware/src/hollerith.c` | Done, host-tested |
| Keypunch logic (shared with K-29) | `firmware/src/keypunch.c` | Done, host-tested |
| Column-binary encode | — | Not written |
| USB composite (MSC + HID + CDC) | — | Not written (TinyUSB) |
| Motion, bail sync, punch sequencing | — | Not written |
| Read, calibration, verify | — | Not written |

## Open questions

- How long a drilled mild-steel die lasts before the holes get ragged (O1 tool steel should last much longer).
- Shear strength and IR transmission of the actual card stock.
- Whether a contact image sensor would read better than 12 discrete pairs.
- Noise. The chunk is a feature, within limits.

# K-29 keypunch

> **Status: designed, not built.** The keypunch logic is working, tested
> code ([`firmware/src/keypunch.c`](../../firmware/src/keypunch.c)). The
> machine itself is a design. See [../README.md](../README.md) for the full
> real-vs-plan list.

The K-29 is the manual model: you sit at it like a typewriter, and every key
you press punches one column, right then, with a chunk. No computer needed.
It's the same punch, read head, card path and main board as the P-80, with a
keyboard on the front and a card bed you can watch.

## How it works

1. Load blank cards in the hopper (upper right) and press **FEED**. A card drops to the punch station with column 1 under the punches.
2. Type. Each character key looks up its IBM 029 code and fires one punch
   stroke. The card steps one column. Blank columns: press **SPACE**.
3. Press **REL** (release). The card moves left to the read station, and you
   can see it there through the window while you punch the next one.
4. Finished cards stack at the upper left.

Because the transport moves both stations in lockstep, the card you just
finished sits under the read head while you type the next one. **DUP**
copies the column above it, one column per press, or a whole field
automatically with a program card. This is exactly how a 1960s keypunch
duplicated fields, and it's why the read station is in the K-29 at all.

## Program card

Like the old keypunches, the K-29 can automate repetitive fields. You punch a
**program card**, feed it, press **PROG LOAD**, and the K-29 reads it at the read
station and stores it. The **PROG** toggle turns it on or off.

Program rows (the same as "program 1" on an IBM 029):

| Row | In the first column of a field | In other columns |
|---|---|---|
| 12 | — | This column continues the field |
| 11 | Auto-skip the whole field | — |
| 0 | Auto-duplicate the whole field from the card at the read station | — |
| 1 | Letters allowed (alpha field) | Letters allowed |

In a numeric field, letter keys are refused (CHECK lamp, buzz) unless you hold
**ALPHA**. That catches the classic "typed an O instead of a zero" mistake.

## Keyboard

67 keys on a typewriter-style layout. Round keycaps on store-bought
MX-compatible clicky switches in a printed plate
([`../printed/k29_key_plate.scad`](../printed/k29_key_plate.scad)),
hand-wired with diodes and scanned by an Adafruit TCA8418 breakout on the I2C bus. See
[`keyboard-layout.md`](keyboard-layout.md).

| Group | Keys |
|---|---|
| Characters | A–Z, 0–9, and every IBM 029 punctuation mark: `& - / . < ( + \| ! $ * ) ; , % _ > ? : # @ ' = "` (via SHIFT) |
| Card | FEED, REL, SKIP, DUP, SPACE, BKSP |
| Shift | SHIFT, ALPHA, NUMERIC |
| Program | PROG LOAD (the PROG on/off toggle is on the panel) |
| Row pad | 12 keys labelled 12, 11, 0–9, plus **PCH**. Hold the rows you want, press PCH, and that exact combination is punched in one column. This is how you punch codes no key has, including column-binary by hand |

## Panel and indicators

- **Column gauge**: a pointer swings along an arc printed 1–80 and shows the
  column under the punches. It's an SG90 servo behind a printed dial
  ([`../printed/k29_gauge.scad`](../printed/k29_gauge.scad)) on GP22, which is
  the reject gate on the P-80.
- Amber 7-segment column readout under the gauge, for when you need the exact number.
- Lamps: READY, CHECK, PROG, ALPHA.
- Toggles: PROG on/off, AUTO FEED (release and feed automatically at column 80), POWER.

## Physical

| | |
|---|---|
| Size | About 480 × 380 × 190 mm (W × D × H), keyboard deck sloped 8° |
| Card path | Along the top rear, right to left: hopper, punch, read, stacker, under a hinged smoked cover |
| Hopper / stacker | 250 / 250 cards |
| Chad drawer | Same drawer as the P-80, pulls out from the right side |
| Power | 12 V 5 A DC brick. No computer needed |
| USB data (optional) | Same composite device as the P-80: decks you type appear in `DECKS/` |

## What's different from the P-80

| | P-80 | K-29 |
|---|---|---|
| Input | Files over USB | Keyboard |
| Read station used for | Verify | DUP, PROG LOAD, reading decks |
| Reject pocket | Yes | No (you can see every card) |
| Servo on GP22 | Reject gate | Column gauge |
| GP13 | Spare | Keyboard interrupt |
| Punch speed | Up to 10 columns/s | As fast as you type (same 10/s limit) |

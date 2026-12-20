# RM-12 read module

> Status: **designed, not built.** The light levels through card stock need
> measuring with real cards and the chosen LEDs.

## Optics

- **Transmissive**, one channel per row: 12 ordinary 3 mm IR LEDs (940 nm)
  above the card, 12 3 mm IR phototransistors below, on the same 6.35 mm row
  pitch as the punches. All of them sit in one printed holder
  ([`printed/read_head.scad`](../printed/read_head.scad)).
- Each detector looks through a printed **0.8 mm slit** (along the path) ×
  2.5 mm (across). A DIY hole is 1.59 mm across (1.40 mm for rectangular), so
  the slit sits inside a hole and the edges are clean.
- Card stock passes some infrared, a hole passes all of it. The firmware sets
  each channel's threshold between the two, so the card doesn't have to be opaque.
- The LEDs run from the 15 V rail in strings of three with one resistor each, switched
  by one PWM'd MOSFET, so the brightness can be turned down for thin stock and
  up for dark stock.

## Electronics

- Two MCP3008 8-channel 10-bit SPI ADCs (through-hole, cheap, everywhere).
- 12 channels are the rows; the other 4 read the card-path sensors S1–S4.
- 10 bits is plenty: the firmware only needs to tell "light" from "card".

## Sampling

- The read station moves with the punch (see [card-path.md](card-path.md)), so
  each column's position is known from the stepper's microstep count.
- Each column is sampled 5 times across its centre ±0.4 mm and decided by
  majority vote.
- At 333 mm/s (read-only mode, ~100 cards/min) a column passes in 6.6 ms.
  The two MCP3008s together sample each channel at about 6 kHz, so that's
  about 40 samples per column.
- The leading edge of every card (all 12 channels go from air to card)
  re-registers column 1. This absorbs roller slip.

## Calibration, every card

1. **Air level**: sampled just before the leading edge.
2. **Card level**: sampled on the 5 mm margin before column 1.
3. Threshold per channel = the midpoint. If air and card are too close
   (wrong stock, dirty window), the machine stops with **CHECK** lit and says
   why on the serial port.

## Verify (P-80)

The read head sees card *n* while card *n+1* is being punched. Each column
read is compared with what was sent to the punch. One mismatch and the gate at
x = +290 mm sends card *n* to the reject pocket, and its data is queued to be
punched again.

## Read as a keyboard

In P-80 read mode, decoded columns are turned back into characters with the
Hollerith table and typed as USB HID keystrokes (US layout), with Enter after
each card. Each deck is also written to `DECKS/` on the USB drive.

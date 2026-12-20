# P-80 hardware design

> **Status: concept.** Nothing here has been prototyped yet. Treat every part
> choice and number as a starting point for the first build, not a spec.

## What it does

One desktop unit, one USB-C cable:

| Function | How the host sees it | Why |
|---|---|---|
| Punch | USB Mass Storage drive named `PUNCH` | Every OS can copy a file to a drive. No driver. |
| Read | USB HID keyboard (plus a `DECKS/` folder on the same drive) | Every OS accepts a keyboard. Cards "type" into any app. |
| Status | USB CDC serial (optional, for `punchctl`) | Scriptable control and diagnostics. |

All three are one composite USB device. TinyUSB on an RP2040 handles this
combination out of the box.

**Known limitation:** HID keyboards send key positions, not characters. The
reader assumes a US layout. For other layouts, read from `DECKS/` or the serial
port instead.

## Block diagram

```mermaid
flowchart LR
  USB[USB-C PD sink\n15 V / 3 A] --> BUCK5[Buck 15→5 V]
  BUCK5 --> LDO[3.3 V LDO]
  LDO --> MCU[RP2040 + 16 MB QSPI]
  MCU <--> HOST[(Host computer)]
  MCU --> STEP[Card-feed stepper\nTMC2209]
  MCU --> BAIL[Punch bail motor\nDC + encoder]
  MCU --> SOL[12× interposer solenoids\nlow-side MOSFETs]
  RD[Read head\n12× IR LED / phototransistor] --> MCU
  SENS[Card-present + jam sensors] --> MCU
  USB --> STEP & BAIL & SOL
```

## Mechanism

Modeled loosely on the IBM 029 keypunch:

- **Punch stroke.** One motor-driven bail makes one stroke per column. Twelve
  small solenoids push *interposers* under the punches that should fire. The
  solenoids only move a lightweight interposer and never do the punching, so
  they stay small and cool, and peak power stays inside USB-PD.
- **Card feed.** A stepper drives pinch rollers. It advances one column
  (0.087 in) per stroke and registers the card against a fixed edge stop.
- **Verify.** After punching, every card passes the read head before it goes
  to the stacker. A mismatch sends it to the reject pocket and the column data
  is re-queued.
- **Chad bin.** A removable drawer under the die. Volume target is about
  20,000 cards' worth.

## Card geometry

See [`mechanical/card-spec.md`](mechanical/card-spec.md).

## Firmware split

| Layer | Location | Notes |
|---|---|---|
| Hollerith encode/decode | `firmware/src/hollerith.c` | Portable C with host tests. Done. |
| Column-binary encode | todo | 12 bits per column, 120 bytes per card |
| USB composite (MSC + HID + CDC) | todo | TinyUSB on RP2040 |
| Motion/punch sequencing | todo | Stepper + bail encoder interrupt |
| Read + verify | todo | 12-channel threshold with per-card calibration |

## Open questions

- Die and punch sourcing. Hardened steel rectangular punches at
  0.055 × 0.125 in are the hard part, and probably need custom wire EDM.
- Whether a linear contact image sensor beats 12 discrete IR pairs for reading.
- Noise. The chunk is a feature, but there are limits.

# Card path (shared by P-80 and K-29)

> Status: **designed, not built.** Dimensions below are the first-prototype
> numbers. Anything marked *verify* needs a real card or a test rig.

## Layout

Cards lie flat and travel along their long axis, **column-1 edge leading**, so
the punch works one column at a time from column 1 to column 80. The top edge
of the card (the row-12 edge) rides against a fixed rear registration rail.

```
 hopper ──► picker ──► S2 ──► [ PUNCH x=0 ] ──────────► [ READ x=+200 ] ──► gate ──► stacker
 (x≈-250)   throat     x=-30    PM-12                       RM-12        x=+290    (x≈+330)
                                                                            └──► reject pocket (P-80 only)
```

`x` is measured along the path in millimetres from the centre line of the punches.

| Item | Position / value | Why |
|---|---|---|
| Punch centre line | x = 0 | Datum |
| Read head centre line | x = +200.0 mm | One card pitch downstream (see *lockstep*) |
| Card pitch on the path | 200.0 mm = 187.33 card + 12.67 gap | Lets two cards move as one |
| Leading-edge sensor S2 | x = −30 mm | Registers column 1 before the first stroke |
| Double-feed sensor S3 | x = −140 mm | Transmissive density check, see below |
| Pinch-roller pairs | x = −120, −40, +40, +120, +160, +240, +320 | Card is always held by at least two pairs |
| Reject gate (P-80) | x = +290 mm | Servo flap; decision is ready before the card gets there |
| Registration rail | Rear edge, polished steel | Row 12 centre sits 6.35 mm from it |

## Lockstep transport

Every drive roller is on one GT2 belt from **one stepper**, so the card at the
punch and the card at the read head always move together. While column *n* of
the new card is under the punches, column *n* of the previous card is under
the read head. That one decision buys two features:

- **P-80 verify:** the previous card is read back while the next one is
  punched, with no extra pass.
- **K-29 DUP:** duplicating a field means reading column *n* of the card at
  the read station and punching the same code into column *n* of the new card,
  exactly like a 1960s keypunch.

## Drive numbers

| Item | Value |
|---|---|
| Drive rollers | Printed 16 mm hubs on 8 mm steel rod, each with two 2 mm O-rings as tyres (≈20 mm OD) |
| Idlers | 608 bearings with an O-ring tyre on printed spring arms (≈3 N each), angled 1.5° toward the rail so the card is pushed onto it |
| Side frames | Printed PETG, with 608 bearings for the shafts ([`printed/side_frame.scad`](../printed/side_frame.scad)) |
| Stepper | NEMA 17, 200 steps/rev, TMC2209 module at 16 microsteps, GT2 belt to a 20T pulley on every shaft |
| Travel per microstep | ≈0.0196 mm (62.83 mm / 3200) |
| Column pitch | 0.087 in = 2.210 mm ≈ 112.6 microsteps |
| Fractional steps | Firmware keeps microsteps-per-column as a calibrated Q16 fixed-point number and accumulates the remainder, so error never builds up across a card |
| Punching feed | One column in ≤20 ms during the bail's up dwell |
| Read-only feed (P-80) | 333 mm/s continuous ≈ 100 cards/min |

**Registration.** When S2 sees the leading edge, the card is moved
`30 + 6.375` mm so column 1's centre lands on x = 0. The read head
re-registers on each card's leading edge too (air → card transition on all 12
channels), so roller slip can't accumulate across cards.

## Hopper and picker

- Bottom-feed hopper, 250 cards (about 45 mm of stack), face down, column-1 edge toward the throat.
- Printed 25 mm picker roller with O-ring tyres under the stack, driven by an N20 gearmotor.
- Separation: a throat gate set to about 1.5 card thicknesses (0.27 mm) with a feeler gauge and two adjusting screws, backed by a strip of rubber as a retard pad. Hopper and gate are printed ([`printed/hopper.scad`](../printed/hopper.scad)).
- **S1 hopper empty:** TCRT5000 module looking up through a slot in the hopper floor.
- **S3 double feed:** transmissive IR (an IR LED and phototransistor in a printed clip). Two cards pass roughly half the light one card does. The threshold is calibrated on the first card of each deck. *Verify with real stock.* If S3 trips, the transport stops before the punch.

## Stacker

Cards drop off the last roller pair onto a 10° inclined tray with a sprung
follower. **S4 stacker full** is an optical flag on the follower. The P-80
reject pocket sits under the gate and holds about 20 cards.

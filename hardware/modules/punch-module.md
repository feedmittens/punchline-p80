# PM-12 punch module

> Status: **designed, not built.** Built from store-bought steel parts and
> 3D-printed PETG. Force figures are first-pass estimates from shearing
> formulas; measure them on the first build.

## How it punches

One column at a time, all 12 rows in one stroke:

1. A **bail** (a steel bar across all 12 punches) goes up and down
   continuously, 10 times a second, driven by a cam on a 12 V gearmotor.
2. Each punch has a sliding **interposer**. A small 12 V solenoid pushes the
   interposer under the bail only for the rows that should be punched in this
   column.
3. On the down stroke the bail drives the selected punches through the card
   and into the steel die. Punches without an interposer stay put.
4. On the up stroke the stripper pulls the card off the punches, the
   solenoids release, and the card advances one column.

The solenoids only move a printed slide. They never do the punching, so
cheap ones work.

## Round holes (DIY) vs rectangular holes

The DIY build punches **round 1/16 in (1.59 mm) holes** with hardened steel
dowel pins, because rectangular 0.055 × 0.125 in punches can't be bought off
the shelf. The holes sit at the standard 80-column positions, so the cards
look right and read fine in any Punchline machine. Vintage IBM-style readers
expect rectangular holes and may not read them reliably.

A rectangular punch-and-die set (wire EDM, from a machine shop) drops into
the same block as an upgrade. Assembled Chadworks units would use that.

## Parts

| Part | What it is | Source |
|---|---|---|
| Punches ×12 | 1/16 in × 1 in hardened steel dowel pins | Hardware store pin assortment |
| Die | 1/4 × 1 in steel flat bar (O1 tool steel if you can get it, mild steel works), drilled 1/16 in through the printed jig, then relieved from below with a 1/8 in bit to leave a 2 mm land | Hardware store + [`printed/die_drill_jig.scad`](../printed/die_drill_jig.scad) |
| Punch guide + stripper | One printed block: guide holes printed at 1.5 mm then drilled 1/16 in for a sliding fit, and a 0.6 mm card slot between the stripper face and the die | [`printed/punch_block.scad`](../printed/punch_block.scad) |
| Interposers ×12 | Printed PETG slides with an M3 set screw as the steel load face | [`printed/interposer.scad`](../printed/interposer.scad) |
| Bail | Second piece of the same flat bar | Hardware store |
| Cam + flywheel | Printed eccentric (3 mm) on the gearmotor's 6 mm D shaft, with a 608 bearing as the follower; flywheel pocket for steel fender washers | [`printed/cam.scad`](../printed/cam.scad) |
| Bail lever | Printed 2:1 lever on a 608 bearing pivot | [`printed/bail_lever.scad`](../printed/bail_lever.scad) |
| Solenoids ×12 | JF-0530B class, 12 V push-pull | Online |
| Return springs | Hardware store spring assortment | |

Making the die is the one fiddly step: clamp the printed jig to the flat bar,
drill the 12 holes on a drill press with a fresh cobalt bit, then file the
top face flat. The punches are dowel pins, so a worn one costs pennies.

## Bail drive

| Item | Value |
|---|---|
| Cycle | Continuous, 10 strokes/s (600 rpm gearmotor) while punching |
| Cam | 3 mm eccentric (6 mm throw) |
| Lever | 2:1, so 3 mm stroke at the bail with 2× force |
| Stroke budget | 0.6 mm card slot + 0.18 mm card + 1.5 mm into the die + margin |
| Position | Slotted optical sensor on the cam: one pulse per stroke gives speed and phase |

### Force and energy (estimates)

Card stock shear strength is taken as about 30 MPa (*verify*).

- Cut perimeter per round hole: π × 1.59 = 5.0 mm, area 0.89 mm² → **≈27 N per hole**
- Typical character (≤3 holes): about 80 N. Worst case binary column (12 holes): about 320 N
- At the cam (through the 2:1 lever): ≤160 N, so ≤0.5 N·m peak at 3 mm. The flywheel covers the peak; a 600 rpm 37 mm gearmotor gives about 0.15 N·m continuous
- Energy: about 5 mJ per hole, 0.06 J for a 12-hole stroke; budget **5 W average**

## Timing in one 100 ms cycle

| ms | Bail | Transport | Interposers |
|---|---|---|---|
| 0–25 | Top dwell | Advance one column (or slew over blank columns) | Released |
| 25–40 | Top dwell | Stopped | Solenoids energised (hit 5 ms, then hold) |
| 40–70 | Down stroke, punches through at ≈60 ms | Stopped | Held |
| 70–100 | Return, stripper clears the card | Stopped | Released at ≈75 ms |

That gives up to **10 columns a second**, about as fast as a good typist on
the K-29. A typical text card with about 40 used columns takes about 5
seconds on the P-80 including feed, so **about 10 cards a minute**.

## Chad

Chad drops through the die relief into a printed chute and a removable
drawer. A round chad is about 0.35 mm³; a typical text card has about 60
holes, so 20,000 cards make roughly 0.4 L of solid chad, about 1.3 L loose.
The drawer is a printed 200 × 100 × 80 mm (1.6 L) box with a chrome pull. A
microswitch says it's in.

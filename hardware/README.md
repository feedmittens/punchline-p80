# Punchline hardware

Two machines, one card path. Both are open hardware under CERN-OHL-S-2.0.

| Model | What it is | You drive it with |
|---|---|---|
| **P-80** | Desktop punch **and** reader. Hopper in, stacker out, verify on every card. | A computer over USB-C (drag a file onto the `PUNCH` drive) |
| **K-29** | Keypunch. A typewriter keyboard punches each column as you type, like a 1960s keypunch. Also reads. | Its own keyboard. No computer needed. USB-C is optional |

Both are built from the same modules, out of **store-bought parts and 3D-printed parts**, so a fix to one lands in both. Start with [`BUILD.md`](BUILD.md).

| Module | Doc | Job |
|---|---|---|
| Card path | [`modules/card-path.md`](modules/card-path.md) | Hopper, picker, lockstep transport, stacker, reject gate |
| Punch module PM-12 | [`modules/punch-module.md`](modules/punch-module.md) | 12 punches, interposers, cam-driven bail, die, chad chute |
| Read module RM-12 | [`modules/read-module.md`](modules/read-module.md) | 12-channel transmissive optical read head |
| Electronics | [`electronics/mainboard.md`](electronics/mainboard.md) | Raspberry Pi Pico and off-the-shelf modules on perfboard, pin map, power budget |

Model-specific docs: [`DESIGN.md`](DESIGN.md) (P-80), [`k29/DESIGN.md`](k29/DESIGN.md) (K-29),
[`styling/RETRO.md`](styling/RETRO.md) (the look), [`enclosure/`](enclosure) (OpenSCAD models).

## What is real and what is still a plan

Nothing here has been built. "Designed" means the numbers are worked out and
written down well enough to start a prototype, not that they are proven.

| Item | State |
|---|---|
| Hollerith encode/decode (C + Python), with tests | **Working code** |
| K-29 keypunch logic (program card, skip, dup, release), with tests | **Working code**, host-tested only |
| Card templates (print and cut) | **Working** |
| Card geometry | Designed. Hole positions still need checking against real cards |
| Card path, station spacing, transport drive | Designed (dimensions and drive chosen) |
| Punch module: mechanism, force and power estimate | Designed (first-pass numbers), DIY version uses store-bought dowel-pin punches and a drilled steel die |
| Read module: optics, sampling, calibration | Designed |
| Electronics: modules, pin map, power budget | Designed. Off-the-shelf modules, no custom PCB. Wiring diagram not drawn yet |
| Printed parts (punch block, die jig, interposers, cam, levers, frames, rollers, read head, hopper, K-29 gauge and key plate) | **Parametric OpenSCAD with STLs.** Not test-printed |
| Enclosures (P-80, K-29) | Massing models only. Printable panels are next |
| Rectangular (IBM-style) punch and die | Optional upgrade. Needs a machine shop (wire EDM) |
| Firmware: USB composite, motion, read, verify | Not written |

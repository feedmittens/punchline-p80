# Printed parts

PETG, 0.2 mm layers, 4 walls, 40% gyroid, unless noted. A printer with a
220 × 220 mm bed or bigger handles everything. Each `.scad` file is
parametric; shared numbers are in [`params.scad`](params.scad). Ready-made
STLs are in [`stl/`](stl).

| Part | File | Qty (P-80 / K-29) | Notes |
|---|---|---|---|
| Die drill jig | `die_drill_jig.scad` | 1 / 1 | A tool, not part of the machine. Run a 1/16 in bit through each hole once before use |
| Punch guide + stripper | `punch_block.scad` | 1 / 1 | Print guide holes undersize, then drill 1/16 in for a sliding fit. 100% infill |
| Interposer | `interposer.scad` | 12 / 12 | Tap M3, fit a set screw as the load face |
| Cam + flywheel | `cam.scad` | 1 / 1 | Add 4 steel fender washers in the pocket. 100% infill hub |
| Bail lever | `bail_lever.scad` | 2 / 2 | 608 bearing pivot |
| Transport side frame | `side_frame.scad` | 4 / 4 | Two segments × two sides (mirror one side in the slicer) |
| Drive roller hub | `roller_hub.scad` | 14 / 14 | Two O-ring tyres each |
| Read head, emitter half | `read_head.scad` (`render="top"`) | 1 / 1 | Black filament so light only goes through the slits |
| Read head, detector half | `read_head.scad` (`render="bottom"`) | 1 / 1 | Black filament |
| Hopper | `hopper.scad` (`half="left"`, `"right"`) | 1 set / 1 set | Glue or screw the halves |
| Column gauge dial + pointer | `k29_gauge.scad` | — / 1 | Colour-change to black for the ticks and numbers |
| Key plate | `k29_key_plate.scad` (`tile=0,1,2`) | — / 1 set | MX switches clip into 14 mm cutouts |

The enclosure shells are still massing models in [`../enclosure`](../enclosure).
The plan is printed front and side panels in oyster PETG between hardwood
cheeks, with a plywood base. Those panel files are next.

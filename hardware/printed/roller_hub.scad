// SPDX-License-Identifier: CERN-OHL-S-2.0
// Drive roller hub: 8 mm bore, set screw, two grooves for 2 mm O-ring tyres.
// Print 14 (two per shaft, one near each card edge).
include <params.scad>
difference() {
    cylinder(d = 16, h = 14);
    translate([0, 0, -1]) cylinder(d = 8.1, h = 16);
    for (z = [3.5, 10.5]) translate([0, 0, z]) rotate_extrude() translate([7.2, 0]) circle(d = 2);
    translate([0, 0, 7]) rotate([0, 90, 0]) cylinder(d = 2.6, h = 10);
}

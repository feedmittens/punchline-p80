// SPDX-License-Identifier: CERN-OHL-S-2.0
// One interposer slide (print 12). The solenoid pushes it 2 mm so its M3 set
// screw sits between the bail and the head of its punch.
include <params.scad>
W = ROW_PITCH - 1.0;  // fits between neighbours
difference() {
    cube([30, W, 6]);
    translate([24, W / 2, -1]) cylinder(d = 2.6, h = 8);          // tap M3 for the set screw (load face)
    translate([4, W / 2, -1]) cylinder(d = 3.2, h = 8);           // solenoid plunger pin
    translate([10, -1, 2]) cube([8, W + 2, 1.2]);                // return-spring slot
}

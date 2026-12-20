// SPDX-License-Identifier: CERN-OHL-S-2.0
// Bail cam + flywheel for a 6 mm D-shaft gearmotor. 3 mm eccentric hub runs
// inside a 608 bearing (the follower). Pocket takes 4 steel fender washers.
include <params.scad>
ECC = 3;
difference() {
    union() {
        cylinder(d = 70, h = 8);                                      // flywheel disc
        translate([ECC, 0, 8]) cylinder(d = B608_ID - 0.1, h = B608_W); // eccentric hub
        // TDC flag for the slotted sensor
        translate([30, -2, 0]) cube([10, 4, 14]);
    }
    // D shaft, centred on the flywheel (not the hub)
    difference() { translate([0, 0, -1]) cylinder(d = 6.2, h = 30); translate([2.6, -4, -1]) cube([4, 8, 30]); }
    // washer pocket
    difference() { translate([0, 0, 4]) cylinder(d = 62, h = 5); translate([0, 0, 3]) cylinder(d = 16, h = 7); }
    // set screw
    translate([0, 0, 4]) rotate([0, 90, 0]) cylinder(d = 2.6, h = 40);
}

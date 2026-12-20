// SPDX-License-Identifier: CERN-OHL-S-2.0
// Transport side frame segment. Holds 608 bearings for the drive-roller shafts at
// the card-path x positions. Print one rail-side and one mirrored, per segment.
include <params.scad>
SHAFTS = [-120, -40, 40, 120];   // segment A; segment B uses [160, 240, 320]
H = 60; T = 10; Z_SHAFT = 30;
x0 = min(SHAFTS) - 25; x1 = max(SHAFTS) + 25;
difference() {
    translate([x0, 0, 0]) cube([x1 - x0, T, H]);
    for (x = SHAFTS) {
        translate([x, -1, Z_SHAFT]) rotate([-90, 0, 0]) cylinder(d = B608_OD + 0.2, h = B608_W + 1);
        translate([x, -1, Z_SHAFT]) rotate([-90, 0, 0]) cylinder(d = 12, h = T + 2);
        // idler arm pivot above each shaft
        translate([x - 18, -1, Z_SHAFT + 20]) rotate([-90, 0, 0]) cylinder(d = M3_INSERT, h = T + 2);
    }
    for (x = [x0 + 8, x1 - 8]) translate([x, T / 2, -1]) cylinder(d = M4_CLEAR, h = 12);  // base screws
}

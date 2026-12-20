// SPDX-License-Identifier: CERN-OHL-S-2.0
// 2:1 bail lever. Pivot on a 608 bearing; cam follower at the long end,
// bail bar clamped at the short end. Print two (one each side of the bail).
include <params.scad>
LONG = 60; SHORT = 30; T = 10;
difference() {
    hull() {
        cylinder(d = B608_OD + 8, h = T);
        translate([LONG, 0, 0]) cylinder(d = 18, h = T);
        translate([-SHORT, 0, 0]) cylinder(d = BAR_T + 10, h = T);
    }
    translate([0, 0, T - B608_W]) cylinder(d = B608_OD + 0.2, h = B608_W + 1);  // pivot bearing
    translate([0, 0, -1]) cylinder(d = 12, h = T + 2);
    translate([LONG, 0, -1]) cylinder(d = B608_ID, h = T + 2);                  // follower pin (8 mm rod)
    translate([-SHORT - BAR_T / 2, -BAR_W / 2 - 1, -1]) cube([BAR_T + 0.3, BAR_W + 2, T + 2]); // bail bar slot
    translate([-SHORT, 0, T / 2]) rotate([90, 0, 0]) cylinder(d = M3_CLEAR, h = 40, center = true);
}

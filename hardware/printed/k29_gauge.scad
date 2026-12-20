// SPDX-License-Identifier: CERN-OHL-S-2.0
// K-29 column gauge: arc dial marked 1-80 and a pointer for an SG90 servo horn.
// Print the dial in cream with the tick marks raised 0.6 mm, swap to black filament at that layer.
include <params.scad>
part = "dial";   // "dial" | "pointer"
R = 56;
if (part == "dial") {
    difference() {
        union() {
            translate([-R - 6, -10, 0]) cube([2 * R + 12, R + 16, 2]);
            for (c = [1 : 80]) {
                a = 170 - (c - 1) * 160 / 79;
                rotate([0, 0, a]) translate([R - (c % 10 == 0 ? 10 : (c % 5 == 0 ? 7 : 4)), -0.4, 2])
                    cube([c % 10 == 0 ? 10 : (c % 5 == 0 ? 7 : 4), 0.8, 0.6]);
            }
            for (c = [10 : 10 : 80]) {
                a = 170 - (c - 1) * 160 / 79;
                rotate([0, 0, a]) translate([R - 18, 0, 2]) rotate([0, 0, -a])
                    linear_extrude(0.6) text(str(c), size = 4, halign = "center", valign = "center", font = "Liberation Mono:style=Bold");
            }
        }
        cylinder(d = 7, h = 10, center = true);   // servo spline passes through
    }
} else {
    difference() {
        hull() { cylinder(d = 10, h = 2); translate([R - 6, 0, 0]) cylinder(d = 2, h = 2); }
        translate([0, 0, -1]) cylinder(d = 4.8, h = 4);   // SG90 horn screw boss
    }
}

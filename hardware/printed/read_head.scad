// SPDX-License-Identifier: CERN-OHL-S-2.0
// Read head: emitter half (3 mm IR LEDs, above the card) and detector half
// (3 mm phototransistors behind 0.8 mm slits, below the card). render = "top" | "bottom".
include <params.scad>
render = "bottom";
L = ROW_PITCH * 13 + 20; D = 18; H = 12; SLIT = 0.8;
module half(slit) difference() {
    cube([L, D, H]);
    for (i = [0 : ROWS - 1]) {
        translate([10 + row_y(i), D / 2, 2]) cylinder(d = 3.1, h = H);                 // 3 mm device
        if (slit) translate([10 + row_y(i) - 1.25, D / 2 - SLIT / 2, -1]) cube([2.5, SLIT, 4]);
        else translate([10 + row_y(i), D / 2, -1]) cylinder(d = 2.0, h = 4);
    }
    for (x = [5, L - 5]) translate([x, D / 2, -1]) cylinder(d = M3_CLEAR, h = H + 2);
}
if (render == "top") half(false); else half(true);

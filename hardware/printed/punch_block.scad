// SPDX-License-Identifier: CERN-OHL-S-2.0
// Punch guide + stripper, one piece. Sits on the steel die with a CARD_SLOT gap
// above it; the card runs through the slot along x.
include <params.scad>
L = ROW_PITCH * 13 + 20;   // across the card path (matches the die bar)
D = BAR_W;                  // along the card path
H = 26;                     // guide length for the 1 in dowel pins
difference() {
    union() {
        translate([0, 0, CARD_SLOT]) cube([L, D, H]);
        // feet that set the card slot, outside the card width
        for (x = [0, L - 8]) cube([8, D, CARD_SLOT + 1]);
    }
    // punch guide holes (print undersize, drill 1/16 in for a sliding fit)
    for (i = [0 : ROWS - 1]) translate([10 + row_y(i), D / 2, -1]) cylinder(d = PRINT_HOLE, h = H + 4);
    // card entry chamfer on both sides of the slot
    for (y = [-1, D - 3]) translate([8, y, CARD_SLOT - 0.01]) cube([L - 16, 4, 1.2]);
    // bolts through to the die bar
    for (x = [5, L - 5]) translate([x, D / 2, -1]) cylinder(d = M4_CLEAR, h = H + 4);
    // slot for the interposer comb on top
    translate([8, D / 2 - 5, H - 4]) cube([L - 16, 10, 6]);
}

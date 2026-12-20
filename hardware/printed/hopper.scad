// SPDX-License-Identifier: CERN-OHL-S-2.0
// Bottom-feed hopper for 250 cards, with the adjustable throat gate.
// Prints in two halves (split at the card's centre line) to fit a 256 mm bed.
include <params.scad>
CL = 187.325; CW = 82.55; WALL = 3; HGT = 60;
half = "left";   // "left" | "right"
module hopper() difference() {
    cube([CL + 2 * WALL + 1, CW + 2 * WALL + 1, HGT]);
    translate([WALL, WALL, WALL]) cube([CL + 1, CW + 1, HGT]);
    // picker roller window in the floor, near the throat
    translate([CL - 40, WALL + 15, -1]) cube([30, CW - 30, WALL + 2]);
    // throat: card exits the column-1 end under the gate
    translate([CL + WALL - 1, WALL + 4, WALL - 0.01]) cube([WALL + 2, CW - 7, 6]);
    // sensor slot for S1
    translate([CL / 2, WALL + CW / 2 - 4, -1]) cube([10, 8, WALL + 2]);
}
intersection() {
    hopper();
    if (half == "left") translate([-1, -1, -1]) cube([CL / 2 + WALL + 1, 200, 200]);
    else translate([CL / 2 + WALL, -1, -1]) cube([200, 200, 200]);
}

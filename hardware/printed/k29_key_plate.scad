// SPDX-License-Identifier: CERN-OHL-S-2.0
// K-29 switch plate for MX switches (14 mm cutouts), typewriter stagger,
// 23 mm pitch for the round caps. Prints as tiles: tile = 0, 1 or 2.
include <params.scad>
tile = 0;
PITCH = 23;
ROWS_K = [[6, 0], [12, 0], [11, 9], [12, 4], [11, 14], [1, 0]];
PAD_X = 330;
module plate() difference() {
    cube([PAD_X + 3 * 22 + 20, 6 * PITCH + 20, 1.5]);
    for (r = [0 : 5]) for (k = [0 : ROWS_K[r][0] - 1])
        translate([10 + ROWS_K[r][1] + k * PITCH, 10 + (5 - r) * PITCH, -1]) cube([14, 14, 4]);
    // space bar (MX 6.25u stabilised) cutout
    translate([90, 10, -1]) cube([14, 14, 4]);
    for (i = [0 : 12]) translate([PAD_X + (i % 3) * 22, 10 + (5 - floor(i / 3)) * PITCH, -1]) cube([14, 14, 4]);
}
W = PAD_X + 3 * 22 + 20;
intersection() { plate(); translate([tile * W / 3 - 0.01, -1, -1]) cube([W / 3 + 0.02, 300, 10]); }

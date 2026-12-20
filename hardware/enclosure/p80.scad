// SPDX-License-Identifier: CERN-OHL-S-2.0
// Punchline P-80 desktop punch and reader: massing model.
// x = width (card travels -x, hopper on the right), y = depth (front at y = 0), z = up.
// Not yet split into fabrication parts. Render: openscad -o p80.png p80.scad
include <common.scad>

W = 420; D = 230; H = 150;
PLINTH = 14;
CHEEK = 19;

module plinth() color(INK) translate([-4, -4, 0]) rounded_box([W + 8, D + 8, PLINTH], 4);

module shell() {
    color(OYSTER) difference() {
        translate([CHEEK, 0, PLINTH]) rounded_box([W - 2 * CHEEK, D, H - PLINTH], 3);
        // card path trough along the top rear
        translate([CHEEK + 10, D - CARD_W - 40, H - 18]) cube([W - 2 * CHEEK - 20, CARD_W + 16, 30]);
        // chad drawer opening
        translate([W / 2 - 125, -1, PLINTH + 6]) cube([250, 20, 100 * 0.45]);
    }
}

module cheeks() color(WALNUT) for (x = [0, W - CHEEK])
    translate([x, -2, PLINTH]) rounded_box([CHEEK, D + 4, H - PLINTH + 6], 4);

module card_path() {
    y0 = D - CARD_W - 32;
    // stacker tray (left) and hopper tower (right)
    color(INK) translate([CHEEK + 12, y0 - 4, H - 16]) cube([CARD_L * 0.55, CARD_W + 8, 4]);
    color(OYSTER) translate([W - CHEEK - 150, y0 - 8, H - 18]) difference() {
        cube([130, CARD_W + 16, 70]);
        translate([6, 8, 6]) cube([118, CARD_W, 80]);
    }
    // a deck in the hopper, a card at the read station, a few in the stacker
    for (i = [0 : 30]) translate([W - CHEEK - 144 + 2, y0, H - 12 + i * 1.6]) color(CREAM) cube([CARD_L * 0.6, CARD_W, 1.2]);
    translate([CHEEK + 40, y0, H - 12]) card();
    for (i = [0 : 6]) translate([CHEEK + 14, y0, H - 11 + i * 1.2]) color(CREAM) cube([CARD_L * 0.53, CARD_W, 1]);
    // smoked window on a hinge over the punch and read stations
    color(SMOKE) translate([CHEEK + 10, y0 - 12, H + 2]) cube([W - 2 * CHEEK - 175, CARD_W + 24, 3]);
    color(CHROME) translate([CHEEK + 10, y0 + CARD_W + 10, H + 2]) rotate([0, 90, 0]) cylinder(d = 5, h = W - 2 * CHEEK - 175);
}

module front_panel() {
    // sloped strip across the front top edge
    translate([CHEEK, 0, H - 40]) rotate([90, 0, 0]) {
        translate([30, 6, 0]) seg_display(4);
        for (i = [0 : 3]) translate([140 + i * 26, 21, 0]) lamp(i != 1);
        for (i = [0 : 3]) translate([262 + i * 24, 16, 0]) rotate([90, 0, 0]) toggle(i == 3 ? BRICK : CHROME);
    }
    translate([W / 2 - 35, -1.5, PLINTH + 76]) rotate([90, 0, 0]) badge();
}

module chad_drawer() {
    color(OYSTER) translate([W / 2 - 123, -2, PLINTH + 7]) cube([246, 4, 43]);
    color(CHROME) translate([W / 2 - 30, -8, PLINTH + 26]) rotate([0, 90, 0]) cylinder(d = 8, h = 60);
}

plinth();
shell();
cheeks();
card_path();
front_panel();
chad_drawer();

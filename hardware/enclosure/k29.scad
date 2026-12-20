// SPDX-License-Identifier: CERN-OHL-S-2.0
// Punchline K-29 keypunch: massing model.
// Card path along the top rear, right to left; a sloped deck in front holds a store-bought USB keyboard.
include <common.scad>

W = 480; D = 380; H = 190;
PLINTH = 16;
DECK_D = 170;     // keyboard deck depth
DECK_SLOPE = 8;

TAN = tan(DECK_SLOPE);
FRONT_H = 40;     // deck height at the front edge, above the plinth

module body() {
    color(INK) translate([-4, -4, 0]) rounded_box([W + 8, D + 8, PLINTH], 4);
    color(OYSTER) {
        // sloped keyboard deck
        hull() {
            translate([0, 0, PLINTH]) rounded_box([W, 2, FRONT_H], 2);
            translate([0, DECK_D - 2, PLINTH]) rounded_box([W, 2, FRONT_H + DECK_D * TAN], 2);
        }
        // rear tower carrying the card path
        difference() {
            translate([0, DECK_D - 4, PLINTH]) rounded_box([W, D - DECK_D + 4, H - PLINTH], 6);
            translate([20, D - CARD_W - 50, H - 20]) cube([W - 40, CARD_W + 20, 30]);
        }
    }
}

module card_bed() {
    y0 = D - CARD_W - 40;
    color(CREAM) translate([20, y0 - 10, H - 20]) cube([W - 40, CARD_W + 20, 2]);
    // hopper (right), stacker (left)
    color(OYSTER) translate([W - 120, y0 - 8, H - 20]) difference() {
        cube([100, CARD_W + 16, 80]);
        translate([6, 8, 6]) cube([88, CARD_W, 80]);
    }
    for (i = [0 : 25]) translate([W - 112, y0, H - 12 + i * 2]) color(CREAM) cube([84, CARD_W, 1.4]);
    // card at the punch and the previous one at the read station, 200 mm apart
    translate([W - 135 - CARD_L, y0, H - 17]) card();
    translate([W - 135 - CARD_L - CARD_PITCH + 60, y0, H - 16]) card("#F3E6C8");
    // smoked cover
    color(SMOKE) translate([20, y0 - 14, H + 2]) cube([W - 150, CARD_W + 28, 3]);
}

module column_gauge() {
    translate([W / 2 - 70, DECK_D - 6, H - 70]) rotate([90, 0, 0]) {
        color(INK) translate([0, 0, 0]) cube([140, 60, 3]);
        color(CREAM) translate([70, 6, 3]) difference() {
            cylinder(r = 56, h = 0.8);
            translate([-60, -60, -1]) cube([120, 60, 3]);
        }
        color(BRICK) translate([70, 6, 4]) rotate([0, 0, 120]) cube([50, 2, 1]);
        color(CHROME) translate([70, 6, 4]) cylinder(d = 8, h = 3);
    }
    translate([W / 2 - 34, DECK_D - 6, H - 104]) rotate([90, 0, 0]) seg_display(2);
}

module key(cap = WALNUT, d = 17) {
    color(CHROME) cylinder(d = d + 2, h = 6);
    color(cap) translate([0, 0, 6]) cylinder(d = d, h = 4);
}

module keyboard() {
    // deck surface: 8 deg slope from the front edge up to the panel
    translate([40, 22, PLINTH + FRONT_H + 22 * TAN + 6]) rotate([DECK_SLOPE, 0, 0]) {
        rows = [[6, 0], [12, 0], [11, 9], [12, 4], [11, 14], [1, 0]];
        for (r = [0 : 5]) {
            n = rows[r][0];
            for (k = [0 : n - 1])
                translate([20 + rows[r][1] + k * 23, 128 - r * 23, 0])
                    key(r == 0 ? (k == 1 ? BRICK : INK) : WALNUT, r == 0 ? 15 : 17);
        }
        // space bar
        color(CHROME) translate([90, 128 - 5 * 23 - 8, 0]) cube([150, 14, 6]);
        color(WALNUT) translate([92, 128 - 5 * 23 - 6, 6]) cube([146, 10, 4]);
        // the keyboard is a store-bought typewriter-style USB keyboard sitting on the deck
        color("#2E2A26") translate([0, -12, -6]) rounded_box([330, 160, 6], 5);
        color(CHROME) translate([300, 140, -2]) rotate([-90, 0, 0]) cylinder(d = 4, h = 30);  // cable to the USB-A jack
    }
}

module panel() {
    for (i = [0 : 3]) translate([40 + i * 26, DECK_D - 6, H - 60]) rotate([90, 0, 0]) lamp(i == 0);
    for (i = [0 : 2]) translate([W - 120 + i * 30, DECK_D - 6, H - 60]) rotate([90, 0, 0]) rotate([90, 0, 0]) toggle(i == 2 ? BRICK : CHROME);
    translate([W / 2 - 35, -1.5, PLINTH + 13]) rotate([90, 0, 0]) badge();
}

body();
card_bed();
column_gauge();
keyboard();
panel();

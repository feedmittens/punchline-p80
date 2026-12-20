// SPDX-License-Identifier: CERN-OHL-S-2.0
// Shared dimensions and colours for the Punchline enclosures (millimetres).

// 80-column card
CARD_L = 187.325;   // 7.375 in
CARD_W = 82.55;     // 3.25 in
CARD_T = 0.178;     // 0.007 in
CARD_PITCH = 200;   // punch-to-read station spacing on the path

// Palette (see ../styling/RETRO.md)
OYSTER = "#EFE4C8";
CREAM  = "#F7EEDA";
INK    = "#1B1A17";
BRICK  = "#B23A22";
WALNUT = "#5A3A24";
AMBER  = "#FFB000";
CHROME = "#C9CCCF";
SMOKE  = [0.25, 0.25, 0.27, 0.55];

$fn = 48;

module rounded_box(size, r = 6) {
    hull() for (x = [r, size[0] - r], y = [r, size[1] - r])
        translate([x, y, 0]) cylinder(r = r, h = size[2]);
}

// A card, lying flat, column-1 edge at x = 0.
module card(c = CREAM) {
    color(c) cube([CARD_L, CARD_W, 0.6]);
}

module toggle(tip = CHROME) {
    color(CHROME) cylinder(d = 12, h = 3);
    color(CHROME) translate([0, 0, 3]) rotate([-25, 0, 0]) cylinder(d1 = 4, d2 = 6, h = 16);
    color(tip) translate([0, 0, 3]) rotate([-25, 0, 0]) translate([0, 0, 16]) sphere(d = 6.5);
}

module lamp(on = true) {
    color(CHROME) cylinder(d = 14, h = 2);
    color(on ? AMBER : "#7A5A20") translate([0, 0, 2]) sphere(d = 9);
}

module seg_display(digits = 4) {
    color(INK) cube([digits * 16 + 12, 30, 2]);
    color(SMOKE) translate([4, 4, 2]) cube([digits * 16 + 4, 22, 1.5]);
    for (i = [0 : digits - 1])
        color(AMBER) translate([10 + i * 16, 9, 3.6]) cube([9, 12, 0.6]);
}

module badge() {
    color(CHROME) cube([70, 14, 1.5]);
    color(BRICK) translate([3, 3, 1.5]) cube([64, 8, 0.6]);
}

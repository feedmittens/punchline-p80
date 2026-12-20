// SPDX-License-Identifier: CERN-OHL-S-2.0
// Drill jig for the steel die: clamp over the 1 x 1/4 in flat bar and drill the 12
// punch holes at 1/16 in on a drill press. The end stop sets column-line position.
include <params.scad>
L = ROW_PITCH * 13 + 20; T = 8;
difference() {
    union() {
        cube([L, BAR_W + 12, T]);                         // top plate
        translate([0, 0, -BAR_T]) cube([L, 6, BAR_T]);    // side lips that straddle the bar
        translate([0, BAR_W + 6, -BAR_T]) cube([L, 6, BAR_T]);
        translate([-6, 0, -BAR_T]) cube([6, BAR_W + 12, BAR_T + T]);  // end stop
    }
    // guide holes, printed exact; run the 1/16 in bit through once before use
    for (i = [0 : ROWS - 1]) translate([10 + row_y(i), 6 + BAR_W / 2, -1]) cylinder(d = PUNCH_D, h = T + 2);
    // two mounting-hole positions to drill through the bar as well
    for (x = [5, L - 5]) translate([x, 6 + BAR_W / 2, -1]) cylinder(d = M4_CLEAR, h = T + 2);
}

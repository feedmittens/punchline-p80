// SPDX-License-Identifier: CERN-OHL-S-2.0
// Shared numbers for the printed parts (millimetres). Print in PETG, 0.2 mm layers,
// 4 walls, 40% gyroid unless a file says otherwise.
ROW_PITCH = 6.35;        // 0.25 in between card rows
ROWS = 12;
PUNCH_D = 1.5875;        // 1/16 in dowel pin
PRINT_HOLE = 1.5;        // printed undersize, drilled 1/16 in afterwards
BAR_W = 25.4;            // 1 in flat bar
BAR_T = 6.35;            // 1/4 in flat bar
CARD_SLOT = 0.6;         // gap the card passes through
B608_OD = 22; B608_W = 7; B608_ID = 8;
M3_INSERT = 4.2;         // heat-set insert hole
M3_CLEAR = 3.3;
M4_CLEAR = 4.4;
$fn = 40;
// y position of row i (0 = row 12) measured from the rail side
function row_y(i) = ROW_PITCH * (i + 1);

# Build your own

Both machines are designed to be built from parts you can buy at a hardware
store, Micro Center or the usual online shops, plus 3D-printed parts. No
custom circuit boards and no machine-shop parts are needed for the DIY build.

> **Status:** these are design-stage instructions. Nobody has built one yet,
> so expect to adjust things on the first build. Please open issues with what
> you find.

## What you need

**Tools:** a 3D printer (220 mm bed or bigger), a drill press, a soldering
iron, a multimeter, files, a hacksaw, a tap set (M3), feeler gauges and
calipers.

**Parts:** [`BOM.csv`](BOM.csv) for the P-80, plus a USB-C laptop charger (45 W or more); add [`k29/BOM.csv`](k29/BOM.csv)
for the K-29. **Printed parts:** [`printed/`](printed).

## Order of work

1. **Print the parts** in [`printed/README.md`](printed/README.md).
2. **Make the die.** Clamp the printed jig on the steel flat bar, drill the
   12 holes at 1/16 in on the drill press, relieve them from below with a
   1/8 in bit (leave a 2 mm land), and file the top flat.
3. **Fit the punches.** Drill the printed guide holes to 1/16 in so the dowel
   pins slide freely, bolt the guide to the die, and check each pin goes
   through the die without catching. Punch a test card by hand with a hammer
   tap on each pin before motorising anything.
4. **Build the transport**: side frames, 608 bearings, 8 mm shafts, roller hubs
   with O-rings, GT2 pulleys and belt to the NEMA 17.
5. **Add the bail, levers, cam and gearmotor**, then the interposers and
   solenoids.
6. **Wire the electronics** on perfboard per
   [`electronics/mainboard.md`](electronics/mainboard.md).
7. **Flash the firmware** (`firmware/`) and run the calibration: card
   registration, then read-head thresholds.
8. **K-29 only:** wire the USB-A keyboard jack to GP14/GP15 through two 22 Ω
   resistors, fit the column gauge, and plug in any USB keyboard.

## Cards

Use the templates in [`../templates`](../templates) on 7-pt cover or ~90 lb
index stock. The DIY punch makes round holes; see
[`modules/punch-module.md`](modules/punch-module.md).

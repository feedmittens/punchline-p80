# K-29 keyboard

The K-29 uses a **store-bought USB keyboard**. Plug it into the USB-A jack on
the front of the machine; the Pico reads it as a USB host (Pico-PIO-USB on
GP14/GP15). Any wired USB keyboard works. A typewriter-style keyboard with
round keys suits the look, and a full-size one gives you the numeric keypad.

The firmware assumes a US layout.

## Key map

| Key | K-29 function |
|---|---|
| Letters, digits, punctuation | Punch that character. Every IBM 029 character is on a US keyboard: `& - / . < ( + \| ! $ * ) ; , % _ > ? : # @ ' = "` |
| Space | SPACE: advance one column, no punch |
| Backspace | BKSP: back one column (a punched hole stays punched) |
| Enter or F2 | REL: release the card to the read station |
| F1 | FEED |
| F3 | SKIP to the next field |
| F4 | DUP one column from the card at the read station (hold to repeat) |
| F5 | PROG LOAD: read the card at the read station as the program card |
| Caps Lock | ALPHA lock (letters allowed in numeric fields) |
| Num Lock | NUMERIC lock |

## Multi-punch (any rows in one column)

Hold **Right Alt** (MULT PCH), press the rows you want, then let go of Right
Alt. The K-29 punches all of them in the current column.

| Key while holding Right Alt | Row |
|---|---|
| `=` or keypad `+` | 12 |
| `-` or keypad `-` | 11 |
| `0`–`9` or keypad `0`–`9` | 0–9 |

This is how you punch codes that no key has, including column-binary by hand.

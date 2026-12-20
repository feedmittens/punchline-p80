#!/usr/bin/env python3
"""Hollerith (IBM 029 keypunch) encoder/decoder for 80-column cards.

Rows are named 12, 11, 0, 1..9 (top to bottom). A card is 80 columns;
each column is a frozenset of punched row names.

    python3 hollerith.py encode "HELLO, WORLD"   # ASCII-art card
    python3 hollerith.py bits "HELLO"            # 12-bit column words
    python3 hollerith.py deck file.txt           # cards needed

SPDX-License-Identifier: GPL-3.0-only
"""
import sys

ROWS = (12, 11, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
COLUMNS = 80

# IBM 029 character set.
TABLE = {
    " ": (), "&": (12,), "-": (11,), "/": (0, 1),
    ".": (12, 3, 8), "<": (12, 4, 8), "(": (12, 5, 8), "+": (12, 6, 8), "|": (12, 7, 8),
    "!": (11, 2, 8), "$": (11, 3, 8), "*": (11, 4, 8), ")": (11, 5, 8), ";": (11, 6, 8),
    ",": (0, 3, 8), "%": (0, 4, 8), "_": (0, 5, 8), ">": (0, 6, 8), "?": (0, 7, 8),
    ":": (2, 8), "#": (3, 8), "@": (4, 8), "'": (5, 8), "=": (6, 8), '"': (7, 8),
}
for d in range(10):
    TABLE[str(d)] = (d,)
for i, ch in enumerate("ABCDEFGHI", 1):
    TABLE[ch] = (12, i)
for i, ch in enumerate("JKLMNOPQR", 1):
    TABLE[ch] = (11, i)
for i, ch in enumerate("STUVWXYZ", 2):
    TABLE[ch] = (0, i)

REVERSE = {frozenset(v): k for k, v in TABLE.items()}


def encode_char(ch):
    """Punches for one character. Lowercase folds to upper; unknown -> ValueError."""
    up = ch.upper()
    if up not in TABLE:
        raise ValueError(f"no IBM 029 code for {ch!r}")
    return frozenset(TABLE[up])


def encode_card(text):
    """80 columns of punches for up to 80 characters, space-padded."""
    if len(text) > COLUMNS:
        raise ValueError(f"card holds {COLUMNS} columns, got {len(text)}")
    return [encode_char(c) for c in text.ljust(COLUMNS)]


def decode_column(punches):
    try:
        return REVERSE[frozenset(punches)]
    except KeyError:
        raise ValueError(f"invalid punch combination {sorted(punches)}") from None


def decode_card(columns):
    return "".join(decode_column(c) for c in columns).rstrip()


def column_word(punches):
    """12-bit word, bit 11 = row 12 ... bit 0 = row 9 (the firmware's format)."""
    w = 0
    for i, r in enumerate(ROWS):
        if r in punches:
            w |= 1 << (11 - i)
    return w


def word_to_punches(w):
    return frozenset(r for i, r in enumerate(ROWS) if w >> (11 - i) & 1)


def text_to_deck(text):
    """Split text into cards: one line per card, long lines wrapped at 80."""
    cards = []
    for line in text.upper().splitlines() or [""]:
        line = line.expandtabs(8)
        for i in range(0, max(len(line), 1), COLUMNS):
            cards.append(line[i:i + COLUMNS])
    return cards


def render(text):
    cols = encode_card(text)
    out = [" " + text.upper().ljust(COLUMNS)]
    for r in ROWS:
        label = "" if r > 9 else str(r)
        out.append(" " + "".join("\u2588" if r in c else (label or ".") for c in cols))
    return "\n".join(out)


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    cmd, arg = argv[1], argv[2]
    if cmd == "encode":
        print(render(arg))
    elif cmd == "bits":
        print(" ".join(f"{column_word(c):03x}" for c in encode_card(arg)))
    elif cmd == "deck":
        with open(arg, encoding="utf-8") as f:
            deck = text_to_deck(f.read())
        print(f"{len(deck)} cards, {len(deck) / 143:.2f} in tall")
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""Print-and-cut templates for 80-column cards (7 3/8 x 3 1/4 in).

    python3 cardstock_template.py            # writes ../templates/*.pdf

letter  : 3 cards per 8.5 x 11 sheet
tabloid : 6 cards per 11 x 17 sheet (landscape)

Each card gets trim marks, the clipped corner (top left), and the
pre-printed digit rows 0-9 at the standard hole positions. Use --blank
for trim marks only.

Hole geometry (verify against a real card before tooling):
  column pitch 0.087 in, column 1 centre 0.251 in from the left edge
  row pitch    0.250 in, row 12 centre   0.250 in from the top edge
  hole         0.055 in wide x 0.125 in tall

SPDX-License-Identifier: CERN-OHL-S-2.0
"""
import os
import sys

from reportlab.lib.colors import Color, black
from reportlab.lib.units import inch
from reportlab.pdfgen import canvas

CARD_W, CARD_H = 7.375, 3.25
COL_PITCH, COL1_X = 0.087, 0.251
ROW_PITCH, ROW12_Y = 0.25, 0.25
CORNER = 0.25
INK = Color(0.62, 0.38, 0.30)
ROWS = (12, 11, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9)

SHEETS = {
    "letter": ((8.5, 11.0), 1, 3),
    "tabloid": ((17.0, 11.0), 2, 3),
}


def trim_marks(c, x, y, w, h, length=0.18, gap=0.06):
    c.setStrokeColor(black)
    c.setLineWidth(0.4)
    for cx in (x, x + w):
        for cy in (y, y + h):
            dy = -1 if cy == y else 1
            dx = -1 if cx == x else 1
            c.line(cx * inch, (cy + dy * gap) * inch, cx * inch, (cy + dy * (gap + length)) * inch)
            c.line((cx + dx * gap) * inch, cy * inch, (cx + dx * (gap + length)) * inch, cy * inch)


def card(c, x, y, printed):
    """x, y = bottom-left of the card in inches (PDF coordinates)."""
    top = y + CARD_H
    c.setLineWidth(0.25)
    c.setStrokeColor(Color(0.7, 0.7, 0.7))
    c.setDash(2, 2)
    p = c.beginPath()
    p.moveTo((x + CORNER) * inch, top * inch)
    p.lineTo((x + CARD_W) * inch, top * inch)
    p.lineTo((x + CARD_W) * inch, y * inch)
    p.lineTo(x * inch, y * inch)
    p.lineTo(x * inch, (top - CORNER) * inch)
    p.close()
    c.drawPath(p)
    c.setDash()
    trim_marks(c, x, y, CARD_W, CARD_H)
    if not printed:
        return
    c.setFillColor(INK)
    c.setFont("Courier", 5.5)
    for ri, r in enumerate(ROWS):
        if r > 9:
            continue
        cy = top - (ROW12_Y + ri * ROW_PITCH)
        for col in range(80):
            cx = x + COL1_X + col * COL_PITCH
            c.drawCentredString(cx * inch, (cy - 0.03) * inch, str(r))
    c.setFont("Courier", 3.5)
    for col in range(80):
        cx = x + COL1_X + col * COL_PITCH
        c.drawCentredString(cx * inch, (top - ROW12_Y - 2.5 * ROW_PITCH - 0.02) * inch, str(col + 1))
    c.setFont("Helvetica", 5)
    c.drawRightString((x + CARD_W - 0.12) * inch, (y + 0.06) * inch, "PUNCHLINE 5081-C")


def sheet(path, name, printed):
    (sw, sh), across, down = SHEETS[name]
    c = canvas.Canvas(path, pagesize=(sw * inch, sh * inch))
    c.setTitle(f"Punchline card template - {name}, {across * down}-up")
    mx = (sw - across * CARD_W) / 2
    my = (sh - down * CARD_H) / 2
    for i in range(across):
        for j in range(down):
            card(c, mx + i * CARD_W, my + j * CARD_H, printed)
    c.setFont("Helvetica", 7)
    c.setFillColor(black)
    c.drawString(0.3 * inch, 0.2 * inch,
                 f"{name} {across * down}-up · 7-pt cover / ~90 lb index · print at 100% (no fit-to-page) · "
                 "check: card = 7.375 x 3.25 in")
    c.showPage()
    c.save()


def main(argv):
    printed = "--blank" not in argv
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "templates")
    os.makedirs(out, exist_ok=True)
    for name in SHEETS:
        suffix = "" if printed else "-blank"
        path = os.path.join(out, f"punchline-cards-{name}{suffix}.pdf")
        sheet(path, name, printed)
        print("wrote", os.path.normpath(path))


if __name__ == "__main__":
    main(sys.argv)

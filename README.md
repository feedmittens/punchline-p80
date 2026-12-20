# Punchline P-80 and K-29

![P-80 and K-29](docs/images/p80.png)

**Punch card machines for 80-column cards.**
Open hardware, open firmware, open card stock. Everything needed to build
your own, from store-bought and 3D-printed parts, is in this repo. Start with
[`hardware/BUILD.md`](hardware/BUILD.md).

| Model | What it is |
|---|---|
| **P-80** | Desktop punch and reader. Drop a file on its USB drive and it punches the deck, then reads every card back to check it |
| **K-29** | Keypunch. Sit down and type: each key punches a column, like a 1960s keypunch. Duplicates fields from the last card, runs program cards. No computer needed |

> Status: **concept.** The encoder, the keypunch logic and the card templates
> work today. The hardware is designed on paper and in OpenSCAD but
> hasn't been prototyped. See [`hardware/README.md`](hardware/README.md) for
> exactly what is real and what is still a plan.

## What's here

| Path | What | License |
|---|---|---|
| `hardware/` | Build guide, mechanism, read head, electronics, both models, printable parts (OpenSCAD + STL), BOMs with where to buy | CERN-OHL-S-2.0 |
| `firmware/` | RP2040 firmware. Hollerith codec and K-29 keypunch logic are done and tested | GPL-3.0-only |
| `tools/hollerith.py` | Encode/decode IBM 029 cards on your computer | GPL-3.0-only |
| `tools/cardstock_template.py` | Generates the print-and-cut card templates | CERN-OHL-S-2.0 |
| `templates/` | Ready-to-print PDFs: letter 3-up, 11×17 6-up, printed or blank | CERN-OHL-S-2.0 |
| `docs/images/` | Renders of both machines, the card path and the cards | CERN-OHL-S-2.0 |
| `tools/site_art.py` | Regenerates the card artwork from the real Hollerith codes | CERN-OHL-S-2.0 |

## Pictures

| P-80 writer + reader | Inside: punch and read head | The cards | K-29 keypunch |
|---|---|---|---|
| ![P-80](docs/images/p80.png) | ![Card path](docs/images/card-path.png) | ![Cards](docs/images/cards.svg) | ![K-29](docs/images/k29.png) |

These are renders of the design, not photos. Nothing has been built yet.

## Try it

```sh
python3 tools/hollerith.py encode "HELLO, WORLD"
python3 -m unittest discover -s tools
make -C firmware test        # Hollerith codec + K-29 keypunch logic
```

## Make cards

Print `templates/punchline-cards-letter.pdf` at **100% (no fit-to-page)** on
7-pt cover or ~90 lb index stock, then cut on the trim marks. Each card is
7⅜ × 3¼ in. Measure one before you cut the rest.

## Licensing

- Hardware design files: [CERN-OHL-S-2.0](LICENSE-HARDWARE). If you
  distribute modified hardware, you have to publish the modified design sources.
- Firmware and software: [GPL-3.0-only](LICENSE-SOFTWARE).
- "Punchline" and "Chadworks" are names, not licensed with the code. Build and
  sell your own, but call it something else.

Not affiliated with IBM.

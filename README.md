# Punchline P-80

**A USB-C punch card punch and reader for 80-column cards.**
Open hardware, open firmware, open card stock. Chadworks sells assembled units;
everything needed to build your own is in this repo.

> Status: **concept.** The encoder, card templates, and website work today.
> The hardware hasn't been prototyped yet. See [`hardware/DESIGN.md`](hardware/DESIGN.md).

## What's here

| Path | What | License |
|---|---|---|
| `hardware/` | Design notes, block diagram, BOM, card spec | CERN-OHL-S-2.0 |
| `firmware/` | RP2040 firmware. The Hollerith codec is done and tested | GPL-3.0-only |
| `tools/hollerith.py` | Encode/decode IBM 029 cards on your computer | GPL-3.0-only |
| `tools/cardstock_template.py` | Generates the print-and-cut card templates | CERN-OHL-S-2.0 |
| `templates/` | Ready-to-print PDFs: letter 3-up, 11×17 6-up, printed or blank | CERN-OHL-S-2.0 |
| `site/` | punchline80.com, as one static page | GPL-3.0-only |
| `infra/` | CloudFormation + deploy script (S3, CloudFront, Route 53) | GPL-3.0-only |

## Try it

```sh
python3 tools/hollerith.py encode "HELLO, WORLD"
python3 -m unittest discover -s tools
make -C firmware test
```

## Make cards

Print `templates/punchline-cards-letter.pdf` at **100% (no fit-to-page)** on
7-pt cover or ~90 lb index stock, then cut on the trim marks. Each card is
7⅜ × 3¼ in. Measure one before you cut the rest.

## Deploy the site

From the repo root, on a machine with a logged-in `aws` CLI:

```sh
cp infra/contact.example.json infra/contact.json   # registrant details, git-ignored
vim infra/contact.json
./infra/deploy.sh             # registers the domain (asks first), then deploys
./infra/deploy.sh --site-only # later updates
```

## Licensing

- Hardware design files: [CERN-OHL-S-2.0](LICENSE-HARDWARE). If you
  distribute modified hardware, you have to publish the modified design sources.
- Firmware, software, and site: [GPL-3.0-only](LICENSE-SOFTWARE).
- "Punchline" and "Chadworks" are names, not licensed with the code. Build and
  sell your own, but call it something else.

Not affiliated with IBM.

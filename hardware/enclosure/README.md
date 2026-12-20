# Enclosures

Parametric OpenSCAD **massing models**: overall size, where the card path,
hopper, stacker, panel and chad drawer go, and the retro look. They are not
yet split into sheet-metal or printable parts.

| File | Model | Size (W × D × H) |
|---|---|---|
| [`p80.scad`](p80.scad) | P-80 desktop punch and reader | ≈420 × 230 × 150 mm |
| [`k29.scad`](k29.scad) | K-29 keypunch | ≈480 × 380 × 190 mm |
| [`common.scad`](common.scad) | Card dimensions, palette, panel parts | |

Render a preview:

```sh
openscad -o p80.png --imgsize=1400,900 --viewall --autocenter p80.scad
```

![P-80](p80.png)
![K-29](k29.png)

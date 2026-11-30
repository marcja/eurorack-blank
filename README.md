# Eurorack Blank Panels

[![Check model](https://github.com/marcja/eurorack-blank/actions/workflows/check.yml/badge.svg)](https://github.com/marcja/eurorack-blank/actions/workflows/check.yml)

![Six blank panels of different widths and support patterns, rendered from the model in cream PETG on a dark background](media/social/social-preview.png)

3D-printable blank panels for Eurorack cases, in any width from **1 HP to 50 HP**. A single parametric OpenSCAD file generates every size. It's tuned for a Bambu Lab X2D, but any printer with a bed at least 128.5 mm deep will work.

## Just want to print one?

Download a ready-made file from the [latest release](https://github.com/marcja/eurorack-blank/releases/latest), or grab it from [`dist/stl/`](dist/stl/):

| File | Width |
|---|---|
| `eurorack_blank_1hp.stl` | 1 HP · 4.78 mm |
| `eurorack_blank_2hp.stl` | 2 HP · 9.86 mm |
| `eurorack_blank_4hp.stl` | 4 HP · 20.02 mm |
| `eurorack_blank_12hp.stl` | 12 HP · 60.66 mm |
| `eurorack_blank_50hp.stl` | 50 HP · 253.7 mm |

The files are already oriented **front face down**, so drop one onto the plate and slice it. They're tuned for Bambu PLA Basic on a Cool Plate SuperTack, which gives the front a smooth, low-gloss finish (see [Printing tips](#printing-tips)).

## Making a different size

The easiest way is the **[online configurator](https://marcja.github.io/eurorack-blank/)**. It shows what each setting does on a live drawing and a 3D view you can turn, builds the STL right in your browser, and gives you the exact command or Customizer preset for your panel.

The same page is in the repo as [`web/index.html`](web/index.html). To build STLs from a local copy, serve it first (`python3 -m http.server -d web`, then open `localhost:8000`).

**On MakerWorld:** [`dist/makerworld/eurorack_blank.scad`](dist/makerworld/eurorack_blank.scad) is a copy for MakerWorld's Parametric Model Maker, generated from the main model. It has no watermark (MakerWorld can't load the bundled font) and goes up to 46 HP, the most MakerWorld's plate layout handles.

Otherwise, you need a recent [OpenSCAD](https://openscad.org) development snapshot. On a Mac, run `brew install --cask openscad@snapshot`. On Windows or Linux, get a snapshot from the [downloads page](https://openscad.org/downloads.html#snapshots). The older 2021.01 release (what plain `brew install openscad` gives you) can't size the watermark, so don't use it.

**With the GUI:** open [`src/eurorack_blank.scad`](src/eurorack_blank.scad) and use **Window → Customizer**. Set `hp`, press F6 to render, then F7 to export the STL.

**From the command line:**

```sh
openscad -D hp=8 -o eurorack_blank_8hp.stl src/eurorack_blank.scad
```

If you ask for a panel that's too wide for the bed, OpenSCAD stops with an error that tells you the maximum.

## What you can adjust

| Setting | Default | What it does |
|---|---|---|
| `hp` | 4 | Panel width in HP (1 HP = 5.08 mm) |
| `thickness` | 2.0 mm | Plate thickness. Keep it at 2 mm so the panel sits flush with your other modules. |
| `width_clearance` | 0.3 mm | How much narrower than nominal the panel is, so neighbours don't rub |
| `front_chamfer` | 0.4 mm | Small bevel on the front edges that hides "elephant's foot" |
| `hole_diameter` | 3.2 mm | M3 screw clearance |
| `hole_slot` | 2.0 mm | Stretches the holes sideways to allow for rail tolerances (0 = round) |
| `four_holes_min_hp` | 10 | Width at which a second column of holes is added |
| `support` | `isogrid` | Stiffening pattern on the back: `none`, `ribs`, `grid`, `diamond`, `isogrid` or `honeycomb` (see below) |
| `support_min_hp` | 4 HP | Narrower panels get no pattern (side flanges still go on every width) |
| `support_border` | on | Closes the pattern with a frame around the edge |
| `rib_height`, `rib_width` | 3 / 1.2 mm | How deep and how thick the support walls are |
| `cell_size` | 20 mm | Pattern pitch: rib spacing, grid square, triangle side, or hexagon width across the flats |
| `diamond_angle` | 60° | Steepness of the diamond ribs |
| `hex_rotate` | off | Turns the honeycomb cells 90° |
| `rail_clearance` | 10 mm | Keeps the support away from the rails at the top and bottom |
| `side_flanges` | on | Deep walls down both side edges, at every width |
| `flange_height`, `flange_width` | 6 / 1.6 mm | How deep and how thick the flanges are |
| `profile` | `arch` | `arch` makes the support deepest in the middle and shallower toward the rails; `flat` keeps it the same depth everywhere |
| `arch_edge_ratio` | 0.5 | How deep the arch is at the rail ends, as a fraction of the middle |
| `watermark` | on | Debosses "DORMANT AUDIO" into the face (see below) |
| `watermark_size` | 4 mm | Text size |
| `watermark_depth` | 0.4 mm | How deep the letters go: two 0.2 mm layers. Keep it a multiple of your layer height. |
| `watermark_grow` | −0.15 mm | Thins (−) or widens (+) the letters. −0.15 cancels the slicer's 0.15 mm elephant's foot compensation, which widens the letters on the first layer |
| `watermark_layout` | `two lines` | `two lines` ("DORMANT" over "AUDIO"), `one line`, or `auto` (one line if it fits, otherwise two) |
| `watermark_margin`, `watermark_from_bottom` | 1.5 / 7 mm | Gap from the right edge and baseline height above the bottom edge |
| `watermark_min_size` | 3 mm | Text is shrunk to fit narrow panels, but never below this size; panels needing anything smaller get no watermark |
| `bed_x`, `bed_y` | 256 × 256 mm | Printer bed size, used for the width check |

## Back support styles

Wide printed panels can flex, so the back can carry a stiffening pattern. Every style stays within the area between the rails.

- **ribs:** vertical ribs spaced evenly across the panel. Simple and quick to print.
- **grid:** square cells. Stiff in both directions.
- **diamond:** two sets of diagonal ribs. Good at resisting twist.
- **isogrid** (default): triangular cells, the pattern used in aerospace panels. One set of ribs runs straight from rail to rail, and the diagonal sets resist twist.
- **honeycomb:** hexagonal cells. Strong and light, and it looks good through a translucent filament.

For any style, a smaller `cell_size` and a taller `rib_height` give a stiffer panel.

**Side flanges** are deep walls down the left and right edges. A panel is held only at its top and bottom rails, so it bends like a plank spanning between them. Deep walls running in that direction add the most stiffness for the least plastic.

**Arched profile:** a plank held at both ends bends most in the middle. With `profile = "arch"`, the support and flanges are deepest at mid-span and shallower toward the rails, so plastic goes where it does the most good.

## Watermark

Every panel from 4 HP up carries a subtle **DORMANT AUDIO** debossed into the face. It's set in Barlow Condensed Bold, right-aligned at the bottom just above the screw heads, on two lines: "DORMANT" over "AUDIO". Panels of 1–3 HP are too narrow for letters that print cleanly, so they're left plain.

To make a panel without the watermark, untick `watermark` in the Customizer, or from the command line:

```sh
openscad -D hp=8 -D watermark=false -o eurorack_blank_8hp_plain.stl src/eurorack_blank.scad
```

The face prints against the bed, so the letters are gaps in the first layer. The layer above bridges over them, which gives the inside of the letters a slightly different texture. The letters are two layers deep and thinned by 0.15 mm (`watermark_grow`). Elephant's foot compensation shrinks the whole first layer, which widens every letter by 0.15 mm on each side; at 4 mm the gaps between letters and the islands inside O, D and A are only 0.3–0.7 mm wide, so without the thinning they close up and the letters run together. The second layer isn't compensated, so it keeps the true shapes. These settings won a 24-variant test print of depth, thinning and letter spacing. The result is a quiet mark rather than a printed label. The font lives in [`src/fonts/`](src/fonts/) under the SIL Open Font License, so the model renders the same on any machine.

## Dimensions

These follow the Doepfer A-100 standard:

- Height is **128.5 mm** (3U).
- Width is **HP × 5.08 mm**, minus the clearance.
- Mounting holes sit **3 mm** from the top and bottom edges and **7.5 mm** from the left edge. Panels of 10 HP and wider get a second column of holes. Panels under 3 HP get a single centred hole.

## Why stop at 50 HP?

The limit comes from the printer, not from Eurorack. The X2D prints an area 256 mm wide, and a 50 HP panel is 253.7 mm wide. If you print with both nozzles, the usable width drops to 235.5 mm. In that case, set `bed_x = 235.5` and the maximum becomes 46 HP.

## Printing tips

These panels are printed on a **Bambu Lab X2D** in **Bambu PLA Basic** on a **Bambu Cool Plate SuperTack**. In Bambu Studio:

| Setting | Value | Why |
|---|---|---|
| Plate type | Bambu Cool Plate SuperTack | Choosing the wrong plate in the slicer is a common cause of bad first layers |
| Filament preset | Bambu PLA Basic, stock | Leave the nozzle temperature at the preset (Bambu's range is 190–230 °C) |
| Bed temperature | 35–45 °C | Use the low end if you see elephant's foot (a bulge at the bottom edge); a hot bed makes it worse |
| Layer height | 0.2 mm, first layer 0.2 mm | Makes the 0.4 mm watermark exactly two layers deep |
| Infill | 100% | The plate is only 10 layers thick; solid is flattest and stiffest |
| Elephant's foot compensation | 0.15 mm | Test panels at this value fit the rack exactly. The model already chamfers the face edges and thins the letters to match (`watermark_grow` = −0.15). If you use a different value here, set `watermark_grow` to its negative |
| Only one wall on first layer | On | The slicer wraps walls around every letter, which leaves a visible halo of a different line pattern around the text. One wall keeps it tight |
| Bottom surface pattern | Monotonic line | Keeps the face lines running one way, right up to the letters |
| Brim | Off | It leaves a lip on the edges that butt against neighbouring panels |
| Initial layer flow ratio | 0.95, only if the first layer looks wavy | Needs Develop mode (Preferences) to show the setting |

- **Door:** start with it closed. The stock PLA profile leaves the chamber unheated, and the X2D's cool mode pulls in outside air. If the extruder starts clicking on a long print (heat creep), print with the door open.
- **Getting panels off:** SuperTack grips hard and its surface is soft. Let the plate cool, then flex it to release the panel rather than prying under the edges with a scraper. If a panel is stuck, put the plate back and warm the bed to 50 °C.
- **SuperTack Pro:** it runs about 10% cooler than the original, and Bambu Studio has no separate preset for it, so use the low end of the bed range.
- **Heat:** PLA softens at around 55–60 °C. A typical case runs well below that, but keep PLA blanks away from a hot power supply.
- **Thin panels:** a 1 HP panel leaves under 1 mm of plastic beside the screw hole, so don't overtighten the screw.
- **Check the fit first:** print a 4 HP panel and test it next to a real module before printing a whole set. If it's tight, increase `width_clearance`.

## What's in the repo

| Folder | What it holds |
|---|---|
| [`src/`](src/) | The model, `eurorack_blank.scad`, and the watermark font it loads |
| [`web/`](web/) | The configurator, published to GitHub Pages |
| [`dist/`](dist/) | Files generated from the model: the shipped STLs and the MakerWorld edition. Don't edit them by hand |
| [`tools/`](tools/) | Scripts that generate and check `dist/` |
| [`media/`](media/) | Render scripts and images for the GitHub social card and the MakerWorld listing |

## Problems or ideas?

[Open an issue](https://github.com/marcja/eurorack-blank/issues/new/choose). For a print or fit problem, check the [printing tips](#printing-tips) first, then include the panel width, your printer, plate and filament, and any slicer settings that differ from the table above. Photos help.

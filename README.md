# Eurorack Blank Panels

3D-printable blank panels for Eurorack cases, in any width from **1 HP to 50 HP**. A single parametric OpenSCAD file generates every size. It's tuned for a Bambu Lab X2D, but any printer with a bed at least 128.5 mm deep will work.

## Just want to print one?

Grab a ready-made file from [`stl/`](stl/):

| File | Width |
|---|---|
| `eurorack_blank_1hp.stl` | 1 HP · 4.78 mm |
| `eurorack_blank_2hp.stl` | 2 HP · 9.86 mm |
| `eurorack_blank_4hp.stl` | 4 HP · 20.02 mm |
| `eurorack_blank_12hp.stl` | 12 HP · 60.66 mm |
| `eurorack_blank_50hp.stl` | 50 HP · 253.7 mm |

The files are already oriented **front face down**, so drop one onto the plate and slice it. A textured PEI plate gives the front a nice matte finish.

## Making a different size

You need [OpenSCAD](https://openscad.org) (`brew install openscad`).

**With the GUI:** open `eurorack_blank.scad` and use **Window → Customizer**. Set `hp`, press F6 to render, then F7 to export the STL.

**From the command line:**

```sh
openscad -D hp=8 -o stl/eurorack_blank_8hp.stl eurorack_blank.scad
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
| `support_min_hp` | 6 HP | Narrower panels are left flat |
| `support_border` | on | Closes the pattern with a frame around the edge |
| `rib_height`, `rib_width` | 3 / 1.2 mm | How deep and how thick the support walls are |
| `cell_size` | 20 mm | Pattern pitch: rib spacing, grid square, triangle side, or hexagon width across the flats |
| `diamond_angle` | 60° | Steepness of the diamond ribs |
| `hex_rotate` | off | Turns the honeycomb cells 90° |
| `rail_clearance` | 10 mm | Keeps the support away from the rails at the top and bottom |
| `side_flanges` | on | Deep walls down both side edges |
| `flange_height`, `flange_width` | 6 / 1.6 mm | How deep and how thick the flanges are |
| `profile` | `arch` | `arch` makes the support deepest in the middle and shallower toward the rails; `flat` keeps it the same depth everywhere |
| `arch_edge_ratio` | 0.5 | How deep the arch is at the rail ends, as a fraction of the middle |
| `watermark` | on | Debosses "DORMANT AUDIO" into the face (see below) |
| `watermark_size` | 3.5 mm | Text size |
| `watermark_depth` | 0.4 mm | How deep the letters go. Two 0.2 mm layers; keep it a multiple of your layer height. |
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
openscad -D hp=8 -D watermark=false -o stl/eurorack_blank_8hp_plain.stl eurorack_blank.scad
```

The face prints against the bed, so the letters are gaps in the first two layers. The textured plate pattern stops at their edges, which makes them read as a quiet, smooth-edged mark rather than a printed label. The font lives in [`fonts/`](fonts/) under the SIL Open Font License, so the model renders the same on any machine.

## Dimensions

These follow the Doepfer A-100 standard:

- Height is **128.5 mm** (3U).
- Width is **HP × 5.08 mm**, minus the clearance.
- Mounting holes sit **3 mm** from the top and bottom edges and **7.5 mm** from the left edge. Panels of 10 HP and wider get a second column of holes. Panels under 3 HP get a single centred hole.

## Why stop at 50 HP?

The limit comes from the printer, not from Eurorack. The X2D prints an area 256 mm wide, and a 50 HP panel is 253.7 mm wide. If you print with both nozzles, the usable width drops to 235.5 mm. In that case, set `bed_x = 235.5` and the maximum becomes 46 HP.

## Printing tips

- **Material:** PETG or ASA. PLA works, but it can sag in a warm case.
- **Settings:** 0.2 mm layers with 100% infill (it's only 2 mm thick anyway).
- **Thin panels:** a 1 HP panel leaves under 1 mm of plastic beside the screw hole, so don't overtighten the screw.
- **Check the fit first:** print a 4 HP panel and test it next to a real module before printing a whole set. If it's tight, increase `width_clearance`.

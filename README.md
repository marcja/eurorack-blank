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
| `thickness` | 2.0 mm | Plate thickness. Use 2.5–3 mm for very narrow panels. |
| `width_clearance` | 0.3 mm | How much narrower than nominal the panel is, so neighbours don't rub |
| `front_chamfer` | 0.4 mm | Small bevel on the front edges that hides "elephant's foot" |
| `hole_diameter` | 3.2 mm | M3 screw clearance |
| `hole_slot` | 2.0 mm | Stretches the holes sideways to allow for rail tolerances (0 = round) |
| `four_holes_min_hp` | 10 | Width at which a second column of holes is added |
| `ribs` / `ribs_min_hp` | on / 6 HP | Stiffening frame on the back of wider panels |
| `rib_height`, `rib_width`, `rib_spacing` | 3 / 1.6 / 40 mm | Rib size and how far apart the ribs are |
| `rail_clearance` | 10 mm | Keeps the ribs away from the rails at the top and bottom |
| `bed_x`, `bed_y` | 256 × 256 mm | Printer bed size, used for the width check |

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
- **Thin panels:** a 1 HP panel leaves under 1 mm of plastic beside the screw hole, so handle it gently or print it thicker.
- **Check the fit first:** print a 4 HP panel and test it next to a real module before printing a whole set. If it's tight, increase `width_clearance`.

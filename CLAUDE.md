# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A single parametric OpenSCAD model (`src/eurorack_blank.scad`) for 3U Eurorack blank panels, printed FDM on a Bambu Lab X2D.

Layout: `src/` holds the model and `fonts/` (they must stay side by side, since the model does `use <fonts/...>`). `web/` holds the configurator (`web/index.html`), with `web/eurorack_blank.scad` and `web/fonts` as symlinks into `src/`. `dist/` holds generated files (`dist/stl/`, `dist/makerworld/`); never edit them by hand. `tools/` has the scripts that generate and check `dist/`. `media/` has the render pipelines and images for the social card (`media/social/`) and the MakerWorld listing (`media/makerworld/`). `.github/` is GitHub config only. Run every command below from the repo root.

## Commands

Use the `openscad@snapshot` Homebrew cask, at the version pinned as `OPENSCAD_VERSION` in `.github/workflows/check.yml`. The 2021.01 stable release (`brew install openscad`) doesn't enable `textmetrics()` by default, so it can't size the watermark.

```sh
# Validate / render one size (assertions fail loudly if hp exceeds the bed)
openscad -D hp=8 -o /tmp/check.stl src/eurorack_blank.scad

# Regenerate the shipped STLs after any model change
# (keep this size list in sync with SIZES in check.yml and the README table)
for hp in 1 2 4 12 50; do openscad -D hp=$hp -o dist/stl/eurorack_blank_${hp}hp.stl src/eurorack_blank.scad; done

# Regenerate the MakerWorld edition after any change to the model (CI checks it's current)
python3 tools/makerworld.py

# Cut a release after the geometry changes (v* tags are immutable, so pick a new version)
gh release create vX.Y.Z dist/stl/eurorack_blank_{1,2,4,12,50}hp.stl --title vX.Y.Z --notes "..."
```

CI (`.github/workflows/check.yml`) re-renders every shipped size with a pinned OpenSCAD AppImage and compares geometry against `dist/stl/` with `tools/compare_stl.py`, so a push with stale STLs goes red. When you upgrade OpenSCAD locally, bump `OPENSCAD_VERSION` and `OPENSCAD_SHA256` there to match (snapshots are at files.openscad.org/snapshots). If the shipped sizes change, update `SIZES` there and the README table too.

Repo settings: `main` is protected by a ruleset (no deletion, no force-push, linear history; direct pushes are fine), only squash merges are allowed, and `v*` tags are immutable. Releases are tagged `vX.Y.Z` with the shipped STLs attached; cut a new one when the geometry changes. The GitHub social preview card is rendered from the real model by `media/social/render.sh` (scene and tuned camera/lights in `scene.html`); re-run it when the panels' look changes, then upload `social-preview.png` by hand in Settings, since GitHub has no API for it.

After geometry changes, render previews at an edge size (1 HP), a mid size (12 HP) and the max (50 HP), and look at them before delivering. The `/openscad` skill's `multi-preview.sh` angles don't suit a face-down panel: its "top" view shows the back, and none of them shows the face the right way round. Render the two views that matter directly:

```sh
openscad -D hp=12 --camera=0,0,0,0,180,0,0 --autocenter --viewall --imgsize=700,1000 -o front.png src/eurorack_blank.scad  # face, as seen in the case
openscad -D hp=12 --camera=0,0,0,0,0,0,0   --autocenter --viewall --imgsize=700,1000 -o back.png  src/eurorack_blank.scad  # back support
```

To check the configurator, serve `web/` (`python3 -m http.server 8000 --bind 127.0.0.1 -d web`) and screenshot it with headless Chrome; settings go in the hash (e.g. `#hp=12&support=honeycomb`). The 3D tab only loads when clicked, so use a throwaway same-origin wrapper page that iframes `index.html` and clicks `#tab-3d` (and a `[data-pose]` button), with `--use-angle=swiftshader --enable-unsafe-swiftshader` for WebGL. Put the wrapper outside the repo or delete it afterwards. A first run with a cold cache can screenshot before the jsDelivr modules arrive, so retake it before assuming the view is broken.

## Design constraints that aren't obvious from the code

- **Spec source:** Doepfer A-100 — 128.5 mm height, 5.08 mm/HP, hole centres 3 mm from top/bottom, 7.5 mm from left, second column at `7.5 + (HP-3)*5.08`. Don't "round" these.
- **Max width is set by the printer, not Eurorack.** X2D main nozzle is 256 × 256 mm → 50 HP max (253.7 mm). Dual-nozzle printing is 235.5 mm wide → 46 HP (`bed_x = 235.5`). Diagonal placement doesn't help because of the 128.5 mm height.
- **Orientation:** the model is built front face down at z=0 so the visible face gets the plate finish. `front_chamfer` is on the bed side to absorb elephant's foot. Ribs extrude upward from the back.
- **Back support** (`support` = ribs/grid/diamond/isogrid/honeycomb) is built as a 2D lattice, intersected with `support_region()`, then extruded. New styles go in `lattice_2d()`: draw an oversized lattice (radius `SUP_R`, centred on `sup_c`) and let the intersection clip it. `ribs` and `grid` use `fitted_ribs()` so they divide the region evenly without sliver cells.
- **Load model:** the panel is a plate supported only at the top and bottom rails, so it bends along Y. That's why isogrid keeps a vertical rib family (angles 90/±30), why side flanges run vertically (and go on every width, since even a 4 HP bare plate is noticeably flimsy; only the lattice is gated by `support_min_hp`), and why `profile = "arch"` uses a parabola in Y (the bending-moment shape). Everything on the back passes through `profiled(peak)`, which intersects the extrusion with that envelope.
- **Support must stay out of the rail zone** (`rail_clearance` from top/bottom) and inset 0.5 mm from the sides so they never touch the rails or neighbouring modules.
- **Narrow panels:** below 15 mm width a single centred hole is used, and `slot_len()` clamps slots to leave ≥ 0.8 mm of material beside the hole.
- **Front-view features are mirrored.** The face is printed down, so anything placed by how it looks from the front (hole columns via `hole_xs_front()`, the watermark) is laid out in front-view coordinates and mirrored with `x -> panel_w - x`. To preview the true front, use `--camera=0,0,0,0,180,0,0`; `180,0,0` shows it upside down.
- **Watermark:** the text is always "DORMANT AUDIO" in Barlow Condensed Bold, loaded from the repo with `use <fonts/BarlowCondensed-Bold.ttf>` (without it, OpenSCAD silently falls back to another font). It's always on two lines by default (the owner's preference; `watermark_layout`). `textmetrics()` shrinks the text to fit; below `watermark_min_size` it's omitted. The baseline must stay at 6.5 mm or more so the text clears the screw heads. Defaults (depth 0.4, `watermark_grow = -0.15`, no extra letter spacing) were picked from a 24-variant test plate (#13). The slicer's elephant's foot compensation (0.15 mm, see README) widens the letters on layer 1, and Barlow's letter gaps and counters are only 0.3–0.7 mm at 4 mm, so positive grow closes them up and the letters merge into blobs (a 0.2 deep, +0.1 grow print did exactly that). The negative grow cancels the compensation, and the second layer keeps the true shapes.
- **The front stays flush:** no bosses, raised front features or extra thickness. Stiffening goes on the back only.
- **The configurator (`web/index.html`) mirrors the model.** Its `PARAMS` list and `geometry()`/`latticeSVG()` copy the parameters, defaults and layout rules for the preview drawing, and `WM` holds Barlow metrics measured with `textmetrics()`. The 3D tab is a separate module script (three.js and three-bvh-csg from jsDelivr through an import map, loaded only when the tab opens). It uses the same `geometry()`, plus its own `latticePieces()` copy of `lattice_2d()` as convex pieces, which it clips to the support region and extrudes under `depthAt()`. The plate's chamfer and watermark are CSG cuts, with the font read from `fonts/` (from a `file:` page it can't be read, so the watermark is left out). After an in-page OpenSCAD build, the tab shows that exact STL until a setting changes. When you add or change a parameter, default or layout rule here, update the page in the same change, including `latticePieces()` for a new support style.
- **The configurator is live on GitHub Pages** (https://marcja.github.io/eurorack-blank/) as the site root. `.github/workflows/pages.yml` deploys it on every push to `main` that touches `web/` or `src/`. It copies `web/` with the symlinks resolved, so the site has `index.html`, `eurorack_blank.scad` and `fonts/` side by side. The page fetches those by relative path, so if you move `src/`, fix the symlinks too.
- **`dist/makerworld/eurorack_blank.scad` is generated; never edit it.** It's the file uploaded to MakerWorld's Parametric Model Maker, which runs one self-contained `.scad` on Bambu's servers. PMM can't load the bundled TTF, `textmetrics()` isn't known to work there, and its 3MF auto-arrange tops out around 240 × 235 mm. So `tools/makerworld.py` strips the whole watermark (turning the flag off isn't enough, because `wm_one`/`wm_two` call `textmetrics()` at top level) and hides the bed at 235 mm, which caps the width at 46 HP. It also centres the panel on the origin in X and Y, because PMM puts the origin at the plate centre and a model built from (0, 0) hangs off a corner. The main model stays corner-based so the shipped STLs don't change. The script cuts by exact anchor text and fails if an anchor moves. If you rename a section header, the `/* [Printer] */` group or the watermark lines, update the script in the same change.
- Parameters use OpenSCAD Customizer comment syntax (`/* [Group] */`, `// [min:step:max]`); keep it when adding parameters, and put derived constants under `/* [Hidden] */`.

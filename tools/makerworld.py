#!/usr/bin/env python3
"""Generate dist/makerworld/eurorack_blank.scad from src/eurorack_blank.scad.

MakerWorld's Parametric Model Maker runs a single self-contained .scad on its
own servers: it can't load the bundled Barlow TTF, textmetrics() isn't known to
work there, and its 3MF auto-arrange tops out around 240 x 235 mm. So the
MakerWorld copy drops the watermark entirely and caps the width at 46 HP
(233.4 mm, which fits 235 mm either way round).

Every cut matches exact anchor text and exits non-zero if an anchor is gone,
so a refactor of the main model fails here (and in CI) instead of silently
shipping a broken MakerWorld file.

Usage: python3 tools/makerworld.py   (run from anywhere)
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
SRC = ROOT / "src" / "eurorack_blank.scad"
OUT = ROOT / "dist" / "makerworld" / "eurorack_blank.scad"

MW_BED = 235      # mm; PMM auto-arrange ceiling, both axes
MW_MAX_HP = 46    # floor((235 + 0.3) / 5.08)

HEADER = f"""\
// GENERATED from src/eurorack_blank.scad by tools/makerworld.py; don't edit.
// MakerWorld (Parametric Model Maker) edition: no watermark, max {MW_MAX_HP} HP.
// Full model, configurator and STLs: https://github.com/marcja/eurorack-blank
//
"""


def fail(msg):
    sys.exit(f"makerworld.py: {msg}")


def replace_once(text, old, new):
    n = text.count(old)
    if n != 1:
        fail(f"expected exactly one {old.splitlines()[0]!r}, found {n}")
    return text.replace(old, new)


def cut_between(text, start, end, keep_end=True):
    """Remove text from `start` up to `end` (kept unless keep_end is False)."""
    if text.count(start) != 1:
        fail(f"anchor {start!r} missing or repeated")
    i = text.find(start)
    j = text.find(end, i + len(start))
    if j < 0:
        fail(f"anchor {end!r} not found after {start!r}")
    return text[:i] + text[j if keep_end else j + len(end):]


def main():
    s = SRC.read_text()

    s = replace_once(s, "use <fonts/BarlowCondensed-Bold.ttf>  // SIL OFL; see fonts/OFL.txt\n\n", "")

    s = replace_once(
        s,
        "// [1:1:50] Width in HP (50 HP is the max for the X2D main nozzle)",
        f"// [1:1:{MW_MAX_HP}] Width in HP ({MW_MAX_HP} HP is the max on MakerWorld)",
    )

    # Watermark parameter group goes; the Printer group becomes hidden constants.
    s = cut_between(s, "/* [Watermark] */", "/* [Printer] */")
    s = cut_between(s, "/* [Printer] */", "/* [Hidden] */")
    s = replace_once(
        s,
        "/* [Hidden] */\n",
        "/* [Hidden] */\n"
        f"// MakerWorld's 3MF auto-arrange handles about 240 x 235 mm, so cap at {MW_BED} mm.\n"
        f"bed_x = {MW_BED};\n"
        f"bed_y = {MW_BED};\n",
    )

    # Watermark geometry, its cut in the panel, and its echo.
    s = cut_between(s, "// ---------------------------------------------------------------- watermark",
                    "// ---------------------------------------------------------------- panel")
    s = replace_once(
        s,
        "        if (has_watermark)\n"
        "            translate([0, 0, -1]) linear_extrude(1 + watermark_depth) watermark_2d();\n",
        "",
    )
    s = cut_between(s, "echo(watermark && !has_watermark", "\n\n", keep_end=False)
    s = replace_once(s, "(hole columns, watermark)", "(hole columns)")

    # PMM puts the OpenSCAD origin at the plate centre, so a model built from
    # (0, 0) hangs off a corner. Centre it in X and Y (Z stays on the bed).
    s = replace_once(
        s,
        "\neurorack_blank();\n",
        "\n// Centred on the origin: MakerWorld puts the origin at the plate centre.\n"
        "translate([-panel_w / 2, -PANEL_H / 2, 0]) eurorack_blank();\n",
    )

    for bad in ("textmetrics", "text(", "use <", "watermark", "WM_"):
        if bad in s:
            fail(f"output still contains {bad!r}")

    s = HEADER + s

    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(s)
    print(f"wrote {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

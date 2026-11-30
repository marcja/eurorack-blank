// Eurorack 3U blank panel — parametric, for FDM printing (Bambu Lab X2D)
//
// Dimensions follow the Doepfer A-100 mechanical spec:
//   * 3U panel height ........ 128.5 mm
//   * 1 HP ................... 5.08 mm (0.2")
//   * panel width ............ HP * 5.08 mm minus a small clearance
//   * mounting hole centres .. 3.0 mm from top/bottom edge (122.5 mm apart)
//                              7.5 mm from the left edge; a second column at
//                              7.5 + (HP - 3) * 5.08 mm on wider panels
//
// Print orientation: the model is built FRONT FACE DOWN at z = 0, so the
// visible face gets the build-plate finish (smooth on a Cool Plate SuperTack).
// Stiffening ribs, if enabled, sit on the back and stay clear of the rails.
//
// Because the face is down, anything placed by how it looks from the front
// (hole columns, watermark) is mirrored in X: front-view x = panel_w - x.

use <fonts/BarlowCondensed-Bold.ttf>  // SIL OFL; see fonts/OFL.txt

/* [Panel] */
hp = 4;                       // [1:1:50] Width in HP (50 HP is the max for the X2D main nozzle)
thickness = 2.0;              // [1.2:0.1:4] Panel thickness in mm
width_clearance = 0.3;        // [0:0.05:1] Total width reduction so neighbours don't bind (Doepfer uses ~0.3-0.4)
front_chamfer = 0.4;          // [0:0.1:1] Chamfer on the bed-side edges (hides elephant's foot)

/* [Mounting holes] */
hole_diameter = 3.2;          // [2.5:0.1:4] M3 clearance
hole_slot = 2.0;              // [0:0.5:6] Extra horizontal slot length (0 = round holes)
four_holes_min_hp = 10;       // [3:1:51] Use 4 holes at and above this width (51 = always 2)

/* [Back support] */
support = "isogrid";          // [none, ribs, grid, diamond, isogrid, honeycomb]
support_min_hp = 4;           // [1:1:50] Only add the lattice at and above this width (flanges go on every width)
support_border = true;        // Close the pattern with a perimeter frame
rib_height = 3.0;             // [1:0.5:8] Depth of the support behind the panel (peak, if arched)
rib_width = 1.2;              // [0.8:0.2:4] Wall thickness of ribs/cells
cell_size = 20;               // [5:1:60] Cell pitch (ribs: max spacing; isogrid: triangle side; honeycomb: across flats)
diamond_angle = 60;           // [20:5:80] Diamond lattice: angle of the ribs from horizontal
hex_rotate = false;           // Honeycomb: rotate cells 90 degrees
rail_clearance = 10.0;        // [6:0.5:15] Keep-out from top/bottom edge where the rails sit

/* [Side flanges] */
side_flanges = true;          // Deep walls down both side edges, at every width (biggest stiffness gain per gram)
flange_height = 6.0;          // [2:0.5:15] Flange depth behind the panel (peak, if arched)
flange_width = 1.6;           // [0.8:0.2:4] Flange wall thickness

/* [Profile] */
// arch: support and flanges are deepest mid-span, tapering toward the rails,
// following the bending moment of a panel supported at top and bottom.
profile = "arch";             // [flat, arch]
arch_edge_ratio = 0.5;        // [0.1:0.05:1] Depth at the rail ends as a fraction of the peak

/* [Watermark] */
// "DORMANT AUDIO", debossed into the front face, right-aligned at the bottom.
// The face prints on the bed, so the letters are gaps in the first layer(s).
watermark = true;             // Deboss the brand on the face
watermark_size = 4.0;         // [2.5:0.25:8] Font size in mm (roughly cap height)
watermark_min_size = 3.0;     // [2:0.25:5] Shrink to fit down to this; below it, omit (strokes stop printing cleanly)
watermark_depth = 0.4;        // [0.1:0.1:1] Depth; two layers (0.4) so the second layer, untouched by elephant's foot compensation, keeps the letter shapes
watermark_grow = -0.15;       // [-0.3:0.05:0.3] Widen (+) or thin (-) the letters; -0.15 cancels the slicer's 0.15 mm elephant's foot compensation, which widens them on the first layer
watermark_layout = "two lines"; // [two lines, one line, auto]
watermark_margin = 1.5;       // [0.5:0.25:5] Gap from the right edge
watermark_from_bottom = 7.0;  // [6.5:0.5:40] Baseline height above the bottom edge (>= 6.5 clears the screw heads)

/* [Printer] */
bed_x = 256;                  // X2D main nozzle: 256 x 256; dual-nozzle: 235.5 x 256
bed_y = 256;

/* [Hidden] */
$fn = 48;
HP_MM = 5.08;
PANEL_H = 128.5;
HOLE_EDGE_Y = 3.0;
HOLE_EDGE_X = 7.5;
eps = 0.01;

panel_w = hp * HP_MM - width_clearance;
max_hp = floor((max(bed_x, bed_y) + width_clearance) / HP_MM);

assert(hp >= 1 && hp == floor(hp), "hp must be a whole number >= 1");
assert(PANEL_H <= min(bed_x, bed_y), "bed too small for a 3U panel");
assert(panel_w <= max(bed_x, bed_y),
       str(hp, " HP (", panel_w, " mm) exceeds the bed; max is ", max_hp, " HP"));

// ---------------------------------------------------------------- holes
// X positions of hole columns. Narrow panels (< 15 mm) centre a single hole.
// The spec measures from the front-view left edge, so mirror into model X.
function hole_xs_front() =
    panel_w < 2 * HOLE_EDGE_X ? [panel_w / 2]
  : hp >= four_holes_min_hp   ? [HOLE_EDGE_X, HOLE_EDGE_X + (hp - 3) * HP_MM]
  :                             [HOLE_EDGE_X];
function hole_xs() = [for (x = hole_xs_front()) panel_w - x];

// Keep at least 0.8 mm of material beside a slot.
function slot_len(x) =
    max(0, min(hole_slot,
               2 * (min(x, panel_w - x) - hole_diameter / 2 - 0.8)));

module hole_2d(x, y) {
    s = slot_len(x);
    translate([x, y])
        hull() {
            translate([-s / 2, 0]) circle(d = hole_diameter);
            translate([ s / 2, 0]) circle(d = hole_diameter);
        }
}

module holes_2d() {
    for (x = hole_xs(), y = [HOLE_EDGE_Y, PANEL_H - HOLE_EDGE_Y])
        hole_2d(x, y);
}

// ---------------------------------------------------------------- plate
module plate() {
    c = min(front_chamfer, thickness / 2);
    hull() {
        translate([c, c, 0]) cube([panel_w - 2 * c, PANEL_H - 2 * c, eps]);
        translate([0, 0, c]) cube([panel_w, PANEL_H, thickness - c]);
    }
}

// ---------------------------------------------------------------- support
// Every pattern is a 2D lattice clipped to the support region: between the
// rails (rail_clearance from top/bottom) and inset 0.5 mm from the sides so
// neighbouring modules are never touched. Lattices are centred on the
// region so the pattern comes out symmetric.
SUP_INSET = 0.5;
sup_x0 = SUP_INSET;
sup_x1 = panel_w - SUP_INSET;
sup_y0 = rail_clearance;
sup_y1 = PANEL_H - rail_clearance;
sup_c  = [(sup_x0 + sup_x1) / 2, (sup_y0 + sup_y1) / 2];
SUP_R  = norm([sup_x1 - sup_x0, sup_y1 - sup_y0]) / 2 + cell_size; // covers region at any angle

module support_region() {
    translate([sup_x0, sup_y0]) square([sup_x1 - sup_x0, sup_y1 - sup_y0]);
}

module support_border_2d() {
    difference() {
        support_region();
        offset(delta = -rib_width) support_region();
    }
}

// Parallel ribs of width w, `pitch` apart, at `angle`, one passing through
// the region centre.
module rib_family(angle, pitch, w = rib_width) {
    n = ceil(SUP_R / pitch);
    translate(sup_c) rotate(angle)
        for (i = [-n : n])
            translate([-SUP_R, i * pitch - w / 2]) square([2 * SUP_R, w]);
}

// Ribs evenly spaced no more than cell_size apart, fitted to the region so
// there are no sliver cells against the border.
module fitted_ribs(vertical) {
    len  = vertical ? sup_y1 - sup_y0 : sup_x1 - sup_x0;
    span = (vertical ? sup_x1 - sup_x0 : sup_y1 - sup_y0) - rib_width;
    n = max(0, ceil(span / cell_size) - 1);
    for (i = [1 : 1 : n])
        if (vertical)
            translate([sup_x0 + i * span / (n + 1), sup_y0]) square([rib_width, len]);
        else
            translate([sup_x0, sup_y0 + i * span / (n + 1)]) square([len, rib_width]);
}

// Hexagonal cells; cell_size is the centre-to-centre pitch (across flats).
module honeycomb_lattice() {
    p  = cell_size;
    dx = p * sqrt(3) / 2;              // column pitch for flat-topped hexes
    nx = ceil(SUP_R / dx);
    ny = ceil(SUP_R / p) + 1;
    difference() {
        translate(sup_c - [SUP_R, SUP_R]) square(2 * SUP_R);
        translate(sup_c) rotate(hex_rotate ? 90 : 0)
            for (i = [-nx : nx], j = [-ny : ny])
                translate([i * dx, j * p + (i % 2 == 0 ? 0 : p / 2)])
                    circle(r = (p - rib_width) / sqrt(3), $fn = 6);
    }
}

module lattice_2d() {
    if (support == "ribs")           fitted_ribs(true);
    else if (support == "grid")      { fitted_ribs(true); fitted_ribs(false); }
    else if (support == "diamond")   { rib_family(diamond_angle, cell_size); rib_family(-diamond_angle, cell_size); }
    // Isogrid: equilateral triangles with side cell_size.
    // One family runs vertically, so continuous ribs span rail to rail
    // (the panel's main bending direction); the diagonals resist twist.
    else if (support == "isogrid")   for (a = [90, 30, -30]) rib_family(a, cell_size * sqrt(3) / 2);
    else if (support == "honeycomb") honeycomb_lattice();
}

module support_2d() {
    intersection() { support_region(); lattice_2d(); }
    if (support_border || support == "ribs") support_border_2d();
}

has_support = support != "none" && hp >= support_min_hp;
has_flanges = side_flanges;

// ---------------------------------------------------------------- flanges
module flanges_2d() {
    for (x = [sup_x0, sup_x1 - flange_width])
        translate([x, sup_y0]) square([flange_width, sup_y1 - sup_y0]);
}

// ---------------------------------------------------------------- profile
// Depth at height y for a member whose peak depth is `peak`. "arch" is a
// parabola (the bending-moment shape for a span supported at both rails).
function depth_at(y, peak) =
    profile == "flat" ? peak
  : let(t = (y - sup_c[1]) / ((sup_y1 - sup_y0) / 2))
    peak * (arch_edge_ratio + (1 - arch_edge_ratio) * (1 - t * t));

// Extrude a 2D back-side shape to `peak`, trimmed to the profile envelope.
module profiled(peak) {
    steps = 32;
    ys = [for (i = [0 : steps]) sup_y0 + i * (sup_y1 - sup_y0) / steps];
    translate([0, 0, thickness - eps])
        intersection() {
            linear_extrude(peak + eps) children();
            // Envelope drawn in the (y, z) plane, swept along x.
            multmatrix([[0, 0, 1, -1], [1, 0, 0, 0], [0, 1, 0, 0]])
                linear_extrude(panel_w + 2)
                    polygon(concat([[sup_y0 - 1, 0]],
                                   [for (y = ys) [y, depth_at(y, peak) + eps]],
                                   [[sup_y1 + 1, 0]]));
        }
}

// ---------------------------------------------------------------- watermark
WM_TEXT = ["DORMANT", "AUDIO"];
WM_FONT = "Barlow Condensed:style=Bold";
WM_LEAD = 1.35;                                  // line pitch as a multiple of size

function wm_width(s, sz) = textmetrics(s, size = sz, font = WM_FONT).size[0];
wm_avail = panel_w - 2 * watermark_margin;
wm_one   = wm_width(str(WM_TEXT[0], " ", WM_TEXT[1]), watermark_size);
wm_two   = max(wm_width(WM_TEXT[0], watermark_size), wm_width(WM_TEXT[1], watermark_size));

// Prefer one line; fall back to two; then shrink to fit down to the minimum.
wm_lines = watermark_layout == "one line"  ? 1
         : watermark_layout == "two lines" ? 2
         : wm_one <= wm_avail ? 1 : 2;
wm_scale = min(1, wm_avail / (wm_lines == 1 ? wm_one : wm_two));
wm_size  = watermark_size * wm_scale;
has_watermark = watermark && wm_size >= watermark_min_size;

// Drawn in front-view coordinates (as you look at the panel), then mirrored.
module watermark_2d() {
    lines = wm_lines == 1 ? [str(WM_TEXT[0], " ", WM_TEXT[1])] : WM_TEXT;
    translate([panel_w, 0]) mirror([1, 0])
        for (i = [0 : len(lines) - 1])
            translate([panel_w - watermark_margin,
                       watermark_from_bottom + (len(lines) - 1 - i) * wm_size * WM_LEAD])
                offset(delta = watermark_grow)
                    text(lines[i], size = wm_size, font = WM_FONT,
                         halign = "right", valign = "baseline");
}

// ---------------------------------------------------------------- panel
module eurorack_blank() {
    difference() {
        union() {
            plate();
            if (has_support) profiled(rib_height) support_2d();
            if (has_flanges) profiled(flange_height) flanges_2d();
        }
        translate([0, 0, -1])
            linear_extrude(thickness + max(rib_height, flange_height) + 2) holes_2d();
        if (has_watermark)
            translate([0, 0, -1]) linear_extrude(1 + watermark_depth) watermark_2d();
    }
}

echo(str("Eurorack blank: ", hp, " HP, ", panel_w, " x ", PANEL_H, " x ",
         thickness, " mm; max for this bed = ", max_hp, " HP"));
echo(watermark && !has_watermark
     ? str("Watermark omitted: would need ", wm_size, " mm text, below watermark_min_size")
     : has_watermark ? str("Watermark: ", wm_lines, " line(s) at ", wm_size, " mm") : "Watermark: off");

eurorack_blank();

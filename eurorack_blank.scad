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
// visible face gets the build-plate finish (try a textured PEI plate).
// Stiffening ribs, if enabled, sit on the back and stay clear of the rails.

/* [Panel] */
hp = 4;                       // [1:1:50] Width in HP (50 HP is the max for the X2D main nozzle)
thickness = 2.0;              // [1.2:0.1:4] Panel thickness in mm
width_clearance = 0.3;        // [0:0.05:1] Total width reduction so neighbours don't bind (Doepfer uses ~0.3-0.4)
front_chamfer = 0.4;          // [0:0.1:1] Chamfer on the bed-side edges (hides elephant's foot)

/* [Mounting holes] */
hole_diameter = 3.2;          // [2.5:0.1:4] M3 clearance
hole_slot = 2.0;              // [0:0.5:6] Extra horizontal slot length (0 = round holes)
four_holes_min_hp = 10;       // [3:1:51] Use 4 holes at and above this width (51 = always 2)

/* [Stiffening ribs] */
ribs = true;                  // Add a rib frame on the back
ribs_min_hp = 6;              // [1:1:50] Only add ribs at and above this width
rib_height = 3.0;             // [1:0.5:8] Rib depth behind the panel
rib_width = 1.6;              // [0.8:0.2:4] Rib wall thickness
rail_clearance = 10.0;        // [6:0.5:15] Keep-out from top/bottom edge where the rails sit
rib_spacing = 40;             // [15:5:100] Max spacing of vertical ribs across wide panels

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
function hole_xs() =
    panel_w < 2 * HOLE_EDGE_X ? [panel_w / 2]
  : hp >= four_holes_min_hp   ? [HOLE_EDGE_X, HOLE_EDGE_X + (hp - 3) * HP_MM]
  :                             [HOLE_EDGE_X];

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

// ---------------------------------------------------------------- ribs
// A rectangular frame between the rails, plus evenly spaced vertical ribs
// on wide panels. Ribs stay inset so neighbouring modules aren't touched.
module ribs_2d() {
    inset = 0.5;
    x0 = inset;
    x1 = panel_w - inset;
    y0 = rail_clearance;
    y1 = PANEL_H - rail_clearance;
    span = x1 - x0 - rib_width;
    n_inner = max(0, ceil(span / rib_spacing) - 1);

    difference() {
        translate([x0, y0]) square([x1 - x0, y1 - y0]);
        translate([x0 + rib_width, y0 + rib_width])
            square([x1 - x0 - 2 * rib_width, y1 - y0 - 2 * rib_width]);
    }
    for (i = [1 : 1 : n_inner])
        translate([x0 + i * span / (n_inner + 1), y0])
            square([rib_width, y1 - y0]);
}

// ---------------------------------------------------------------- panel
module eurorack_blank() {
    difference() {
        union() {
            plate();
            if (ribs && hp >= ribs_min_hp)
                translate([0, 0, thickness - eps])
                    linear_extrude(rib_height + eps) ribs_2d();
        }
        translate([0, 0, -1])
            linear_extrude(thickness + rib_height + 2) holes_2d();
    }
}

echo(str("Eurorack blank: ", hp, " HP, ", panel_w, " x ", PANEL_H, " x ",
         thickness, " mm; max for this bed = ", max_hp, " HP"));

eurorack_blank();

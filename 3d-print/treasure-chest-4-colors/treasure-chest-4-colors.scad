// SPDX-License-Identifier: CC-BY-NC-SA-4.0
// Copyright (c) 2026 NobseVomBerg
// License: https://creativecommons.org/licenses/by-nc-sa/4.0/
// Commercial use, including selling prints, only with separate permission.
//
// Parametric treasure chest for multi-colour printing
// - prints without supports: box upright, lid with the open side on the bed
// - hinge pin: a piece of 1.75 mm filament, no screws, no glue
// - snap latch: a flexible bar inside the front wall
// - up to four colours: body, straps, motif, accents
//
// Source and instructions: https://github.com/NobseVomBerg/GrabBag (folder 3d-print/treasure-chest-4-colors)

/* [Size] */
// Outer width (X)
width = 80; // [60:1:220]
// Outer depth (Y)
depth = 50; // [35:1:160]
// Height of the closed chest
total_height = 50; // [30:1:160]
// Height of the lid, part of the total height
lid_height = 21; // [10:0.5:90]
// Wall thickness
wall = 2.4; // [2:0.1:4]
// Floor thickness
floor_t = 1.6; // [0.8:0.2:4]
// Radius of the vertical corners
corner_r = 3; // [1:0.5:10]

/* [Decoration] */
// Motif on top of the lid
motif = "heart"; // [heart, star, none]
// Width of the motif
motif_size = 20; // [8:1:80]
// Straps across box and lid
straps = true;
// Width of the straps
strap_w = 6; // [3:0.5:15]
// Distance of the strap centre from the side
strap_inset = 13; // [6:0.5:60]
// Trim around the bottom edge
base_trim = true;
// Lock plate, hasp and keyhole on the front
lock = true;
// Rivets on the straps and inner motif (accent colour)
accents = true;

/* [Colours] */
body_color = "#5BC0EB"; // color
strap_color = "#222222"; // color
motif_color = "#FF7F11"; // color
accent_color = "#F8F9FA"; // color

/* [Fit] */
// Diameter of the hinge pin (filament)
pin_d = 1.75;
// Extra hole diameter in the box knuckles, the pin sits tight here
pin_fit_tight = 0.25; // [0.1:0.05:0.6]
// Extra hole diameter in the lid knuckles, the pin turns freely here
pin_fit_free = 0.5; // [0.3:0.05:0.9]
// Clearance between moving parts
play = 0.3; // [0.2:0.05:0.6]
// The lid stops a few degrees after this angle
open_angle = 105; // [90:5:150]
// Snap latch at the front
latch = true;
// How far the latch engages; smaller opens more easily
latch_bite = 0.45; // [0.2:0.05:0.8]
// Flat ceiling inside the lid, so that it prints without supports
lid_flat_ceiling = true;

/* [Output] */
// What to show or export
part = "plate"; // [plate:Print plate - all colours, closed:Preview - closed, open:Preview - open, body:Export - body colour, straps:Export - strap colour, motif:Export - motif colour, accents:Export - accent colour]
// Which pieces to put on the plate
piece = "both"; // [both, box, lid]

/* [Hidden] */
$fn = 48;
arch_fn = 96;
eps = 0.01;

// --- derived sizes -----------------------------------------------------------
hw = depth / 2;                    // half depth
box_h = total_height - lid_height; // height of the box
lid_straight = 3;                  // vertical part of the lid above the rim
arch_h = lid_height - lid_straight;
strap_x = width / 2 - strap_inset; // strap centre
strap_proud = 0.6;                 // decoration stands out of the wall ...
strap_inlay = 0.6;                 // ... and reaches into it
trim_h = 3;

// lid inside: ellipse, optionally with a flat ceiling where the overhang gets too steep
arch_ai = hw - wall;
arch_bi = arch_h - wall;
ceil_y = arch_ai * arch_ai / sqrt(arch_bi * arch_bi + arch_ai * arch_ai);
ceil_z = lid_straight + arch_bi * sqrt(1 - pow(ceil_y / arch_ai, 2));

// hinge: axis behind the back wall, above the rim, so the lid knuckles stand on the bed
hinge_r = 3;
hinge_b = hinge_r + play;          // axis behind the back wall
hinge_a = hinge_r;                 // axis above the rim
hinge_y = hw + hinge_b;
hinge_len = straps ? width - 2 * (strap_inset + strap_w / 2 + 1.5) : width - 2 * (corner_r + 5);
hinge_seg = (hinge_len - 4 * play) / 5;
cam_r = 0.6;                       // stop cam on the box knuckles
cam_rho = hinge_b + 0.9;
cam_phi = 180 - open_angle - acos((hinge_b - cam_r) / (cam_rho - cam_r));

// latch: bar inside the front wall, fixed at both ends, with a ridge in the middle
latch_len = min(36, width - 2 * wall - 14); // free length of the bar
latch_post = 4;
latch_t = 1.0;
latch_gap = 0.4;
latch_drop = 1.5;                  // bar below the rim
latch_rise = lid_straight - 0.2;   // bar above the rim
latch_zc = 1.4;                    // ridge above the rim
ridge_len = min(12, latch_len / 3);

// lock plate (box) and hasp (lid)
lock_w = 14;
lock_h = 10;
lock_proud = 1.0;
hasp_w = 10;
hasp_h = 8;
hasp_proud = 2.4;                  // stands out further than the lock plate: finger grip
hasp_inlay = 0.8;
key_depth = 0.6;

rivet_d = 3;
rivet_h = 0.9;
motif_proud = 1.0;

assert(lid_height >= lid_straight + 6, "lid_height is too small");
assert(arch_h <= hw, "lid_height is too large for this depth: at most depth / 2 + 3");
assert(box_h >= 15, "total_height - lid_height must be at least 15");
assert(hinge_len >= 25, "the hinge needs 25 mm between the straps: increase width or reduce strap_inset");
assert(wall >= 2, "wall must be at least 2");

// --- helpers -----------------------------------------------------------------

// rounded rectangle, inset > 0 shrinks, inset < 0 grows
module footprint(inset = 0) {
    r = max(corner_r - inset, 0.5);
    offset(r = r) square([width - 2 * inset - 2 * r, depth - 2 * inset - 2 * r], center = true);
}

// extrude a 2D shape given in (y, z) along x
module along_x(x0, x1) {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
}

// extrude a 2D shape given in (x, z) from y0 towards +y
module along_y(y0, len) {
    translate([0, y0 + len, 0]) rotate([90, 0, 0]) linear_extrude(len) children();
}

// lid cross-section in (y, z): vertical part plus half ellipse, grown by "grow"
module arch2d(grow = 0, z0 = 0) {
    a = hw + grow;
    b = arch_h + grow;
    polygon(concat(
        [[-a, z0]],
        [for (i = [0 : arch_fn]) [-a * cos(180 * i / arch_fn), lid_straight + b * sin(180 * i / arch_fn)]],
        [[a, z0]]));
}

module heart2d(size) {
    s = size / 32;
    scale([s, s]) translate([0, 2.5])
        polygon([for (i = [0 : 89]) let (t = 4 * i)
            [16 * pow(sin(t), 3), 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)]]);
}

module star2d(size) {
    r = size / 2;
    polygon([for (i = [0 : 9]) let (q = (i % 2 == 0) ? r : r * 0.45, t = -90 + 36 * i)
        [q * cos(t), q * sin(t)]]);
}

module motif2d(size) {
    if (motif == "heart") heart2d(size);
    else if (motif == "star") star2d(size);
}

function seg_x(i) = -hinge_len / 2 + i * (hinge_seg + play);

// --- box ---------------------------------------------------------------------

module box_cavity() {
    translate([0, 0, floor_t]) linear_extrude(box_h + lid_height) footprint(wall);
}

module box_shell() {
    difference() {
        linear_extrude(box_h) footprint();
        box_cavity();
    }
}

// knuckle with a 45 degree gusset down to the back wall and the stop cam; (0, 0) is the hinge axis
module box_knuckle2d() {
    gusset = hinge_b + hinge_r * sqrt(2) - hinge_a;
    difference() {
        hull() {
            circle(r = hinge_r);
            rotate(cam_phi) translate([cam_rho - cam_r, 0]) circle(r = cam_r, $fn = 16);
            translate([-hinge_b - 1, -hinge_a - gusset]) square([1, gusset]);
        }
        // room for the back wall of the lid
        translate([-hinge_b - 2, -hinge_a]) square([2 + play, 3 * hinge_r]);
    }
}

module box_hinge() {
    translate([0, hinge_y, box_h + hinge_a])
        for (i = [0, 2, 4]) along_x(seg_x(i), seg_x(i) + hinge_seg) box_knuckle2d();
}

module box_bore() {
    translate([seg_x(0) - 1, hinge_y, box_h + hinge_a]) rotate([0, 90, 0])
        cylinder(d = pin_d + pin_fit_tight, h = hinge_len + 2, $fn = 24);
}

// flexible bar: fixed to the front wall at both ends, free in between
module box_latch() {
    yi = -hw + wall;
    y0 = yi + latch_gap;
    xe = latch_len / 2 + latch_post;
    // bar
    translate([-xe, y0, box_h - latch_drop]) cube([2 * xe, latch_t, latch_drop + latch_rise]);
    // posts with a 45 degree underside
    for (s = [-1, 1]) translate([s > 0 ? latch_len / 2 : -xe, 0, 0]) hull() {
        translate([0, yi - 0.2, box_h - latch_drop])
            cube([latch_post, latch_gap + latch_t + 0.2, latch_drop]);
        translate([0, yi - 0.2, box_h - latch_drop - latch_gap - latch_t - 0.5])
            cube([latch_post, 0.2, latch_drop]);
    }
    // ridge that snaps into the groove of the lid
    p = latch_gap + latch_bite;
    along_x(-ridge_len / 2, ridge_len / 2)
        polygon([[y0 + eps, box_h + latch_zc - p], [y0 + eps, box_h + latch_zc + p], [y0 - p, box_h + latch_zc]]);
}

module wall_ring2d() {
    difference() {
        footprint(-strap_proud);
        footprint(strap_inlay);
    }
}

// outline in (x, z); "lift" raises the lower edge
module lock2d(lift = 0) {
    translate([0, box_h - lock_h / 2 + lift / 2])
        offset(r = 1.5) square([lock_w - 3, lock_h - lift - 3], center = true);
}

module box_strap_geo() {
    if (straps) for (s = [-1, 1]) intersection() {
        linear_extrude(box_h) wall_ring2d();
        translate([s * strap_x - strap_w / 2, -depth, -1]) cube([strap_w, 2 * depth, box_h + 2]);
    }
    if (base_trim) linear_extrude(trim_h) wall_ring2d();
    // lock plate, chamfered underneath
    if (lock) hull() {
        along_y(-hw - eps, strap_inlay + eps) lock2d();
        along_y(-hw - lock_proud, eps) lock2d(lock_proud);
    }
}

module box_accent_geo() {
    if (lock && accents) {
        zk = box_h - lock_h / 2;
        along_y(-hw - lock_proud, key_depth) {
            translate([0, zk + 1.2]) circle(d = 3.2, $fn = 24);
            polygon([[-0.7, zk + 1.2], [0.7, zk + 1.2], [1.3, zk - 2.6], [-1.3, zk - 2.6]]);
        }
    }
    if (straps && accents)
        for (s = [-1, 1], side = [-1, 1], z = [trim_h + 4, box_h - lock_h / 2])
            translate([s * strap_x, side * (hw + strap_proud - rivet_d / 2 + rivet_h), z])
                sphere(d = rivet_d, $fn = 24);
}

module box_part(c) {
    if (c == "body") difference() {
        union() {
            box_shell();
            box_hinge();
            if (latch) box_latch();
        }
        box_bore();
        box_strap_geo();
        box_accent_geo();
    }
    else if (c == "straps") difference() {
        box_strap_geo();
        box_cavity();
        box_accent_geo();
    }
    else if (c == "accents") difference() {
        box_accent_geo();
        box_cavity();
    }
}

// --- lid (rim at z = 0) --------------------------------------------------------

module lid_outer() {
    intersection() {
        along_x(-width / 2, width / 2) arch2d();
        linear_extrude(lid_height + 1) footprint();
    }
}

module lid_cavity() {
    intersection() {
        along_x(-width / 2 + wall, width / 2 - wall) intersection() {
            arch2d(-wall, -1);
            if (lid_flat_ceiling) translate([-hw, -2]) square([depth, ceil_z + 2]);
        }
        translate([0, 0, -1]) linear_extrude(lid_height + 2) footprint(wall);
    }
}

// knuckle with a flat foot on the bed, joined to the back wall; (0, 0) is the hinge axis
module lid_knuckle2d() {
    hull() {
        circle(r = hinge_r);
        translate([-hinge_b - 1, -hinge_a]) square([1, hinge_a + hinge_r]);
        translate([-hinge_b - 1, -hinge_a]) square([hinge_b + 1 + hinge_r * (sqrt(2) - 1), eps]);
    }
}

module lid_hinge() {
    translate([0, hinge_y, hinge_a])
        for (i = [1, 3]) along_x(seg_x(i), seg_x(i) + hinge_seg) lid_knuckle2d();
}

module lid_bore() {
    translate([seg_x(1) - play / 2, hinge_y, hinge_a]) rotate([0, 90, 0])
        cylinder(d = pin_d + pin_fit_free, h = seg_x(3) + hinge_seg - seg_x(1) + play, $fn = 24);
}

// groove for the ridge of the latch
module lid_groove() {
    yi = -hw + wall;
    q = latch_bite + 0.2;
    along_x(-ridge_len / 2 - 1, ridge_len / 2 + 1)
        polygon([[yi + 0.1, latch_zc - q - 0.1], [yi + 0.1, latch_zc + q + 0.1], [yi - q, latch_zc]]);
}

module lid_strap_geo() {
    if (straps) for (s = [-1, 1])
        along_x(s * strap_x - strap_w / 2, s * strap_x + strap_w / 2) difference() {
            arch2d(strap_proud);
            arch2d(-strap_inlay, -1);
        }
    // hasp above the lock plate
    if (lock) along_y(-hw - hasp_proud, hasp_proud + hasp_inlay) intersection() {
        translate([-hasp_w / 2, 0]) square([hasp_w, hasp_h]);
        translate([0, hasp_h - hasp_w]) circle(r = hasp_w);
    }
}

// shell that follows the lid surface, from "lo" below it to "hi" above it
module on_lid(lo, hi) {
    intersection() {
        translate([0, 0, lid_straight]) linear_extrude(arch_h + hi + 1) children();
        difference() {
            along_x(-width / 2, width / 2) arch2d(hi);
            along_x(-width / 2 - 1, width / 2 + 1) arch2d(lo, -1);
        }
    }
}

module lid_motif_geo() {
    on_lid(-strap_inlay, motif_proud) motif2d(motif_size);
}

module lid_accent_geo() {
    if (accents) {
        on_lid(motif_proud - 0.6, motif_proud + 0.4) motif2d(motif_size * 0.5);
        if (straps) {
            a = hw + strap_proud;
            b = arch_h + strap_proud;
            for (s = [-1, 1], t = [35, 90, 145]) {
                n = [-cos(t) / a, sin(t) / b] / norm([-cos(t) / a, sin(t) / b]);
                c = [-a * cos(t), lid_straight + b * sin(t)] - n * (rivet_d / 2 - rivet_h);
                translate([s * strap_x, c[0], c[1]]) sphere(d = rivet_d, $fn = 24);
            }
        }
    }
}

module lid_part(c) {
    if (c == "body") difference() {
        union() {
            lid_outer();
            lid_hinge();
        }
        lid_cavity();
        if (latch) lid_groove();
        lid_bore();
        lid_strap_geo();
        lid_motif_geo();
        lid_accent_geo();
    }
    else if (c == "straps") difference() {
        lid_strap_geo();
        lid_cavity();
        lid_accent_geo();
    }
    else if (c == "motif") difference() {
        lid_motif_geo();
        lid_accent_geo();
    }
    else if (c == "accents") difference() {
        lid_accent_geo();
        lid_cavity();
    }
}

// --- placement ---------------------------------------------------------------

// lid on the box, turned around the hinge axis
module lid_placed(angle = 0) {
    translate([0, hinge_y, box_h + hinge_a]) rotate([-angle, 0, 0])
        translate([0, -hinge_y, -hinge_a]) children();
}

module chest(c, layout) {
    if (layout == "plate") {
        shift = (piece == "both") ? width / 2 + 4 : 0;
        if (piece != "lid") translate([-shift, 0, 0]) box_part(c);
        if (piece != "box") translate([shift, 0, 0]) lid_part(c);
    } else {
        box_part(c);
        lid_placed(layout == "open" ? open_angle - 2 : 0) lid_part(c);
    }
}

single = (part == "body" || part == "straps" || part == "motif" || part == "accents");
layout = single ? "plate" : part;

if (!single || part == "body") color(body_color) chest("body", layout);
if (!single || part == "straps") color(strap_color) chest("straps", layout);
if (!single || part == "motif") color(motif_color) chest("motif", layout);
if (!single || part == "accents") color(accent_color) chest("accents", layout);

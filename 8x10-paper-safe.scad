// Paper Safe - 3D Printable Light-Tight Container
//
// Specifications:
// - Inner: 8.5" wide x 10.5" long x 2" high
// - Outer: 9" wide x 10.75" long x 2.5" high + 3mm stacking extension
// - Open ONLY on the front 2" x 9" face
// - 0.125" light trap trough around the opening perimeter
// - 0.125" rounded edges on exterior and interior
// - Stackable: 3mm tapered foot on bottom, matching inset on top

include <common.scad>

// ===========================================
// TEST PRINT OPTIONS
// ===========================================
test_print_front = 0;  // Set to 1 to print only front 50mm for validation
test_print_depth_mm = 50;  // Depth of test print section from front

/**
 * Coordinate System:
 *   X = Width  (positive = right)
 *   Y = Depth  (positive = back/away from viewer)
 *   Z = Height (positive = up)
 *
 * Origin: Front-left corner at ground level (front face at Y = outer_length_mm)
 *
 * Note: The paper safe opens at the FRONT (+Y face). The cavity is accessed
 * from the front, with a light trap trough around the opening perimeter.
 */

/**
 * ===========================================
 * COMPONENT INDEX
 * ===========================================
 *
 * | Component          | Origin [X,Y,Z]              | Size [W,D,H]                              | Attaches To           |
 * |--------------------|-----------------------------|--------------------------------------------|----------------------|
 * | outer_shell        | [0, 0, 0]                   | [228.6, 273.05, 79.2]                     | (ground)             |
 * | inner_cavity       | [6.35, 6.35, 19.05]         | [215.9, 266.7+, 50.8]                     | inside outer_shell   |
 * | light_trap_trough  | [~1.59, 273.05, ~14.27]     | [~225.4, 3.175+, ~47.6] (ring shape)      | front face opening   |
 * | body_hinge         | [0, 273.05, 0]              | [228.6, ~12.7, ~12.7]                     | front bottom edge    |
 * | stack_foot         | [10, 10, -3]                | [208.6, 253.05, 3] (tapered)              | below shell (Z<0)    |
 * | stack_inset        | [10, 10, 76.2]              | [208.6, 253.05, 3] (tapered, subtracted)  | top of shell         |
 *
 * Notes:
 * - outer_length_mm = 273.05 mm (10.75")
 * - total_outer_height_mm = 79.2 mm (3" + 3mm stacking extension)
 * - Inner cavity unchanged at 50.8mm height
 * - Stacking features: 3mm foot on bottom, 3mm inset on top
 * - All dimensions derived from inch specifications
 */

// ===========================================
// CONNECTION INTERFACES
// ===========================================

// Front face center point (where door would interface)
function outer_shell_front_center() = [
    outer_width_mm / 2,
    outer_depth_mm,
    total_height_mm / 2
];

// Hinge axis line (center of hinge pin, runs along X axis)
function body_hinge_axis_start() = [
    0,
    outer_depth_mm + hinge_knuckle_radius_mm,
    hinge_knuckle_radius_mm
];

function body_hinge_axis_end() = [
    outer_width_mm,
    outer_depth_mm + hinge_knuckle_radius_mm,
    hinge_knuckle_radius_mm
];

// Top surface center (for stacking or labeling)
function outer_shell_top_center() = [
    outer_width_mm / 2,
    outer_depth_mm / 2,
    total_height_mm
];

// Inner cavity opening center (front face)
function inner_cavity_opening_center() = [
    outer_width_mm / 2,
    outer_depth_mm,
    bottom_extension_mm + wall_vert_mm + inner_height_mm / 2
];

// ===========================================
// MODULES
// ===========================================

/**
 * Outer Shell - Rounded box with sharp front edges
 *
 * POSITION:
 *   Origin: [0, 0, 0] (front-left-bottom corner)
 *
 * BOUNDING BOX:
 *   Min: [0, 0, 0]
 *   Max: [228.6, 273.05, 76.2]
 *   Size: [228.6, 273.05, 76.2] mm (9" x 10.75" x 3")
 *
 * ALIGNMENT:
 *   X: Starts at origin, extends to +X
 *   Y: Starts at origin, extends to +Y (front face at max Y)
 *   Z: Starts at ground, extends upward
 *
 * CONNECTS TO:
 *   - inner_cavity: Subtracted from this shell
 *   - light_trap_trough: Subtracted at front opening
 *   - body_hinge: Added at front bottom edge
 */
module outer_shell() {
    $fn = render_resolution;
    hull() {
        // Back face - fully rounded corners (4 bottom + 4 top)
        // Bottom back corners - spheres
        translate([fillet_radius_mm, fillet_radius_mm, fillet_radius_mm])
            sphere(r = fillet_radius_mm);
        translate([outer_width_mm - fillet_radius_mm, fillet_radius_mm, fillet_radius_mm])
            sphere(r = fillet_radius_mm);
        // Top back corners - spheres
        translate([fillet_radius_mm, fillet_radius_mm, total_height_mm - fillet_radius_mm])
            sphere(r = fillet_radius_mm);
        translate([outer_width_mm - fillet_radius_mm, fillet_radius_mm, total_height_mm - fillet_radius_mm])
            sphere(r = fillet_radius_mm);

        // Front face - sharp corners (no rounding)
        // Use small cubes at exact corners for sharp edges
        front_face_thickness_mm = csg_epsilon_mm;
        translate([0, outer_depth_mm - front_face_thickness_mm, 0])
            cube([outer_width_mm, front_face_thickness_mm, total_height_mm]);
    }
}

/**
 * Inner Cavity - Rectangular void with rounded inside edges
 *
 * POSITION:
 *   Origin: [6.35, 6.35, 19.05] (inside shell, above bottom extension)
 *
 * BOUNDING BOX:
 *   Min: [6.35, 6.35, 19.05]
 *   Max: [222.25, 273.05+, 69.85]
 *   Size: [215.9, 266.7+, 50.8] mm (8.5" x 10.5"+ x 2")
 *
 * ALIGNMENT:
 *   X: Centered within outer shell (wall_side on each side)
 *   Y: Offset from back by wall_back, extends past front face
 *   Z: Bottom at wall_vert + bottom_extension, top at total_height - wall_vert
 *
 * CONNECTS TO:
 *   - outer_shell: Subtracted from outer_shell to create cavity
 *   - Opens at front (+Y) face only
 */
module inner_cavity() {
    $fn = render_resolution;
    translate([wall_side_mm, wall_back_mm, wall_vert_mm + bottom_extension_mm]) {
        minkowski() {
            translate([fillet_radius_mm, fillet_radius_mm, fillet_radius_mm])
                cube([inner_width_mm - 2 * fillet_radius_mm,
                      inner_depth_mm + fillet_radius_mm,  // Extends past front face
                      inner_height_mm - 2 * fillet_radius_mm]);
            sphere(r = fillet_radius_mm);
        }
    }
}

/**
 * Light Trap Trough - Groove around opening perimeter for light sealing
 *
 * POSITION:
 *   Origin: At front face, centered in wall thickness
 *
 * GEOMETRY:
 *   Rectangular ring with semicircular cross-section:
 *   - Front edge: flat/square at front face
 *   - Back edge: rounded (semicircular)
 *   - Corners: rounded quarter-spheres where sections meet
 *
 * ALIGNMENT:
 *   X: Centered in side walls
 *   Y: Front face flush, extends inward with rounded back
 *   Z: Centered in vertical walls (above bottom extension)
 *
 * CONNECTS TO:
 *   - outer_shell: Subtracted from front face opening
 *   - Interfaces with door's matching rounded ridge
 */
module light_trap_trough() {
    $fn = render_resolution;

    // Calculate center offsets for trough placement
    side_center_offset_mm = (wall_side_mm - trough_width_mm) / 2;
    vert_center_offset_mm = (wall_vert_mm - trough_width_mm) / 2;

    // Radius for rounded back (semicircular profile)
    trough_radius = trough_width_mm / 2;

    // Y positions: front face and back (rounded)
    front_y = outer_depth_mm + csg_epsilon_mm;  // Slightly past front for clean cut
    back_y = outer_depth_mm - trough_depth_mm + trough_radius;

    // X positions for left and right vertical sections
    left_x = side_center_offset_mm + trough_radius;
    right_x = outer_width_mm - side_center_offset_mm - trough_radius;

    // Z positions for bottom and top horizontal sections
    bottom_z = vert_center_offset_mm + bottom_extension_mm + trough_radius;
    top_z = outer_height_mm - vert_center_offset_mm + bottom_extension_mm - trough_radius;

    // Heights and widths for the sections
    vertical_height = top_z - bottom_z;
    horizontal_width = right_x - left_x;

    // Helper module for trough section with flat front, rounded back
    module trough_section(length, orientation) {
        hull() {
            // Front edge - flat rectangle
            if (orientation == "vertical") {
                translate([0, front_y, 0])
                    cube([trough_width_mm, csg_epsilon_mm, length], center = false);
                translate([-trough_radius, front_y, 0])
                    cube([trough_width_mm, csg_epsilon_mm, length], center = false);
            } else {
                translate([0, front_y, -trough_radius])
                    cube([length, csg_epsilon_mm, trough_width_mm], center = false);
            }
            // Back edge - cylinder (rounded)
            if (orientation == "vertical") {
                translate([0, back_y, 0])
                    cylinder(r = trough_radius, h = length);
            } else {
                translate([0, back_y, 0])
                    rotate([0, 90, 0])
                        cylinder(r = trough_radius, h = length);
            }
        }
    }

    // Helper module for rounded corner (quarter sphere with flat front)
    module trough_corner() {
        hull() {
            // Front edge - flat square
            translate([-trough_radius, front_y, -trough_radius])
                cube([trough_width_mm, csg_epsilon_mm, trough_width_mm]);
            // Back edge - sphere (rounded)
            translate([0, back_y, 0])
                sphere(r = trough_radius);
        }
    }

    // Left vertical section
    translate([left_x, 0, bottom_z])
        trough_section(vertical_height, "vertical");

    // Right vertical section
    translate([right_x, 0, bottom_z])
        trough_section(vertical_height, "vertical");

    // Bottom horizontal section
    translate([left_x, 0, bottom_z])
        trough_section(horizontal_width, "horizontal");

    // Top horizontal section
    translate([left_x, 0, top_z])
        trough_section(horizontal_width, "horizontal");

    // Rounded corners where sections meet
    // Bottom-left corner
    translate([left_x, 0, bottom_z])
        trough_corner();

    // Bottom-right corner
    translate([right_x, 0, bottom_z])
        trough_corner();

    // Top-left corner
    translate([left_x, 0, top_z])
        trough_corner();

    // Top-right corner
    translate([right_x, 0, top_z])
        trough_corner();
}

/**
 * Hinge Knuckle - Single barrel segment for hinge mechanism
 *
 * POSITION:
 *   Origin: Local to calling module
 *
 * BOUNDING BOX:
 *   Cylinder with diameter = 4 * pin_diameter, length = parameter
 *
 * ALIGNMENT:
 *   Oriented along Z axis (requires rotation for X-axis hinge)
 *
 * CONNECTS TO:
 *   - body_hinge: Forms part of hinge assembly
 */
module hinge_knuckle(length_mm) {
    $fn = render_resolution;
    cylinder(d = hinge_knuckle_outer_diameter_mm, h = length_mm);
}

/**
 * Hinge Pin Hole - Cylindrical void for hinge pin
 *
 * POSITION:
 *   Origin: Local to calling module
 *
 * ALIGNMENT:
 *   Oriented along Z axis (requires rotation for X-axis hinge)
 */
module hinge_pin_hole(length_mm) {
    $fn = render_resolution;
    cylinder(d = hinge_pin_diameter_mm + hinge_pin_clearance_mm, h = length_mm + 1);
}

/**
 * Body Hinge - Knuckles attached to main body at bottom of opening
 *
 * POSITION:
 *   Origin: [0, outer_depth_mm, 0] (front-left-bottom of hinge)
 *
 * BOUNDING BOX:
 *   Min: [0, 273.05, 0]
 *   Max: [228.6, 285.75, 12.7]
 *   Size: [228.6, 12.7, 12.7] mm
 *
 * ALIGNMENT:
 *   X: Spans full width of safe
 *   Y: Extends forward from front face
 *   Z: Bottom at ground level (Z=0), hinge center at Z = knuckle_radius
 *
 * CONNECTS TO:
 *   - outer_shell: Attached at front bottom edge
 *   - Door hinge: Interleaves with door's hinge knuckles (odd numbered)
 *   - Hinge pin: Runs through center of all knuckles
 *
 * Note: Body uses even-indexed knuckles (0, 2, 4), door uses odd (1, 3)
 * Spring clearance applied to innermost edges of end knuckles
 */
module body_hinge() {
    $fn = render_resolution;

    knuckle_total_mm = outer_width_mm;
    knuckle_length_mm = (knuckle_total_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;

    // Position at bottom of safe (Z=0), hinge center at radius height
    hinge_z_mm = hinge_knuckle_radius_mm;  // Center height so bottom touches Z=0
    hinge_y_mm = outer_depth_mm;

    difference() {
        union() {
            for (i = [0 : 2 : hinge_num_knuckles - 1]) {  // Even knuckles for body
                // Adjust for spring clearance on end knuckles
                actual_clearance_left_mm = (i == hinge_num_knuckles - 1) ? spring_clearance_mm : 0;
                actual_clearance_right_mm = (i == 0) ? spring_clearance_mm : 0;
                adjusted_length_mm = knuckle_length_mm - actual_clearance_left_mm - actual_clearance_right_mm;
                knuckle_x_mm = i * (knuckle_length_mm + hinge_gap_mm) + actual_clearance_left_mm;

                // Fill space behind this knuckle only
                translate([knuckle_x_mm, hinge_y_mm, 0])
                    cube([adjusted_length_mm, hinge_knuckle_radius_mm, hinge_knuckle_radius_mm * 2]);

                // Hinge knuckle barrel
                translate([0, hinge_y_mm + hinge_knuckle_radius_mm, hinge_z_mm])
                    rotate([0, 90, 0])
                        translate([0, 0, knuckle_x_mm])
                            hinge_knuckle(adjusted_length_mm);
            }
        }
        // Hinge pin hole through everything
        boolean_extra_mm = 1;
        translate([-boolean_extra_mm, hinge_y_mm + hinge_knuckle_radius_mm, hinge_z_mm])
            rotate([0, 90, 0])
                cylinder(d = hinge_pin_diameter_mm + hinge_pin_clearance_mm, h = outer_width_mm + 2 * boolean_extra_mm);
    }
}

/**
 * Body Spring Hole - Left
 * Inside of body knuckle 0 (right edge, toward door knuckle 1)
 * Farthest from center, Z height below hinge pin
 */
module body_spring_hole_left() {
    $fn = render_resolution;
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;
    boolean_extra_mm = csg_epsilon_mm;
    hole_z_mm = hinge_knuckle_radius_mm - hinge_pin_diameter_mm;

    left_hole_x_mm = knuckle_length_mm - spring_clearance_mm / 2;
    translate([left_hole_x_mm, outer_depth_mm + boolean_extra_mm, hole_z_mm])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);
}

/**
 * Body Spring Hole - Right
 * Inside of body knuckle 4 (left edge, toward door knuckle 3)
 * Farthest from center, Z height below hinge pin
 */
module body_spring_hole_right() {
    $fn = render_resolution;
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;
    boolean_extra_mm = csg_epsilon_mm;
    hole_z_mm = hinge_knuckle_radius_mm - hinge_pin_diameter_mm;

    right_hole_x_mm = 4 * (knuckle_length_mm + hinge_gap_mm) + spring_clearance_mm / 2;
    translate([right_hole_x_mm, outer_depth_mm + boolean_extra_mm, hole_z_mm])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);
}

/**
 * Body Spring Holes - Holes for torsion spring legs
 *
 * POSITION:
 *   At front face, inside outer hinge knuckles (0 and 4)
 *
 * BOUNDING BOX:
 *   Two cylindrical voids extending into body
 *
 * ALIGNMENT:
 *   X: At inner edges of body knuckles 0 and 4 (farthest from center)
 *   Y: From front face extending into body (-Y direction)
 *   Z: Below hinge pin center
 *
 * CONNECTS TO:
 *   - body_hinge: Located at inner edges of end knuckles
 *   - Torsion spring: spring legs insert into these holes
 */
module body_spring_holes() {
    body_spring_hole_left();
    body_spring_hole_right();
}

/**
 * Stack Foot - Tapered foot on bottom for stacking
 *
 * POSITION:
 *   Origin: [0, 0, -3] (extends below main body)
 *
 * BOUNDING BOX:
 *   Min: [stack_inset_mm + 3, stack_inset_mm + 3, -stack_height_mm]
 *   Max: [outer_width_mm - stack_inset_mm - 3, outer_depth_mm - stack_inset_mm - 3, 0]
 *
 * GEOMETRY:
 *   - Base (Z=-3mm): inset 13mm from outer edges (smaller, narrower end)
 *   - Top (Z=0): inset 10mm from outer edges (larger, flush with body)
 *   - 45° outward slope from bottom to top
 *   - Rounded corners matching body fillet
 *
 * CONNECTS TO:
 *   - outer_shell: attached at bottom (Z=0)
 *   - stack_inset: mates with inset on top of another safe
 */
module stack_foot() {
    $fn = render_resolution;

    // Calculate dimensions at base and top
    // At 45°, horizontal inset equals vertical rise
    // Foot tapers outward from bottom to top (smaller at bottom)
    bottom_inset = stack_inset_mm + stack_height_mm;  // 13mm at bottom (Z=-3, smaller)
    top_inset = stack_inset_mm;                        // 10mm at top (Z=0, larger)

    hull() {
        // Bottom rounded rectangle (at Z = -stack_height_mm, smaller)
        translate([bottom_inset + stack_corner_radius_mm, bottom_inset + stack_corner_radius_mm, -stack_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - bottom_inset - stack_corner_radius_mm, bottom_inset + stack_corner_radius_mm, -stack_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([bottom_inset + stack_corner_radius_mm, outer_depth_mm - bottom_inset - stack_corner_radius_mm, -stack_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - bottom_inset - stack_corner_radius_mm, outer_depth_mm - bottom_inset - stack_corner_radius_mm, -stack_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);

        // Top rounded rectangle (at Z = 0, flush with body bottom, larger)
        translate([top_inset + stack_corner_radius_mm, top_inset + stack_corner_radius_mm, 0])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - top_inset - stack_corner_radius_mm, top_inset + stack_corner_radius_mm, 0])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([top_inset + stack_corner_radius_mm, outer_depth_mm - top_inset - stack_corner_radius_mm, 0])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - top_inset - stack_corner_radius_mm, outer_depth_mm - top_inset - stack_corner_radius_mm, 0])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
    }
}

/**
 * Stack Inset - Recessed area on top for stacking
 *
 * POSITION:
 *   Origin: Top of body, used as subtraction
 *
 * BOUNDING BOX:
 *   Min: [stack_inset_mm - tol, stack_inset_mm - tol, total_height_mm - stack_height_mm - tol]
 *   Max: [outer_width_mm - stack_inset_mm + tol, outer_depth_mm - stack_inset_mm + tol, total_height_mm]
 *
 * GEOMETRY:
 *   - Matches foot shape but with stack_tolerance_mm (0.5mm) added to all dimensions
 *   - Top (Z=total_height): inset 10mm - tolerance from outer edges (larger opening)
 *   - Bottom: inset 13mm - tolerance from outer edges (larger at bottom too)
 *   - 45° inward slope matching foot angle
 *   - Rounded corners matching body fillet
 *
 * CONNECTS TO:
 *   - outer_shell: subtracted from top
 *   - stack_foot: receives foot from safe stacked above
 */
module stack_inset() {
    $fn = render_resolution;

    // Tolerance added to all dimensions for fit
    tol = stack_tolerance_mm;

    // Calculate dimensions at top and bottom of inset
    // Inset matches foot shape but larger by tolerance on all sides
    // Foot: top is at stack_inset_mm (10mm), bottom is at stack_inset_mm + stack_height_mm (13mm)
    // Inset: subtract tolerance to make opening larger
    top_inset = stack_inset_mm - tol;                        // 9.5mm at top (larger opening)
    bottom_inset = stack_inset_mm + stack_height_mm - tol;   // 12.5mm at bottom (larger opening)

    // Inset is deeper by tolerance as well
    inset_bottom_z = total_height_mm - stack_height_mm - tol;

    hull() {
        // Bottom of inset (smaller opening, but still larger than foot by tolerance)
        translate([bottom_inset + stack_corner_radius_mm, bottom_inset + stack_corner_radius_mm, inset_bottom_z])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - bottom_inset - stack_corner_radius_mm, bottom_inset + stack_corner_radius_mm, inset_bottom_z])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([bottom_inset + stack_corner_radius_mm, outer_depth_mm - bottom_inset - stack_corner_radius_mm, inset_bottom_z])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - bottom_inset - stack_corner_radius_mm, outer_depth_mm - bottom_inset - stack_corner_radius_mm, inset_bottom_z])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);

        // Top of inset (larger opening at surface)
        translate([top_inset + stack_corner_radius_mm, top_inset + stack_corner_radius_mm, total_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - top_inset - stack_corner_radius_mm, top_inset + stack_corner_radius_mm, total_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([top_inset + stack_corner_radius_mm, outer_depth_mm - top_inset - stack_corner_radius_mm, total_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
        translate([outer_width_mm - top_inset - stack_corner_radius_mm, outer_depth_mm - top_inset - stack_corner_radius_mm, total_height_mm])
            cylinder(r = stack_corner_radius_mm, h = csg_epsilon_mm);
    }
}

/**
 * Paper Safe Body - Complete body assembly without door
 *
 * POSITION:
 *   Origin: [0, 0, 0] (front-left-bottom corner of main body)
 *
 * BOUNDING BOX:
 *   Min: [0, 0, -3] (foot extends below)
 *   Max: [228.6, 285.75, 79.2]
 *   Size: [228.6, 285.75, 82.2] mm (including foot)
 *
 * ALIGNMENT:
 *   Front face (opening) at Y = 273.05 mm
 *   Hinge extends to Y = 285.75 mm
 *   Foot extends to Z = -3 mm
 *
 * CONNECTS TO:
 *   - Door: Via interleaved hinge knuckles
 *   - Hinge pin: Through body and door knuckles
 *   - Springs: Via spring holes
 *   - Stacking: stack_foot below (Z=-3 to 0), stack_inset on top
 */
module paper_safe() {
    difference() {
        union() {
            difference() {
                outer_shell();
                inner_cavity();
                light_trap_trough();
            }
            body_hinge();
            stack_foot();
        }
        body_spring_holes();
        stack_inset();
    }
}

// ===========================================
// DEBUG / VISUALIZATION
// ===========================================

/**
 * Debug Axes - Render coordinate axes at origin
 *
 * Colors: Red = Z (up), Green = X (right), Blue = Y (back)
 */
module debug_axes(length_mm = debug_axes_length_mm) {
    $fn = debug_axes_resolution;

    color("red")   cylinder(h = length_mm, r = debug_axes_radius_mm);           // Z axis (up)
    color("green") rotate([0, 90, 0]) cylinder(h = length_mm, r = debug_axes_radius_mm);  // X axis (right)
    color("blue")  rotate([-90, 0, 0]) cylinder(h = length_mm, r = debug_axes_radius_mm); // Y axis (back)
}

/**
 * Debug Bounds - Show bounding box for a component (transparent)
 */
module debug_bounds(min_pt, max_pt) {
    color("yellow", 0.2)
        translate(min_pt)
            cube([max_pt[0] - min_pt[0], max_pt[1] - min_pt[1], max_pt[2] - min_pt[2]]);
}

/**
 * Assembly Colored - Color-coded assembly for visual debugging
 *
 * Shows each component in a distinct color for identification.
 */
module assembly_colored() {
    color("SlateGray") paper_safe();
}

/**
 * Assembly Exploded - Exploded view separating components
 *
 * Separates components along relevant axes for visualization.
 * Since paper_safe is a single unified body, this shows the
 * logical components offset for clarity.
 */
module assembly_exploded(separation_mm = 30) {
    // Main body shell
    color("SlateGray", 0.8)
        difference() {
            outer_shell();
            inner_cavity();
            light_trap_trough();
        }

    // Body hinge (shown separately, offset in +Y)
    translate([0, separation_mm, 0])
        color("DarkGray") {
            difference() {
                body_hinge();
                body_spring_holes();
            }
        }

    // Ghost of inner cavity (shown as transparent positive)
    translate([0, 0, separation_mm])
        color("LightBlue", 0.3)
            translate([wall_side_mm, wall_back_mm, wall_vert_mm + bottom_extension_mm])
                cube([inner_width_mm, inner_depth_mm, inner_height_mm]);
}

/**
 * Debug Bounding Box - Show overall bounds of paper safe
 */
module debug_paper_safe_bounds() {
    // Overall bounding box including hinge
    min_pt = [0, 0, 0];
    max_pt = [outer_width_mm,
              outer_depth_mm + hinge_knuckle_outer_diameter_mm,
              total_height_mm];
    debug_bounds(min_pt, max_pt);
}

// ===========================================
// ASSEMBLY
// ===========================================

/**
 * Main Assembly
 *
 * Combines all components in their final positions.
 * Currently only includes the paper safe body.
 * Door component would be added here when implemented.
 *
 * Use assembly_colored() or assembly_exploded() for debugging.
 *
 * When test_print_front = 1, only renders front test_print_depth_mm
 * for validation printing of the front section.
 */
module assembly() {
    if (test_print_front == 1) {
        intersection() {
            paper_safe();
            // Keep only the front test_print_depth_mm from the front face
            front_start_y = outer_depth_mm - test_print_depth_mm;
            translate([0, front_start_y, 0])
                cube([outer_width_mm,
                      test_print_depth_mm + hinge_knuckle_outer_diameter_mm,  // Include hinge
                      total_height_mm]);
        }
    } else {
        paper_safe();
    }
}

// ===========================================
// DEFAULT RENDER
// ===========================================

// Render the paper safe assembly
assembly();

// ===========================================
// DEBUG VIEWS (uncomment to use)
// ===========================================

// Show coordinate axes at origin
// debug_axes(100);

// Show overall bounding box
// debug_paper_safe_bounds();

// Color-coded assembly
// assembly_colored();

// Exploded view
// assembly_exploded(50);

// Cross-section view (uncomment to see inside)
// difference() {
//     paper_safe();
//     translate([-1, -1, total_height_mm/2])
//         cube([outer_width_mm + 2, outer_depth_mm + 2, total_height_mm]);
// }

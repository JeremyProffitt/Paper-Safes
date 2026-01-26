// Paper Safe - 3D Printable Light-Tight Container
//
// Specifications:
// - Inner: 8.5" wide x 10.5" long x 2" high
// - Outer: 9" wide x 10.75" long x 2.5" high
// - Open ONLY on the front 2" x 9" face
// - 0.125" light trap trough around the opening perimeter
// - 0.125" rounded edges on exterior and interior

include <common.scad>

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
 * | outer_shell        | [0, 0, 0]                   | [228.6, 273.05, 76.2]                     | (ground)             |
 * | inner_cavity       | [6.35, 6.35, 19.05]         | [215.9, 266.7+, 50.8]                     | inside outer_shell   |
 * | light_trap_trough  | [~1.59, 273.05, ~14.27]     | [~225.4, 3.175+, ~47.6] (ring shape)      | front face opening   |
 * | body_hinge         | [0, 273.05, 0]              | [228.6, ~12.7, ~12.7]                     | front bottom edge    |
 *
 * Notes:
 * - outer_length_mm = 273.05 mm (10.75")
 * - total_outer_height_mm = 76.2 mm (3" = 2.5" + 0.5" bottom extension)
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
 * BOUNDING BOX:
 *   Outer ring at front face (Y = outer_depth_mm)
 *   X: ~1.59 to ~227.01 mm
 *   Z: ~14.27 to ~61.93 mm (above bottom extension)
 *
 * ALIGNMENT:
 *   X: Centered in side walls
 *   Y: Flush with front face, extends inward by trough_depth
 *   Z: Centered in vertical walls (above bottom extension)
 *
 * CONNECTS TO:
 *   - outer_shell: Subtracted from front face opening
 *   - Interfaces with door's matching tongue/ridge
 */
module light_trap_trough() {
    $fn = render_resolution;

    // Calculate center offsets for trough placement
    side_center_offset_mm = (wall_side_mm - trough_width_mm) / 2;
    vert_center_offset_mm = (wall_vert_mm - trough_width_mm) / 2;

    // Corner radius for both inner and outer corners
    corner_radius_mm = trough_width_mm / 2;

    // Outer boundary dimensions (in 2D: x = width, y = height)
    trough_outer_width_mm = outer_width_mm - 2 * side_center_offset_mm;
    trough_outer_height_mm = outer_height_mm - 2 * vert_center_offset_mm;

    // Inner boundary dimensions
    trough_inner_width_mm = trough_outer_width_mm - 2 * trough_width_mm;
    trough_inner_height_mm = trough_outer_height_mm - 2 * trough_width_mm;

    extrusion_extra_mm = 1;  // Small extra for clean boolean subtraction

    // Create trough as a 2D rounded ring extruded into depth
    // Position at the front face, raised by bottom_extension
    translate([side_center_offset_mm, outer_depth_mm, vert_center_offset_mm + bottom_extension_mm])
        rotate([90, 0, 0])
            linear_extrude(height = trough_depth_mm + extrusion_extra_mm)
                difference() {
                    // Outer rounded rectangle
                    offset(r = corner_radius_mm)
                        offset(delta = -corner_radius_mm)
                            square([trough_outer_width_mm, trough_outer_height_mm]);

                    // Inner rounded rectangle (subtracted)
                    translate([trough_width_mm, trough_width_mm])
                        offset(r = corner_radius_mm)
                            offset(delta = -corner_radius_mm)
                                square([trough_inner_width_mm, trough_inner_height_mm]);
                }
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
 * Body Spring Hole - Left Upper
 * Inside of body knuckle 0 (right edge, toward door knuckle 1)
 * At hinge center height
 */
module body_spring_hole_left_upper() {
    $fn = render_resolution;
    hinge_z_mm = hinge_knuckle_radius_mm;
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;
    boolean_extra_mm = csg_epsilon_mm;

    left_hole_x_mm = knuckle_length_mm - spring_clearance_mm / 2;
    translate([left_hole_x_mm, outer_depth_mm + boolean_extra_mm, hinge_z_mm])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);
}

/**
 * Body Spring Hole - Right Upper
 * Inside of body knuckle 4 (left edge, toward door knuckle 3)
 * At hinge center height
 */
module body_spring_hole_right_upper() {
    $fn = render_resolution;
    hinge_z_mm = hinge_knuckle_radius_mm;
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;
    boolean_extra_mm = csg_epsilon_mm;

    right_hole_x_mm = 4 * (knuckle_length_mm + hinge_gap_mm) + spring_clearance_mm / 2;
    translate([right_hole_x_mm, outer_depth_mm + boolean_extra_mm, hinge_z_mm])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);
}

/**
 * Body Spring Hole - Left Lower
 * Under hinge pin, aligned with door left spring hole
 */
module body_spring_hole_left_lower() {
    $fn = render_resolution;
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;
    boolean_extra_mm = csg_epsilon_mm;
    under_pin_z_mm = hinge_knuckle_radius_mm - hinge_pin_diameter_mm;

    door_left_x_mm = 1 * (knuckle_length_mm + hinge_gap_mm) + spring_clearance_mm / 2;
    translate([door_left_x_mm, outer_depth_mm + boolean_extra_mm, under_pin_z_mm])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);
}

/**
 * Body Spring Hole - Right Lower
 * Under hinge pin, aligned with door right spring hole
 */
module body_spring_hole_right_lower() {
    $fn = render_resolution;
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;
    boolean_extra_mm = csg_epsilon_mm;
    under_pin_z_mm = hinge_knuckle_radius_mm - hinge_pin_diameter_mm;

    door_right_x_mm = 4 * (knuckle_length_mm + hinge_gap_mm) - spring_clearance_mm / 2;
    translate([door_right_x_mm, outer_depth_mm + boolean_extra_mm, under_pin_z_mm])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);
}

/**
 * Body Spring Holes - All holes for torsion spring legs
 *
 * POSITION:
 *   At front face and hinge area
 *
 * BOUNDING BOX:
 *   Multiple cylindrical voids extending into body
 *
 * ALIGNMENT:
 *   Y: From front face extending into body (-Y direction)
 *   Z: At hinge center height (upper) and below pin (lower)
 *
 * CONNECTS TO:
 *   - body_hinge: Located at inner edges of end knuckles
 *   - Matches with door spring holes for spring leg insertion
 */
module body_spring_holes() {
    body_spring_hole_left_upper();
    body_spring_hole_right_upper();
    body_spring_hole_left_lower();
    body_spring_hole_right_lower();
}

/**
 * Paper Safe Body - Complete body assembly without door
 *
 * POSITION:
 *   Origin: [0, 0, 0] (front-left-bottom corner at ground level)
 *
 * BOUNDING BOX:
 *   Min: [0, 0, 0]
 *   Max: [228.6, 285.75, 76.2]
 *   Size: [228.6, 285.75, 76.2] mm
 *
 * ALIGNMENT:
 *   Front face (opening) at Y = 273.05 mm
 *   Hinge extends to Y = 285.75 mm
 *
 * CONNECTS TO:
 *   - Door: Via interleaved hinge knuckles
 *   - Hinge pin: Through body and door knuckles
 *   - Springs: Via spring holes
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
        }
        body_spring_holes();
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
 */
module assembly() {
    paper_safe();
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

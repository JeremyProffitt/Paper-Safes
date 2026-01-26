/**
 * Door for Paper Safe
 *
 * Coordinate System:
 *   X = Width  (positive = right)
 *   Y = Depth  (positive = back/away from viewer)
 *   Z = Height (positive = up)
 *
 * Origin: Front-left corner at ground level (Z=0)
 *
 * This door is designed to fit the paper_safe.scad body.
 * The door swings open at the front of the safe, hinged at the bottom.
 */

/**
 * ===========================================
 * COMPONENT INDEX
 * ===========================================
 *
 * | Component        | Origin [X,Y,Z]              | Size [W,D,H]                          | Attaches To           |
 * |------------------|-----------------------------|---------------------------------------|-----------------------|
 * | door_panel       | [0, outer_length, 0]        | [outer_width, door_thickness, height] | door_ridge, door_hinge|
 * | door_ridge       | [ridge_x, ridge_y, ridge_z] | [ridge_total_width, depth, height]    | door_panel back face  |
 * | door_hinge       | [0, hinge_y, 0]             | [outer_width, radius, diameter]       | door_panel bottom     |
 * | door_spring_holes| (subtracted from door)      | cylindrical holes                     | door body             |
 *
 */

// ===========================================
// DIMENSIONS (all values in millimeters)
// ===========================================

// --- Unit Conversion ---
door_inch_to_mm = 25.4;

// --- Global / Shared Dimensions (from paper_safe.scad) ---
door_outer_width_mm = 9 * door_inch_to_mm;           // 228.6mm - Total width of safe exterior
door_outer_length_mm = 10.75 * door_inch_to_mm;      // 273.05mm - Total depth of safe exterior
door_outer_height_mm = 2.5 * door_inch_to_mm;        // 63.5mm - Total height of safe exterior

door_inner_width_mm = 8.5 * door_inch_to_mm;         // 215.9mm - Interior width
door_inner_length_mm = 10.5 * door_inch_to_mm;       // 266.7mm - Interior depth
door_inner_height_mm = 2 * door_inch_to_mm;          // 50.8mm - Interior height

door_bottom_extension_mm = 0.5 * door_inch_to_mm;    // 12.7mm - How far door extends below main body

// --- Wall Thicknesses (derived from paper_safe.scad) ---
door_wall_side_mm = (door_outer_width_mm - door_inner_width_mm) / 2;  // Side wall thickness
door_wall_back_mm = door_outer_length_mm - door_inner_length_mm;       // Back wall thickness
door_wall_vert_mm = (door_outer_height_mm - door_inner_height_mm) / 2; // Vertical wall thickness

// --- Trough Dimensions (from paper_safe.scad) ---
door_trough_depth_mm = 0.125 * door_inch_to_mm;      // 3.175mm - Depth of sealing trough
door_trough_width_mm = 0.125 * door_inch_to_mm;      // 3.175mm - Width of sealing trough

// --- Hinge Dimensions ---
door_hinge_pin_diameter_mm = 0.125 * door_inch_to_mm;  // 3.175mm - Hinge pin diameter
door_hinge_gap_mm = 0.05 * door_inch_to_mm;            // 1.27mm - Gap between knuckles
door_hinge_num_knuckles = 5;                           // Number of hinge knuckles total

// --- Trough Center Position (from paper_safe.scad) ---
door_side_center_mm = (door_wall_side_mm - door_trough_width_mm) / 2;
door_vert_center_mm = (door_wall_vert_mm - door_trough_width_mm) / 2;

// --- Resolution ---
$fn = 50;

// --- door_panel dimensions ---
door_panel_thickness_mm = 0.25 * door_inch_to_mm;    // 6.35mm - Thickness of door panel
door_panel_fillet_mm = 0.125 * door_inch_to_mm;      // 3.175mm - Corner rounding radius
door_panel_width_mm = door_outer_width_mm;           // Same as safe outer width
door_panel_total_height_mm = door_bottom_extension_mm + door_outer_height_mm;  // Full height including extension

// --- door_ridge dimensions ---
door_ridge_width_mm = 0.1 * door_inch_to_mm;         // 2.54mm - Width of sealing ridge
door_ridge_depth_mm = 0.1 * door_inch_to_mm;         // 2.54mm - Depth of ridge into trough
door_ridge_offset_mm = (door_trough_width_mm - door_ridge_width_mm) / 2;  // Center ridge in trough

// --- door_spring dimensions ---
door_spring_hole_diameter_mm = 0.1 * door_inch_to_mm;  // 2.54mm - Torsion spring hole diameter
door_spring_hole_length_mm = 1.5 * door_inch_to_mm;    // 38.1mm - Spring hole depth (unused, using 2 inch)
door_spring_clearance_mm = 0.1 * door_inch_to_mm;      // 2.54mm - Space for spring inside hinges
door_spring_hole_depth_mm = 2 * door_inch_to_mm;       // 50.8mm - Actual hole depth

// --- Hinge Derived Dimensions ---
door_hinge_knuckle_outer_diameter_mm = door_hinge_pin_diameter_mm * 4;  // 12.7mm - Knuckle outer diameter
door_hinge_knuckle_radius_mm = door_hinge_knuckle_outer_diameter_mm / 2; // 6.35mm - Knuckle radius
door_hinge_pin_clearance_mm = 0.02 * door_inch_to_mm;  // 0.508mm - Clearance for pin hole

// ===========================================
// CONNECTION INTERFACES
// ===========================================

/**
 * Returns the position where the door panel meets the safe body.
 * This is the back face of the door panel at the top of the opening.
 */
function door_panel_back_face() = [
    0,
    door_outer_length_mm,
    0
];

/**
 * Returns the hinge axis position (center of rotation).
 * The hinge rotates around this line parallel to X axis.
 */
function door_hinge_axis() = [
    0,
    door_outer_length_mm - door_hinge_knuckle_radius_mm,
    door_hinge_knuckle_radius_mm
];

/**
 * Returns the position for the left spring hole.
 */
function door_spring_hole_left_pos() = [
    (door_outer_width_mm - (door_hinge_num_knuckles - 1) * door_hinge_gap_mm) / door_hinge_num_knuckles + door_hinge_gap_mm + door_spring_clearance_mm / 2,
    door_outer_length_mm + door_panel_thickness_mm / 2,
    0
];

/**
 * Returns the position for the right spring hole.
 */
function door_spring_hole_right_pos() = [
    4 * ((door_outer_width_mm - (door_hinge_num_knuckles - 1) * door_hinge_gap_mm) / door_hinge_num_knuckles + door_hinge_gap_mm) - door_spring_clearance_mm / 2,
    door_outer_length_mm + door_panel_thickness_mm / 2,
    0
];

// ===========================================
// MODULES
// ===========================================

/**
 * Door Panel - Main door surface
 *
 * POSITION:
 *   Origin: [0, outer_length, 0] (front-left-bottom corner)
 *
 * BOUNDING BOX:
 *   Min: [0, outer_length, 0]
 *   Max: [outer_width, outer_length + thickness, total_height]
 *   Size: [228.6, 6.35, 76.2] mm
 *
 * ALIGNMENT:
 *   X: Spans full width of safe opening
 *   Y: Back face flush with front of safe body, extends forward by thickness
 *   Z: From ground level (Z=0) to top of opening
 *
 * CONNECTS TO:
 *   - Safe body: back face seals against front opening
 *   - door_ridge: ridge protrudes from back face into trough
 *   - door_hinge: hinge attaches at bottom back edge
 */
module door_panel() {
    translate([0, door_outer_length_mm, 0])
        hull() {
            // Back edge - sharp (against the safe body)
            translate([0, 0, 0])
                cube([door_panel_width_mm, 0.01, door_panel_total_height_mm]);

            // Front corners - rounded with fillet
            translate([door_panel_fillet_mm, door_panel_thickness_mm - door_panel_fillet_mm, door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_width_mm - door_panel_fillet_mm, door_panel_thickness_mm - door_panel_fillet_mm, door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_fillet_mm, door_panel_thickness_mm - door_panel_fillet_mm, door_panel_total_height_mm - door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_width_mm - door_panel_fillet_mm, door_panel_thickness_mm - door_panel_fillet_mm, door_panel_total_height_mm - door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
        }
}

/**
 * Door Ridge - Sealing ridge that fits into body trough
 *
 * POSITION:
 *   Origin: Positioned to center ridge within trough groove
 *
 * BOUNDING BOX:
 *   Left ridge:  [ridge_x, ridge_y, ridge_z] to [ridge_x + width, ridge_y + depth, ridge_z + height]
 *   Right ridge: mirrored on right side
 *   Top ridge:   spans between left and right at top
 *
 * ALIGNMENT:
 *   X: Left and right ridges positioned to center in side troughs
 *   Y: Back face of ridge at outer_length - ridge_depth
 *   Z: Bottom at vert_center + ridge_offset + bottom_extension
 *
 * CONNECTS TO:
 *   - door_panel: protrudes from back face
 *   - Safe body trough: fits into 3-sided trough for sealing
 */
module door_ridge() {
    // Position ridge to align with center of trough
    ridge_x = door_side_center_mm + door_ridge_offset_mm;
    ridge_z = door_vert_center_mm + door_ridge_offset_mm + door_bottom_extension_mm;
    ridge_y = door_outer_length_mm - door_ridge_depth_mm;

    // Ridge dimensions
    ridge_height = door_outer_height_mm - 2 * (door_vert_center_mm + door_ridge_offset_mm);
    ridge_total_width = door_outer_width_mm - 2 * ridge_x;

    // Left vertical wall
    translate([ridge_x, ridge_y, ridge_z])
        cube([door_ridge_width_mm, door_ridge_depth_mm, ridge_height]);

    // Right vertical wall
    translate([door_outer_width_mm - ridge_x - door_ridge_width_mm, ridge_y, ridge_z])
        cube([door_ridge_width_mm, door_ridge_depth_mm, ridge_height]);

    // Top horizontal wall
    translate([ridge_x, ridge_y, ridge_z + ridge_height - door_ridge_width_mm])
        cube([ridge_total_width, door_ridge_depth_mm, door_ridge_width_mm]);
}

/**
 * Hinge Knuckle - Single barrel segment for hinge
 *
 * POSITION:
 *   Origin: Center of cylinder at [0, 0, 0], extends in +Z
 *
 * BOUNDING BOX:
 *   Size: diameter = 4x pin diameter, height = length parameter
 *
 * ALIGNMENT:
 *   Centered on origin, rotated into position by parent module
 *
 * CONNECTS TO:
 *   - door_hinge: assembled into alternating knuckle pattern
 */
module door_hinge_knuckle(length) {
    cylinder(d = door_hinge_knuckle_outer_diameter_mm, h = length);
}

/**
 * Hinge Pin Hole - Cylindrical hole for hinge pin
 *
 * POSITION:
 *   Origin: Center of cylinder at [0, 0, 0], extends in +Z
 *
 * BOUNDING BOX:
 *   Size: diameter = pin + clearance, height = length + 1 for clean cut
 *
 * ALIGNMENT:
 *   Aligned with hinge axis for pin insertion
 *
 * CONNECTS TO:
 *   - door_hinge: subtracted to create pin passage
 */
module door_hinge_pin_hole(length) {
    cylinder(d = door_hinge_pin_diameter_mm + door_hinge_pin_clearance_mm, h = length + 1);
}

/**
 * Door Hinge - Barrel hinge knuckles attached to door bottom
 *
 * POSITION:
 *   Origin: [0, hinge_y, 0] where hinge_y = outer_length - knuckle_radius
 *
 * BOUNDING BOX:
 *   Min: [0, outer_length - knuckle_diameter, 0]
 *   Max: [outer_width, outer_length, knuckle_diameter]
 *   Size: [228.6, 12.7, 12.7] mm
 *
 * ALIGNMENT:
 *   X: Spans full width of door
 *   Y: Extends backward from door panel back face
 *   Z: Bottom surface at Z=0 (ground level)
 *
 * CONNECTS TO:
 *   - door_panel: attached at bottom back edge
 *   - Safe body hinge: interleaves with body knuckles
 *   - Hinge pin: pin passes through all knuckles
 */
module door_hinge() {
    knuckle_total_mm = door_outer_width_mm;
    knuckle_length_mm = (knuckle_total_mm - (door_hinge_num_knuckles - 1) * door_hinge_gap_mm) / door_hinge_num_knuckles;

    // Position at bottom (Z=0), hinge center at radius height
    hinge_z = door_hinge_knuckle_radius_mm;  // Center height so bottom touches Z=0
    hinge_y = door_outer_length_mm - door_hinge_knuckle_radius_mm;  // Hinge is behind door

    difference() {
        union() {
            for (i = [1 : 2 : door_hinge_num_knuckles - 1]) {  // Odd knuckles for door (indices 1, 3)
                // Adjust for spring clearance on end knuckles
                clearance_left = (i == 1) ? door_spring_clearance_mm : 0;
                clearance_right = (i == door_hinge_num_knuckles - 2) ? door_spring_clearance_mm : 0;
                adjusted_length = knuckle_length_mm - clearance_left - clearance_right;
                knuckle_x = i * (knuckle_length_mm + door_hinge_gap_mm) + clearance_left;

                // Fill space from door back face to hinge barrel
                translate([knuckle_x, hinge_y, 0])
                    cube([adjusted_length, door_hinge_knuckle_radius_mm, door_hinge_knuckle_radius_mm * 2]);

                // Hinge knuckle barrel
                translate([0, hinge_y, hinge_z])
                    rotate([0, 90, 0])
                        translate([0, 0, knuckle_x])
                            door_hinge_knuckle(adjusted_length);
            }
        }
        // Hinge pin hole through everything
        translate([-1, hinge_y, hinge_z])
            rotate([0, 90, 0])
                cylinder(d = door_hinge_pin_diameter_mm + door_hinge_pin_clearance_mm, h = door_outer_width_mm + 2);
    }
}

/**
 * Door Spring Holes - Holes for torsion spring legs
 *
 * POSITION:
 *   Left hole:  at inside edge of door knuckle 1
 *   Right hole: at inside edge of door knuckle 3
 *
 * BOUNDING BOX:
 *   Cylindrical holes: diameter = spring_hole_diameter, depth = 2 inches
 *   Plus slots connecting to back wall
 *
 * ALIGNMENT:
 *   X: Positioned at spring clearance zones between door and body knuckles
 *   Y: Centered in door thickness, with slot to back wall
 *   Z: Vertical holes going upward from bottom
 *
 * CONNECTS TO:
 *   - door body: subtracted to create spring mounting points
 *   - Torsion spring: spring legs insert into these holes
 */
module door_spring_holes() {
    knuckle_length_mm = (door_outer_width_mm - (door_hinge_num_knuckles - 1) * door_hinge_gap_mm) / door_hinge_num_knuckles;

    // Height of top of hinge pin hole
    pin_hole_top = door_hinge_knuckle_radius_mm + (door_hinge_pin_diameter_mm + door_hinge_pin_clearance_mm) / 2;

    // Left spring hole - inside of door knuckle 1 (left edge, toward body knuckle 0)
    left_hole_x = 1 * (knuckle_length_mm + door_hinge_gap_mm) + door_spring_clearance_mm / 2;

    // Vertical hole going up
    translate([left_hole_x, door_outer_length_mm + door_panel_thickness_mm / 2, -0.01])
        cylinder(d = door_spring_hole_diameter_mm, h = door_spring_hole_depth_mm);

    // Slot from hole to back wall, up to top of hinge pin hole
    translate([left_hole_x - door_spring_hole_diameter_mm / 2, door_outer_length_mm - 0.01, -0.01])
        cube([door_spring_hole_diameter_mm, door_panel_thickness_mm / 2 + 0.02, pin_hole_top + 0.01]);

    // Right spring hole - inside of door knuckle 3 (right edge, toward body knuckle 4)
    right_hole_x = 4 * (knuckle_length_mm + door_hinge_gap_mm) - door_spring_clearance_mm / 2;

    // Vertical hole going up
    translate([right_hole_x, door_outer_length_mm + door_panel_thickness_mm / 2, -0.01])
        cylinder(d = door_spring_hole_diameter_mm, h = door_spring_hole_depth_mm);

    // Slot from hole to back wall, up to top of hinge pin hole
    translate([right_hole_x - door_spring_hole_diameter_mm / 2, door_outer_length_mm - 0.01, -0.01])
        cube([door_spring_hole_diameter_mm, door_panel_thickness_mm / 2 + 0.02, pin_hole_top + 0.01]);
}

/**
 * Complete Door - Full door assembly with all components
 *
 * POSITION:
 *   Origin: [0, outer_length, 0] (front-left-bottom at safe front face)
 *
 * BOUNDING BOX:
 *   Min: [0, outer_length - knuckle_radius, 0]
 *   Max: [outer_width, outer_length + thickness, total_height]
 *
 * ALIGNMENT:
 *   X: Spans full width of safe
 *   Y: Back face at safe front, extends forward and backward for hinge
 *   Z: From ground (Z=0) to top of opening
 *
 * CONNECTS TO:
 *   - Safe body: seals against front opening, hinge interleaves with body knuckles
 */
module door() {
    difference() {
        union() {
            door_panel();
            door_ridge();
            door_hinge();
        }
        door_spring_holes();
    }
}

// ===========================================
// DEBUG / VISUALIZATION
// ===========================================

/**
 * Debug Axes - Render coordinate axes at origin
 * Red = Z (up), Green = X (right), Blue = Y (back)
 */
module debug_axes(length = 50) {
    color("red")   translate([0, 0, 0]) cylinder(h = length, r = 1, $fn = 16);  // Z axis
    color("green") rotate([0, 90, 0]) cylinder(h = length, r = 1, $fn = 16);    // X axis
    color("blue")  rotate([-90, 0, 0]) cylinder(h = length, r = 1, $fn = 16);   // Y axis
}

/**
 * Debug Bounds - Show bounding box for visualization
 * Displays a transparent yellow box between min and max points
 */
module debug_bounds(min_pt, max_pt) {
    size = [max_pt[0] - min_pt[0], max_pt[1] - min_pt[1], max_pt[2] - min_pt[2]];
    color("yellow", 0.2)
        translate(min_pt)
            cube(size);
}

/**
 * Assembly Colored - Color-coded view for visual debugging
 * Each component shown in a different color for identification
 */
module assembly_colored() {
    difference() {
        union() {
            color("SteelBlue")    door_panel();
            color("DarkOrange")   door_ridge();
            color("ForestGreen")  door_hinge();
        }
        color("Red") door_spring_holes();
    }
}

/**
 * Assembly Exploded - Exploded view separating components along Z axis
 * Useful for understanding how components fit together
 */
module assembly_exploded(separation = 30) {
    translate([0, 0, 0])              door_panel();
    translate([0, -separation, 0])    door_ridge();
    translate([0, 0, -separation])    door_hinge();
}

/**
 * Main Assembly - Combines all components in final positions
 *
 * Use assembly_colored() or assembly_exploded() for debugging.
 */
module assembly() {
    door();
}

// ===========================================
// DEFAULT RENDER
// ===========================================

assembly();

// ===========================================
// PRINTING ORIENTATION (uncomment to use)
// ===========================================

// Position door flat for printing (front face down)
// rotate([-90, 0, 0])
//     translate([0, -door_outer_length_mm - door_panel_thickness_mm, 0])
//         door();

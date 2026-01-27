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

include <common.scad>

/**
 * ===========================================
 * COMPONENT INDEX
 * ===========================================
 *
 * | Component        | Origin [X,Y,Z]              | Size [W,D,H]                          | Attaches To           |
 * |------------------|-----------------------------|---------------------------------------|-----------------------|
 * | door_panel       | [0, outer_depth, 0]         | [228.6, 6.35, 79.2]                   | door_front, door_hinge|
 * | door_front       | [0, outer_depth+6.35, 0]    | [228.6, 5, 79.2]                      | door_panel front face |
 * | door_ridge       | [ridge_x, ridge_y, ridge_z] | [U-shape, 2.54 deep]                  | door_panel back face  |
 * | door_hinge       | [0, hinge_y, 0]             | [228.6, ~12.7, ~12.7]                 | door_panel bottom     |
 * | door_grip_grooves| (subtracted)                | [1 deep, 2 wide, half height]         | left/right edges      |
 * | door_spring_holes| (subtracted from door)      | cylindrical holes                     | door body             |
 *
 */

// ===========================================
// RESOLUTION (from common.scad)
// ===========================================
$fn = render_resolution;

// ===========================================
// LOCAL DERIVED DIMENSIONS
// ===========================================
door_panel_width_mm = outer_width_mm;           // Same as safe outer width
door_panel_total_height_mm = total_height_mm;   // Full height including extensions (79.2mm)

// ===========================================
// CONNECTION INTERFACES
// ===========================================

/**
 * Returns the position where the door panel meets the safe body.
 * This is the back face of the door panel at the top of the opening.
 */
function door_panel_back_face() = [
    0,
    outer_depth_mm,
    0
];

/**
 * Returns the hinge axis position (center of rotation).
 * The hinge rotates around this line parallel to X axis.
 */
function door_hinge_axis() = [
    0,
    outer_depth_mm - hinge_knuckle_radius_mm,
    hinge_knuckle_radius_mm
];

/**
 * Returns the position for the left spring hole.
 */
function door_spring_hole_left_pos() = [
    (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles + hinge_gap_mm + spring_clearance_mm / 2,
    outer_depth_mm + door_panel_thickness_mm / 2,
    0
];

/**
 * Returns the position for the right spring hole.
 */
function door_spring_hole_right_pos() = [
    4 * ((outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles + hinge_gap_mm) - spring_clearance_mm / 2,
    outer_depth_mm + door_panel_thickness_mm / 2,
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
    translate([0, outer_depth_mm, 0])
        hull() {
            // Back edge - sharp (against the safe body)
            translate([0, 0, 0])
                cube([door_panel_width_mm, hull_slice_thickness_mm, door_panel_total_height_mm]);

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
 * Door Front Extension - Additional thickness in front of door panel
 *
 * POSITION:
 *   Origin: [0, outer_depth_mm + door_panel_thickness_mm, 0]
 *
 * BOUNDING BOX:
 *   Min: [0, outer_depth_mm + door_panel_thickness_mm, 0]
 *   Max: [outer_width_mm, outer_depth_mm + door_panel_thickness_mm + door_front_extension_mm, total_height_mm]
 *   Size: [228.6, 5, 79.2] mm
 *
 * GEOMETRY:
 *   - Extends 5mm in front of the door panel front face
 *   - Rounded front corners matching door panel fillet
 *
 * CONNECTS TO:
 *   - door_panel: flush with front face
 */
module door_front() {
    translate([0, outer_depth_mm + door_panel_thickness_mm, 0])
        hull() {
            // Back edge (meets door panel front) - sharp to match
            translate([0, 0, 0])
                cube([door_panel_width_mm, hull_slice_thickness_mm, door_panel_total_height_mm]);

            // Front corners - rounded with fillet
            translate([door_panel_fillet_mm, door_front_extension_mm - door_panel_fillet_mm, door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_width_mm - door_panel_fillet_mm, door_front_extension_mm - door_panel_fillet_mm, door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_fillet_mm, door_front_extension_mm - door_panel_fillet_mm, door_panel_total_height_mm - door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_width_mm - door_panel_fillet_mm, door_front_extension_mm - door_panel_fillet_mm, door_panel_total_height_mm - door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
        }
}

/**
 * Door Grip Grooves - Finger grooves on left and right edges
 *
 * POSITION:
 *   Left groove: X = 0 to door_groove_depth_mm
 *   Right groove: X = outer_width_mm - door_groove_depth_mm to outer_width_mm
 *
 * GEOMETRY:
 *   - 1mm deep into door from each side edge
 *   - 2mm wide
 *   - Extends from top down to halfway
 *   - Rounded on all edges (semicircular cross-section)
 *
 * CONNECTS TO:
 *   - door_panel and door_front: subtracted to create grip areas
 */
module door_grip_grooves() {
    groove_start_z = door_panel_total_height_mm;  // Start at top
    groove_end_z = door_panel_total_height_mm * door_groove_height_ratio;  // End halfway down
    groove_length = groove_start_z - groove_end_z;
    groove_radius = door_groove_width_mm / 2;  // 1mm radius for 2mm wide groove

    // Total door depth including front extension
    total_door_depth = door_panel_thickness_mm + door_front_extension_mm;
    door_center_y = outer_depth_mm + total_door_depth / 2;

    // Left groove - semicircular cross-section, rounded at bottom
    translate([0, door_center_y, groove_end_z])
        hull() {
            // Bottom rounded end (sphere for fully rounded terminus)
            translate([door_groove_depth_mm / 2, 0, groove_radius])
                rotate([90, 0, 0])
                    cylinder(r = groove_radius, h = total_door_depth + 2 * csg_epsilon_mm, center = true);
            // Top (extends past top of door for clean cut)
            translate([door_groove_depth_mm / 2, 0, groove_length + groove_radius + csg_epsilon_mm])
                rotate([90, 0, 0])
                    cylinder(r = groove_radius, h = total_door_depth + 2 * csg_epsilon_mm, center = true);
        }

    // Right groove - semicircular cross-section, rounded at bottom
    translate([outer_width_mm, door_center_y, groove_end_z])
        hull() {
            // Bottom rounded end
            translate([-door_groove_depth_mm / 2, 0, groove_radius])
                rotate([90, 0, 0])
                    cylinder(r = groove_radius, h = total_door_depth + 2 * csg_epsilon_mm, center = true);
            // Top (extends past top of door for clean cut)
            translate([-door_groove_depth_mm / 2, 0, groove_length + groove_radius + csg_epsilon_mm])
                rotate([90, 0, 0])
                    cylinder(r = groove_radius, h = total_door_depth + 2 * csg_epsilon_mm, center = true);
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
 *   Y: Protrudes from back of door panel
 *   Z: Bottom at vert_center + ridge_offset + bottom_extension
 *
 * CONNECTS TO:
 *   - door_panel: protrudes from back face
 *   - Safe body trough: fits into 3-sided trough for sealing
 */
module door_ridge() {
    // Position ridge to align with center of trough
    ridge_x = trough_side_center_mm + door_ridge_offset_mm;
    ridge_z = trough_vert_center_mm + door_ridge_offset_mm + bottom_extension_mm;
    // Ridge protrudes from back of door panel
    ridge_y = outer_depth_mm - door_ridge_depth_mm;

    // Ridge dimensions
    ridge_height = outer_height_mm - 2 * (trough_vert_center_mm + door_ridge_offset_mm);
    ridge_total_width = outer_width_mm - 2 * ridge_x;

    // Left vertical wall
    translate([ridge_x, ridge_y, ridge_z])
        cube([door_ridge_width_mm, door_ridge_depth_mm, ridge_height]);

    // Right vertical wall
    translate([outer_width_mm - ridge_x - door_ridge_width_mm, ridge_y, ridge_z])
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
    cylinder(d = hinge_knuckle_outer_diameter_mm, h = length);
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
    cylinder(d = hinge_pin_diameter_mm + hinge_pin_clearance_mm, h = length + 1);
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
    knuckle_total_mm = outer_width_mm;
    knuckle_length_mm = (knuckle_total_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;

    // Position at bottom (Z=0), hinge center at radius height
    hinge_z = hinge_knuckle_radius_mm;  // Center height so bottom touches Z=0
    hinge_y = outer_depth_mm - hinge_knuckle_radius_mm;  // Hinge is behind door

    difference() {
        union() {
            for (i = [1 : 2 : hinge_num_knuckles - 1]) {  // Odd knuckles for door (indices 1, 3)
                // Adjust for spring clearance on end knuckles
                clearance_left = (i == 1) ? spring_clearance_mm : 0;
                clearance_right = (i == hinge_num_knuckles - 2) ? spring_clearance_mm : 0;
                adjusted_length = knuckle_length_mm - clearance_left - clearance_right;
                knuckle_x = i * (knuckle_length_mm + hinge_gap_mm) + clearance_left;

                // Fill space from door back face to hinge barrel
                translate([knuckle_x, hinge_y, 0])
                    cube([adjusted_length, hinge_knuckle_radius_mm, hinge_knuckle_radius_mm * 2]);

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
                cylinder(d = hinge_pin_diameter_mm + hinge_pin_clearance_mm, h = outer_width_mm + 2);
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
    knuckle_length_mm = (outer_width_mm - (hinge_num_knuckles - 1) * hinge_gap_mm) / hinge_num_knuckles;

    // Height of top of hinge pin hole
    pin_hole_top = hinge_knuckle_radius_mm + (hinge_pin_diameter_mm + hinge_pin_clearance_mm) / 2;

    // Left spring hole - inside of door knuckle 1 (left edge, toward body knuckle 0)
    left_hole_x = 1 * (knuckle_length_mm + hinge_gap_mm) + spring_clearance_mm / 2;

    // Vertical hole going up
    translate([left_hole_x, outer_depth_mm + door_panel_thickness_mm / 2, -csg_epsilon_mm])
        cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);

    // Slot from hole to back wall, up to top of hinge pin hole
    translate([left_hole_x - spring_hole_diameter_mm / 2, outer_depth_mm - csg_epsilon_mm, -csg_epsilon_mm])
        cube([spring_hole_diameter_mm, door_panel_thickness_mm / 2 + 2 * csg_epsilon_mm, pin_hole_top + csg_epsilon_mm]);

    // Right spring hole - inside of door knuckle 3 (right edge, toward body knuckle 4)
    right_hole_x = 4 * (knuckle_length_mm + hinge_gap_mm) - spring_clearance_mm / 2;

    // Vertical hole going up
    translate([right_hole_x, outer_depth_mm + door_panel_thickness_mm / 2, -csg_epsilon_mm])
        cylinder(d = spring_hole_diameter_mm, h = spring_hole_depth_mm);

    // Slot from hole to back wall, up to top of hinge pin hole
    translate([right_hole_x - spring_hole_diameter_mm / 2, outer_depth_mm - csg_epsilon_mm, -csg_epsilon_mm])
        cube([spring_hole_diameter_mm, door_panel_thickness_mm / 2 + 2 * csg_epsilon_mm, pin_hole_top + csg_epsilon_mm]);
}

/**
 * Complete Door - Full door assembly with all components
 *
 * POSITION:
 *   Origin: [0, outer_depth, 0] (front-left-bottom at safe front face)
 *
 * BOUNDING BOX:
 *   Min: [0, outer_depth - knuckle_radius, 0]
 *   Max: [outer_width, outer_depth + thickness + front_extension, total_height]
 *
 * ALIGNMENT:
 *   X: Spans full width of safe
 *   Y: Front extends 5mm beyond door panel, hinge extends backward from panel back
 *   Z: From ground (Z=0) to top of opening
 *
 * CONNECTS TO:
 *   - Safe body: seals against front opening, hinge interleaves with body knuckles
 */
module door() {
    difference() {
        union() {
            door_panel();
            //door_front();
            door_ridge();
            door_hinge();
        }
        door_spring_holes();
        door_grip_grooves();
    }
}

// ===========================================
// DEBUG / VISUALIZATION
// ===========================================

/**
 * Debug Axes - Render coordinate axes at origin
 * Red = Z (up), Green = X (right), Blue = Y (back)
 */
module debug_axes(length = debug_axes_length_mm) {
    color("red")   translate([0, 0, 0]) cylinder(h = length, r = debug_axes_radius_mm, $fn = debug_axes_resolution);  // Z axis
    color("green") rotate([0, 90, 0]) cylinder(h = length, r = debug_axes_radius_mm, $fn = debug_axes_resolution);    // X axis
    color("blue")  rotate([-90, 0, 0]) cylinder(h = length, r = debug_axes_radius_mm, $fn = debug_axes_resolution);   // Y axis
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
            color("SlateGray")    door_front();
            color("DarkOrange")   door_ridge();
            color("ForestGreen")  door_hinge();
        }
        color("Red") door_spring_holes();
        color("Yellow") door_grip_grooves();
    }
}

/**
 * Assembly Exploded - Exploded view separating components along Z axis
 * Useful for understanding how components fit together
 */
module assembly_exploded(separation = exploded_separation_mm) {
    translate([0, 0, 0])              door_panel();
    translate([0, separation/2, 0])   door_front();
    translate([0, -separation, 0])    door_ridge();
    translate([0, 0, -separation])    door_hinge();
}

/**
 * Main Assembly - Door centered in X/Y, base at Z=0
 *
 * Positions the door so that:
 *   X: Centered (left edge at -width/2, right edge at +width/2)
 *   Y: Centered (back face at -depth/2, front at +depth/2)
 *   Z: Base at 0 (bottom at Z=0, top at Z=height)
 *
 * Use assembly_colored() or assembly_exploded() for debugging.
 */
module assembly() {
    // Calculate door bounding box
    // X: 0 to outer_width_mm
    // Y: outer_depth_mm - hinge_knuckle_radius_mm to outer_depth_mm + door_panel_thickness_mm + door_front_extension_mm
    // Z: 0 to door_panel_total_height_mm

    door_min_y = outer_depth_mm - hinge_knuckle_radius_mm;
    door_max_y = outer_depth_mm + door_panel_thickness_mm + door_front_extension_mm;
    door_depth = door_max_y - door_min_y;

    // Center offsets (X and Y centered, Z base at 0)
    center_x = outer_width_mm / 2;
    center_y = door_min_y + door_depth / 2;

    translate([-center_x, -center_y, 0])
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
//     translate([0, -outer_depth_mm - door_panel_thickness_mm, 0])
//         door();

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
 * | door_panel       | [0, outer_depth, 0]         | [228.6, 11.35, 78.2]                  | door_light_seal, door_hinge|
 * | door_light_seal  | [2.1, outer_depth-1, 2.1]   | [ring, 2.8 wide, 1 deep]              | door_panel back face  |
 * | door_hinge       | [0, hinge_y, 0]             | [228.6, ~12.7, ~12.7]                 | door_panel bottom     |
 * | door_side_indents| sides at X=0, X=228.6       | curved, 1mm deep, half to top         | door_panel sides      |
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
 * Door Panel - Main door surface with front extension
 *
 * POSITION:
 *   Origin: [0, outer_depth_mm, 0] (front-left-bottom corner)
 *
 * BOUNDING BOX:
 *   Min: [0, outer_depth_mm, 0]
 *   Max: [outer_width_mm, outer_depth_mm + total_thickness, total_height_mm]
 *   Size: [228.6, 11.35, 78.2] mm
 *
 * ALIGNMENT:
 *   X: Spans full width of safe opening
 *   Y: Back face flush with front of safe body, extends forward by total thickness
 *   Z: From ground level (Z=0) to top of opening
 *
 * CONNECTS TO:
 *   - Safe body: back face seals against front opening
 *   - door_ridge: ridge protrudes from back face into trough
 *   - door_hinge: hinge attaches at bottom back edge
 */
module door_panel() {
    // Total door panel thickness includes front extension
    total_thickness = door_panel_thickness_mm + door_front_extension_mm;

    translate([0, outer_depth_mm, 0])
        hull() {
            // Back edge - sharp (against the safe body)
            translate([0, 0, 0])
                cube([door_panel_width_mm, hull_slice_thickness_mm, door_panel_total_height_mm]);

            // Front corners - rounded with fillet
            translate([door_panel_fillet_mm, total_thickness - door_panel_fillet_mm, door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_width_mm - door_panel_fillet_mm, total_thickness - door_panel_fillet_mm, door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_fillet_mm, total_thickness - door_panel_fillet_mm, door_panel_total_height_mm - door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
            translate([door_panel_width_mm - door_panel_fillet_mm, total_thickness - door_panel_fillet_mm, door_panel_total_height_mm - door_panel_fillet_mm])
                sphere(r = door_panel_fillet_mm);
        }
}

/**
 * Door Light Seal - Raised ridge matching trough shape for light sealing
 *
 * POSITION:
 *   Origin: At back of door panel, inset from outer edges
 *
 * GEOMETRY:
 *   Positive version of the paper safe's light trap trough:
 *   - Rounded rectangle ring matching trough shape
 *   - 0.1mm clearance from trough walls on all sides
 *   - Width: trough_width - 0.2mm (2.8mm)
 *   - Height: matches trough depth (1mm)
 *
 * ALIGNMENT:
 *   X: Inset from outer edge by door_seal_inset_mm (2.1mm)
 *   Y: Protrudes from back of door panel into trough
 *   Z: Inset from top/bottom by door_seal_inset_mm (above bottom extension)
 *
 * CONNECTS TO:
 *   - door_panel: protrudes from back face
 *   - Safe body trough: fits into trough channel for sealing
 */
module door_light_seal() {
    $fn = render_resolution;

    // Radius for rounded corners (half of seal width)
    seal_radius = door_seal_width_mm / 2;

    // Seal outer boundary dimensions (in XZ plane)
    seal_outer_width = outer_width_mm - 2 * door_seal_inset_mm;
    seal_outer_height = outer_height_mm - 2 * door_seal_inset_mm;

    // Seal inner boundary (opening inside the seal ring)
    seal_inner_width = seal_outer_width - 2 * door_seal_width_mm;
    seal_inner_height = seal_outer_height - 2 * door_seal_width_mm;

    // 2D seal profile - outer boundary (rounded corners)
    module seal_outer_2d() {
        offset(r = seal_radius)
            offset(delta = -seal_radius)
                square([seal_outer_width, seal_outer_height]);
    }

    // 2D seal profile - inner boundary (rounded corners)
    module seal_inner_2d() {
        offset(r = seal_radius)
            offset(delta = -seal_radius)
                square([seal_inner_width, seal_inner_height]);
    }

    // Position at back of door panel, raised by bottom_extension
    // Extrude in -Y direction (into the safe body trough)
    translate([door_seal_inset_mm, outer_depth_mm, door_seal_inset_mm + bottom_extension_mm])
        rotate([90, 0, 0])
            linear_extrude(height = door_seal_height_mm)
                difference() {
                    seal_outer_2d();
                    translate([door_seal_width_mm, door_seal_width_mm, 0])
                        seal_inner_2d();
                }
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
 * Door Side Indents - Curved finger grip indents on sides of door
 *
 * POSITION:
 *   Left side: X = 0, Right side: X = outer_width_mm
 *
 * GEOMETRY:
 *   Curved scallop-shaped indents created by hulling spheres:
 *   - Starts at halfway up the door (Z = total_height_mm / 2)
 *   - Extends to top of door (Z = total_height_mm)
 *   - 1mm deep into the side surfaces
 *   - Smooth curved profile with rounded transitions
 *
 * ALIGNMENT:
 *   X: At left and right edges of door
 *   Y: Spans full depth of door panel
 *   Z: From halfway up to top
 *
 * CONNECTS TO:
 *   - door_panel: subtracted from sides
 */
module door_side_indents() {
    $fn = render_resolution;

    // Total door thickness
    total_thickness = door_panel_thickness_mm + door_front_extension_mm;

    // Indent starts halfway up
    indent_start_z = total_height_mm / 2;

    // Y center of door panel
    door_y_center = outer_depth_mm + total_thickness / 2;

    // For a curved indent 1mm deep, position large-radius spheres
    // so they just cut 1mm into the side surface
    sphere_x_offset = door_indent_curve_radius_mm - door_indent_depth_mm;

    // Left side indent - hull of spheres from halfway to top
    hull() {
        // Bottom sphere (at start of indent)
        translate([-sphere_x_offset, door_y_center, indent_start_z])
            sphere(r = door_indent_curve_radius_mm);
        // Top sphere (at top of door)
        translate([-sphere_x_offset, door_y_center, total_height_mm])
            sphere(r = door_indent_curve_radius_mm);
    }

    // Right side indent - mirror of left
    hull() {
        // Bottom sphere (at start of indent)
        translate([outer_width_mm + sphere_x_offset, door_y_center, indent_start_z])
            sphere(r = door_indent_curve_radius_mm);
        // Top sphere (at top of door)
        translate([outer_width_mm + sphere_x_offset, door_y_center, total_height_mm])
            sphere(r = door_indent_curve_radius_mm);
    }
}

/**
 * Complete Door - Full door assembly with all components
 *
 * POSITION:
 *   Origin: [0, outer_depth_mm, 0] (front-left-bottom at safe front face)
 *
 * BOUNDING BOX:
 *   Min: [0, outer_depth_mm - knuckle_radius, 0]
 *   Max: [outer_width_mm, outer_depth_mm + 11.35mm, total_height_mm]
 *
 * ALIGNMENT:
 *   X: Spans full width of safe
 *   Y: Door panel (11.35mm thick) extends forward from safe front, hinge extends backward
 *   Z: From ground (Z=0) to top of opening
 *
 * CONNECTS TO:
 *   - Safe body: seals against front opening, hinge interleaves with body knuckles
 */
module door() {
    difference() {
        union() {
            door_panel();
            door_light_seal();
            door_hinge();
        }
        door_spring_holes();
        door_side_indents();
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
            color("DarkOrange")   door_light_seal();
            color("ForestGreen")  door_hinge();
        }
        color("Red") door_spring_holes();
        color("Purple") door_side_indents();
    }
}

/**
 * Assembly Exploded - Exploded view separating components along Y axis
 * Useful for understanding how components fit together
 */
module assembly_exploded(separation = exploded_separation_mm) {
    translate([0, 0, 0])              door_panel();
    translate([0, -separation, 0])    door_light_seal();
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

// Paper Safe - 3D Printable Light-Tight Container
// All dimensions in inches, converted to mm for OpenSCAD
//
// Specifications:
// - Inner: 8.5" wide x 10.5" long x 2" high
// - Outer: 9" wide x 10.75" long x 2.5" high
// - Open ONLY on the front 2" x 9" face
// - 0.125" light trap trough around the opening perimeter
// - 0.125" rounded edges on exterior and interior

// Conversion factor
inch = 25.4;

// Outer dimensions
outer_width = 9 * inch;
outer_length = 10.75 * inch;
outer_height = 2.5 * inch;

// Inner dimensions
inner_width = 8.5 * inch;
inner_length = 10.5 * inch;
inner_height = 2 * inch;

// Bottom extension (extra solid material below the cavity)
bottom_extension = 0.5 * inch;

// Calculated wall thicknesses
wall_side = (outer_width - inner_width) / 2;       // 0.25" each side
wall_back = outer_length - inner_length;            // 0.25" back wall
wall_vert = (outer_height - inner_height) / 2;      // 0.25" top and bottom

// Total outer height including extension
total_outer_height = outer_height + bottom_extension;

// Edge rounding radius
fillet_r = 0.125 * inch;

// Light trap trough dimensions (groove around opening perimeter)
trough_depth = 0.125 * inch;
trough_width = 0.125 * inch;

// Resolution for smooth curves
$fn = 50;

// Outer shell - rounded box with sharp front edges (where the opening is)
// Extended bottom by bottom_extension
module outer_shell() {
    hull() {
        // Back face - fully rounded corners (4 bottom + 4 top)
        // Bottom back corners - spheres
        translate([fillet_r, fillet_r, fillet_r])
            sphere(r = fillet_r);
        translate([outer_width - fillet_r, fillet_r, fillet_r])
            sphere(r = fillet_r);
        // Top back corners - spheres
        translate([fillet_r, fillet_r, total_outer_height - fillet_r])
            sphere(r = fillet_r);
        translate([outer_width - fillet_r, fillet_r, total_outer_height - fillet_r])
            sphere(r = fillet_r);

        // Front face - sharp corners (no rounding)
        // Use small cubes at exact corners for sharp edges
        translate([0, outer_length - 0.01, 0])
            cube([outer_width, 0.01, total_outer_height]);
    }
}

// Inner cavity - rectangular void with rounded inside edges
// This cavity exits ONLY through the front (+Y) face
// Positioned above the bottom_extension
module inner_cavity() {
    translate([wall_side, wall_back, wall_vert + bottom_extension]) {
        minkowski() {
            translate([fillet_r, fillet_r, fillet_r])
                cube([inner_width - 2*fillet_r,
                      inner_length + fillet_r,  // Extends past front face
                      inner_height - 2*fillet_r]);
            sphere(r = fillet_r);
        }
    }
}

// Light trap trough - groove running around the opening perimeter
// Located in the middle of each wall thickness at the front face
// Both inner and outer corners are rounded
// Positioned above the bottom_extension
module light_trap_trough() {
    // Calculate center offsets for trough placement
    side_center = (wall_side - trough_width) / 2;
    vert_center = (wall_vert - trough_width) / 2;

    // Corner radius for both inner and outer corners
    corner_r = trough_width / 2;

    // Outer boundary dimensions (in 2D: x = width, y = height)
    outer_w = outer_width - 2*side_center;
    outer_h = outer_height - 2*vert_center;

    // Inner boundary dimensions
    inner_w = outer_w - 2*trough_width;
    inner_h = outer_h - 2*trough_width;

    // Create trough as a 2D rounded ring extruded into depth
    // Position at the front face, raised by bottom_extension
    translate([side_center, outer_length, vert_center + bottom_extension])
        rotate([90, 0, 0])
            linear_extrude(height = trough_depth + 1)
                difference() {
                    // Outer rounded rectangle
                    offset(r = corner_r)
                        offset(delta = -corner_r)
                            square([outer_w, outer_h]);

                    // Inner rounded rectangle (subtracted)
                    translate([trough_width, trough_width])
                        offset(r = corner_r)
                            offset(delta = -corner_r)
                                square([inner_w, inner_h]);
                }
}

// Hinge dimensions (shared with door)
hinge_pin_diameter = 0.125 * inch;
hinge_gap = 0.05 * inch;  // Gap between knuckles
num_knuckles = 5;  // Total knuckles (alternating between body and door)

// Spring dimensions
spring_hole_diameter = 0.1 * inch;
spring_hole_length = 1.5 * inch;
spring_clearance = 0.1 * inch;  // Space taken off inside of hinges for spring

// Calculate trough center position (shared with door)
side_center = (wall_side - trough_width) / 2;
vert_center = (wall_vert - trough_width) / 2;

// Hinge knuckle (single barrel segment)
// Wall thickness = 3x the original (outer diameter = 4x pin diameter)
module hinge_knuckle(length) {
    cylinder(d = hinge_pin_diameter * 4, h = length);
}

// Hinge pin hole
module hinge_pin_hole(length) {
    cylinder(d = hinge_pin_diameter + 0.02*inch, h = length + 1);
}

// Body hinge knuckles (attached to main body at bottom of opening)
// With spring clearance on inside of both ends
// Lowered to bottom of paper safe
module body_hinge() {
    knuckle_total = outer_width;
    knuckle_length = (knuckle_total - (num_knuckles - 1) * hinge_gap) / num_knuckles;

    // Position at bottom of safe (Z=0), hinge center at radius height
    hinge_knuckle_radius = hinge_pin_diameter * 2;  // Half of outer diameter (4x pin)
    hinge_z = hinge_knuckle_radius;  // Center height so bottom touches Z=0
    hinge_y = outer_length;

    difference() {
        union() {
            for (i = [0 : 2 : num_knuckles - 1]) {  // Even knuckles for body
                // Adjust for spring clearance on end knuckles
                actual_clearance_left = (i == num_knuckles - 1) ? spring_clearance : 0;
                actual_clearance_right = (i == 0) ? spring_clearance : 0;
                adjusted_length = knuckle_length - actual_clearance_left - actual_clearance_right;
                knuckle_x = i * (knuckle_length + hinge_gap) + actual_clearance_left;

                // Fill space behind this knuckle only
                translate([knuckle_x, hinge_y, 0])
                    cube([adjusted_length, hinge_knuckle_radius, hinge_knuckle_radius * 2]);

                // Hinge knuckle barrel
                translate([0, hinge_y + hinge_knuckle_radius, hinge_z])
                    rotate([0, 90, 0])
                        translate([0, 0, knuckle_x])
                            hinge_knuckle(adjusted_length);
            }
        }
        // Hinge pin hole through everything
        translate([-1, hinge_y + hinge_knuckle_radius, hinge_z])
            rotate([0, 90, 0])
                cylinder(d = hinge_pin_diameter + 0.02*inch, h = outer_width + 2);
    }
}

// Spring holes for torsion spring (on body)
// Located at INSIDE ends of body hinges (between body and door knuckles)
// Goes straight into the body (in -Y direction)
module body_spring_holes() {
    hinge_knuckle_radius = hinge_pin_diameter * 2;
    hinge_z = hinge_knuckle_radius;
    knuckle_length = (outer_width - (num_knuckles - 1) * hinge_gap) / num_knuckles;

    // Spring hole depth (2 inches)
    hole_depth = 2 * inch;

    // Door spring hole X positions (to line up with)
    door_left_x = 1 * (knuckle_length + hinge_gap) + spring_clearance / 2;
    door_right_x = 4 * (knuckle_length + hinge_gap) - spring_clearance / 2;

    // Left spring hole - inside of body knuckle 0 (right edge, toward door knuckle 1)
    left_hole_x = knuckle_length - spring_clearance / 2;
    translate([left_hole_x, outer_length + 0.01, hinge_z])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter, h = hole_depth);

    // Right spring hole - inside of body knuckle 4 (left edge, toward door knuckle 3)
    right_hole_x = 4 * (knuckle_length + hinge_gap) + spring_clearance / 2;
    translate([right_hole_x, outer_length + 0.01, hinge_z])
        rotate([90, 0, 0])
            cylinder(d = spring_hole_diameter, h = hole_depth);

    // Holes under hinge pin that line up with door spring holes
    // 0.1" diameter, 2" deep, from front face, under hinge pin
    under_pin_z = hinge_knuckle_radius - hinge_pin_diameter;  // Below the pin

    // Same X positions as door spring holes
    // Left hole
    translate([door_left_x, outer_length + 0.01, under_pin_z])
        rotate([90, 0, 0])
            cylinder(d = 0.1 * inch, h = hole_depth);

    // Right hole
    translate([door_right_x, outer_length + 0.01, under_pin_z])
        rotate([90, 0, 0])
            cylinder(d = 0.1 * inch, h = hole_depth);
}

// Main paper safe with hinge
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

// Render paper safe
paper_safe();

// === Debug Views ===
// Cross-section (uncomment to see inside)
// difference() {
//     paper_safe();
//     translate([-1, -1, total_outer_height/2])
//         cube([outer_width + 2, outer_length + 2, total_outer_height]);
// }

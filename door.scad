// Door for Paper Safe
// Uses same dimensions as paper_safe.scad

// Conversion factor
inch = 25.4;

// Outer dimensions (from paper_safe.scad)
outer_width = 9 * inch;
outer_length = 10.75 * inch;
outer_height = 2.5 * inch;

// Inner dimensions (from paper_safe.scad)
inner_width = 8.5 * inch;
inner_length = 10.5 * inch;
inner_height = 2 * inch;

// Bottom extension (from paper_safe.scad)
bottom_extension = 0.5 * inch;

// Wall thicknesses (from paper_safe.scad)
wall_side = (outer_width - inner_width) / 2;
wall_back = outer_length - inner_length;
wall_vert = (outer_height - inner_height) / 2;

// Trough dimensions (from paper_safe.scad)
trough_depth = 0.125 * inch;
trough_width = 0.125 * inch;

// Hinge dimensions (from paper_safe.scad)
hinge_pin_diameter = 0.125 * inch;
hinge_gap = 0.05 * inch;
num_knuckles = 5;

// Trough center position (from paper_safe.scad)
side_center = (wall_side - trough_width) / 2;
vert_center = (wall_vert - trough_width) / 2;

// Resolution
$fn = 50;

// Door dimensions
door_thickness = 0.25 * inch;
ridge_width = 0.1 * inch;
ridge_depth = 0.1 * inch;
door_fillet = 0.125 * inch;  // Rounding for door edges

// Spring dimensions
spring_hole_diameter = 0.1 * inch;
spring_hole_length = 1.5 * inch;
spring_clearance = 0.1 * inch;  // Space taken off inside of hinges for spring

// Ridge offset to center in trough
ridge_offset = (trough_width - ridge_width) / 2;

// Door panel that covers the opening
// Rounded on front face and side corners
// Extended down to meet the lowered hinge at Z=0
module door_panel() {
    door_width = outer_width;
    // Total door height: from Z=0 to top of opening
    door_total_height = bottom_extension + outer_height;

    translate([0, outer_length, 0])
        hull() {
            // Back edge - sharp (against the safe body)
            translate([0, 0, 0])
                cube([door_width, 0.01, door_total_height]);

            // Front corners - rounded
            translate([door_fillet, door_thickness - door_fillet, door_fillet])
                sphere(r = door_fillet);
            translate([door_width - door_fillet, door_thickness - door_fillet, door_fillet])
                sphere(r = door_fillet);
            translate([door_fillet, door_thickness - door_fillet, door_total_height - door_fillet])
                sphere(r = door_fillet);
            translate([door_width - door_fillet, door_thickness - door_fillet, door_total_height - door_fillet])
                sphere(r = door_fillet);
        }
}

// Ridge that fits into the trough (on 3 sides: left, right, top)
// A 0.1" wide wall running around the perimeter
module door_ridge() {
    // Position ridge to align with center of trough
    ridge_x = side_center + ridge_offset;
    ridge_z = vert_center + ridge_offset + bottom_extension;
    ridge_y = outer_length - ridge_depth;

    // Ridge dimensions
    ridge_height = outer_height - 2*(vert_center + ridge_offset);
    ridge_total_width = outer_width - 2*ridge_x;

    // Left vertical wall
    translate([ridge_x, ridge_y, ridge_z])
        cube([ridge_width, ridge_depth, ridge_height]);

    // Right vertical wall
    translate([outer_width - ridge_x - ridge_width, ridge_y, ridge_z])
        cube([ridge_width, ridge_depth, ridge_height]);

    // Top horizontal wall
    translate([ridge_x, ridge_y, ridge_z + ridge_height - ridge_width])
        cube([ridge_total_width, ridge_depth, ridge_width]);
}

// Hinge knuckle (single barrel segment)
// Wall thickness = 3x the original (outer diameter = 4x pin diameter)
module hinge_knuckle(length) {
    cylinder(d = hinge_pin_diameter * 4, h = length);
}

// Hinge pin hole
module hinge_pin_hole(length) {
    cylinder(d = hinge_pin_diameter + 0.02*inch, h = length + 1);
}

// Door hinge knuckles (attached to door at bottom)
// With spring clearance on inside of both ends
// Lowered to bottom of door (Z=0)
// Hinge extends from back of door panel (Y = outer_length) toward -Y
module door_hinge() {
    knuckle_total = outer_width;
    knuckle_length = (knuckle_total - (num_knuckles - 1) * hinge_gap) / num_knuckles;

    // Position at bottom (Z=0), hinge center at radius height
    hinge_knuckle_radius = hinge_pin_diameter * 2;  // Half of outer diameter (4x pin)
    hinge_z = hinge_knuckle_radius;  // Center height so bottom touches Z=0
    hinge_y = outer_length - hinge_knuckle_radius;  // Hinge is behind door

    difference() {
        union() {
            for (i = [1 : 2 : num_knuckles - 1]) {  // Odd knuckles for door
                // Adjust for spring clearance on end knuckles
                clearance_left = (i == 1) ? spring_clearance : 0;
                clearance_right = (i == num_knuckles - 2) ? spring_clearance : 0;
                adjusted_length = knuckle_length - clearance_left - clearance_right;
                knuckle_x = i * (knuckle_length + hinge_gap) + clearance_left;

                // Fill space from door back face to hinge barrel
                translate([knuckle_x, hinge_y, 0])
                    cube([adjusted_length, hinge_knuckle_radius, hinge_knuckle_radius * 2]);

                // Hinge knuckle barrel
                translate([0, hinge_y, hinge_z])
                    rotate([0, 90, 0])
                        translate([0, 0, knuckle_x])
                            hinge_knuckle(adjusted_length);
            }
        }
        // Hinge pin hole through everything
        translate([-1, hinge_y, hinge_z])
            rotate([0, 90, 0])
                cylinder(d = hinge_pin_diameter + 0.02*inch, h = outer_width + 2);
    }
}

// Spring holes for torsion spring (on door)
// Located at INSIDE ends of door hinges (between door and body knuckles)
// Accessible from back wall, going UP into the door body
module door_spring_holes() {
    hinge_knuckle_radius = hinge_pin_diameter * 2;
    knuckle_length = (outer_width - (num_knuckles - 1) * hinge_gap) / num_knuckles;

    // Height of top of hinge pin hole
    pin_hole_top = hinge_knuckle_radius + (hinge_pin_diameter + 0.02*inch) / 2;

    // Spring hole depth (2 inches)
    hole_depth = 2 * inch;

    // Left spring hole - inside of door knuckle 1 (left edge, toward body knuckle 0)
    left_hole_x = 1 * (knuckle_length + hinge_gap) + spring_clearance / 2;

    // Vertical hole going up 2 inches
    translate([left_hole_x, outer_length + door_thickness/2, -0.01])
        cylinder(d = spring_hole_diameter, h = hole_depth);

    // Slot from hole to back wall, up to top of hinge pin hole
    translate([left_hole_x - spring_hole_diameter/2, outer_length - 0.01, -0.01])
        cube([spring_hole_diameter, door_thickness/2 + 0.02, pin_hole_top + 0.01]);

    // Right spring hole - inside of door knuckle 3 (right edge, toward body knuckle 4)
    right_hole_x = 4 * (knuckle_length + hinge_gap) - spring_clearance / 2;

    // Vertical hole going up 2 inches
    translate([right_hole_x, outer_length + door_thickness/2, -0.01])
        cylinder(d = spring_hole_diameter, h = hole_depth);

    // Slot from hole to back wall, up to top of hinge pin hole
    translate([right_hole_x - spring_hole_diameter/2, outer_length - 0.01, -0.01])
        cube([spring_hole_diameter, door_thickness/2 + 0.02, pin_hole_top + 0.01]);
}

// Complete door assembly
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

// Render the door
door();

// === For Printing ===
// Uncomment below to position door flat for printing
// rotate([-90, 0, 0])
//     translate([0, -outer_length - door_thickness, 0])
//         door();

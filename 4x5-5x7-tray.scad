/**
 * 4x5 and 5x7 Paper Tray for 8x10 Paper Safe
 *
 * Coordinate System:
 *   X = Width  (positive = right)
 *   Y = Depth  (positive = back/away from viewer)
 *   Z = Height (positive = up)
 *
 * Origin: Front-left corner at ground level (Z=0)
 *
 * This tray fits inside the 8x10-paper-safe with:
 *   - 2mm clearance on left and right sides
 *   - 5mm clearance on front and back
 *   - Base at 3/4 of paper safe inner height
 *
 * Features two paper cutouts with finger grips:
 *   - 4x5 inch paper slot
 *   - 5x7 inch paper slot
 */

include <common.scad>

/**
 * ===========================================
 * COMPONENT INDEX
 * ===========================================
 *
 * | Component          | Origin [X,Y,Z]              | Size [W,D,H]                    | Attaches To           |
 * |--------------------|-----------------------------|---------------------------------|-----------------------|
 * | tray_body          | [0, 0, 0]                   | [211.9, 256.7, 38.1]            | (sits in paper safe)  |
 * | paper_4x5_cutout   | [x_4x5, y_4x5, 0]           | [127, 101.6, 38.1]              | through entire tray   |
 * | paper_5x7_cutout   | [x_5x7, y_5x7, 0]           | [177.8, 127, 38.1]              | through entire tray   |
 * | finger_grips       | (left/right of each cutout) | semicircular, 15mm radius       | through entire tray   |
 *
 */

// ===========================================
// TRAY DIMENSIONS (all values in millimeters)
// ===========================================

// --- Tray Outer Dimensions (fits inside paper safe) ---
tray_side_clearance_mm = 2;                   // Clearance on left and right
tray_end_clearance_mm = 5;                    // Clearance on front and back
tray_width_mm = inner_width_mm - 2 * tray_side_clearance_mm;   // 211.9 mm
tray_depth_mm = inner_depth_mm - 2 * tray_end_clearance_mm;    // 256.7 mm
tray_height_mm = inner_height_mm * 0.75;      // 38.1 mm (3/4 of inner height)

// --- Tray Construction ---
// Solid tray with cutouts going all the way through

// --- Paper Cutout Dimensions (rotated 90 degrees) ---
paper_4x5_width_mm = 5 * inch_to_mm;          // 127 mm (5" side along X)
paper_4x5_depth_mm = 4 * inch_to_mm;          // 101.6 mm (4" side along Y)

paper_5x7_width_mm = 7 * inch_to_mm;          // 177.8 mm (7" side along X)
paper_5x7_depth_mm = 5 * inch_to_mm;          // 127 mm (5" side along Y)

// --- Finger Grip Dimensions ---
finger_grip_radius_mm = 15;                   // Radius of finger grip semicircle

// --- Cutout Floor ---
cutout_floor_thickness_mm = 5;                // Solid material floor beneath paper cutouts

// --- Edge Rounding ---
tray_edge_radius_mm = 3;               // Radius for rounding top and bottom edges

// --- Layout: Position paper cutouts front to back ---
front_margin_mm = 18;                         // Margin from front edge
cutout_gap_mm = 5;                            // Gap between cutouts

// Calculate X positions (centered horizontally)
paper_4x5_x_mm = (tray_width_mm - paper_4x5_width_mm) / 2;
paper_5x7_x_mm = (tray_width_mm - paper_5x7_width_mm) / 2;

// Calculate Y positions (4x5 starts at front margin, 5x7 after 4x5 + gap)
paper_4x5_y_mm = front_margin_mm;                                           // Front
paper_5x7_y_mm = front_margin_mm + paper_4x5_depth_mm + cutout_gap_mm;      // Back

// --- Front Indent ---
front_indent_length_mm = 4 * inch_to_mm;     // 4 inches = 101.6 mm
// Diameter = distance from front (0) to 4x5 cutout start (18mm) minus 4mm = 14mm radius = 7mm
front_indent_radius_mm = (paper_4x5_y_mm - 4) / 2;  // 7mm radius (14mm diameter)
front_indent_inset_front_mm = 2;              // 2mm from front of base

// ===========================================
// CONNECTION INTERFACES
// ===========================================

/**
 * Returns the center point of the tray.
 */
function tray_center() = [
    tray_width_mm / 2,
    tray_depth_mm / 2,
    tray_height_mm / 2
];

/**
 * Returns the center of the 4x5 paper cutout.
 */
function paper_4x5_center() = [
    paper_4x5_x_mm + paper_4x5_width_mm / 2,
    paper_4x5_y_mm + paper_4x5_depth_mm / 2,
    tray_height_mm / 2
];

/**
 * Returns the center of the 5x7 paper cutout.
 */
function paper_5x7_center() = [
    paper_5x7_x_mm + paper_5x7_width_mm / 2,
    paper_5x7_y_mm + paper_5x7_depth_mm / 2,
    tray_height_mm / 2
];

// ===========================================
// MODULES
// ===========================================

/**
 * Rounded Rectangle 2D - Rectangle with rounded corners
 *
 * Creates a 2D rounded rectangle centered at origin.
 */
module rounded_rect_2d(width, depth, radius) {
    offset(r = radius)
        offset(delta = -radius)
            square([width, depth]);
}

/**
 * Front Indent - Capsule-shaped indentation on front face
 *
 * A rounded groove for gripping/comfort between front edge and 4x5 cutout
 */
module front_indent() {
    $fn = render_resolution;
    
    // Centered on tray width
    indent_x = (tray_width_mm - front_indent_length_mm) / 2;
    
    // Y position: pill extends 2mm from front (front edge at Y=2mm, center at Y=2+radius)
    indent_y = 2 + front_indent_radius_mm;
    
    // Z position: pill bottom at tray height minus radius
    indent_z = tray_height_mm;
    
    // Create capsule-shaped indent using hull of two spheres
    translate([indent_x, indent_y, indent_z])
        hull() {
            sphere(r = front_indent_radius_mm, $fn = render_resolution);
            translate([front_indent_length_mm, 0, 0])
                sphere(r = front_indent_radius_mm, $fn = render_resolution);
        }
}

/**
 * Finger Grip - Semicircular cutout for grabbing paper
 *
 * POSITION:
 *   Centered at the specified position
 *
 * GEOMETRY:
 *   Cylinder cutting through entire tray height
 */
module finger_grip(pos) {
    translate([pos[0], pos[1], -csg_epsilon_mm])
        cylinder(r = finger_grip_radius_mm, h = tray_height_mm + 2 * csg_epsilon_mm, $fn = render_resolution);
}

/**
 * Paper Cutout with Finger Grips - Rectangular hole with finger grips on sides
 *
 * POSITION:
 *   Origin at corner of cutout
 *
 * GEOMETRY:
 *   - Sharp-cornered rectangle cutout for paper
 *   - Semicircular finger grips centered on left and right edges
 */
module paper_cutout(x, y, width, depth) {
    // Main rectangular cutout with sharp corners - leaves 5mm floor at bottom
    translate([x, y, cutout_floor_thickness_mm])
        linear_extrude(height = tray_height_mm - cutout_floor_thickness_mm + csg_epsilon_mm)
            square([width, depth]);

    // Finger grips on left and right sides only (centered on each edge)
    center_y = y + depth / 2;

    // Left edge (X = x)
    finger_grip([x, center_y]);

    // Right edge (X = x + width)
    finger_grip([x + width, center_y]);
}

/**
 * Tray Body - Solid tray with paper cutouts
 *
 * POSITION:
 *   Origin: [0, 0, 0] (front-left-bottom corner)
 *
 * BOUNDING BOX:
 *   Min: [0, 0, 0]
 *   Max: [tray_width_mm, tray_depth_mm, tray_height_mm]
 *
 * GEOMETRY:
 *   Solid block with rounded corners and paper cutouts through full height
 */
module tray_body() {
    $fn = render_resolution;

    difference() {
        union() {
            // Main body - middle portion (between rounded edges)
            translate([0, 0, tray_edge_radius_mm])
                linear_extrude(height = tray_height_mm - 2 * tray_edge_radius_mm)
                    rounded_rect_2d(tray_width_mm, tray_depth_mm, fillet_radius_mm);

            // Bottom transition with rounded edges using minkowski
            intersection() {
                // Full size bounding box for the bottom portion
                cube([tray_width_mm, tray_depth_mm, tray_edge_radius_mm]);

                // Minkowski of the shape (shrunk) with a sphere
                // Only translate in Z - offset already handles X/Y shrinkage, minkowski expands back
                translate([0, 0, tray_edge_radius_mm])
                    minkowski() {
                        linear_extrude(height = hull_slice_thickness_mm)
                            offset(r = -tray_edge_radius_mm)
                                rounded_rect_2d(tray_width_mm, tray_depth_mm, fillet_radius_mm);
                        sphere(r = tray_edge_radius_mm);
                    }
            }

            // Top transition with rounded edges using minkowski
            intersection() {
                // Bounding box for the top portion
                translate([0, 0, tray_height_mm - tray_edge_radius_mm])
                    cube([tray_width_mm, tray_depth_mm, tray_edge_radius_mm]);

                // Minkowski of the shape (shrunk) with a sphere
                translate([0, 0, tray_height_mm - tray_edge_radius_mm])
                    minkowski() {
                        linear_extrude(height = hull_slice_thickness_mm)
                            offset(r = -tray_edge_radius_mm)
                                rounded_rect_2d(tray_width_mm, tray_depth_mm, fillet_radius_mm);
                        sphere(r = tray_edge_radius_mm);
                    }
            }
        }

        // Paper cutouts with finger grips (cut through entire height)
        paper_cutout(paper_4x5_x_mm, paper_4x5_y_mm, paper_4x5_width_mm, paper_4x5_depth_mm);
        paper_cutout(paper_5x7_x_mm, paper_5x7_y_mm, paper_5x7_width_mm, paper_5x7_depth_mm);

        // Front indent - negative
        front_indent();
    }
}

/**
 * Complete Tray Assembly
 *
 * POSITION:
 *   Origin: [0, 0, 0] (front-left-bottom corner)
 *
 * BOUNDING BOX:
 *   Min: [0, 0, 0]
 *   Max: [211.9, 256.7, 38.1]
 */
module tray() {
    tray_body();
}

// ===========================================
// DEBUG / VISUALIZATION
// ===========================================

/**
 * Debug Axes - Render coordinate axes at origin
 */
module debug_axes(length = debug_axes_length_mm) {
    $fn = debug_axes_resolution;
    color("red")   cylinder(h = length, r = debug_axes_radius_mm);           // Z axis
    color("green") rotate([0, 90, 0]) cylinder(h = length, r = debug_axes_radius_mm);  // X axis
    color("blue")  rotate([-90, 0, 0]) cylinder(h = length, r = debug_axes_radius_mm); // Y axis
}

/**
 * Debug Bounds - Show bounding box
 */
module debug_bounds(min_pt, max_pt) {
    color("yellow", 0.2)
        translate(min_pt)
            cube([max_pt[0] - min_pt[0], max_pt[1] - min_pt[1], max_pt[2] - min_pt[2]]);
}

/**
 * Assembly Colored - Color-coded view
 */
module assembly_colored() {
    color("SandyBrown") tray();
}

/**
 * Show tray positioned inside paper safe (for visualization)
 */
module tray_in_safe() {
    // Position tray inside the safe cavity
    translate([wall_side_mm + tray_side_clearance_mm,
               wall_back_mm + tray_end_clearance_mm,
               wall_vert_mm + bottom_extension_mm])
        color("SandyBrown", 0.8) tray();
}

// ===========================================
// ASSEMBLY
// ===========================================

/**
 * Main Assembly - Tray centered for printing
 *
 * Positions the tray so that:
 *   X: Centered
 *   Y: Centered
 *   Z: Base at 0
 */
module assembly() {
    translate([-tray_width_mm / 2, -tray_depth_mm / 2, 0])
        tray();
}

// ===========================================
// DEFAULT RENDER
// ===========================================

assembly();

// ===========================================
// DEBUG VIEWS (uncomment to use)
// ===========================================

// Show coordinate axes
// debug_axes(50);

// Show colored assembly
// assembly_colored();

// Show tray positioned inside paper safe
// tray_in_safe();

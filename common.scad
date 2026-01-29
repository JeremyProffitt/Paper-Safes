/**
 * Common Dimensions for Paper Safe
 *
 * This file contains shared dimensions used by both paper_safe.scad and door.scad.
 * Import with: use <common.scad>
 *
 * Coordinate System:
 *   X = Width  (positive = right)
 *   Y = Depth  (positive = back/away from viewer)
 *   Z = Height (positive = up)
 */

// ===========================================
// UNIT CONVERSION
// ===========================================
inch_to_mm = 25.4;  // Millimeters per inch

// ===========================================
// GLOBAL DIMENSIONS (all values in millimeters)
// ===========================================

// --- Outer Shell Dimensions ---
outer_width_mm = 9 * inch_to_mm;              // 228.6 mm - Total width
outer_depth_mm = 10.75 * inch_to_mm;          // 273.05 mm - Total depth
outer_height_mm = 2.5 * inch_to_mm;           // 63.5 mm - Height (without extension)
bottom_extension_mm = 0.5 * inch_to_mm;       // 12.7 mm - Extra solid below cavity
stack_extension_mm = 2;                        // 2 mm - Extra height on top for stacking
total_height_mm = outer_height_mm + bottom_extension_mm + stack_extension_mm;  // 78.2 mm

// --- Inner Cavity Dimensions ---
inner_width_mm = 8.5 * inch_to_mm;            // 215.9 mm - Interior width
inner_depth_mm = 10.5 * inch_to_mm;           // 266.7 mm - Interior depth
inner_height_mm = 2 * inch_to_mm;             // 50.8 mm - Interior height

// --- Wall Thicknesses (derived) ---
wall_side_mm = (outer_width_mm - inner_width_mm) / 2;   // 6.35 mm - Side walls
wall_back_mm = outer_depth_mm - inner_depth_mm;          // 6.35 mm - Back wall
wall_vert_mm = (outer_height_mm - inner_height_mm) / 2;  // 6.35 mm - Top/bottom
wall_thickness_mm = 0.25 * inch_to_mm;                   // 6.35 mm - Common wall thickness

// --- Fillet/Rounding ---
fillet_radius_mm = 0.125 * inch_to_mm;        // 3.175 mm - Edge rounding radius

// --- Light Trap Trough Dimensions ---
trough_depth_mm = 1;                          // 1 mm - Groove depth
trough_width_mm = 3;                          // 3 mm - Groove width
trough_inset_mm = 2;                          // 2 mm - Inset from outer edge

// Trough center positions within wall
trough_side_center_mm = trough_inset_mm;
trough_vert_center_mm = trough_inset_mm;

// ===========================================
// HINGE DIMENSIONS
// ===========================================
hinge_pin_diameter_mm = 0.125 * inch_to_mm;   // 3.175 mm - Hinge pin diameter
hinge_gap_mm = 0.2;                           // 0.2 mm - Gap between knuckles
hinge_num_knuckles = 5;                        // Total knuckles (alternating body/door)
hinge_knuckle_outer_diameter_mm = hinge_pin_diameter_mm * 4;  // 12.7 mm
hinge_knuckle_radius_mm = hinge_knuckle_outer_diameter_mm / 2;  // 6.35 mm
hinge_pin_clearance_mm = 0.02 * inch_to_mm;   // 0.508 mm - Pin hole clearance

// ===========================================
// SPRING DIMENSIONS
// ===========================================
spring_hole_diameter_mm = 0.1 * inch_to_mm;   // 2.54 mm - Spring hole diameter
spring_hole_depth_mm = 2 * inch_to_mm;        // 50.8 mm - Spring hole depth
spring_clearance_mm = 2;                      // 2 mm - Space for spring at hinge ends

// ===========================================
// STACKING DIMENSIONS
// ===========================================
stack_height_mm = 2;                          // Height of foot and depth of inset
stack_inset_mm = 10;                          // Inset from outer edges at wider end
stack_slope_degrees = 45;                     // Slope angle of foot sides
stack_corner_radius_mm = fillet_radius_mm;    // Corner rounding (matches body fillet)
stack_tolerance_mm = 0.5;                     // Tolerance added to inset for fit

// ===========================================
// DOOR PANEL DIMENSIONS
// ===========================================
door_panel_thickness_mm = 0.25 * inch_to_mm;  // 6.35 mm - Thickness of door panel
door_panel_fillet_mm = 0.125 * inch_to_mm;    // 3.175 mm - Corner rounding radius
door_front_extension_mm = 5;                   // 5 mm - Extension in front of door panel

// --- Door Light Seal (raised ridge matching trough shape) ---
door_seal_clearance_mm = 0.1;                 // 0.1 mm - Clearance from trough walls
door_seal_width_mm = trough_width_mm - 0.2;   // 2.8 mm - Width of seal (trough width minus 0.2mm)
door_seal_inset_mm = trough_inset_mm + door_seal_clearance_mm;  // 2.1 mm - Inset from outer edge
door_seal_height_mm = trough_depth_mm;        // 1 mm - Height of seal (matches trough depth)

// --- Door Side Indents (curved finger grips) ---
door_indent_depth_mm = 1;                     // 1 mm - How deep the indent goes into the side
door_indent_curve_radius_mm = 20;             // 20 mm - Radius of curvature (larger = gentler curve)

// ===========================================
// CSG AND DEBUG CONSTANTS
// ===========================================
csg_epsilon_mm = 0.01;                        // Small offset for CSG boolean operations
hull_slice_thickness_mm = 0.01;               // Thin slice for hull operations
debug_axes_length_mm = 50;                    // Default length for debug axes
debug_axes_radius_mm = 1;                     // Radius for debug axes cylinders
debug_axes_resolution = 16;                   // $fn for debug axes
exploded_separation_mm = 30;                  // Default separation for exploded view

// ===========================================
// RENDER RESOLUTION
// ===========================================
high_quality = false;                          // Set to true for STL export (smoother curves)
preview_resolution = 50;                       // $fn for fast preview
export_resolution = 150;                       // $fn for STL export
render_resolution = high_quality ? export_resolution : preview_resolution;

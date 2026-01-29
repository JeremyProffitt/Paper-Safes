# 8x10 Paper Safe Door

## Overview

This is a hinged door designed to fit the 8x10-paper-safe.scad body. The door swings open at the front of the safe, hinged at the bottom using a barrel hinge mechanism. The design includes a light seal ridge that fits into the trough (moat) on the safe body for improved light-tight closure, and holes for torsion springs to provide automatic closing action.

The door is designed with filleted front edges for aesthetics and comfortable handling. The door panel is 11.35mm thick (6.35mm base + 5mm extension) for comfortable gripping.

**Key Features:**
- Door panel 11.35mm thick total (includes 5mm front extension)
- Light seal ridge on the back face (positive version of trough with 0.1mm clearance)
- Curved side indents for finger grip (upper half of door, 1mm deep)
- Barrel hinge at the bottom for smooth operation

## Dimensions

| Parameter | Value | Description |
|-----------|-------|-------------|
| **Unit Conversion** | | |
| door_inch_to_mm | 25.4 | Conversion factor from inches to millimeters |
| **Global / Shared Dimensions** | | |
| door_outer_width_mm | 228.6 | Total width of safe exterior (9 inches) |
| door_outer_length_mm | 273.05 | Total depth of safe exterior (10.75 inches) |
| door_outer_height_mm | 63.5 | Total height of safe exterior (2.5 inches) |
| door_inner_width_mm | 215.9 | Interior width (8.5 inches) |
| door_inner_length_mm | 266.7 | Interior depth (10.5 inches) |
| door_inner_height_mm | 50.8 | Interior height (2 inches) |
| door_bottom_extension_mm | 12.7 | How far door extends below main body (0.5 inches) |
| **Wall Thicknesses (Derived)** | | |
| door_wall_side_mm | 6.35 | Side wall thickness |
| door_wall_back_mm | 6.35 | Back wall thickness |
| door_wall_vert_mm | 6.35 | Vertical wall thickness |
| **Trough Dimensions** | | |
| door_trough_depth_mm | 3.175 | Depth of sealing trough (0.125 inches) |
| door_trough_width_mm | 3.175 | Width of sealing trough (0.125 inches) |
| **door_panel Dimensions** | | |
| door_panel_thickness_mm | 6.35 | Thickness of door panel (0.25 inches) |
| door_panel_fillet_mm | 3.175 | Corner rounding radius (0.125 inches) |
| door_panel_width_mm | 228.6 | Same as safe outer width |
| door_panel_total_height_mm | 78.2 | Full height including extensions |
| door_front_extension_mm | 5 | Additional thickness added to door panel |
| **door_light_seal Dimensions** | | |
| door_seal_clearance_mm | 0.1 | Clearance from trough walls |
| door_seal_width_mm | 2.8 | Width of seal (trough width minus 0.2mm) |
| door_seal_inset_mm | 2.1 | Inset from outer edge (trough_inset + clearance) |
| door_seal_height_mm | 1 | Height of seal (matches trough depth) |
| **door_side_indents Dimensions** | | |
| door_indent_depth_mm | 1 | How deep the indent goes into the side |
| door_indent_curve_radius_mm | 20 | Radius of curvature (larger = gentler curve) |
| **door_spring Dimensions** | | |
| door_spring_hole_diameter_mm | 2.54 | Torsion spring hole diameter (0.1 inches) |
| door_spring_hole_depth_mm | 50.8 | Actual spring hole depth (2 inches) |
| door_spring_clearance_mm | 2.54 | Space for spring inside hinges (0.1 inches) |
| **Hinge Dimensions** | | |
| door_hinge_pin_diameter_mm | 3.175 | Hinge pin diameter (0.125 inches) |
| door_hinge_gap_mm | 1.27 | Gap between knuckles (0.05 inches) |
| door_hinge_num_knuckles | 5 | Number of hinge knuckles total |
| door_hinge_knuckle_outer_diameter_mm | 12.7 | Knuckle outer diameter (4x pin diameter) |
| door_hinge_knuckle_radius_mm | 6.35 | Knuckle radius |
| door_hinge_pin_clearance_mm | 0.508 | Clearance for pin hole (0.02 inches) |
| **Resolution** | | |
| $fn | 50 | Circle/sphere facet count |

## Component Diagram

### Top View (looking down, -Z)

```
        +Y (back)
           ^
           |
           |  [LIGHT SEAL - ring on back face]
    +------+--+======+--+------+
    |      |  |      |  |      |
    |      |  +------+  |      |
    |      |            |      |
    |     [DOOR PANEL]         |
    |    (228.6 x 6.35)        |
    |                          |
    +--------------------------+  --> +X (right)
   /
  Origin [0, 273.05]

  Legend:
  ====== = door_light_seal (ring matching trough shape)
```

### Side View (looking from right, -X)

```
        +Z (up)
           ^
           |
      78.2 |  +-------+
           |  |       |
           |  |       |
           |  | DOOR  |
           |  | PANEL |
           |  | 11.35 |
           |  |       |
      12.7 |  |       |  <- bottom_extension below body opening
         0 +--O=======+-------> +Y (back)
              |       |
             HINGE   SEAL
           (12.7 dia)

  Legend:
  O = Hinge barrel (rotates around X axis)
  DOOR PANEL = 11.35mm thick (6.35mm + 5mm extension)
  SEAL = Light seal protrusion (1mm deep, on back face)
```

### Front View (looking from front, -Y)

```
        +Z (up)
           ^
           |
      78.2 +--+--------------------------------------------+--+
           (  |============================================|  )  <- curved indent
           (  |                                            |  )
           (  |           DOOR PANEL                       |  )
      39.1 +--+         (228.6 x 78.2)                     +--+  <- indent starts
           |  |                                            |  |
           |  |                                            |  |
           |  |                                            |  |
      12.7 +--+--------------------------------------------+--+
           |                                                  |
         0 +--[K]--[=]--[K]--[=]--[K]--[=]--[K]--[=]--[K]--+---> +X (right)
           0                                              228.6

  Legend:
  [K] = Body hinge knuckle (indices 0, 2, 4 - on safe body)
  [=] = Door hinge knuckle (indices 1, 3 - on door)
  ( ) = Curved side indents (1mm deep, from halfway to top)
  === = Light seal (ring shape on back face, fits into trough)
```

## Components

### door_panel

- **Purpose**: Main door surface that closes the front opening of the safe. Features rounded front corners for aesthetics and handling comfort, with a sharp back edge for flush sealing. Includes integrated front extension for comfortable gripping.
- **Position**: Origin at [0, 273.05, 0] (front-left-bottom corner at safe front face)
- **Bounding Box**: [0, 273.05, 0] to [228.6, 284.4, 78.2]
- **Size**: 228.6mm (W) x 11.35mm (D) x 78.2mm (H)
- **Attachment**: Back face seals against front opening of safe body; connects to door_light_seal and door_hinge

### door_light_seal

- **Purpose**: Raised ring that protrudes from the back face of the door and fits into the trough (moat) on the safe body. Provides improved light-tight sealing.
- **Position**: Inset 2.1mm from outer edges (0.1mm clearance from trough walls)
- **Bounding Box**: Ring shape from [2.1, 272.05, 14.8] with outer dimensions matching trough minus clearance
- **Size**: Seal width = 2.8mm (trough width - 0.2mm), height = 1mm (matches trough depth)
- **Clearance**: 0.1mm on all sides from trough walls
- **Attachment**: Protrudes from door_panel back face; fits into safe body trough

### door_hinge

- **Purpose**: Barrel hinge mechanism with alternating knuckles. Door knuckles (indices 1 and 3) interleave with safe body knuckles (indices 0, 2, 4) to form a complete hinge.
- **Position**: Origin at [0, 266.7, 0] (hinge center at Y = 273.05 - 6.35)
- **Bounding Box**: [0, 260.35, 0] to [228.6, 273.05, 12.7]
- **Size**: 228.6mm (W) x 12.7mm (D) x 12.7mm (H)
- **Attachment**: Attached at bottom back edge of door_panel; interleaves with safe body hinge knuckles; pin passes through all knuckles

### door_hinge_knuckle

- **Purpose**: Individual barrel segment of the hinge. Multiple knuckles form the complete hinge mechanism.
- **Position**: Centered on hinge axis, positioned along X axis
- **Size**: Diameter = 12.7mm, length varies based on knuckle count and gaps
- **Attachment**: Part of door_hinge assembly

### door_side_indents

- **Purpose**: Curved finger grip indents on the sides of the door for easier opening. Creates a smooth scalloped surface.
- **Position**: Left side at X=0, Right side at X=228.6mm
- **Vertical extent**: From halfway up (Z = 39.1mm) to top (Z = 78.2mm)
- **Size**: 1mm deep, curved profile with 20mm radius of curvature
- **Geometry**: Hull of spheres creating smooth curved transitions at top and bottom
- **Attachment**: Subtracted from door_panel sides

### door_spring_holes

- **Purpose**: Vertical holes for torsion spring legs that provide automatic door closing action. Includes slots connecting to the back wall for spring leg insertion.
- **Position**:
  - Left hole: Inside edge of door knuckle 1
  - Right hole: Inside edge of door knuckle 3
- **Size**: Diameter = 2.54mm, depth = 50.8mm
- **Attachment**: Subtracted from door body; torsion spring legs insert into these holes

## Assembly Notes

### Print Orientation

**Recommended**: Print with the front face (filleted side) facing down on the build plate.
- This orientation provides the best surface finish on the visible front face
- The back face with ridge can be printed facing up
- Support structures may be needed for the hinge knuckle overhangs

**Alternative**: The SCAD file includes a commented-out printing orientation module that rotates the door to lie flat with the front face down.

### Infill Recommendations

- **Infill**: 20-30% for good strength-to-weight ratio
- **Walls/Perimeters**: 3-4 perimeters for structural integrity
- **Top/Bottom layers**: 4-5 layers for solid surfaces

### Material Recommendations

- **PLA**: Good for prototyping; adequate strength for light use
- **PETG**: Better durability and heat resistance; recommended for regular use
- **ABS**: Best for strength and heat resistance; requires enclosed printer

### Tolerances

- Hinge pin clearance: 0.508mm (allows for thermal expansion and print variations)
- Spring hole diameter designed for standard 2.54mm (0.1 inch) spring wire
- Ridge designed with small offset to center within body trough

### Assembly with Safe Body

1. Insert hinge pin through aligned knuckles (door and body knuckles interleave)
2. Install torsion springs with legs in spring holes
3. Verify ridge fits cleanly into body trough when door is closed
4. Test door swing through full range of motion

## Changelog

| Date | Change |
|------|--------|
| 2026-01-28 | Added curved side indents for finger grip (1mm deep, 20mm curve radius, upper half of door) |
| 2026-01-28 | Replaced door_ridge with door_light_seal (positive version of trough with 0.1mm clearance, 2.8mm wide, 1mm tall) |
| 2026-01-27 | Merged front extension into door_panel (now 11.35mm thick), reduced stack height to 2mm |
| 2026-01-27 | Changed from back extension to front extension (5mm), updated grip grooves to 1mm deep x 2mm wide |
| 2026-01-26 | Initial documentation created |

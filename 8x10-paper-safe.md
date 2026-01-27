# 8x10 Paper Safe Body

## Overview

The Paper Safe is a 3D printable light-tight container designed to safely store light-sensitive photographic paper. It features an internal cavity sized to hold 8.5" x 10.5" paper with 2" of depth, an integrated light trap trough around the opening perimeter to ensure complete light sealing when closed, and a barrel hinge mechanism at the front bottom edge for door attachment. The design includes spring holes for a torsion spring to provide automatic closing action.

The body opens at the front face only, with a 0.5" solid bottom extension below the cavity for structural rigidity. All exterior edges (except the front face) and interior cavity edges are rounded with a 0.125" fillet radius for comfortable handling and easier printing.

**Stacking Feature**: The safe is designed to stack securely. A 3mm tapered foot on the bottom mates with a matching 3mm inset on the top, allowing multiple safes to be stacked with positive locking. The foot/inset have 45° sloped sides and are inset 10mm from the outer edges.

## Dimensions

| Parameter | Value | Description |
|-----------|-------|-------------|
| **Conversion** | | |
| inch_to_mm | 25.4 | Millimeters per inch |
| **Global / Shared** | | |
| fillet_radius_mm | 3.175 | Edge rounding radius (0.125") |
| wall_thickness_mm | 6.35 | Common wall thickness (0.25") |
| **outer_shell** | | |
| outer_shell_width_mm | 228.6 | Width of outer shell (9") - X dimension |
| outer_shell_depth_mm | 273.05 | Depth of outer shell (10.75") - Y dimension |
| outer_shell_height_mm | 63.5 | Height without extension (2.5") - Z dimension |
| outer_shell_bottom_extension_mm | 12.7 | Extra solid below cavity (0.5") |
| outer_shell_stack_extension_mm | 2 | Extra height on top for stacking |
| outer_shell_total_height_mm | 78.2 | Total height including extensions (3" + 2mm) |
| **inner_cavity** | | |
| inner_cavity_width_mm | 215.9 | Width of cavity (8.5") - X dimension |
| inner_cavity_depth_mm | 266.7 | Depth of cavity (10.5") - Y dimension |
| inner_cavity_height_mm | 50.8 | Height of cavity (2") - Z dimension |
| inner_cavity_wall_side_mm | 6.35 | Side wall thickness (calculated) |
| inner_cavity_wall_back_mm | 6.35 | Back wall thickness (calculated) |
| inner_cavity_wall_vert_mm | 6.35 | Top/bottom wall thickness (calculated) |
| **light_trap_trough** | | |
| light_trap_trough_depth_mm | 3.175 | Groove depth into front face (0.125") |
| light_trap_trough_width_mm | 3.175 | Groove width (0.125") |
| **hinge** | | |
| hinge_pin_diameter_mm | 3.175 | Hinge pin diameter (0.125") |
| hinge_gap_mm | 1.27 | Gap between knuckles (0.05") |
| hinge_num_knuckles | 5 | Total knuckles (alternating body/door) |
| hinge_knuckle_outer_diameter_mm | 12.7 | Knuckle barrel diameter (4x pin) |
| hinge_knuckle_radius_mm | 6.35 | Knuckle barrel radius |
| hinge_pin_clearance_mm | 0.508 | Pin hole clearance (0.02") |
| **spring** | | |
| spring_hole_diameter_mm | 2.54 | Spring leg hole diameter (0.1") |
| spring_hole_depth_mm | 50.8 | Spring hole depth (2") |
| spring_clearance_mm | 2.54 | Space for spring at hinge ends (0.1") |
| spring_under_pin_hole_diameter_mm | 2.54 | Hole diameter under pin (0.1") |
| **stacking** | | |
| stack_height_mm | 2 | Height of foot and depth of inset |
| stack_inset_mm | 10 | Inset from outer edges at wider end |
| stack_slope_degrees | 45 | Slope angle of foot/inset sides |
| stack_corner_radius_mm | 3.175 | Corner rounding (matches fillet) |
| stack_tolerance_mm | 0.5 | Tolerance added to inset for fit |
| **render** | | |
| render_resolution | 50 | $fn value for smooth curves |

## Component Diagram

### Top View (looking down, -Z)

```
                        +Y (back)
                           ^
                           |
    +----------------------+----------------------+
    |                                             |
    |    +-----------------------------------+    |
    |    |                                   |    |
    |    |                                   |    |
    |    |                                   |    |
    |    |        INNER CAVITY               |    |
    |    |        215.9 x 266.7 mm           |    |
    |    |        (8.5" x 10.5")             |    |
    |    |                                   |    |
    |    |                                   |    |
    |    |                                   |    |
    |    +-----------------------------------+    |
    |              LIGHT TRAP TROUGH              |
    +=====+=====+=====+=====+=====+=====+=====+===+  --> +X (right)
    [ K0 ]     [ K2 ]     [ K4 ]  <-- Body hinge knuckles
          [ K1 ]     [ K3 ]       <-- Door hinge knuckles (not shown)
   /
  Origin [0,0]

  Outer shell: 228.6 x 273.05 mm (9" x 10.75")
  Hinge extends forward from front face
```

### Side View (looking from right, -X)

```
        +Z (up)
           ^
           |
    +------+--------------------------------------------+  Z = 76.2
    |      |          WALL (top)                        |
    |      +--------------------------------------------+  Z = 69.85
    |      |                                            |
    |      |                                            |
    |      |          INNER CAVITY                      |
    |      |          50.8 mm (2") high                 |
    |      |                                            |
    |      |                                            |
    |      +--------------------------------------------+  Z = 19.05
    |      |          WALL (bottom)                     |
    +------+--------------------------------------------+  Z = 12.7
    |      |          BOTTOM EXTENSION                  |
    +------+=====+--------------------------------------+  Z = 0   --> +Y (back)
           |  O  |  <-- Hinge knuckle (side view)
           +-----+
              ^
              Hinge pin center at Z = 6.35

    Y = 0                   Y = 273.05    Y = 285.75
    (back)                  (front face)  (hinge front)
```

### Front View (looking from front, -Y)

```
        +Z (up)
           ^
           |
    +------+----------------------------------------------+  Z = 76.2
    |      |                                              |
    |      |   +--------------------------------------+   |
    |      |   |     LIGHT TRAP TROUGH               |   |
    |      |   |   +------------------------------+  |   |
    |      |   |   |                              |  |   |  Z = 69.85
    |      |   |   |                              |  |   |
    |      |   |   |      OPENING TO CAVITY       |  |   |
    |      |   |   |      (front face open)       |  |   |
    |      |   |   |                              |  |   |
    |      |   |   |                              |  |   |
    |      |   |   +------------------------------+  |   |  Z = 19.05
    |      |   |     LIGHT TRAP TROUGH               |   |
    |      |   +--------------------------------------+   |
    +------+----------------------------------------------+  Z = 12.7
    |                  BOTTOM EXTENSION                   |
    +==O===+====+===O===+====+===O===+====+===O===+====O==+  Z = 0   --> +X (right)
       K0        K1        K2        K3        K4
       ^                                        ^
       Body knuckles (even)    Door knuckles (odd, not shown)

    X = 0                                      X = 228.6

    Outer width: 228.6 mm (9")
    Opening width: 215.9 mm (8.5")
```

## Components

### outer_shell

- **Purpose**: Main exterior enclosure providing structural integrity and protection from light
- **Position**: Origin [0, 0, 0] (front-left-bottom corner)
- **Bounding Box**: [0, 0, 0] to [228.6, 273.05, 76.2]
- **Size**: 228.6 x 273.05 x 76.2 mm (9" x 10.75" x 3")
- **Features**:
  - Rounded corners on back, sides, top, and bottom (fillet_radius = 3.175 mm)
  - Sharp corners at front face for flush door interface
  - Includes 12.7 mm (0.5") bottom extension for rigidity

### inner_cavity

- **Purpose**: Hollow interior space to hold photographic paper
- **Position**: Origin [6.35, 6.35, 19.05] (offset by wall thickness + bottom extension)
- **Bounding Box**: [6.35, 6.35, 19.05] to [222.25, 273.05+, 69.85]
- **Size**: 215.9 x 266.7+ x 50.8 mm (8.5" x 10.5"+ x 2")
- **Features**:
  - Rounded interior edges (fillet_radius = 3.175 mm)
  - Opens at front face (extends past Y = 273.05)
  - Sized for standard 8.5" x 10.5" photo paper
- **Attachment**: Subtracted from outer_shell

### light_trap_trough

- **Purpose**: Groove around opening perimeter that interfaces with door tongue for light sealing
- **Position**: Front face at Y = 273.05, centered in wall thickness
- **Bounding Box**: Ring shape around opening
  - X: ~1.59 to ~227.01 mm
  - Z: ~14.27 to ~61.93 mm (above bottom extension)
- **Size**: 3.175 mm wide x 3.175 mm deep groove
- **Features**:
  - Rounded corners matching the overall fillet radius
  - Creates labyrinth seal when door tongue is inserted
- **Attachment**: Subtracted from outer_shell front face

### body_hinge

- **Purpose**: Barrel hinge knuckles attached to body for door rotation
- **Position**: Origin [0, 273.05, 0] (front-left-bottom of hinge)
- **Bounding Box**: [0, 273.05, 0] to [228.6, 285.75, 12.7]
- **Size**: 228.6 x 12.7 x 12.7 mm
- **Features**:
  - 3 knuckles (indices 0, 2, 4) for body
  - 2 knuckles (indices 1, 3) reserved for door
  - Pin hole diameter: 3.175 mm + 0.508 mm clearance
  - Solid fill behind each knuckle connecting to main body
  - Spring clearance applied to inner edges of end knuckles
- **Attachment**: Unioned with outer_shell at front bottom edge

### body_spring_holes

- **Purpose**: Holes for torsion spring legs to provide automatic closing force
- **Position**: At front face and hinge area
- **Features**:
  - 2 spring holes entering from front face into body at hinge center height
  - 2 additional holes under the hinge pin aligned with door spring holes
  - Hole diameter: 2.54 mm (0.1")
  - Hole depth: 50.8 mm (2")
- **Attachment**: Subtracted from body_hinge and outer_shell

### stack_foot

- **Purpose**: Tapered foot on bottom for secure stacking
- **Position**: Origin [12, 12, -2] (extends below main body)
- **Bounding Box**: [12, 12, -2] to [216.6, 261.05, 0]
- **Size**: 204.6 x 249.05 x 2 mm at base, expanding to 208.6 x 253.05 at top
- **Features**:
  - Base (Z=-2mm): inset 12mm from outer edges (smaller, narrower end)
  - Top (Z=0): inset 10mm from outer edges (larger, flush with body)
  - 45° outward slope from bottom to top
  - Rounded corners matching body fillet radius
- **Attachment**: Unioned with outer_shell, extends below Z=0

### stack_inset

- **Purpose**: Recessed area on top to receive foot from stacked safe above
- **Position**: Origin [9.5, 9.5, 75.7] (top of body, with tolerance)
- **Bounding Box**: [9.5, 9.5, 75.7] to [219.1, 263.55, 78.2]
- **Size**: Matches foot shape plus 0.5mm tolerance on all dimensions
- **Features**:
  - Top (Z=78.2): inset 9.5mm from outer edges (10mm - 0.5mm tolerance)
  - Bottom (Z=75.7): inset 11.5mm from outer edges (12mm - 0.5mm tolerance)
  - Depth: 2.5mm (2mm + 0.5mm tolerance)
  - 45° inward slope matching foot angle
  - Rounded corners matching body fillet radius
  - 0.5mm tolerance on all dimensions for easy stacking
- **Attachment**: Subtracted from outer_shell at top

### paper_safe (main assembly module)

- **Purpose**: Complete body assembly combining all components
- **Position**: Origin [0, 0, 0] (main body), foot extends to Z=-2
- **Bounding Box**: [0, 0, -2] to [228.6, 285.75, 78.2]
- **Size**: 228.6 x 285.75 x 80.2 mm (including foot)
- **Construction**:
  1. outer_shell - inner_cavity - light_trap_trough
  2. + body_hinge
  3. + stack_foot
  4. - body_spring_holes
  5. - stack_inset

## Assembly Notes

### Print Orientation

- **Recommended**: Print with the back face (Y=0) facing down on the build plate
- **Alternative**: Print with the bottom (Z=0) facing down if your printer supports the overhangs
- The barrel hinge may require supports if printed with front face down

### Infill

- **Walls**: 3-4 perimeters recommended for light-tightness
- **Infill**: 15-25% is sufficient for structural integrity
- **Top/Bottom layers**: 4-5 layers minimum to ensure light-tight surfaces

### Material Recommendations

- **Primary**: PLA - Easy to print, sufficient for indoor use
- **Alternative**: PETG - Better impact resistance and heat tolerance
- **Premium**: ASA - UV resistant for long-term storage
- **Color**: Black or dark colors recommended for additional light blocking

### Post-Processing

1. Check for any light leaks by placing a bright light inside in a dark room
2. If leaks are found, apply black acrylic paint or tape to affected areas
3. Sand any rough edges on the light trap trough for smooth door insertion
4. Insert hinge pin (3.175 mm / 0.125" diameter rod) through all knuckles
5. Install torsion spring with legs in spring holes for automatic closing

### Hardware Required

- 1x Hinge pin: 3.175 mm (1/8") diameter, ~240 mm length
- 1x Torsion spring: Appropriately sized for spring holes
- Door component (separate SCAD file)

## Changelog

| Date | Change |
|------|--------|
| 2026-01-26 | Initial documentation created |

# Common Dimensions

## Overview

Shared dimension constants and parameters used by both `8x10-paper-safe.scad` and `8x10-paper-safe-door.scad`. This file centralizes all measurements to ensure consistency between the body and door components.

## Usage

Import in OpenSCAD files with:
```openscad
include <common.scad>
```

Note: Use `include` (not `use`) because this file defines variables, not just modules/functions.

## Dimensions

| Parameter | Value | Description |
|-----------|-------|-------------|
| **Unit Conversion** | | |
| inch_to_mm | 25.4 | Millimeters per inch |
| **Outer Shell** | | |
| outer_width_mm | 228.6 | Total width (9") |
| outer_depth_mm | 273.05 | Total depth (10.75") |
| outer_height_mm | 63.5 | Height without extension (2.5") |
| bottom_extension_mm | 12.7 | Extra solid below cavity (0.5") |
| stack_extension_mm | 2 | Extra height on top for stacking |
| total_height_mm | 78.2 | Full height including extensions (3" + 2mm) |
| **Inner Cavity** | | |
| inner_width_mm | 215.9 | Interior width (8.5") |
| inner_depth_mm | 266.7 | Interior depth (10.5") |
| inner_height_mm | 50.8 | Interior height (2") |
| **Wall Thicknesses** | | |
| wall_side_mm | 6.35 | Side wall thickness |
| wall_back_mm | 6.35 | Back wall thickness |
| wall_vert_mm | 6.35 | Top/bottom wall thickness |
| wall_thickness_mm | 6.35 | Common wall thickness (0.25") |
| **Fillet/Rounding** | | |
| fillet_radius_mm | 3.175 | Edge rounding radius (0.125") |
| **Light Trap Trough** | | |
| trough_depth_mm | 3.175 | Groove depth (0.125") |
| trough_width_mm | 3.175 | Groove width (0.125") |
| trough_side_center_mm | 1.5875 | Trough center in side wall |
| trough_vert_center_mm | 1.5875 | Trough center in vertical wall |
| **Hinge** | | |
| hinge_pin_diameter_mm | 3.175 | Hinge pin diameter (0.125") |
| hinge_gap_mm | 1.27 | Gap between knuckles (0.05") |
| hinge_num_knuckles | 5 | Total knuckles (body: 0,2,4; door: 1,3) |
| hinge_knuckle_outer_diameter_mm | 12.7 | Knuckle outer diameter |
| hinge_knuckle_radius_mm | 6.35 | Knuckle radius |
| hinge_pin_clearance_mm | 0.508 | Pin hole clearance (0.02") |
| **Spring** | | |
| spring_hole_diameter_mm | 2.54 | Spring hole diameter (0.1") |
| spring_hole_depth_mm | 50.8 | Spring hole depth (2") |
| spring_clearance_mm | 2.54 | Space for spring at hinge ends (0.1") |
| **Stacking** | | |
| stack_height_mm | 2 | Height of foot and depth of inset |
| stack_inset_mm | 10 | Inset from outer edges at wider end |
| stack_slope_degrees | 45 | Slope angle of foot sides |
| stack_corner_radius_mm | 3.175 | Corner rounding (matches fillet) |
| stack_tolerance_mm | 0.5 | Tolerance added to inset for fit |
| **Door Panel** | | |
| door_panel_thickness_mm | 6.35 | Door panel thickness (0.25") |
| door_panel_fillet_mm | 3.175 | Door corner rounding (0.125") |
| door_front_extension_mm | 5 | Extension in front of door panel |
| **Door Grip Grooves** | | |
| door_groove_depth_mm | 1 | Depth of grip grooves |
| door_groove_width_mm | 2 | Width of grip grooves |
| door_groove_height_ratio | 0.5 | Grooves extend from top to halfway |
| **Door Ridge** | | |
| door_ridge_width_mm | 2.54 | Sealing ridge width (0.1") |
| door_ridge_depth_mm | 2.54 | Ridge depth into trough (0.1") |
| door_ridge_offset_mm | 0.3175 | Ridge offset to center in trough |
| **CSG Constants** | | |
| csg_epsilon_mm | 0.01 | Small offset for boolean operations |
| hull_slice_thickness_mm | 0.01 | Thin slice for hull operations |
| **Debug Constants** | | |
| debug_axes_length_mm | 50 | Default debug axes length |
| debug_axes_radius_mm | 1 | Debug axes cylinder radius |
| debug_axes_resolution | 16 | $fn for debug axes |
| exploded_separation_mm | 30 | Default exploded view separation |
| **Render Resolution** | | |
| render_resolution | 50 | $fn value for smooth curves |

## Component Diagram

### Cross Section (Side View)

```
        +Z (up)
           ^
           |
    +------+------------------+
    |      |                  |  outer_height_mm (63.5)
    |  +---+---------------+  |
    |  |   inner cavity    |  |  inner_height_mm (50.8)
    |  |                   |  |
    |  +-------------------+  |
    |      wall_vert_mm       |
    +-------------------------+
    |  bottom_extension_mm    |  (12.7)
    +-------------------------+----> +Y (back)

    |<-- wall_side_mm (6.35) -->|
```

### Top View

```
        +Y (back)
           ^
           |
    +------+------------------+
    |                         |
    |  +-------------------+  |  wall_back_mm (6.35)
    |  |                   |  |
    |  |   inner cavity    |  |  inner_depth_mm (266.7)
    |  |                   |  |
    |  |                   |  |
    |  +-------------------+  |
    |      [trough]           |  <- opening with light trap
    +-------------------------+----> +X (right)

    |<----- outer_width_mm (228.6) ----->|
```

## Changelog

| Date | Change |
|------|--------|
| 2026-01-27 | Changed stack height from 3mm to 2mm |
| 2026-01-27 | Changed door_back_extension_mm to door_front_extension_mm, updated door groove dimensions (1mm deep, 2mm wide) |
| 2026-01-26 | Initial creation - extracted from 8x10-paper-safe.scad and 8x10-paper-safe-door.scad |

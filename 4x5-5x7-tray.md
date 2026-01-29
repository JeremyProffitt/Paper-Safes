# 4x5 and 5x7 Paper Tray

## Overview

A solid tray designed to fit inside the 8x10 paper safe, providing organized storage for 4x5 inch and 5x7 inch photographic paper. The tray is 3/4 the height of the paper safe interior, with paper cutouts going through the full height for easy access via finger grip cutouts on the sides.

**Key Features:**
- Fits inside 8x10 paper safe with 2mm side clearance and 5mm front/back clearance
- Base at 3/4 of paper safe inner height (38.1mm)
- Two paper slots: 4x5 inch (front) and 5x7 inch (back), both centered
- Semicircular finger grips on left and right sides of each cutout
- Rounded corners throughout for smooth handling

## Dimensions

| Parameter | Value | Description |
|-----------|-------|-------------|
| **Tray Outer Dimensions** | | |
| tray_width_mm | 211.9 | Tray width (inner_width - 4mm clearance) |
| tray_depth_mm | 256.7 | Tray depth (inner_depth - 10mm clearance) |
| tray_height_mm | 38.1 | Tray height (3/4 of inner_height) |
| tray_side_clearance_mm | 2 | Clearance on left and right sides |
| tray_end_clearance_mm | 5 | Clearance on front and back |
| **Tray Construction** | | |
| cutout_floor_thickness_mm | 5 | Solid material floor beneath paper cutouts |
| tray_edge_radius_mm | 3 | Radius for rounding the top and bottom edges |
| **4x5 Paper Cutout (rotated)** | | |
| paper_4x5_width_mm | 127 | 5 inches (along X) |
| paper_4x5_depth_mm | 101.6 | 4 inches (along Y) |
| **5x7 Paper Cutout (rotated)** | | |
| paper_5x7_width_mm | 177.8 | 7 inches (along X) |
| paper_5x7_depth_mm | 127 | 5 inches (along Y) |
| **Finger Grips** | | |
| finger_grip_radius_mm | 15 | Radius of semicircular finger grips |
| **Layout** | | |
| front_margin_mm | 18 | Margin from front edge of tray |
| cutout_gap_mm | 5 | Gap between the two paper cutouts |

## Component Diagram

### Top View (looking down, -Z)

```
        +Y (back)
           ^
           |
    +------+------------------------------------------+------+
    |      |                                          |      |
    |      |          +---------------------+         |      |
    |      |         O|                     |O        |      |
    |      |          |        5x7          |         |      |
    |      |          |      178x127        |         |      |
    |      |         O|                     |O        |      |
    |      |          +---------------------+         |      |
    |      |                                          |      |
    |      |                  gap                     |      |
    |      |                                          |      |
    |      |            +-----------+                 |      |
    |      |           O|           |O                |      |
    |      |            |    4x5    |                 |      |
    |      |            |  127x102  |                 |      |
    |      |           O|           |O                |      |
    |      |            +-----------+                 |      |
    |      |                                          |      |
    +------+------------------------------------------+------+  --> +X (right)
   /
  Origin [0,0]

  Legend:
  O = Finger grip (15mm radius semicircle, left/right sides only)
  gap = 10mm between cutouts
  4x5 at front, 5x7 at back, both centered
  Outer dimensions: 211.9 x 256.7 mm
```

### Side View (looking from right, -X)

```
        +Z (up)
           ^
           |
     38.1  +--+--------+----------------+---------+--+
           |  |        |                |         |  |
           |  |  4x5   |     SOLID      |   5x7   |  |
           |  | cutout |                |  cutout |  |
           |  |        |                |         |  |
         0 +--+--------+----------------+---------+--+-------> +Y (back)
              |<------------- 256.7mm -------------->|

  Legend:
  Cutouts go through entire tray height (38.1mm)
  Solid block between and around cutouts
```

### Front View (looking from front, -Y)

```
        +Z (up)
           ^
           |
     38.1  +--+--+-------+--+--+-----------+--+------+--+
           |  |  |       |  |  |           |  |      |  |
     35.1  +--+  | 4x5   |  +  |    5x7    |  +------+--+
           |  |  |cutout |  |  |   cutout  |  |      |  |
           |  |  |       |  |  |           |  |      |  |
           |  +--+-------+--+--+-----------+--+      |  |
           |  |                                      |  |
         0 +--+--------------------------------------+--+-------> +X (right)
           0  |<--------------- 211.9mm ------------>| 211.9

  Legend:
  Cutouts go through the floor for paper access
  Walls extend full height
```

## Components

### tray_body

- **Purpose**: Solid tray block with paper cutouts (leaving 5mm floor)
- **Position**: Origin at [0, 0, 0]
- **Bounding Box**: [0, 0, 0] to [211.9, 256.7, 38.1]
- **Features**: Solid block with 3mm rounded corners throughout, 5mm solid floor beneath cutouts, 3mm rounded edges on both top and bottom (all 8 horizontal edges where top/bottom faces meet the side walls)

### paper_cutout (4x5)

- **Purpose**: Rectangular opening for 4x5 inch paper with finger grips
- **Position**: Front of tray, centered horizontally
- **Size**: 127mm x 101.6mm (landscape orientation) with sharp corners
- **Finger grips**: 15mm radius semicircles on left and right edges

### paper_cutout (5x7)

- **Purpose**: Rectangular opening for 5x7 inch paper with finger grips
- **Position**: Back of tray, centered horizontally
- **Size**: 177.8mm x 127mm (landscape orientation) with sharp corners
- **Finger grips**: 15mm radius semicircles on left and right edges

### grab_tab

- **Purpose**: Handle for easy gripping and removal of tray
- **Position**: Front center of tray, extends inward from front edge
- **Size**: 50mm wide x 12mm deep x 15mm tall
- **Features**: Rounded corners for comfortable gripping, positioned in upper part of front face

## Assembly Notes

### Print Orientation

**Recommended**: Print with base on build plate (as designed).
- Solid construction requires no supports
- Cutouts print cleanly as vertical walls

### Infill Recommendations

- **Infill**: 15-20% for adequate strength
- **Walls/Perimeters**: 3 perimeters for durability
- **Top/Bottom layers**: 4 layers for solid floor

### Material Recommendations

- **PLA**: Good for general use
- **PETG**: Better durability, recommended for frequent use
- **Black material**: Recommended to prevent light leaks and fogging

### Fit Inside Paper Safe

The tray is designed to slide easily into the paper safe:
- 2mm clearance on each side allows for easy insertion/removal
- 5mm clearance front/back provides grip space
- Tray sits on the bottom of the cavity

### Usage

1. Load 4x5 paper in the left cutout
2. Load 5x7 paper in the right cutout
3. Use finger grips to lift paper from any side
4. Slide tray into paper safe
5. Close door for light-tight storage

## Changelog

| Date | Change |
|------|--------|
| 2026-01-29 | Added 3mm rounded edges on top and bottom (all 8 horizontal edges) |
| 2026-01-28 | Added capsule-shaped indent on front (4 inches, 2mm inset from edges) |
| 2026-01-28 | Set 4x5 at 18mm from front, 5x7 at 5mm after 4x5, both centered left-right |
| 2026-01-28 | Added 5mm solid floor beneath paper cutouts |
| 2026-01-28 | Rounded bottom-left and bottom-right corners to match paper safe cavity rounding |
| 2026-01-28 | Changed to solid tray with cutouts through full height |
| 2026-01-28 | Removed front/back finger grips, keeping only left/right sides |
| 2026-01-28 | Moved 5x7 to back, 4x5 to front, both centered horizontally |
| 2026-01-28 | Rotated paper slots 90 degrees to landscape orientation |
| 2026-01-28 | Initial design created |

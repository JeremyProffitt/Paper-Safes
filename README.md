# Paper Safes

OpenSCAD designs for light-tight paper safes used to store photographic paper. These designs are intended for 3D printing.

## Features

- Light-tight construction with light trap trough
- Barrel hinge mechanism for smooth door operation
- Torsion spring support for automatic door closing
- Designed for standard photographic paper sizes
- Interior trays for organizing smaller paper sizes

## Designs

### 8x10 Paper Safe Body

| Front View | Rear View |
|------------|-----------|
| ![Front](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/8x10-paper-safe_front.png) | ![Rear](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/8x10-paper-safe_rear.png) |

The main body of the paper safe featuring:
- Outer shell with filleted corners
- Inner cavity sized for photographic paper
- Light trap trough along the opening edge
- Integrated barrel hinge knuckles (positions 0, 2, 4)
- Spring mounting holes for torsion spring

**Documentation**: [8x10-paper-safe.md](8x10-paper-safe.md)

**Download STL**: [8x10-paper-safe.stl](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/8x10-paper-safe.stl)

---

### 8x10 Paper Safe Door

| Front View | Rear View |
|------------|-----------|
| ![Front](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/8x10-paper-safe-door_front.png) | ![Rear](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/8x10-paper-safe-door_rear.png) |

Bottom-hinged door that mates with the paper safe body:
- Flat panel with filleted corners
- U-shaped sealing ridge on back face
- Interleaved barrel hinge knuckles (positions 1, 3)
- Spring mounting holes aligned with body

**Documentation**: [8x10-paper-safe-door.md](8x10-paper-safe-door.md)

**Download STL**: [8x10-paper-safe-door.stl](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/8x10-paper-safe-door.stl)

---

### 4x5 and 5x7 Paper Tray

| Front View | Rear View |
|------------|-----------|
| ![Front](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/4x5-5x7-tray_front.png) | ![Rear](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/4x5-5x7-tray_rear.png) |

Interior tray that fits inside the 8x10 paper safe for organizing smaller paper sizes:
- Holds 4x5 inch (front) and 5x7 inch (back) paper, both centered
- Semicircular finger grips on left and right sides of each cutout
- 2mm side clearance, 5mm front/back clearance
- Floor at 3/4 height of paper safe interior

**Documentation**: [4x5-5x7-tray.md](4x5-5x7-tray.md)

**Download STL**: [4x5-5x7-tray.stl](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/4x5-5x7-tray.stl)

---

## Building

### Prerequisites

- [OpenSCAD](https://openscad.org/) installed and available in PATH

### Generate STL and Preview Images

**Linux/macOS:**
```bash
./build.sh
```

**Windows:**
```batch
build.bat
```

Generated files will be placed in the `build/` directory.

## Assembly

1. Print both the paper safe body and door
2. Insert a hinge pin (diameter specified in documentation) through the barrel hinge
3. Install torsion spring in the spring holes
4. Test door operation and adjust spring tension as needed

## License

See [LICENSE](LICENSE) for details.

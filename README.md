# Paper Safes

OpenSCAD designs for light-tight paper safes used to store photographic paper. These designs are intended for 3D printing.

## Features

- Light-tight construction with light trap trough
- Barrel hinge mechanism for smooth door operation
- Torsion spring support for automatic door closing
- Designed for standard photographic paper sizes

## Designs

### Paper Safe Body

| Front View | Rear View |
|------------|-----------|
| ![Front](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/paper_safe_front.png) | ![Rear](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/paper_safe_rear.png) |

The main body of the paper safe featuring:
- Outer shell with filleted corners
- Inner cavity sized for photographic paper
- Light trap trough along the opening edge
- Integrated barrel hinge knuckles (positions 0, 2, 4)
- Spring mounting holes for torsion spring

**Documentation**: [paper_safe.md](paper_safe.md)

**Download STL**: [paper_safe.stl](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/paper_safe.stl)

---

### Door

| Front View | Rear View |
|------------|-----------|
| ![Front](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/door_front.png) | ![Rear](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/door_rear.png) |

Bottom-hinged door that mates with the paper safe body:
- Flat panel with filleted corners
- U-shaped sealing ridge on back face
- Interleaved barrel hinge knuckles (positions 1, 3)
- Spring mounting holes aligned with body

**Documentation**: [door.md](door.md)

**Download STL**: [door.stl](https://github.com/JeremyProffitt/Paper-Safes/releases/latest/download/door.stl)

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

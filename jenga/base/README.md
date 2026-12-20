# Jenga base and piece (CAD)

Base designed in SolidWorks to hold the Jenga tower on the perforated plate of the robot cell, and the
model of the Jenga piece.

## Files

| File | What it is |
|---|---|
| `Jenga Base.SLDPRT` | Original SolidWorks part of the base |
| `Jenga Base.3MF` | Export for 3D printing |
| `jenga_base.stl` | Same mesh as the 3MF, as STL (converted, same coordinates) |
| `jenga_pieza.SLDPRT` | Original SolidWorks part of the Jenga piece |
| `jenga_pieza.stl` | Piece as a plain 75 × 25 × 15 mm block, Z up (made from the dimensions) |
| `jenga_pieza_simulador.step` | Piece used in the RC+ simulator. The simulator takes the file's Y axis as vertical, so the 15 mm height is along Y |

## Base

| Item | Value |
|---|---|
| Overall size | 120 × 95.684 × 14 mm |
| Opening for the tower | 76 × 76 mm (one Jenga floor is 75 × 76.5 mm) |
| Opening position | 22 mm and 9.842 mm from the corner used as the Local origin |
| Fixing | Two screws in the perforated plate, 5 holes apart (holes every 2 cm), in a line going away from the robot |

In the robot programs the base is described by its **Local**: origin at the corner of the plate closest to
the robot, Z up, tower growing towards +X and −Y, with `OffsetX = 22` and `OffsetY = −9.842` to the
opening. The Local values of the real cell are in [`../../config/`](../../config/).

## Piece

Standard Jenga piece: 75 × 25 × 15 mm. Three pieces per floor, with 0.5 mm between them in the programs
(`Holgura`), and each floor turned 90° from the one below.

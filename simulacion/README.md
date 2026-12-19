# 3D simulator scene

Scene of the EPSON RC+ 5.0 simulator cell used by the simulator versions of
**pick and place** ([`pick-and-place/simulador/`](../pick-and-place/simulador/)) and **stacking**
([`stacking/simulador/`](../stacking/simulador/)).

**View it in 3D:** [`simulacion.html`](../simulacion.html) (on the project website). It shows the cell with the
real models and animates each program's path step by step, with the SPEL+ line being executed.

## Files

| File | What it is |
|---|---|
| `modelos/*.step` | Original models loaded into the RC+ simulator (as CAD objects) |
| `modelos/*.glb` | The same models converted for viewing in the browser |
| `pick_and_place_rcplus.mp4` | Video of the pick and place in the RC+ simulator (real C3-A600S model, virtual controller timing, 64.9 s cycle), made with *Create Movie* |

| Model | Use in the scene |
|---|---|
| `Infeed_Fixture` | Infeed with the token and block stacks (60 mm pins) |
| `Alignment_Fixture` | Alignment station |
| `Part_Tray` | Tray with 3 slots for tokens and 3 for blocks |
| `Token`, `Block` | Pieces 6 mm high |
| `EOAT_Assembly_Suction` | Suction cup mounted on the flange (tip at 95.17 mm, `Tool 1`) |

## Positions

The robot (C3-A600S) is in the scene at **(80, −70, 0)**, so
`robot coordinate = scene coordinate − (80, −70, 0)`.
The origin of each fixture is on the top face of its plate, at Z = 10 (the plate is 10 mm thick).

### Pick and place

| Object | Scene X, Y, Z (mm) | Robot X, Y, Z (mm) | Z rotation | Local |
|---|---|---|---|---|
| C3-A600S robot | 80, −70, 0 | 0, 0, 0 | 0° | — |
| Infeed Fixture | 331.667, 316.111, 10 | 251.667, 386.111, 10 | 180° | 2 |
| Alignment Fixture | −140.556, 265.0, 10 | −220.556, 335.0, 10 | 0° | 1 |
| Part Tray | 21.667, 368.0, 10 | −58.333, 438.0, 10 | 0° | 3 |
| 3 tokens (stack) | 289.167, 302.951, 10 / 16 / 22 | 209.167, 372.951, … | — | — |
| 3 blocks (stack) | 297.167, 278.611, 10 / 16 / 22 | 217.167, 348.611, … | 180° | — |

The Locals are defined by the program itself (`Local 1`, `Local 2`, `Local 3`), with the Z axis inverted.

### Stacking

| Object | Scene X, Y, Z (mm) | Robot X, Y, Z (mm) |
|---|---|---|
| Infeed Fixture | 331.667, 316.111, 10 (180° rotation) | 251.667, 386.111, 10 |
| 6 blocks (stack) | 304, 269, from Z = 10 | 224, 339, from Z = 10 |
| 6 tokens (stack) | 289.167, 302.951, from Z = 10 | 209.167, 372.951, from Z = 10 |
| Tower (on the table) | 330, 190, 0 | 250, 260, 0 |

Values from [`stacking/simulador/Config.inc`](../stacking/simulador/Config.inc). The infeed position
was deduced from the token stack, which falls exactly in its slot; the program's block stack ends up about
12 mm outside the fixture's block slot.

## Rebuilding the scene in RC+

1. Open the project (`PickAndPlaceSimu` or `TorreBloques`) and open the simulator.
2. Place the C3-A600S robot at (80, −70, 0).
3. Add each `.step` as a CAD object with the position and rotation from the table. The simulator takes the STEP's Y axis as vertical, so also give each object an **X rotation of −90°** so it sits flat.
4. In *Hand*, load `EOAT_Assembly_Suction.step` on the flange and define `Tool 1` = (0, 0, 95.17).
5. For stacking, add the pieces (`Token.step`, `Block.step`) to the stacks.

The simulator keeps a single scene per virtual controller (`C:\EpsonRC50\simulator\<controller>\SimObjects.dat`).
Since 2026-12-14 that scene is the pick and place cell (fixtures, 3 tokens and 3 blocks). The previous Jenga tower scene was saved as `SimObjects_jenga_backup.dat`, in the same folder.

## What is not exact in the 3D view

- The total duration of each animation is the one measured in RC+ (pick and place 64.9 s, stacking 106 s); the split between moves is approximate.

- The arm is a simplified C3 model with approximate dimensions; the pose is computed only to draw it.
- Moves are interpolated in straight lines.
- When the program pushes the piece in the alignment station, the view does not move it.

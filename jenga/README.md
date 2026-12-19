# Jenga

Standard piece: 75 × 25 × 15 mm, 3 per level. Each level is rotated 90° from the one below.

| Folder | What it does |
|---|---|
| [`armar-torre/`](armar-torre/) | Builds the tower from scratch, picking each piece from above |
| [`sacar-piezas/`](sacar-piezas/) | Removes the center piece of floors 5, 6 and 7 with the horizontal nozzle |
| [`experimental-jugar/`](experimental-jugar/) | Remove 6 pieces and place them on top. Unfinished |

`puntos.csv` is the current points file of the project, shared by the three versions.

## Building the tower

The height is set with `NumNiveles` (18 levels = 54 pieces = 270 mm). Center position of piece `i` (0, 1, 2) relative to `Jenga_Base`, with `paso = 25 + 0.5 mm`:

| Level (from 0) | X | Y | U rotation |
|---|---|---|---|
| Even | 37.5 | −(12.5 + i × paso) | 0° |
| Odd | 12.5 + i × paso | −37.5 | 90° |

The height of the top face is `(level + 1) × 15 mm`.

- `ModoPick = 1`: the operator puts the piece on the nozzle and presses *Continue*.
- `ModoPick = 2`: the robot picks 3 pieces placed together and asks for a refill.
- `NivelInicial` and `PosInicial`: let you continue a half-built tower.

**Before using it:**
- The file says `Tool 8`, but the current project points are for `Tool 1`. Change that line if you use `Tool 1`.
- `LocalTorre = 4` is only shown on screen. The Local that counts is the one of the `Jenga_Base` point, which is currently 1.
- `ZViaje` takes the height of `Retract_Safe`. It has to be above the finished tower.

## Removing pieces

At start it asks for the tower height (8 to 18 floors) and the direction of the last floor (X or Y). Then, for each piece, it applies suction to the end, pulls in a straight line and releases it away from the tower.

- Floors in X: removed from the **front**, with `Ori_Frente`.
- Floors in Y: removed from the **right**, with `Ori_Derecha`. That point has not been taught yet, so `DerechaLista = False` and those pieces are skipped.

The tower uses `Local 2`, with its origin at the corner of the base plate. The tower opening is at X 9.842, Y −22.

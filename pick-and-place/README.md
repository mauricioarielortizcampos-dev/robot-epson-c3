# Pick and place

> **Earlier version.** The current program, run on the real robot, is in [`../pick-and-place-stacking/`](../pick-and-place-stacking/).

Moves 3 tokens and then 3 blocks from the infeed to the tray, passing through the alignment station.

1. **Infeed:** picks the top piece of the stack. The height drops 6 mm for each piece removed.
2. **Align:** drops the piece in the fixture, settles it and picks it up again centered.
3. **Tray:** places it in its slot. The slots are 30 mm apart in X.

## Files

- `Program.prg`: complete program.
- `puntos.csv`: project points. The program uses the seven listed below.
- `simulador/Program.prg`: version for the RC+ simulator (project `PickAndPlaceSimu`). It defines Locals 1–3, `Tool 1` (suction cup at 95.17 mm) and the station points inside the program, measured on the STEP models of the scene. It uses `Retract_Safe` from `simulador/puntos.csv`.
- `simulador/puntos.csv`: points of the simulator project.

| Point | Local | Use |
|---|---|---|
| `Retract_Safe` | 1 | Safe position |
| `Infeed_Token`, `Infeed_Block` | 1 | Bottom piece of each stack |
| `Align_Token`, `Align_Block` | 2 | Alignment station |
| `Tray_Token`, `Tray_Block` | 3 | Tray slot 0 |

In Locals 1, 2 and 3 the Z axis points **up**.

## Parameters

| Variable | Value | Meaning |
|---|---|---|
| `Tokens`, `Blocks` | 2 | Index of the last piece: 2, 1, 0 = 3 pieces |
| `TokenHeight`, `BlockHeight` | 6.0 | Height of each piece in mm |

## To check

In `Alignment_Block`, the line `Move Align_Block +X(-5) -Z(5)` goes 5 mm below the taught point, while the other retreats use `+Z`. It is worth checking at low speed that this is intentional.

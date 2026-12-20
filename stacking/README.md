# Stacking: tower of blocks and tokens

> **Earlier version.** The current program, run on the real robot, is in [`../pick-and-place-stacking/`](../pick-and-place-stacking/).

Builds a tower alternating block and token until both stacks are empty: 6 + 6 pieces of 6 mm, 72 mm in total.

## Files

| File | What it does |
|---|---|
| `Config.inc` | Point numbers, tool output, number and height of the pieces, speeds |
| `Main.prg` | `main` (full cycle) and `ProbarPuntos` (visits each point slowly) |
| `Stacking.prg` | Pick, place and alternating sequence |
| `puntos.csv` | Project points |
| `simulador/` | Version with fixed coordinates for the simulator (C3-A600S). It also uses the `Retract_Safe` point |

## Points to teach

| Point | Label | How to teach it |
|---|---|---|
| P0 | `Retract_Safe` | Rest position, high and clear of everything |
| P10 | `Bloque_Arriba` | Top block with the stack **full** |
| P11 | `Ficha_Arriba` | Top token with the stack **full** |
| P12 | `Torre_Base` | A block resting where the tower goes |

The P10–P12 values in `puntos.csv` come from the simulator: they must be taught again on the real robot.

## Height calculation

- Block *n*: `P10 − (n − 1) × ALTO_BLOQUE`
- Token *n*: `P11 − (n − 1) × ALTO_FICHA`
- Tower: `P12 + accumulated height + piece height − ALTO_BLOQUE`

## Test order

1. Run `ProbarPuntos`. It moves at 10 % speed, goes down to 5 mm from each point and waits 3 s.
2. Run `main` with `POTENCIA_ALTA 0`.
3. Once it works, raise `VEL_PTP` and `ACC_PTP`.

If a point has not been taught, the program says which one and does not move. If an error occurs, it does not release the piece.

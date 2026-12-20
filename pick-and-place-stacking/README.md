# Pick and place + stacking (`PickAndPlaceFinal`)

**Current version** of the pick and place and stacking programs, in one RC+ project that was run on the
real robot. RC+ project `PickAndPlaceFinal` (formerly `ESTEBSSN`). It replaces
[`../pick-and-place/`](../pick-and-place/) and [`../stacking/`](../stacking/), which are kept as
earlier versions.

## Files

| File | What it is |
|---|---|
| `Program.prg` | Complete program: menu, pick and place and stacking |
| [`../config/puntos-PickAndPlaceFinal.csv`](../config/puntos-PickAndPlaceFinal.csv) | Points of the project (taught with `Tool 2`) |

## Menu

At start the Run window asks which task to run:

| Option | What it does |
|---|---|
| 1 | Pick and place: 3 tokens and 3 blocks, infeed → alignment station → tray |
| 2 | Stacking: alternating tower of blocks and tokens |
| 3 | Pick and place, then a pause to refill the infeed and clear the tower place, then stacking |

## Stacking without the alignment station

The stacking takes each piece **directly from the infeed** and places it on the tower, without going
through the alignment station:

- `Stack_Pick_Block` / `Stack_Pick_Token`: like the pick and place picks, but the last `SlowDist` (5 mm)
  down and up are done slowly (`SpeedS 20`, `AccelS 200`).
- `Place_Stack`: goes above the tower, comes down fast to `SlowDist` mm above the release height, does the
  last millimetres slowly and releases the piece `ReleaseGap` (4 mm) **above** its place, so the nozzle does
  not press the tower. If it still presses, raise `ReleaseGap`.
- The tower base is the point `P20` (`Stack_Base`), taught with the nozzle on one block placed where the
  tower goes. The tower height is added up piece by piece (6 mm each).
- 10 blocks and 10 tokens by default (`StackBlocks = 9`, `StackTokens = 9`, indices of the top piece).

## Before running

- **Locals:** the points are in Locals 1, 2, 3 and 8 (infeed, alignment station, tray). These Locals now
  hold the Jenga bases or are empty (see [`../config/`](../config/)), so they must be taught again before
  using this program.
- **Tool 2** = (0, 0, 150.5, 0, 0, 180).
- `P20` is saved in Local 1. A comment in `Place_Stack` mentions Local 3 and −Z as "up", but the code moves
  up with +Z: check the direction at low speed after teaching the Locals.
- The program starts with `Power High`. Use `Power Low` for the first run after teaching the Locals.
- Still to check (C2): `Move Align_Block +X(-5) -Z(5)` in `Alignment_Block` goes 5 mm below the taught point.

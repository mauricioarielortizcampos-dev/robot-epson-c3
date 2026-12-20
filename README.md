# Epson C3: pick and place, stacking and Jenga

Robotics project with a 6-axis **Epson C3** arm and a vacuum tool, programmed in **SPEL+** with
EPSON RC+ 5.0 (v5.4.7).

The same arm does three tasks. It moves tokens and blocks from an infeed to a tray, stacks them
into an alternating tower, and works with a Jenga tower: one program builds it floor by floor and
another pulls pieces out of it.

![The three tasks: filled tray, stacked tower and Jenga tower](results/overview.png)

**[Project website](https://mauricioarielortizcampos-dev.github.io/robot-epson-c3/)** (in Spanish,
with an interactive Jenga tower) | **[3D simulator scene](https://mauricioarielortizcampos-dev.github.io/robot-epson-c3/simulacion.html)** (pick and place, stacking and Jenga, animated)

> **AI disclosure.** The stacking and Jenga programs, the analysis scripts, the website and this
> README were developed with an AI assistant (Claude, by Anthropic). The pick and place program
> is adapted from the `PickPlaceDEMO` project.

---

## Status (2026-12-20)

| Part | Content | Status |
|---|---|---|
| 1 | Pick and place: infeed, alignment, tray | ✅ points taught on the robot, ⏳ one move to review (C2) |
| 2 | Stacking: alternating tower of blocks and tokens | ✅ run on the real robot in [`pick-and-place-stacking/`](pick-and-place-stacking/), straight from the infeed (no alignment station); ⏳ its Locals must be taught again (now used by the Jenga) |
| 3 | Jenga: build the tower, turning each floor 90° | ✅ HMI version builds a real tower with the measured `Tool 3` (C8) and travels above an 18-floor tower (C7) |
| 4 | Jenga: pull pieces from the tower | ✅ floors in X and in Y pulled on the real robot with the HMI version (C10); final test at normal power: 7 pieces pulled in a row, tower stayed up; tight pieces still knock the tower |
| 5 | Jenga: pull pieces and place them on top | ⏳ unfinished, stopped by error 4066 |
| 6 | Photos and video of the robot | ⏳ to do (the [3D simulation](simulacion.html) now also animates the Jenga programs) |

## Verification

`calc/verify.py` reads the numbers from the SPEL+ programs and checks the geometry without the
robot. With the old programs 6 of 10 checks passed; C7, C8 and C10 were then solved in the HMI version and
checked on the real robot (2026-12-20), so 9 of 10 pass now. Only C2 (pick and place) is still open.

| Check | Task | What | Measured | Target | Status |
|---|---|---|---|---|---|
| C1 | Pick and place | Pieces moved per cycle | 3 tokens + 3 blocks | 3 + 3 | **PASS** |
| C2 | Pick and place | Moves below the taught plane | 1: `Move Align_Block +X(-5) -Z(5)` | 0 | **REVISE** |
| C3 | Stacking | Sequence alternates block and token | 12 pieces, no repeats | no repeats | **PASS** |
| C4 | Stacking | Final tower height | 72 mm | 72 mm | **PASS** |
| C5 | Stacking | Last block pick height vs simulator cell | 16 mm | 16 mm | **PASS** |
| C6 | Jenga build | Smallest gap between pieces in a level | 0.5 mm | > 0 mm | **PASS** |
| C7 | Jenga build | Carried piece clears the finished 18-level tower | 44.5 mm in `sacar-piezas-hmi/` (old program: −39.4 mm) | > 0 mm | **PASS** |
| C8 | Jenga build | One measured tool for building and pulling | `Tool 3` in `sacar-piezas-hmi/` | one tool | **PASS** |
| C9 | Jenga pull | Straight pull vs piece length | 105 mm | > 75 mm | **PASS** |
| C10 | Jenga pull | Planned pieces reachable (floors 5, 6, 7) | 3 of 3 on the real robot (`sacar-piezas-hmi/`) | 3 of 3 | **PASS** |

**C2.** Every other retreat in `Alignment_Block` goes up (`+Z`), but this move goes 5 mm below the
taught point. It may be a sign left over from an earlier version whose Z axis pointed down. Check it
at low speed.

**C7.** The program travels at the height of `Retract_Safe` (Z = 245.6 mm). The check assumes the
table is at Z = 0 of the robot and the piece hangs 15 mm below the nozzle. Two fixes:

| Option | Result |
|---|---|
| Set `NumNiveles` to 15 or less | the carried piece passes above the finished tower, with 5.6 mm to spare at 15 floors |
| Raise `ZViaje` above 285 mm | allows the full 18 floors, if the arm reaches that height |

**C7 (HMI version).** `jenga/sacar-piezas-hmi/` computes the travel height from the tower:
`ZViaje = floors × 15 + 30 + 20` mm, so 320 mm for 18 floors. The top of an 18-floor tower is at
Z = 260.5 mm and the carried piece hangs 15 mm under the nozzle, which leaves 44.5 mm of clearance.
On 2026-12-20 `TargetOK` on the real controller (no motion) confirmed that the robot reaches Z = 320 mm
above `Retract_Safe` and above the farthest pieces of both towers, and the release point on floor 18 of
tower B. Before moving, `ARMAR` also checks every pick and place point at the travel height, and it now
refuses to build if the robot cannot reach the travel height needed for the tower ("Tower too tall to
travel above it") instead of travelling lower.

**C8.** `jenga/armar-torre/Main.prg` selects `Tool 8`, but the current points are for `Tool 1`.
The HMI version ([`jenga/sacar-piezas-hmi/`](jenga/sacar-piezas-hmi/)) uses one tool for building and
pulling, `Tool 3` = (−0.014, 2.923, 88.827). It was measured with the 4-point method and corrected with
test-mode runs on the real robot (the nozzle stopped 20 mm short with the first value, 108.827 mm). The
old `Tool 1` (74.499 mm) was 14.3 mm too short, which had been hidden by hand-tuned offsets. On
2026-12-20 the robot built a real tower with it without problems.

**C10.** Floors alternate direction, so the pieces of the floors in Y come out through a side face.
The old program (`jenga/sacar-piezas/`) skips them until `Ori_Derecha` is taught. The HMI version
([`jenga/sacar-piezas-hmi/`](jenga/sacar-piezas-hmi/)) no longer needs that point: it computes the
nozzle orientation and tries up to 40 wrist postures. On the real robot (10-floor tower) it reached
floors 5, 6 and 7 and pulled pieces 7-1, 7-3 (floor in Y) and 6-2 (floor in X). Loose pieces come out
cleanly; tight pieces usually knock the tower over, because the robot has no force sensing.

## Robot cell

| Item | Value |
|---|---|
| Robot | Epson C3, 6 axes (the simulator uses the C3-A600S) |
| Tool | Vacuum nozzle, TCP at the tip: `Tool 3` (Jenga with HMI), `Tool 2` (pick and place, stacking) |
| Saved values | Tools, Locals, points and network: [`config/`](config/) |
| Vacuum | digital output 8 (`On 8` picks, `Off 8` releases) |
| Tokens and blocks | 6 mm high |
| Jenga piece | 75 × 25 × 15 mm, 3 per floor |

| Task | Local 1 | Local 2 | Local 3 |
|---|---|---|---|
| Pick and place | infeed | alignment fixture | tray |
| Jenga | tower being built | finished tower, for pulling | not used |

Locals are stored in the controller, not in the project. The two tasks use the same numbers for
different fixtures, so check them when you change task.

## Tasks → programs

| Task | What it does | Program | Points |
|---|---|---|---|
| **Pick and place + stacking (current)** | menu: pick and place, stacking straight from the infeed (no alignment station), or both | [`Program.prg`](pick-and-place-stacking/Program.prg) | [`puntos-PickAndPlaceFinal.csv`](config/puntos-PickAndPlaceFinal.csv) |
| **Jenga with HMI (current)** | pull the chosen piece (floors in X and Y) and build the tower, from a Weintek HMI | [`Main.prg`](jenga/sacar-piezas-hmi/Main.prg), [`hmi/`](jenga/sacar-piezas-hmi/hmi/) | [`puntos-jengaHMIred.csv`](config/puntos-jengaHMIred.csv) |
| Pick and place (earlier version) | 3 tokens, then 3 blocks, from infeed to tray | [`Program.prg`](pick-and-place/Program.prg) | [`puntos.csv`](pick-and-place/puntos.csv) |
| Pick and place, simulator | same task, Locals, Tool and station points set in the program for the simulator scene | [`simulador/Program.prg`](pick-and-place/simulador/Program.prg) | [`puntos.csv`](pick-and-place/simulador/puntos.csv) |
| Stacking (earlier version) | 6 blocks and 6 tokens in an alternating tower | [`Main.prg`](stacking/Main.prg), [`Stacking.prg`](stacking/Stacking.prg), [`Config.inc`](stacking/Config.inc) | [`puntos.csv`](stacking/puntos.csv) |
| Stacking, simulator | same task with fixed coordinates | [`stacking/simulador/`](stacking/simulador/) | computed in the program |
| Jenga, build (earlier version) | up to 18 floors, 3 pieces per floor | [`armar-torre/Main.prg`](jenga/armar-torre/Main.prg) | [`puntos.csv`](jenga/puntos.csv) |
| Jenga, pull (earlier version) | centre pieces of floors 5, 6 and 7 | [`sacar-piezas/Main.prg`](jenga/sacar-piezas/Main.prg) | [`puntos.csv`](jenga/puntos.csv) |
| Jenga, play | pull 6 pieces and place them on top (unfinished) | [`experimental-jugar/Main.prg`](jenga/experimental-jugar/Main.prg) | [`puntos.csv`](jenga/puntos.csv) |

## Results

### Pick and place

![Taught points at the infeed, the alignment fixture and the tray](results/pick_and_place_points.png)

- Each piece is picked from the top of its pile, released in the alignment fixture, pushed into
  place and picked again before going to the tray.
- Only one tray position per type is taught. The other slots are 30 mm apart along X.

### Stacking

![Pick height in each pile and tower height after each piece](results/stacking_heights.png)

- Four taught points are enough. The program computes every other height.
- Simulator run: 12 pieces, 72 mm tower, 106 s in `Power Low`.
- `ProbarPuntos` visits every point slowly before the first cycle. If a point is missing, the
  program names it and does not move.

### Jenga: building

![Piece positions on odd and even floors](results/jenga_levels.png)

- The robot always picks a piece the same way and turns it 90° on alternate floors.
- `NumNiveles` sets the height. `NivelInicial` and `PosInicial` resume a half-built tower.
- `ModoPick` chooses who loads the pieces: an operator puts each one on the nozzle (1), or the robot
  takes them in groups of three (2).

### Jenga: pulling

- With the nozzle horizontal, the robot grips the end of the piece, pulls it 105 mm in a straight
  line at 30 mm/s and drops it away from the tower.
- At the start it asks for the number of floors and the direction of the top one, and works out
  which face each piece comes out of.

### Errors found

| Error | Cause | Fix |
|---|---|---|
| 4066 with the nozzle horizontal | the computed point copied the wrist configuration of `Retract_Safe` | teach `Ori_Frente` in the real pose, which stores `Wrist = Flip` |
| 1107 when using `LJM` | the controller firmware is older than RC+ | remove `LJM` and check the flags of the taught point |
| Nozzle pointing sideways | tower points taught with another orientation | copy U, V and W from `Retract_Safe` |

## Pipeline

```
pick-and-place/*.prg ─┐
stacking/*.prg, *.inc ─┼─> EPSON RC+ 5.0 ──> simulator or Epson C3
jenga/*/Main.prg ─────┘
        │
        └─> calc/params.py ─┬─> verify.py ──> results/verification.md
            (reads the      └─> plots.py ───> results/*.png
             programs and
             puntos.csv)
```

The checks and figures read the programs directly. After changing a parameter, run them again and
copy the new table into this README.

## How to run

**On the robot or the simulator**

1. Create a project in EPSON RC+ 5.0 and add the `.prg` and `.inc` files of one task.
2. Define `Tool 1` and the Locals of the cell in *Robot Manager*.
3. Teach the points with `Tool 1` selected, using the labels or numbers in `puntos.csv`.
4. Build the project with *Project → Rebuild*.
5. Change `Power High` to `Power Low` for the first run. Keep the speed low and a hand on the
   emergency stop.

**Checks and figures** (Python 3; only `plots.py` needs matplotlib)

```bash
cd calc
python verify.py    # results/verification.md
python plots.py     # results/*.png
```

## Assumptions to confirm

1. Tokens and blocks are exactly 6 mm high. Measure them with a caliper.
2. The stacking points P10–P12 come from the simulator and do not match the real cell.
3. The Jenga pieces are the standard 75 × 25 × 15 mm, with 0.5 mm between them.
4. The table is at Z = 0 of the robot for the travel-height check (C7).
5. The vacuum sensor check is off in the programs, so they do not detect a dropped piece.

## Progress log

- **2026-11-23**: stacking program written and run in the RC+ simulator, with a version for the real
  robot based on four taught points.
- **2026-11-26**: pick and place adapted to the real robot.
- **2026-12-02**: latest pick and place points. Jenga project started, with the program that builds
  the tower.
- **2026-12-04**: horizontal nozzle for Jenga. `Ori_Frente` taught after error 4066, and the program
  reduced to pulling the centre pieces of floors 5, 6 and 7.
- **2026-12-07**: repository and website published. Geometry checks added, which found the Jenga
  travel height problem (C7).
- **2026-12-14**: simulator version of pick and place added, plus the simulator scene: STEP models,
  positions ([`simulacion/`](simulacion/)) and an animated 3D view ([`simulacion.html`](simulacion.html)).
  Scene rebuilt in the RC+ simulator; pick and place cycle measured there at 64.9 s and recorded as video.

## Next steps

1. Review the `-Z(5)` move in pick and place (C2).
2. ~~Fix the tool and the travel height in the Jenga building program (C7, C8).~~ Done in the HMI version (`Tool 3`, travel height checked for 18 floors).
3. ~~Teach `Ori_Derecha` and pull the remaining pieces (C10).~~ Done with the HMI version, without `Ori_Derecha`. Next: handle tight pieces.
4. Teach P10–P12 and run the stacking cycle on the real robot.
5. Add photos and video of the three tasks.

# Pull pieces with the HMI (`jengaHMIred`)

Newer version of [`sacar-piezas/`](../sacar-piezas/), controlled from a Weintek HMI
(MT8071iP/MT8072iP) over Ethernet. The robot pulls the piece the user picks (floor and position)
with the horizontal nozzle, if it can reach it and the tower stays standing.

Unlike `sacar-piezas/`, it does **not** need the `Ori_Frente` and `Ori_Derecha` points: it computes
the nozzle orientation itself and tries up to 40 wrist postures (U, V, flip, J4 and J6 flags) until
the whole path is reachable. That is how the pieces of the floors in Y can be pulled (check C10).

## Files

| File | What it is |
|---|---|
| `Main.prg` | Complete program (project `jengaHMIred` in RC+ 5.0) |
| [`hmi/`](hmi/) | HMI project for EasyBuilder Pro (`.emtp`, compiled `.exob`), the code of its macros and a guide |

The points are the same as in [`../puntos.csv`](../puntos.csv), except `Retract_Safe`, which was converted to
`Tool 3`: (344.877, 30.306, 231.299, 29.889, 0.002, −179.992). This program only uses `Retract_Safe`.

## How it works

- Tower in **Local 1**, origin at the corner of the base plate, Z up, tower growing towards +X and −Y.
  Real cell: Local 1 = (322.214, 290.529, 0, 0, 0, 0), tower opening at `OffsetX = 22`, `OffsetY = −9.842`.
- Floors in X are pulled from the −X face, floors in Y from the −Y face. With this base position both
  faces look towards the robot.
- Before moving, each path (entry, approach, pull, release, return) is checked with `TargetOK` at 11
  points per straight segment.
- Pieces are refused if: the floor is too low (the arm would hit the table, floors 1–3), it is the top
  floor, or removing it would leave neither the centre piece nor both edge pieces.

## HMI orders

Port `#201` (TCP 2001) receives orders, port `#202` (TCP 9090) sends a status line every 0.2–0.3 s.

| Order | What it does |
|---|---|
| `CARGAR n d` | Tower with `n` floors (2–18), last floor direction `d` (0 = X, 1 = Y) |
| `REVISAR p q` | Checks if piece `q` (1–3) of floor `p` can be pulled, without moving |
| `QUITAR p q` | Pulls that piece |
| `ARMAR` | Takes tower A apart from the top and builds it on base B (needs only floor 1 on B) |
| `ENSAYO 1` / `ENSAYO 0` | Test mode (approaches to 10 mm, touches nothing) / real mode |
| `PAUSA` / `SEGUIR` | Pause after the current move / continue |

Controller TCP/IP settings: Port 201 = HMI IP (192.168.50.10), port 2001, CRLF; Port 202 = HMI IP,
port 9090, CRLF. The controller is 192.168.50.3.

`Ensayo = True` and `PotenciaAlta = False` (Power Low) in `Configurar` are the safe start values.
The uploaded file has `Ensayo = False` and `PotenciaAlta = True` (normal power), as used for the final
test; switch test mode with `ENSAYO 1` / `ENSAYO 0`. Use Power Low again after any change to the points or Locals.

## Tool and calibration (2026-12-20)

- `Tool 3` = (−0.014, 2.923, 88.827), used for pulling and building.
- Tower A (Local 1): `ZBase(0) = −9.5`. Tower B (Local 2 = 361.230, −88.671, 0): `ZBase(1) = −11.3`.
- Horizontal pull: `PresionLateral = 4` (the nozzle goes 4 mm into the piece end so the suction cup seals).
- Building (`ARMAR`, nozzle vertical): picks 2.7 mm above the top face of tower A, releases 2 mm above its
  place on tower B. Small per-tower offsets measured in test mode: `AjusteArribaX/Y` = (+4, −2) mm on A
  and (+2, −1) mm on B.
- `ARMAR` takes tower A apart from the top and builds it on base B. Tested for real on 2026-12-20.

## Results on the real robot (2026-12-20)

Tower of 10 floors, last floor in X, so odd floors are in Y and even floors in X.

| Floor | Direction | Piece | Check | Test mode | Real pull |
|---|---|---|---|---|---|
| 3 | Y | 1 | refused: too low | — | — |
| 5 | Y | 1, 3 | reachable | ✅ | — |
| 6 | X | 1, 3 | reachable | ✅ | — |
| 6 | X | 2 | reachable | ✅ | ✅ removed |
| 7 | Y | 1, 3 | reachable | ✅ (piece 3) | ✅ both removed |
| 8 | X | 1, 3 | reachable | — | — |

**Final test, normal power (2026-12-20):** with `PotenciaAlta = True` (Power High) the robot pulled
**7 pieces in a row without the tower falling**.

**Limitation:** loose pieces come out cleanly, but tight pieces usually knock the tower over. The
robot works in open loop (no force or vacuum sensor), so it cannot feel how tight a piece is.

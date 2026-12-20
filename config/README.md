# Controller configuration (Epson C3, controller EPSON_Robot_2)

Values read from the real controller and the RC+ projects on **2026-12-20**. Tools and Locals are stored
in the **controller**, not in the RC+ project, so they are lost if someone redefines them. Keep this file
to restore them (*Robot Manager → Tools / Locals*, or `TlSet` / `Local` in the command window).

## Tools

| Tool | X | Y | Z | U | V | W | Used by |
|---|---|---|---|---|---|---|---|
| 1 | −0.762 | −2.677 | 74.499 | 0 | 0 | 0 | old Jenga programs (14.3 mm too short for the real nozzle) |
| 2 | 0.000 | 0.000 | 150.500 | 0 | 0 | 180 | pick and place + stacking (`PickAndPlaceFinal`, formerly `ESTEBSSN`) |
| **3** | **−0.014** | **2.923** | **88.827** | 0 | 0 | 0 | **Jenga with HMI (`jengaHMIred`)**: measured with the 4-point method, Z corrected in test mode |

```
TlSet 3, XY(-0.014, 2.923, 88.827, 0, 0, 0)
```

## Locals

| Local | X | Y | Z | U | V | W | Used by |
|---|---|---|---|---|---|---|---|
| **1** | **322.214** | **290.529** | 0 | 0 | 0 | 0 | Jenga tower A (pulling pieces, source for `ARMAR`) |
| **2** | **361.230** | **−88.671** | 0 | 0 | 0 | 0 | Jenga base B (where `ARMAR` builds) |
| 3 | — | — | — | — | — | — | not defined |
| 4 | 493.614 | −106.739 | 30.000 | 90.000 | 0 | 0 | older Jenga version |

Origin at the corner of each base plate, Z up, tower growing towards +X and −Y. The tower opening is at
`OffsetX = 22`, `OffsetY = −9.842` from the origin.

```
Local 1, XY(322.214, 290.529, 0, 0, 0, 0)
Local 2, XY(361.230, -88.671, 0, 0, 0, 0)
```

> **Warning.** `PickAndPlaceFinal` (pick and place + stacking, formerly `ESTEBSSN`) uses Locals 1, 2, 3 and 8 for the infeed,
> alignment station and tray. Locals 1 and 2 now hold the Jenga bases and Locals 3 and 8 are empty, so
> `PickAndPlaceFinal` will not work until its Locals are taught again. Those values were not saved anywhere.

## Points

| File | Project | Notes |
|---|---|---|
| [`puntos-jengaHMIred.csv`](puntos-jengaHMIred.csv) | `jengaHMIred` (Jenga with HMI) | Only `Retract_Safe` is used. It is written for `Tool 3`: (344.877, 30.306, 231.299, 29.889, 0.002, −179.992) |
| [`puntos-PickAndPlaceFinal.csv`](puntos-PickAndPlaceFinal.csv) | `PickAndPlaceFinal` (pick and place + stacking) | Taught with `Tool 2`, in Locals 1, 2, 3 and 8 |

Converted from the RC+ `Points.pts` files (the originals contain machine identifiers). Columns: point,
label, local, X, Y, Z, U, V, W, hand, elbow, wrist, J4 flag, J6 flag, description.

## Program constants that depend on the calibration (`jengaHMIred`, function `Configurar`)

| Constant | Value | Meaning |
|---|---|---|
| `ZBase(0)` | −9.5 | Tower A: Z of the top of floor *k* = `ZBase(0) + k × 15` |
| `ZBase(1)` | −11.3 | Base B, same rule |
| `OffsetX`, `OffsetY` | 22, −9.842 | Tower opening from the Local origin |
| `PresionLateral` | 4 | The horizontal nozzle goes 4 mm into the piece end |
| `AjusteArribaX/Y(0)` | +4, −2 | Extra offset of the vertical nozzle over tower A (`ARMAR`) |
| `AjusteArribaX/Y(1)` | +2, −1 | Same over base B |
| `AlturaMinMesa` | 47 | Lowest horizontal nozzle height (floors 1–3 cannot be pulled) |

## Network (HMI)

| Item | Value |
|---|---|
| Controller IP | 192.168.50.3 / 255.255.255.0, gateway 192.168.50.1 |
| HMI IP | 192.168.50.10 |
| Port 201 (orders from the HMI) | IP 192.168.50.10, TCP 2001, CRLF, timeout 2 s |
| Port 202 (status to the HMI) | IP 192.168.50.10, TCP 9090, CRLF, timeout 2 s |
| Values found before (another group) | Port 201: 127.0.0.1, 5050 · Port 202: 127.0.0.1, 5051 · timeout 0 |

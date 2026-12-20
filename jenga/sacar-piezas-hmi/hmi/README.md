# HMI for the Jenga program (Weintek, EasyBuilder Pro)

Touch screen that controls [`../Main.prg`](../Main.prg) (`jengaHMIred`) over Ethernet.
HMI model: Weintek MT8071iP / MT8072iP (800 × 480), project made with EasyBuilder Pro V6.10.

![HMI screen in the EasyBuilder Pro editor](pantalla_editor.png)

## Files

| File | What it is |
|---|---|
| `JengaHMI.emtp` | EasyBuilder Pro project (screen, objects, devices and macros) |
| `JengaHMI.exob` | Compiled project, ready to download to the HMI |
| `macros/*.txt` | Code of the 10 macros of this project, copied from `JengaHMI.emtp` on 2026-12-20 |
| `pantalla_editor.png` | The screen in the editor (object names and addresses shown in red) |

The project was started from the course HMI template, so it still contains the template's own macros
(`Reconnect`, `AutoMode`, `RAdd…`, …). They are not used by the Jenga screen. The course template
itself is not included here.

## Network

| Item | Value |
|---|---|
| Robot controller | 192.168.50.3 |
| HMI | 192.168.50.10 (mask 255.255.255.0) |
| Device `OutPut To Robot` | Free Protocol, Ethernet, 192.168.50.3, port **2001** → robot port `#201` (orders) |
| Device `InPut Fr Robot` | Free Protocol, Ethernet, 192.168.50.3, port **9090** ← robot port `#202` (status) |
| Local HMI device name | `P02HMI#1` (used by the macros) |

In RC+ (*Setup → Controller → TCP/IP*) Port 201 and Port 202 must have the **HMI's IP** (192.168.50.10),
ports 2001 / 9090, terminator CRLF, timeout 2 s. The robot is the server on both ports. The robot is shared
with other groups: if the HMI does not connect, check first that nobody changed these ports (on 2026-12-20
they had been set to 127.0.0.1, ports 5050/5051).

## Screen (Window 10)

| Object | Address | What it does |
|---|---|---|
| Floors | `LW10` | Floors of the tower to load (2–18) |
| Dir 0=X 1=Y | `LW11` | Direction of the last floor |
| Floor / Piece 1-3 | `LW12` / `LW13` | Piece to check or take |
| Status | `LW100` | 0 ready, 1 working, 2 locked |
| Testing | `LW101` | 1 = test mode (the robot touches nothing) |
| Floors now | `LW102` | Floors of tower A |
| **Load Tower** | macro `M_Cargar` | Sends `CARGAR n d` |
| **Check** | macro `M_Revisar` | Sends `REVISAR p q` (the robot says if it can take the piece, without moving) |
| **Take Piece** | macro `M_Quitar` | Sends `QUITAR p q` |
| **Pause / Continue** | macros `M_Pausa` / `M_Seguir` | Pause after the current move / continue |
| **Build Tower** | macro `M_Armar` | Sends `ARMAR` (tower A → base B) |
| **Testing ON / OFF** | macros `M_EnsayoOn` / `M_EnsayoOff` | `ENSAYO 1` / `ENSAYO 0` |
| Tower lamps | `LB100`–`LB153` | 3 lamps per floor; `LB100` is the top row (floor 18), `LB151`–`LB153` the bottom row (floor 1) |
| Warning lamp | `LB200` | On if the chosen piece would leave its floor without the center piece and with only one edge |
| Message | `LW200` (ASCII, 36 characters = 18 words) | Last message of the robot |

Diagnostic registers written by `M_Estado`: `LW104` warning (0/1), `LW105` bytes received, `LW106` status
lines received, `LW107` length of the last line, `LW108` read counter.

## Macros

| Macro | Runs | What it does |
|---|---|---|
| `M_Estado` | at HMI start, endless loop | Reads the status line from `#202` with `INPORT2` and fills `LW100`–`LW103`, the lamps, the message and the warning |
| `M_Latido` | at HMI start, endless loop | Sends an empty line (CR LF) every second to `#201`, so the HMI reopens the order port by itself if the robot program restarts. The robot ignores empty lines |
| `M_Cargar`, `M_Revisar`, `M_Quitar`, `M_Pausa`, `M_Seguir`, `M_Armar`, `M_EnsayoOn`, `M_EnsayoOff` | on button press | Send one order |

## Protocol

**Orders (HMI → robot, `#201`):** 18 ASCII characters padded with spaces + CR LF (20 bytes).
`CARGAR n d` · `REVISAR p q` · `QUITAR p q` · `ARMAR` · `PAUSA` · `SEGUIR` · `ENSAYO 0|1`.

**Status (robot → HMI, `#202`):** one line of 61 characters + CR LF every 0.3 s.

| Position | Content |
|---|---|
| 0 | state: 0 ready, 1 working, 2 locked |
| 1 | test mode (0/1) |
| 2–3 | floors of tower A |
| 4 | direction of floor 1 (0 = X, 1 = Y) |
| 5–22 | one digit per floor 1–18: 1 = piece 1, 2 = piece 2, 4 = piece 3, added (7 = all three) |
| 23–58 | message (36 characters) |

## How to use

1. Robot in `Retract_Safe`, RC+ connected, run window → **Start**. The run window shows
   "Esperando al HMI en #201..." and "#202...", then "HMI conectado en #202" and "#201".
2. **Testing ON** for the first tries.
3. Floors and direction → **Load Tower**. The lamps light up.
4. Floor and piece → **Check**, then **Take Piece**. Or **Build Tower**.
5. **Testing OFF** only when the robot is idle: an order sent while it is moving is ignored.

If the first button press does nothing, press it again: the first press can be lost while the HMI opens
the order connection.

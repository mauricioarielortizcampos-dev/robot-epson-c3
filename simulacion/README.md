# Escena 3D del simulador

Escena de la celda del simulador de EPSON RC+ 5.0 que usan las versiones para el simulador de
**pick and place** ([`pick-and-place/simulador/`](../pick-and-place/simulador/)) y **stacking**
([`stacking/simulador/`](../stacking/simulador/)).

**Verla en 3D:** [`simulacion.html`](../simulacion.html) (en la página del proyecto). Muestra la celda con los
modelos reales y anima el recorrido de cada programa paso a paso, con la línea de SPEL+ que se está ejecutando.

## Archivos

| Archivo | Qué es |
|---|---|
| `modelos/*.step` | Modelos originales que se cargan en el simulador de RC+ (como objetos CAD) |
| `modelos/*.glb` | Los mismos modelos convertidos para verlos en el navegador |
| `pick_and_place_rcplus.mp4` | Video del pick and place en el simulador de RC+ (modelo real del C3-A600S, tiempos del controlador virtual, ciclo de 64.9 s), hecho con *Create Movie* |

| Modelo | Uso en la escena |
|---|---|
| `Infeed_Fixture` | Alimentador con las pilas de tokens y blocks (pines de 60 mm) |
| `Alignment_Fixture` | Estación de alineación |
| `Part_Tray` | Bandeja con 3 alojamientos para tokens y 3 para blocks |
| `Token`, `Block` | Piezas de 6 mm de alto |
| `EOAT_Assembly_Suction` | Ventosa montada en la brida (punta a 95.17 mm, `Tool 1`) |

## Posiciones

El robot (C3-A600S) está en la escena en **(80, −70, 0)**, así que
`coordenada de robot = coordenada de escena − (80, −70, 0)`.
El origen de cada fixture está en la cara superior de su placa, a Z = 10 (la placa mide 10 mm).

### Pick and place

| Objeto | Escena X, Y, Z (mm) | Robot X, Y, Z (mm) | Giro en Z | Local |
|---|---|---|---|---|
| Robot C3-A600S | 80, −70, 0 | 0, 0, 0 | 0° | — |
| Infeed Fixture | 331.667, 316.111, 10 | 251.667, 386.111, 10 | 180° | 2 |
| Alignment Fixture | −140.556, 265.0, 10 | −220.556, 335.0, 10 | 0° | 1 |
| Part Tray | 21.667, 368.0, 10 | −58.333, 438.0, 10 | 0° | 3 |
| 3 tokens (pila) | 289.167, 302.951, 10 / 16 / 22 | 209.167, 372.951, … | — | — |
| 3 blocks (pila) | 297.167, 278.611, 10 / 16 / 22 | 217.167, 348.611, … | 180° | — |

Los Locals los define el propio programa (`Local 1`, `Local 2`, `Local 3`), con el eje Z invertido.

### Stacking

| Objeto | Escena X, Y, Z (mm) | Robot X, Y, Z (mm) |
|---|---|---|
| Infeed Fixture | 331.667, 316.111, 10 (giro 180°) | 251.667, 386.111, 10 |
| 6 blocks (pila) | 304, 269, desde Z = 10 | 224, 339, desde Z = 10 |
| 6 tokens (pila) | 289.167, 302.951, desde Z = 10 | 209.167, 372.951, desde Z = 10 |
| Torre (sobre la mesa) | 330, 190, 0 | 250, 260, 0 |

Valores de [`stacking/simulador/Config.inc`](../stacking/simulador/Config.inc). La posición del alimentador
se dedujo de la pila de tokens, que cae justo en su alojamiento; la pila de blocks del programa queda unos
12 mm fuera del alojamiento de blocks del fixture.

## Volver a armar la escena en RC+

1. Abre el proyecto (`PickAndPlaceSimu` o `TorreBloques`) y abre el simulador.
2. Coloca el robot C3-A600S en (80, −70, 0).
3. Agrega cada `.step` como objeto CAD con la posición y el giro de la tabla. El simulador toma el eje Y del STEP como vertical, así que a cada objeto ponle además **giro en X = −90°** para que quede apoyado.
4. En *Hand*, carga `EOAT_Assembly_Suction.step` en la brida y define `Tool 1` = (0, 0, 95.17).
5. Para stacking, agrega las piezas (`Token.step`, `Block.step`) en las pilas.

El simulador guarda una sola escena por controlador virtual (`C:\EpsonRC50\simulator\<controlador>\SimObjects.dat`).
Desde el 2026-12-14 esa escena es la celda de pick and place (fixtures, 3 tokens y 3 blocks). La escena anterior de la torre de Jenga quedó guardada en `SimObjects_jenga_backup.dat`, en la misma carpeta.

## Lo que no es exacto en la vista 3D

- La duración total de cada animación es la medida en RC+ (pick and place 64.9 s, stacking 106 s); el reparto entre movimientos es aproximado.

- El brazo es un modelo simplificado del C3 con medidas aproximadas; la postura se calcula solo para dibujarlo.
- Los movimientos se interpolan en línea recta.
- Cuando el programa empuja la pieza en la estación de alineación, la vista no la mueve.

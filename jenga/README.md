# Jenga

Pieza estándar: 75 × 25 × 15 mm, 3 por nivel. Cada nivel va girado 90° respecto al anterior.

| Carpeta | Qué hace |
|---|---|
| [`armar-torre/`](armar-torre/) | Arma la torre desde cero, con la pieza tomada desde arriba |
| [`sacar-piezas/`](sacar-piezas/) | Saca la pieza central de los pisos 5, 6 y 7 con el nozzle horizontal |
| [`experimental-jugar/`](experimental-jugar/) | Sacar 6 piezas y ponerlas arriba. Sin terminar |

`puntos.csv` es el archivo de puntos actual del proyecto, compartido por las tres versiones.

## Armar la torre

La altura se elige con `NumNiveles` (18 niveles = 54 piezas = 270 mm). Posición del centro de la pieza `i` (0, 1, 2) respecto a `Jenga_Base`, con `paso = 25 + 0.5 mm`:

| Nivel (desde 0) | X | Y | Giro U |
|---|---|---|---|
| Par | 37.5 | −(12.5 + i × paso) | 0° |
| Impar | 12.5 + i × paso | −37.5 | 90° |

La altura de la cara superior es `(nivel + 1) × 15 mm`.

- `ModoPick = 1`: el operador pone la pieza en el nozzle y pulsa *Continue*.
- `ModoPick = 2`: el robot toma 3 piezas puestas juntas y pide rellenar.
- `NivelInicial` y `PosInicial`: permiten continuar una torre a medias.

**Antes de usarlo:**
- El archivo dice `Tool 8`, pero los puntos actuales del proyecto son para `Tool 1`. Cambia esa línea si usas `Tool 1`.
- `LocalTorre = 4` solo se muestra en pantalla. El Local que cuenta es el del punto `Jenga_Base`, que ahora es el 1.
- `ZViaje` toma la altura de `Retract_Safe`. Tiene que quedar por encima de la torre terminada.

## Sacar piezas

Al iniciar pregunta la altura de la torre (8 a 18 pisos) y la dirección del último piso (X o Y). Luego, por cada pieza, succiona la punta, tira en línea recta y la suelta lejos de la torre.

- Pisos en X: se sacan por el **frente**, con `Ori_Frente`.
- Pisos en Y: se sacan por la **derecha**, con `Ori_Derecha`. Ese punto todavía no está enseñado, así que `DerechaLista = False` y esas piezas se saltan.

La torre usa el `Local 2`, con origen en la esquina de la placa base. El hueco de la torre está en X 9.842, Y −22.

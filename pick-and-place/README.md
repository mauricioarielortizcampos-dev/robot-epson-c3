# Pick and place

Mueve 3 tokens y después 3 blocks desde el alimentador hasta la bandeja, pasando por la estación de alineación.

1. **Infeed:** toma la pieza de arriba de la pila. La altura baja 6 mm por cada pieza retirada.
2. **Align:** suelta la pieza en el fixture, la acomoda y la vuelve a tomar centrada.
3. **Tray:** la deja en su alojamiento. Los alojamientos están separados 30 mm en X.

## Archivos

- `Program.prg`: programa completo.
- `puntos.csv`: puntos del proyecto. El programa usa los siete de abajo.
- `simulador/Program.prg`: versión para el simulador de RC+ (proyecto `PickAndPlaceSimu`). Define dentro del programa los Locals 1–3, `Tool 1` (ventosa a 95.17 mm) y los puntos de las estaciones, medidos sobre los modelos STEP de la escena. Usa `Retract_Safe` de `simulador/puntos.csv`.
- `simulador/puntos.csv`: puntos del proyecto del simulador.

| Punto | Local | Uso |
|---|---|---|
| `Retract_Safe` | 1 | Posición segura |
| `Infeed_Token`, `Infeed_Block` | 1 | Pieza de abajo de cada pila |
| `Align_Token`, `Align_Block` | 2 | Estación de alineación |
| `Tray_Token`, `Tray_Block` | 3 | Alojamiento 0 de la bandeja |

En los Locals 1, 2 y 3 el eje Z apunta hacia **arriba**.

## Parámetros

| Variable | Valor | Significado |
|---|---|---|
| `Tokens`, `Blocks` | 2 | Índice de la última pieza: 2, 1, 0 = 3 piezas |
| `TokenHeight`, `BlockHeight` | 6.0 | Alto de cada pieza en mm |

## Por revisar

En `Alignment_Block`, la línea `Move Align_Block +X(-5) -Z(5)` baja 5 mm respecto al punto enseñado, mientras que los demás retiros usan `+Z`. Conviene comprobar a baja velocidad que sea intencional.

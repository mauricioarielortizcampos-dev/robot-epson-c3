# Stacking: torre de bloques y fichas

Arma una torre alternando bloque y ficha hasta vaciar las dos pilas: 6 + 6 piezas de 6 mm, 72 mm en total.

## Archivos

| Archivo | Qué hace |
|---|---|
| `Config.inc` | Números de punto, salida de la herramienta, cantidad y alto de las piezas, velocidades |
| `Main.prg` | `main` (ciclo completo) y `ProbarPuntos` (visita cada punto despacio) |
| `Stacking.prg` | Tomar, dejar y secuencia alternada |
| `puntos.csv` | Puntos del proyecto |
| `simulador/` | Versión con coordenadas fijas para el simulador (C3-A600S). Usa también el punto `Retract_Safe` |

## Puntos que hay que enseñar

| Punto | Etiqueta | Cómo enseñarlo |
|---|---|---|
| P0 | `Retract_Safe` | Reposo, alto y lejos de todo |
| P10 | `Bloque_Arriba` | Bloque de arriba con la pila **llena** |
| P11 | `Ficha_Arriba` | Ficha de arriba con la pila **llena** |
| P12 | `Torre_Base` | Un bloque apoyado donde va la torre |

Los valores de P10–P12 en `puntos.csv` son del simulador: hay que enseñarlos de nuevo en el robot real.

## Cálculo de alturas

- Bloque *n*: `P10 − (n − 1) × ALTO_BLOQUE`
- Ficha *n*: `P11 − (n − 1) × ALTO_FICHA`
- Torre: `P12 + altura acumulada + alto de la pieza − ALTO_BLOQUE`

## Orden de prueba

1. Ejecuta `ProbarPuntos`. Va al 10 % de velocidad, baja a 5 mm de cada punto y espera 3 s.
2. Ejecuta `main` con `POTENCIA_ALTA 0`.
3. Cuando funcione, sube `VEL_PTP` y `ACC_PTP`.

Si falta enseñar un punto, el programa dice cuál y no se mueve. Si ocurre un error, no suelta la pieza.

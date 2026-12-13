# Robot Epson C3: pick and place, stacking y Jenga

Programas SPEL+ para un brazo Epson C3 de 6 ejes con herramienta de vacío, hechos en EPSON RC+ 5.0 (v5.4.7).

| Tarea | Qué hace | Carpeta |
|---|---|---|
| **Pick and place** | Toma 3 tokens y 3 blocks del alimentador, los alinea y los deja en la bandeja | [`pick-and-place/`](pick-and-place/) |
| **Stacking** | Arma una torre alternando 6 bloques y 6 fichas | [`stacking/`](stacking/) |
| **Jenga** | Arma una torre de Jenga girando cada nivel 90°, y saca piezas centrales de una torre ya armada | [`jenga/`](jenga/) |

La escena del simulador (modelos STEP y posiciones) está en [`simulacion/`](simulacion/), y se ve animada en [`simulacion.html`](simulacion.html).

`index.html` es la página web del proyecto. Se publica con GitHub Pages desde la raíz del repositorio.

## Estado de cada programa

| Programa | Estado |
|---|---|
| `pick-and-place/` | Versión más reciente, con puntos enseñados en el robot |
| `pick-and-place/simulador/` | Versión para la escena del simulador: define los Locals, `Tool 1` y los puntos de las estaciones dentro del programa |
| `stacking/` | Ciclo completo probado en el simulador: 12 piezas, 72 mm, 106 s en `Power Low`. Los puntos P10–P12 son los del simulador |
| `stacking/simulador/` | Versión con coordenadas fijas para la escena del simulador |
| `jenga/armar-torre/` | Arma la torre desde cero. Revisar `Tool` antes de usarlo (ver su README) |
| `jenga/sacar-piezas/` | Saca por el frente. La cara derecha está desactivada hasta enseñar `Ori_Derecha` |
| `jenga/experimental-jugar/` | Sin terminar: dio el error 4066 al poner el nozzle horizontal |

## Configuración común

- **Herramienta:** `Tool 1`, con el TCP en la punta de la ventosa.
- **Vacío:** salida digital `8` (`On 8` toma, `Off 8` suelta).
- **Locals:** se guardan en el controlador, no en el proyecto. Hay que definirlos con *Robot Manager → Locals* en cada celda.
- **Puntos:** cada carpeta trae un `puntos.csv` de referencia. Dependen de la posición de los fixtures, así que hay que enseñarlos de nuevo en otra celda.

## Cómo usar un programa

1. En RC+ 5.0, crea un proyecto nuevo y agrega los archivos `.prg` y `.inc` de la carpeta.
2. Define `Tool 1` y los Locals que indica el README de la tarea.
3. Enseña los puntos en *Jog & Teach* con `Tool 1` seleccionado, usando las mismas etiquetas o números.
4. Compila con *Project → Rebuild*.
5. Haz la primera prueba en `Power Low`, a baja velocidad y con la mano en el paro de emergencia.

> Varios programas traen `Power High`. Cámbialo a `Power Low` para la primera prueba en una celda nueva.

## Errores que aparecieron

| Error | Causa | Solución |
|---|---|---|
| **4066** al poner el nozzle horizontal | El punto calculado heredaba la configuración de muñeca de `Retract_Safe` | Enseñar `Ori_Frente` en la postura real, que guarda `Wrist = Flip` |
| **1107** función no soportada | Apareció al usar `LJM` / `AutoLJM`; el firmware del controlador es más antiguo que RC+ | Quitar `LJM` y revisar las banderas del punto enseñado |
| La punta quedaba de lado | `Jenga_Base` y `Jenga_Origen` se enseñaron con otra orientación | Copiar U, V y W de `Retract_Safe` |

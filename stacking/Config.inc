' ==========================================================
'  Config.inc - Torre bloque / ficha  (VERSION ROBOT REAL)
'  En el laboratorio solo hay que:
'    1) Ensenar los 4 puntos de abajo (Robot Manager > Jog & Teach)
'    2) Revisar la salida de la pinza y las alturas medidas
' ==========================================================

' ---------- PUNTOS A ENSENAR (numero de punto) ----------
' Todos con la HERRAMIENTA ya seleccionada y la pinza en posicion
' de agarre (cerrada sobre la pieza), con la orientacion final.
#define PT_HOME    0   ' P0  Retract_Safe: reposo seguro, lejos de todo
#define PT_BLOQUE  10  ' P10 Bloque de ARRIBA con la pila de bloques LLENA
#define PT_FICHA   11  ' P11 Ficha de ARRIBA con la pila de fichas LLENA
#define PT_TORRE   12  ' P12 Un BLOQUE apoyado en el lugar de la torre

' ---------- Herramienta ----------
#define HERRAMIENTA 1  ' Tool 1 debe estar definido en el controlador

' ---------- Pinza ----------
#define SAL_PINZA   8  ' Salida que cierra la pinza (On = cerrar)
#define T_AGARRE    0.5
#define T_SOLTAR    0.3
#define USAR_SENSOR 0  ' 1 = verificar pieza con ENT_PIEZA despues de agarrar
#define ENT_PIEZA   8

' ---------- Piezas (medir con calibrador) ----------
#define N_BLOQUES   6
#define N_FICHAS    6
#define ALTO_BLOQUE 6.0
#define ALTO_FICHA  6.0
#define EMPEZAR_CON_BLOQUE 1  ' 1 = bloque, ficha, bloque...  0 = ficha primero

' ---------- Movimiento ----------
#define APROX       40.0  ' mm por encima de cada punto antes de bajar en linea recta
#define POTENCIA_ALTA 0   ' 0 = Power Low (primeras pruebas), 1 = Power High
#define VEL_PTP     20    ' % Speed
#define ACC_PTP     20    ' % Accel
#define VEL_LIN     100   ' mm/s SpeedS (bajar / subir)
#define ACC_LIN     1000  ' mm/s2 AccelS
#define VEL_PRUEBA  10    ' % Speed para ProbarPuntos

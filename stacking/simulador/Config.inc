' Config.inc - Parametros torre bloque/ficha (celda simulador C3-A600S)
' Coordenadas en el sistema del ROBOT (Local 0).
' Robot colocado en la escena en (80, -70, 0):
'   coord. robot = coord. escena - (80, -70, 0)

#define SAL_PINZA 8
#define T_AGARRE 0.3
#define T_SOLTAR 0.2

#define N_FICHAS 6
#define N_BLOQUES 6
#define ALTO_FICHA 6.0
#define ALTO_BLOQUE 6.0
#define EMPEZAR_CON_BLOQUE 1

' Pila de bloques: escena (304, 269), primer bloque Z=10
#define BLQ_X 224.0
#define BLQ_Y 339.0
#define BLQ_Z0 10.0

' Pila de fichas: escena (289.167, 302.951), primera ficha Z=10
#define FCH_X 209.167
#define FCH_Y 372.951
#define FCH_Z0 10.0

' Torre: sobre la mesa, escena (330, 190, 0)
#define TOR_X 250.0
#define TOR_Y 260.0
#define TOR_Z0 0.0

' Orientacion de la herramienta (apuntando hacia abajo)
#define ORI_U 90.0
#define ORI_V 0.0
#define ORI_W 180.0

#define APROX 60.0
#define VEL_PTP 30
#define ACC_PTP 30
#define VEL_LIN 300
#define ACC_LIN 3000

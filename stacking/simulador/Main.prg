' Main.prg - Torre alternada bloque / ficha
' Las posiciones de las piezas se calculan desde Config.inc
'   P20 = agarre del bloque de ABAJO de la pila de bloques
'   P21 = agarre de la ficha de ABAJO de la pila de fichas
'   P22 = posicion de la primera pieza de la torre
#include "Config.inc"

Global Integer gFichas
Global Integer gBloques
Global Real gAltura

Function main
    Real t
    OnErr GoTo ManejoError

    Motor On
    Power Low
    Speed VEL_PTP
    Accel ACC_PTP, ACC_PTP
    SpeedS VEL_LIN
    AccelS ACC_LIN
    Tool 1
    Off SAL_PINZA

    ' Agarre en la cara superior de cada pieza
    P20 = XY(BLQ_X, BLQ_Y, BLQ_Z0 + ALTO_BLOQUE, ORI_U, ORI_V, ORI_W)
    P21 = XY(FCH_X, FCH_Y, FCH_Z0 + ALTO_FICHA, ORI_U, ORI_V, ORI_W)
    P22 = XY(TOR_X, TOR_Y, TOR_Z0, ORI_U, ORI_V, ORI_W)

    gFichas = 0
    gBloques = 0
    gAltura = 0
    TmReset 0

    Go Retract_Safe
    ConstruirTorre
    Go Retract_Safe

    t = Tmr(0)
    Print "=== Torre terminada ==="
    Print "Bloques: ", gBloques, "  Fichas: ", gFichas
    Print "Altura de la torre: ", gAltura, " mm   Tiempo: ", t, " s"
    Exit Function

ManejoError:
    Print "ERROR ", Err, ": ", ErrMsg$(Err)
    Off SAL_PINZA
Fend

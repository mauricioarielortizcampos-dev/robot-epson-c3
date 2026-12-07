' ==========================================================
'  Main.prg - Torre alternada bloque / ficha (ROBOT REAL)
'
'  Funciones para ejecutar desde la ventana Run:
'    main          Ciclo completo
'    ProbarPuntos  Visita cada punto despacio para comprobarlo
'                  (sin tocar la pinza). Ejecutar ANTES de main.
' ==========================================================
#include "Config.inc"

Global Integer gFichas
Global Integer gBloques
Global Real gAltura
Global Integer gPuntosOK
Global Integer gFallo

Function main
    Real t
    OnErr GoTo ManejoError

    VerificarPuntos
    If gPuntosOK = 0 Then Exit Function

    Preparar
    Speed VEL_PTP
    Accel ACC_PTP, ACC_PTP

    gFichas = 0
    gBloques = 0
    gAltura = 0
    gFallo = 0
    TmReset 0

    PinzaAbrir
    Go P(PT_HOME)
    ConstruirTorre
    Go P(PT_HOME)

    t = Tmr(0)
    If gFallo = 1 Then
        Print "=== Ciclo DETENIDO por falla de agarre ==="
    Else
        Print "=== Torre terminada ==="
    EndIf
    Print "Bloques: ", gBloques, "  Fichas: ", gFichas
    Print "Altura de la torre: ", gAltura, " mm   Tiempo: ", t, " s"
    Exit Function

ManejoError:
    ' No se abre la pinza para no soltar una pieza en el aire
    Print "ERROR ", Err, ": ", ErrMsg$(Err)
Fend

' ----------------------------------------------------------
' Visita cada punto ensenado: primero encima (APROX) y luego
' a 5 mm del punto, con pausa para revisar. No mueve la pinza.
' ----------------------------------------------------------
Function ProbarPuntos
    OnErr GoTo ErrPrueba
    VerificarPuntos
    If gPuntosOK = 0 Then Exit Function

    Preparar
    Speed VEL_PRUEBA
    Accel VEL_PRUEBA, VEL_PRUEBA

    Go P(PT_HOME)
    Print "Revisando P", PT_BLOQUE, " (bloque de arriba)"
    VisitarPunto PT_BLOQUE
    Print "Revisando P", PT_FICHA, " (ficha de arriba)"
    VisitarPunto PT_FICHA
    Print "Revisando P", PT_TORRE, " (base de la torre)"
    VisitarPunto PT_TORRE
    Go P(PT_HOME)
    Print "Prueba de puntos terminada"
    Exit Function

ErrPrueba:
    Print "ERROR ", Err, ": ", ErrMsg$(Err)
Fend

Function VisitarPunto(n As Integer)
    Go P(n) +Z(APROX)
    Move P(n) +Z(5)
    Wait 3
    Move P(n) +Z(APROX)
Fend

' ----------------------------------------------------------
Function Preparar
    Motor On
    If POTENCIA_ALTA = 1 Then
        Power High
    Else
        Power Low
    EndIf
    SpeedS VEL_LIN
    AccelS ACC_LIN
    Tool HERRAMIENTA
Fend

' Comprueba que los 4 puntos esten ensenados
Function VerificarPuntos
    gPuntosOK = 1
    If PDef(P(PT_HOME)) = 0 Then
        Print "Falta ensenar P", PT_HOME, " (Home / Retract_Safe)"
        gPuntosOK = 0
    EndIf
    If PDef(P(PT_BLOQUE)) = 0 Then
        Print "Falta ensenar P", PT_BLOQUE, " (bloque de arriba, pila llena)"
        gPuntosOK = 0
    EndIf
    If PDef(P(PT_FICHA)) = 0 Then
        Print "Falta ensenar P", PT_FICHA, " (ficha de arriba, pila llena)"
        gPuntosOK = 0
    EndIf
    If PDef(P(PT_TORRE)) = 0 Then
        Print "Falta ensenar P", PT_TORRE, " (bloque en la base de la torre)"
        gPuntosOK = 0
    EndIf
Fend

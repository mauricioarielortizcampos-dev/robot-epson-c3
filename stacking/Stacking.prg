' ==========================================================
'  Stacking.prg - Tomar de las pilas y armar la torre (ROBOT REAL)
' ==========================================================
#include "Config.inc"

Function PinzaCerrar
    On SAL_PINZA
    Wait T_AGARRE
Fend

Function PinzaAbrir
    Off SAL_PINZA
    Wait T_SOLTAR
Fend

' Baja a P(n) + dz, agarra y sube. Si hay sensor y no detecta
' la pieza, marca gFallo = 1.
Function Agarrar(n As Integer, dz As Real)
    Go P(n) +Z(dz + APROX)
    Move P(n) +Z(dz)
    PinzaCerrar
    Move P(n) +Z(dz + APROX)
    If USAR_SENSOR = 1 Then
        If Sw(ENT_PIEZA) = Off Then
            Print "No se detecto la pieza en P", n
            PinzaAbrir
            gFallo = 1
        EndIf
    EndIf
Fend

' Bloque de arriba: P10 se enseno con la pila llena,
' cada bloque sacado deja el siguiente ALTO_BLOQUE mas abajo
Function TomarBloque
    Print "Tomando bloque ", gBloques + 1
    Agarrar PT_BLOQUE, -gBloques * ALTO_BLOQUE
    gBloques = gBloques + 1
Fend

Function TomarFicha
    Print "Tomando ficha ", gFichas + 1
    Agarrar PT_FICHA, -gFichas * ALTO_FICHA
    gFichas = gFichas + 1
Fend

' P12 = un bloque apoyado en la base de la torre.
' Se agarra cada pieza a la misma distancia de su cara superior,
' asi que la pieza se suelta a: P12 + altura_torre + alto - ALTO_BLOQUE
Function DejarEnTorre(alto As Real)
    Real z
    z = gAltura + alto - ALTO_BLOQUE
    Print "Dejando pieza en torre, altura ", gAltura
    Go P(PT_TORRE) +Z(z + APROX)
    Move P(PT_TORRE) +Z(z)
    PinzaAbrir
    Move P(PT_TORRE) +Z(z + APROX)
    gAltura = gAltura + alto
Fend

' Bloque, ficha, bloque, ficha... hasta vaciar las pilas
Function ConstruirTorre
    Integer turnoBloque
    turnoBloque = EMPEZAR_CON_BLOQUE

    Do While (gFichas < N_FICHAS Or gBloques < N_BLOQUES) And gFallo = 0
        If (turnoBloque = 1 And gBloques < N_BLOQUES) Or gFichas >= N_FICHAS Then
            TomarBloque
            If gFallo = 0 Then DejarEnTorre ALTO_BLOQUE
            turnoBloque = 0
        Else
            TomarFicha
            If gFallo = 0 Then DejarEnTorre ALTO_FICHA
            turnoBloque = 1
        EndIf
    Loop
Fend

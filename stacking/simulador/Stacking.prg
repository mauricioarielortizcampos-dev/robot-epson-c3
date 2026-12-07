' Stacking.prg - Tomar del alimentador y apilar en la torre
#include "Config.inc"

' Toma la ficha de ARRIBA de la pila de fichas
Function TomarFicha
    Real z
    z = (N_FICHAS - 1 - gFichas) * ALTO_FICHA
    Print "Tomando ficha ", gFichas + 1
    Go P21 +Z(z + APROX)
    Move P21 +Z(z)
    On SAL_PINZA
    Wait T_AGARRE
    Move P21 +Z(z + APROX)
    gFichas = gFichas + 1
Fend

' Toma el bloque de ARRIBA de la pila de bloques
Function TomarBloque
    Real z
    z = (N_BLOQUES - 1 - gBloques) * ALTO_BLOQUE
    Print "Tomando bloque ", gBloques + 1
    Go P20 +Z(z + APROX)
    Move P20 +Z(z)
    On SAL_PINZA
    Wait T_AGARRE
    Move P20 +Z(z + APROX)
    gBloques = gBloques + 1
Fend

' Deja la pieza sujeta encima de la torre y suma su altura
Function DejarEnTorre(alto As Real)
    Real z
    z = gAltura + alto
    Print "Dejando pieza en torre, altura ", gAltura
    Go P22 +Z(z + APROX)
    Move P22 +Z(z)
    Off SAL_PINZA
    Wait T_SOLTAR
    Move P22 +Z(z + APROX)
    gAltura = gAltura + alto
Fend

' Bloque, ficha, bloque, ficha... hasta vaciar el alimentador
Function ConstruirTorre
    Integer turnoBloque
    turnoBloque = EMPEZAR_CON_BLOQUE

    Do While gFichas < N_FICHAS Or gBloques < N_BLOQUES
        If (turnoBloque = 1 And gBloques < N_BLOQUES) Or gFichas >= N_FICHAS Then
            TomarBloque
            DejarEnTorre ALTO_BLOQUE
            turnoBloque = 0
        Else
            TomarFicha
            DejarEnTorre ALTO_FICHA
            turnoBloque = 1
        EndIf
    Loop
Fend

' ============================================================
'  Pick and Place - version para el simulador (RC+ 5 Simple)
'  Basado en Main.prg de PickPlaceDEMOl3LASTEST3
' ============================================================
Global Double TokenHeight
Global Double BlockHeight

Function main
    Integer TokenID
    Integer BlockID
    Integer TotalTokens
    Integer TotalBlocks

    Motor On
    Power High
    Speed 30
    Accel 30, 30
    SpeedS 100
    AccelS 500

    ' --- Estaciones y herramienta (medidas de los STEP del simulador) ---
    ' Robot en el simulador: X = 80, Y = -70 (coordenadas de robot =
    ' coordenadas del simulador - base del robot). Origen de cada Local =
    ' origen del modelo CAD, sobre la cara superior (Z = 10). Z del Local
    ' invertido: en este programa -Z significa "subir".
    Local 1, XY(-220.556, 335.0, 10, 0, 180, 0)     ' CAD_3 Alignment Fixture
    Local 2, XY(251.667, 386.111, 10, 0, 0, 180)    ' CAD_1 Infeed Fixture (girado 180)
    Local 3, XY(-58.333, 438.0, 10, 0, 180, 0)      ' CAD_2 Part Tray (Y = 368 en el simulador)

    ' Puntos de las estaciones, segun las guias de los modelos CAD
    ' Token: centro del alojamiento entre los pines X=30 (Y 4.32 y 22)
    ' Block: esquina entre el pin (22,36) y los pines (30,52) y (42,52)
    ' Z = -6: parte superior de la pieza (6 mm) apoyada en la placa
    Infeed_Token = XY(-42.5, 13.16, -6, 0, 0, 0) /2
    Infeed_Block = XY(-34.5, 37.5, -6, 0, 0, 0) /2
    Align_Token = XY(-42.5, 13.16, -6, 0, 0, 0) /1
    Align_Block = XY(-34.5, 37.5, -6, 0, 0, 0) /1
    ' Bandeja: alojamientos en X = 25, 55, 85 (tokens Y = 45, blocks Y = 15)
    Tray_Token = XY(-25, 45, 0, 0, 0, 0) /3
    Tray_Block = XY(-25, 15, 0, 90, 0, 0) /3

    ' Ventosa de EOAT_Assembly_Suction: punta a 95.17 mm de la brida
    TLSet 1, XY(0, 0, 95.17, 0, 0, 0)
    Tool 1

    TotalTokens = 2
    TotalBlocks = 2
    TokenHeight = 6.0
    BlockHeight = 6.0

    Go Retract_Safe

    ' Recorre las posiciones 2, 1 y 0 (3 piezas)
    For TokenID = TotalTokens To 0 Step -1
        Call Pick_Infeed_Token(TokenID)
        Call Alignment_Token(TokenID)
        Call Place_Tray_Token(TokenID)
    Next TokenID

    For BlockID = TotalBlocks To 0 Step -1
        Call Pick_Infeed_Block(BlockID)
        Call Alignment_Block(BlockID)
        Call Place_Tray_Block(BlockID)
    Next BlockID

    Go Retract_Safe
Fend

' --- FUNCIONES DE TOKENS ---

Function Pick_Infeed_Token(id As Integer)
    Print "Picking Token from Infeed. Token ID = ", id
    Go Infeed_Token -Z(50 + (id * TokenHeight)) CP
    Move Infeed_Token -Z(id * TokenHeight)
    On 8
    Wait 0.5
    Move Infeed_Token +X(-1) -Z(80 + (id * TokenHeight)) CP
Fend

Function Alignment_Token(id As Integer)
    Print "Aligning Token. Token ID = ", id
    Go Align_Token -Z(20) CP
    Move Align_Token
    Off 8
    Move Align_Token +X(5)
    Move Align_Token +X(5) -Z(5) CP
    Go Align_Token -Z(5) CP
    Move Align_Token
    On 8
    Wait 0.5
    Move Align_Token -Z(20) CP
Fend

Function Place_Tray_Token(id As Integer)
    Print "Placing Token in Tray. Tray Position ID = ", id
    Go Tray_Token +X(-30.0 * id) +Y(-0.05 * id) -Z(50) CP
    Move Tray_Token +X(-30.0 * id) +Y(-0.05 * id)
    Off 8
    Wait 0.5
    Move Tray_Token +X(-30.0 * id) +Y(-0.05 * id) -Z(80) CP
Fend

' --- FUNCIONES DE BLOCKS ---

Function Pick_Infeed_Block(id As Integer)
    Print "Picking Block from Infeed. Block ID = ", id
    Go Infeed_Block -Z(50 + (id * BlockHeight)) CP
    Move Infeed_Block -Z(id * BlockHeight)
    On 8
    Wait 0.5
    Move Infeed_Block +X(-1) +Y(1) -Z(80 + (id * BlockHeight)) CP
Fend

Function Alignment_Block(id As Integer)
    Print "Aligning Block. Block ID = ", id
    Go Align_Block -Z(20) CP
    Move Align_Block
    Off 8
    Move Align_Block +Y(-5)
    Move Align_Block +X(5) +Y(-6) CP
    Move Align_Block +X(5) +Y(-6) -Z(5) CP
    Go Align_Block -Z(5) CP
    Move Align_Block
    On 8
    Wait 0.5
    Move Align_Block -Z(20) CP
Fend

Function Place_Tray_Block(id As Integer)
    Print "Placing Block in Tray. Block Position ID = ", id
    Go Tray_Block +X(-30.0 * id) +Y(-0.05 * id) -Z(50) CP
    Move Tray_Block +X(-30.0 * id) +Y(-0.05 * id)
    Off 8
    Wait 0.5
    Move Tray_Block +X(-30.0 * id) +Y(-0.05 * id) -Z(80) CP
Fend

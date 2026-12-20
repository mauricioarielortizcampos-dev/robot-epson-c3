Integer Tokens
Integer Blocks
Double TokenHeight
Double BlockHeight

' --- Stacking ---
Integer StackTokens
Integer StackBlocks
Double StackHeight
Double ReleaseGap
Double SlowDist

Function main

Motor On
Power High
Speed 30
Accel 30, 30
SpeedS 500
AccelS 5000
Tool 2

Tokens = 2
Blocks = 2
TokenHeight = 6.0
BlockHeight = 6.0
Integer TokenID
Integer BlockID

' Stacking: indice de la pieza de ARRIBA del infeeder (9 ... 0 = 10 piezas)
StackTokens = 9
StackBlocks = 9

' Soltar en la torre: mm por ENCIMA de la altura calculada, y
' mm finales que baja despacio. Si todavia presiona, sube ReleaseGap.
ReleaseGap = 4.0
SlowDist = 5.0

' ================= MENU =================
Integer Opcion
Opcion = 0
Do While Opcion < 1 Or Opcion > 3
	Print ""
	Print "Que programa quieres ejecutar?"
	Print "  1 = Pick and place"
	Print "  2 = Stacking"
	Print "  3 = Pick and place y luego stacking"
	Print "Escribe 1, 2 o 3 y presiona Enter:"
	Input Opcion
	If Opcion < 1 Or Opcion > 3 Then Print "Opcion no valida"
Loop

Go Retract_Safe

' ================= 1) PICK AND PLACE =================
If Opcion = 1 Or Opcion = 3 Then
	For TokenID = Tokens To 0 Step -1
		Pick_Infeed_Token()
		Alignment_Token()
		Place_Tray_Token()
	Next TokenID

	For BlockID = Blocks To 0 Step -1
		Pick_Infeed_Block()
		Alignment_Block()
		Place_Tray_Block()
	Next BlockID

	Go Retract_Safe
	Off 8
	Print "=== Pick and place terminado ==="
EndIf

' ================= 2) PAUSA PARA EL SETUP =================
' Solo cuando se corren los dos: el infeeder quedo vacio
If Opcion = 3 Then
	Print "SETUP DEL STACKING:"
	Print "  - Llena el infeeder con ", StackBlocks + 1, " blocks y ", StackTokens + 1, " tokens"
	Print "  - Deja libre el lugar de la torre (P20)"
	Print "Cuando termines, presiona Continue en la ventana Run"
	Pause
EndIf

' ================= 3) STACKING =================
If Opcion = 2 Or Opcion = 3 Then
	Stacking()
	Go Retract_Safe
	Off 8
	Print "=== Stacking terminado. Altura de la torre: ", StackHeight, " mm ==="
EndIf

Fend

Function Pick_Infeed_Token
	'Pick Token from Infeed
	Print "Picking Token from Infeed. Token ID = ", Tokens
	Go Infeed_Token +Z(50 + (Tokens * TokenHeight))
	Move Infeed_Token +Z(Tokens * TokenHeight)
	On 8
	Wait .5
	Move Infeed_Token +X(-1) +Z(60 + (Tokens * TokenHeight)) CP
	'Tokens = Tokens - 1
Fend


Function Pick_Infeed_Block
	'Pick Block from Infeed
	Print "Picking Block from Infeed. Block ID = ", Blocks
	Go Infeed_Block +Z(50 + (Blocks * BlockHeight))
	Move Infeed_Block +Z(Blocks * BlockHeight)
	On 8
	Wait .5
	Move Infeed_Block +X(-1) +Y(1) +Z(60 + (Blocks * BlockHeight)) CP
	'Blocks = Blocks - 1
Fend


Function Alignment_Token
	'Alignment Token
	Print "Aligning Token. Token ID = ", Tokens
	Go Align_Token +Z(50)
	Move Align_Token
	Off 8
	Move Align_Token +X(5)
	Move Align_Token +X(5) +Z(25)
	Go Align_Token +Z(25)
	Move Align_Token +X(2)
	On 8
	Wait .5
	Move Align_Token +Z(30) CP
Fend


Function Alignment_Block
	'Alignment Block
	Print "Aligning Block. Block ID = ", Blocks
	Go Align_Block +Z(50)
	Move Align_Block -X(5)
	Off 8
	Move Align_Block +X(-5)
	Move Align_Block +X(-5) -Z(5)
	Go Align_Block +Z(2) +X(-1)
	Move Align_Block -Y(6.5) +X(-1) CP
	Move Align_Block -Y(6.5) +X(-1) +Z(15)
	Go Align_Block +Z(15) CP
	Move Align_Block +Z(0.79) +Y(1) +X(0.1)
	On 8
	Wait .5
	Move Align_Block +Z(40) CP
Fend


Function Place_Tray_Token
	'Tray Token
	Print "Placing Token in Tray. Tray Position ID = ", Tokens
	Go Tray_Token -X(-.05 * Tokens) -Y(-30. * Tokens) -Z(50) CP
	Move Tray_Token -X(-.05 * Tokens) -Y(-30. * Tokens)
	If Tokens = 2 Then Move Tray_Token -X((-.05 * Tokens)) -Y((-30. * Tokens) + 1) +Z(15.5)
	If Tokens = 1 Then Move Tray_Token -X(-.05 * Tokens) -Y(-30. * Tokens) +Z(8.6)
	Off 8
	Move Tray_Token -X(-.05 * Tokens - 1) -Y(-30. * Tokens) CP
	Move Tray_Token -X(-.05 * Tokens - 1) -Y(-30. * Tokens) -Z(50) CP

	Tokens = Tokens - 1
Fend


Function Place_Tray_Block
	'Tray Block
	Print "Placing Block in Tray. Block Position ID = ", Blocks
    Move Tray_Block -X(-.05 * Blocks) -Y(-30. * Blocks) -Z(40)
    Move Tray_Block -X(-.05 * Blocks) -Y(-30. * Blocks)
    If Blocks = 2 Then Go Tray_Block -X((-.05 * Blocks) + 1.2) -Y((-30. * Blocks) + 1.2) +Z(16)
    If Blocks = 1 Then Go Tray_Block -X(-.05 * Blocks + 1) -Y(-30. * Blocks + 1) +Z(7.2)
    Off 8
	Wait .5
	Move Tray_Block -X(-.05 * Blocks) -Y(-30. * Blocks) -Z(50) CP
	Blocks = Blocks - 1
Fend


' ============================================================
'  STACKING: toma del infeeder (sin alignment) y apila en la
'  torre, alternando block y token. Toma las piezas con
'  Stack_Pick_Block / Stack_Pick_Token: los mismos puntos que el
'  pick and place, pero bajando despacio los ultimos mm.
'
'  Punto nuevo a ensenar (Local 0, con Tool 2):
'    P20 (Stack_Base) = ventosa apoyada sobre UN block puesto
'                       en el lugar de la torre
' ============================================================
Function Stacking
	If PDef(P20) = 0 Then
		Print "Falta ensenar P20 (Stack_Base): ventosa sobre un block en el lugar de la torre"
		Exit Function
	EndIf
	Tokens = StackTokens
	Blocks = StackBlocks
	StackHeight = 0
	Print "=== Iniciando stacking ==="

	Do While Tokens >= 0 Or Blocks >= 0
		If Blocks >= 0 Then
			Stack_Pick_Block()
			Place_Stack(BlockHeight)
			Blocks = Blocks - 1
		EndIf
		If Tokens >= 0 Then
			Stack_Pick_Token()
			Place_Stack(TokenHeight)
			Tokens = Tokens - 1
		EndIf
	Loop
Fend


' Suelta la pieza encima de la torre y suma su altura.
' Como P20 se enseno sobre un block de 6 mm, la pieza
' nueva se suelta StackHeight mm mas arriba de ese punto.
Function Place_Stack(alto As Double)
	Double z
	' -Z = subir en el Local 3 (donde esta P20)
	z = StackHeight + ReleaseGap
	Print "Stacking piece. Tower height = ", StackHeight
	Go P20 +Z(StackHeight + 50)
	' Baja rapido hasta SlowDist mm antes de soltar
	Move P20 +Z(z + SlowDist)
	' Ultimos mm despacio, sin aplastar la torre
	SpeedS 20
	AccelS 200
	Move P20 +Z(z)
	Off 8
	Wait .5
	' Se separa despacio para no mover la pieza
	Move P20 +Z(z + SlowDist)
	SpeedS 500
	AccelS 5000
	Move P20 +Z(StackHeight + 50) CP
	StackHeight = StackHeight + alto
Fend


' --- TOMAR DEL INFEEDER SUAVE (solo stacking) ---
' Igual que Pick_Infeed_*, pero los ultimos SlowDist mm los baja
' y los sube despacio. En el Local del infeeder +Z = subir.
Function Stack_Pick_Token
	Double z
	z = Tokens * TokenHeight
	Print "Picking Token from Infeed (suave). Token ID = ", Tokens
	Go Infeed_Token +Z(50 + z)
	Move Infeed_Token +Z(z + SlowDist)
	SpeedS 20
	AccelS 200
	Move Infeed_Token +Z(z)
	On 8
	Wait .5
	Move Infeed_Token +Z(z + SlowDist)
	SpeedS 500
	AccelS 5000
	Move Infeed_Token +X(-1) +Z(60 + z) CP
Fend


Function Stack_Pick_Block
	Double z
	z = Blocks * BlockHeight
	Print "Picking Block from Infeed (suave). Block ID = ", Blocks
	Go Infeed_Block +Z(50 + z)
	Move Infeed_Block +Z(z + SlowDist)
	SpeedS 20
	AccelS 200
	Move Infeed_Block +Z(z)
	On 8
	Wait .5
	Move Infeed_Block +Z(z + SlowDist)
	SpeedS 500
	AccelS 5000
	Move Infeed_Block +X(-1) +Y(1) +Z(60 + z) CP
Fend

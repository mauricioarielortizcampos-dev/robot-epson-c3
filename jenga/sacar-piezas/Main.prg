' =====================================================================
'  JengaTower - Main.prg   (Epson RC+ 5.0 / SPEL+)
'  Saca los bloques CENTRALES de los pisos 5, 6 y 7 de la torre,
'  succionando la punta de la pieza con el nozzle horizontal y tirando
'  en linea recta. No arma nada: la pieza se suelta lejos de la torre.
'
'  Al iniciar pregunta en la ventana Run:
'    1) Altura de la torre (numero de pisos)
'    2) Direccion del ultimo piso: X o Y
'
'  Pisos en X -> se sacan por el FRENTE  (Ori_Frente, nozzle hacia +X)
'  Pisos en Y -> se sacan por la DERECHA (Ori_Derecha, nozzle hacia +Y)
'  Si Ori_Derecha aun no esta ensenado, dejar DerechaLista = False y esas
'  piezas se saltan.
'
'  Local de la torre (LocalTorre): origen en la esquina inferior izquierda
'  de la placa, Z=0 en la mesa, torre hacia +X, -Y.
'
'  PUNTOS (se usa su orientacion y configuracion de brazo):
'    Retract_Safe, Ori_Frente, Ori_Derecha
' =====================================================================

' ---------------- Pieza / torre ----------------
Double LargoPieza
Double AnchoPieza
Double AltoPieza
Double Holgura
Integer LocalTorre
Double OffsetX
Double OffsetY
Double ZBaseTorre

' ---------------- Datos que se piden ----------------
Integer NumPisos
Integer DirUltimo
Integer DirPiso1

' ---------------- Plan ----------------
Integer PlanPiso(2)
Integer PlanPos(2)        ' 0 = izq/frente, 1 = centro, 2 = der/fondo
Boolean DerechaLista

' ---------------- Vacio ----------------
Integer SalidaVacio
Double TiempoVacio
Double TiempoSoltar

' ---------------- Movimiento ----------------
Double Aprox              ' mm de separacion lateral antes de tocar
Double PresionLateral     ' mm que empuja de mas contra la punta al succionar
Double AlejarSoltar       ' mm extra que se aleja antes de soltar la pieza
Double ZSoltar            ' Z (en el Local) a la que suelta la pieza sacada
Double MargenSeguro
Double ZViaje
Integer VelLenta
Integer VelSacar
Integer VelRapida

' ---------------- Internas ----------------
Double PosX
Double PosY
Integer RespXY

Function main
	Integer k

	' ===== CONFIGURACION =====
	LargoPieza = 75.0
	AnchoPieza = 25.0
	AltoPieza = 15.0
	Holgura = 0.5

	LocalTorre = 2
	OffsetX = 9.842
	OffsetY = -22.0
	ZBaseTorre = -4.5

	SalidaVacio = 8
	TiempoVacio = 0.8
	TiempoSoltar = 0.5

	Aprox = 30
	PresionLateral = 0.5
	AlejarSoltar = 50
	ZSoltar = 40
	MargenSeguro = 40
	VelLenta = 50
	VelSacar = 30
	VelRapida = 500

	DerechaLista = False      ' poner True cuando Ori_Derecha este ensenado

	' Plan: bloque central de los pisos 5, 6 y 7
	PlanPiso(0) = 5
	PlanPos(0) = 1
	PlanPiso(1) = 6
	PlanPos(1) = 1
	PlanPiso(2) = 7
	PlanPos(2) = 1
	' ==========================

	Motor On
	Power High
	Speed 20
	Accel 20, 20
	SpeedS VelRapida
	AccelS 3000
	Tool 1

	Off SalidaVacio

	Pedir_Datos()
	DirPiso1 = (DirUltimo + (NumPisos - 1)) Mod 2

	ZViaje = ZBaseTorre + NumPisos * AltoPieza + MargenSeguro + 20
	If ZViaje < CZ(Retract_Safe) Then ZViaje = CZ(Retract_Safe)
	Print "Torre de ", NumPisos, " pisos. Z de viaje = ", ZViaje

	Go Retract_Safe
	Move Retract_Safe :Z(ZViaje)

	For k = 0 To 2
		Sacar_Pieza(PlanPiso(k), PlanPos(k))
	Next k

	Go Retract_Safe :Z(ZViaje)
	Go Retract_Safe
	Print "Listo."
Fend


Function Pedir_Datos
	Boolean ok
	ok = False
	Do While ok = False
		Print "Altura de la torre (numero de pisos):"
		Input NumPisos
		If NumPisos >= 8 And NumPisos <= 18 Then
			ok = True
		Else
			Print "Valor no valido (minimo 8)."
		EndIf
	Loop
	Print "Direccion del ULTIMO piso (lado largo): X o Y"
	Pedir_XY()
	DirUltimo = RespXY
Fend


Function Pedir_XY
	String resp$
	Boolean ok
	ok = False
	Do While ok = False
		Input resp$
		resp$ = UCase$(resp$)
		If resp$ = "X" Then
			RespXY = 0
			ok = True
		ElseIf resp$ = "Y" Then
			RespXY = 1
			ok = True
		Else
			Print "Escribe X o Y."
		EndIf
	Loop
Fend


' Centro de la pieza iPos en un piso X (0) o Y (1), relativo a la esquina del hueco
Function Calcular_Pos(dirPiso As Integer, iPos As Integer)
	Double paso
	paso = AnchoPieza + Holgura
	If dirPiso = 0 Then
		PosX = LargoPieza /2
		PosY = -(AnchoPieza / 2 + iPos * paso)
	Else
		PosX = AnchoPieza /2 + iPos * paso
		PosY = -(LargoPieza / 2)
	EndIf
Fend


' Deja en P102 el punto del nozzle frente a la punta de la pieza:
'   piso X -> cara frente  (Ori_Frente),  sepMM hacia -X
'   piso Y -> cara derecha (Ori_Derecha), sepMM hacia -Y
' sepMM > 0 = separado de la pieza, sepMM < 0 = empujando contra ella
Function Punto_Lateral(dirPiso As Integer, iPos As Integer, zc As Double, sepMM As Double)
	Calcular_Pos(dirPiso, iPos)
	If dirPiso = 0 Then
		P102 = Ori_Frente :X(OffsetX - sepMM) :Y(OffsetY + PosY) :Z(zc)
	Else
		P102 = Ori_Derecha :X(OffsetX + PosX) :Y(OffsetY - LargoPieza - sepMM) :Z(zc)
	EndIf
	PLocal(102) = LocalTorre
Fend


' ---------------------------------------------------------------------
' Saca la pieza tirando en linea recta y la suelta lejos de la torre
' ---------------------------------------------------------------------
Function Sacar_Pieza(piso As Integer, iPos As Integer)
	Integer d
	Double zc

	d = (DirPiso1 + (piso - 1)) Mod 2
	zc = ZBaseTorre + (piso - 1) * AltoPieza + AltoPieza / 2

	If d = 1 And DerechaLista = False Then
		Print "Piso ", piso, ": va por la DERECHA y Ori_Derecha no esta listo. Se salta."
		Exit Function
	EndIf

	If d = 0 Then
		Print "Sacando centro del piso ", piso, " por el FRENTE"
	Else
		Print "Sacando centro del piso ", piso, " por la DERECHA"
	EndIf

	' Llegar por arriba y bajar en vertical, separado de la torre
	Punto_Lateral(d, iPos, zc, Aprox)
	Go P102 :Z(ZViaje)
	Move P102
	' Acercarse y succionar la punta
	SpeedS VelLenta
	Punto_Lateral(d, iPos, zc, -PresionLateral)
	Move P102
	On SalidaVacio
	Wait TiempoVacio
	' Tirar en linea recta hasta que salga completa
	SpeedS VelSacar
	Punto_Lateral(d, iPos, zc, LargoPieza + Aprox)
	Move P102
	' Alejarse un poco mas, bajar y soltar lejos de la torre
	SpeedS VelLenta
	Punto_Lateral(d, iPos, zc, LargoPieza + Aprox + AlejarSoltar)
	Move P102
	Move P102 :Z(ZSoltar)
	Off SalidaVacio
	Wait TiempoSoltar
	SpeedS VelRapida
	Move P102 :Z(ZViaje)
Fend


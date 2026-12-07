' =====================================================================
'  JengaTower - Main.prg   (Epson RC+ 5.0 / SPEL+)
'  Juego de Jenga sobre UNA torre (8 pisos):
'  saca 6 piezas de los pisos del medio succionando la punta de la
'  pieza con el nozzle HORIZONTAL (cara frente o derecha), y las pone
'  cruzadas arriba en los pisos 9 y 10. No toca el piso 1 ni el 8.
'
'  Plan (fijo):
'    piso 5 (frente) : centro, luego borde izquierdo  (queda el derecho)
'    piso 4 (derecha): centro, luego borde del fondo  (queda el del frente)
'    piso 3 (frente) : centro, luego borde derecho    (queda el izquierdo)
'
'  Al iniciar pregunta en la ventana Run:
'    1) Altura de la torre (numero de pisos)
'    2) Direccion del ultimo piso: X o Y
'
'  Local de la torre (LocalTorre): origen en la esquina inferior izquierda
'  de la placa, Z=0 en la mesa, torre hacia +X, -Y. El robot esta del lado
'  -X ("frente"). "Derecha" = cara -Y. La cara de atras no se usa.
'
'  PUNTOS (solo se usa su orientacion U/V/W, la posicion no importa):
'    Retract_Safe : posicion segura, punta hacia abajo
'    Ori_Frente   : nozzle HORIZONTAL apuntando hacia +X del Local
'                   (como para succionar la punta de una pieza desde el frente)
'    Ori_Derecha  : nozzle HORIZONTAL apuntando hacia +Y del Local
'                   (como para succionar la punta de una pieza desde la derecha)
' =====================================================================

' ---------------- Pieza / torre ----------------
Integer PiezasPorPiso
Double LargoPieza
Double AnchoPieza
Double AltoPieza
Double Holgura
Integer LocalTorre
Double OffsetX            ' esquina del hueco respecto a la esquina de la base
Double OffsetY
Double ZBaseTorre         ' Z (en el Local) donde apoya el piso 1

' ---------------- Datos que se piden ----------------
Integer NumPisos
Integer DirUltimo         ' 0 = X, 1 = Y
Integer DirPiso1

' ---------------- Plan de extraccion ----------------
Integer PlanPiso(5)
Integer PlanPos(5)        ' 0 = izquierda/frente, 1 = centro, 2 = derecha/fondo

' ---------------- Vacio ----------------
Integer SalidaVacio
Double TiempoVacio
Double TiempoSoltar

' ---------------- Movimiento ----------------
Double Aprox              ' mm de separacion lateral antes de tocar / al retirarse
Double PresionLateral     ' mm que empuja de mas contra la punta al succionar
Double PlaceGap           ' mm por encima de su sitio en que se suelta
Double MargenSeguro
Double ZViaje
Integer VelLenta
Integer VelSacar          ' SpeedS al tirar la pieza hacia afuera
Integer VelRapida

' ---------------- Internas ----------------
Double PosX
Double PosY
Integer RespXY
Double UFrente            ' orientacion del nozzle horizontal (frente, hacia +X)
Double VFrente
Double WFrente
Double UDerecha           ' orientacion del nozzle horizontal (derecha, hacia +Y)
Double VDerecha
Double WDerecha

Function main
	Integer k
	Integer piso
	Integer dir5

	' ===== CONFIGURACION =====
	PiezasPorPiso = 3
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
	PlaceGap = 1.0
	MargenSeguro = 40
	VelLenta = 50
	VelSacar = 30
	VelRapida = 500

	' Nozzle horizontal: W = -90 lo pone horizontal. U elige hacia donde apunta.
	' V gira el nozzle sobre su propio eje: si algun punto no alcanza, usar 90 o -90.
	UFrente = -90         ' apunta a +X (cara frente)
	VFrente = 0
	WFrente = -90
	UDerecha = 0          ' apunta a +Y (cara derecha)
	VDerecha = 0
	WDerecha = -90

	' Plan: (piso, pieza) en orden. Pieza: 0 = izq/frente, 1 = centro, 2 = der/fondo
	PlanPiso(0) = 5
	PlanPos(0) = 1
	PlanPiso(1) = 5
	PlanPos(1) = 0
	PlanPiso(2) = 4
	PlanPos(2) = 1
	PlanPiso(3) = 4
	PlanPos(3) = 2
	PlanPiso(4) = 3
	PlanPos(4) = 1
	PlanPiso(5) = 3
	PlanPos(5) = 2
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

	' El plan supone piso 5 de frente (X), piso 4 derecha (Y), piso 3 frente (X)
	dir5 = (DirPiso1 + 4) Mod 2
	If dir5 <> 0 Then
		Print "ATENCION: con estos datos el piso 5 va en Y (no de frente)."
		Print "Las caras se eligen solas segun la direccion de cada piso."
		Print "Pulsa Continue para seguir o Stop para cancelar."
		Pause
	EndIf

	ZViaje = ZBaseTorre + (NumPisos + 2) * AltoPieza + MargenSeguro + 20
	If ZViaje < CZ(Retract_Safe) Then ZViaje = CZ(Retract_Safe)
	Print "Torre de ", NumPisos, " pisos. Z de viaje = ", ZViaje

	Go Retract_Safe
	Move Retract_Safe :Z(ZViaje)

	For k = 0 To 5
		Sacar_Pieza(PlanPiso(k), PlanPos(k))
		piso = NumPisos + 1 + Int(k / 3)
		Colocar_Arriba(piso, k Mod 3)
	Next k

	Go Retract_Safe :Z(ZViaje)
	Go Retract_Safe
	Print "Listo: torre de ", NumPisos + 2, " pisos."
Fend


Function Pedir_Datos
	Boolean ok
	ok = False
	Do While ok = False
		Print "Altura de la torre (numero de pisos):"
		Input NumPisos
		If NumPisos >= 6 And NumPisos <= 16 Then
			ok = True
		Else
			Print "Valor no valido."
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
'   piso X -> punta en la cara frente  (nozzle apunta +X), sepMM hacia -X
'   piso Y -> punta en la cara derecha (nozzle apunta +Y), sepMM hacia -Y
' sepMM > 0 = separado de la pieza, sepMM < 0 = empujando contra ella
Function Punto_Lateral(dirPiso As Integer, iPos As Integer, zc As Double, sepMM As Double)
	Calcular_Pos(dirPiso, iPos)
	If dirPiso = 0 Then
		P102 = Retract_Safe :U(UFrente) :V(VFrente) :W(WFrente) :X(OffsetX - sepMM) :Y(OffsetY + PosY) :Z(zc)
	Else
		P102 = Retract_Safe :U(UDerecha) :V(VDerecha) :W(WDerecha) :X(OffsetX + PosX) :Y(OffsetY - LargoPieza - sepMM) :Z(zc)
	EndIf
	PLocal(102) = LocalTorre
Fend


' ---------------------------------------------------------------------
' Saca la pieza iPos del piso indicado tirando en linea recta
' ---------------------------------------------------------------------
Function Sacar_Pieza(piso As Integer, iPos As Integer)
	Integer d
	Double zc

	d = (DirPiso1 + (piso - 1)) Mod 2
	zc = ZBaseTorre + (piso - 1) * AltoPieza + AltoPieza / 2
	If d = 0 Then
		Print "Sacando piso ", piso, " pieza ", iPos + 1, " por el FRENTE"
	Else
		Print "Sacando piso ", piso, " pieza ", iPos + 1, " por la DERECHA"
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
	SpeedS VelRapida
	Move P102 :Z(ZViaje)
Fend


' ---------------------------------------------------------------------
' Coloca la pieza (sostenida por la punta) en el piso de arriba
' ---------------------------------------------------------------------
Function Colocar_Arriba(piso As Integer, iPos As Integer)
	Integer d
	Double zc

	d = (DirPiso1 + (piso - 1)) Mod 2
	zc = ZBaseTorre + (piso - 1) * AltoPieza + AltoPieza / 2 + PlaceGap
	Print "Colocando piso ", piso, " pieza ", iPos + 1

	Punto_Lateral(d, iPos, zc, 0)
	Go P102 :Z(ZViaje)
	SpeedS VelLenta
	Move P102
	Off SalidaVacio
	Wait TiempoSoltar
	' Retirarse en linea recta y subir
	Punto_Lateral(d, iPos, zc, Aprox)
	Move P102
	SpeedS VelRapida
	Move P102 :Z(ZViaje)
Fend


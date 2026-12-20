' =====================================================================
'  jengaHMIred - Main.prg   (ROBOT REAL, HMI Weintek por Ethernet)
'
'  ARMAR : desarma la torre A desde arriba y arma la torre B
'          (mismo metodo que el programa anterior, nozzle hacia abajo).
'  QUITAR: saca UNA pieza que elige el usuario (torre, piso, posicion)
'          con el nozzle horizontal, si el robot llega y la torre aguanta.
'
'  Manejo: HMI Weintek (MT8071iP/MT8072iP) por TCP/IP, como el ejemplo
'  del curso (HMI_Robot_template):
'    #201 = ordenes del HMI al robot (texto + CR LF)
'    #202 = estado del robot al HMI, cada 0.2 s (una linea de 61 caracteres)
'  Ordenes: CARGAR n d | REVISAR p q | QUITAR p q | ARMAR | PAUSA | SEGUIR | ENSAYO 0/1
'    n = pisos (2-18), d = ultimo piso 0=X 1=Y, p = piso, q = pieza 1-3
'  Linea de estado (posiciones desde 0):
'    0 estado (0 listo, 1 trabajando, 2 bloqueado)   1 ensayo (0/1)
'    2-3 pisos de la torre A   4 direccion del piso 1 (0=X 1=Y)
'    5-22 un digito por piso (1 a 18): suma de 1 (pieza 1), 2 (pieza 2), 4 (pieza 3)
'    23-58 mensaje (36 caracteres)
'
'  AJUSTES: funcion Configurar. Empezar siempre con Ensayo = True.
'
'  LOCALS: uno por base, origen en la esquina inferior izquierda de la
'  placa, Z hacia ARRIBA, torre hacia +X y -Y.
'  PUNTOS: Retract_Safe (posicion segura, punta hacia abajo).
'
'  Posiciones:  piso en X -> 1 = borde +Y,  2 = centro, 3 = borde -Y
'               piso en Y -> 1 = borde -X,  2 = centro, 3 = borde +X
' =====================================================================

' ---------------- Estado de las torres (se conserva al apagar) -------
' Torre 0 = A (la que se desarma)   Torre 1 = B (la que se arma)
Global Preserve Integer gAltura(1)        ' pisos de cada torre
Global Preserve Integer gDir1             ' direccion del piso 1: 0 = X, 1 = Y
Global Preserve Integer gHay(1, 18, 2)    ' 1 = la pieza esta en su sitio

' ---------------- Pedido desde la pantalla ----------------
Global Integer gTorre                     ' 0 = A, 1 = B
Global Integer gPiso
Global Integer gPos                       ' 0, 1, 2
Global Boolean gOcupado
Global Boolean gParar
Global Boolean gPausado                   ' la tarea main esta detenida con Halt (boton Pause del HMI)
Global Boolean gBloqueado                 ' hubo un error: hay que reiniciar
Global String gMsg$

' ---------------- Red con el HMI ----------------
Global Integer gPedido                    ' 0 nada, 1 cargar, 2 revisar, 3 quitar, 4 armar
Global Integer gPedN
Global Integer gPedD
Global String gLinea$
String gP$(0)                     ' palabras de la ultima orden del HMI

' ---------------- Configuracion ----------------
Double LargoPieza
Double AnchoPieza
Double AltoPieza
Double Holgura
Double GiroY
Double GiroBase
Integer LocalT(1)
Double ZBase(1)
Double AjusteArribaX(1)   ' mm extra en X al bajar con el nozzle vertical, por torre
Double AjusteArribaY(1)   ' mm extra en Y al bajar con el nozzle vertical, por torre
Double OffsetX
Double OffsetY
Boolean Ensayo            ' True = se acerca a SepEnsayo mm y no toca nada
Boolean PotenciaAlta
Double SepEnsayo
Double EspesorBase        ' mm entre la mesa y la cara de abajo del piso 1
Double AlturaMinMesa      ' altura minima del nozzle horizontal sobre la mesa
Integer SalidaVacio
Double TiempoVacio
Double TiempoSoltar
Double PlaceGap
Double PickPresion
Double MargenSeguro
Double Aprox
Double PresionLateral
Double AlejarSoltar
Double SepEntrada        ' mm extra delante de la torre donde entra el nozzle horizontal
Integer VelLenta
Integer VelVertical
Integer VelSacar
Integer VelRapida

' ---------------- Internas ----------------
Double PosX
Double PosY
Double PosU
Double ZViaje
Double OriU
Double OriV
Integer OriFlip
Integer OriJ4
Integer OriJ6
String gDiag$
Double ZEntrada
Double ZSalida
Double SepSoltar         ' separacion de la torre donde suelta la pieza (elegida al revisar)
Double VertU
Double VertV
Double VertW
Double RLx
Double RLy
Double RLz

Function main
	Integer n
	Configurar()
	gOcupado = False
	gParar = False
	gPausado = False
	gBloqueado = False
	gPedido = 0
	gMsg$ = "Ready"
	gTorre = 0
	MemOff 201
	MemOff 202
	' Si el robot no esta en Retract_Safe no acepta ordenes de movimiento
	If Dist(Here, Retract_Safe) > 30 Then
		gBloqueado = True
		Avisar("Not at Retract_Safe: jog it, restart")
	EndIf
	Xqt RedEntrada, NoPause
	Xqt RedSalida, NoPause
	Do
		Do While gPedido = 0
			Wait 0.05
		Loop
		Select gPedido
			Case 1
				Cargar_Torre(gPedN, gPedD)
				Avisar("Tower A loaded: " + Str$(gPedN) + " floors")
			Case 2
				gOcupado = True
				If Se_Puede_Quitar(gTorre, gPiso, gPos) = True Then gMsg$ = "This piece can be removed"
				gOcupado = False
				Refrescar()
			Case 3
				gOcupado = True
				Tarea_Quitar()
			Case 4
				gOcupado = True
				Tarea_Armar()
		Send
		gPedido = 0
	Loop
Fend


Function Configurar
	' ===== PUESTA EN MARCHA =====
	Ensayo = False            ' True = solo ensayo (se acerca a SepEnsayo mm y no toca nada)
	PotenciaAlta = False       ' True = potencia normal (solo con todo probado)
	SepEnsayo = 10
	' ============================

	LargoPieza = 75.0
	AnchoPieza = 25.0
	AltoPieza = 15.0
	Holgura = 0.5
	GiroY = 90
	GiroBase = 0
	' Base con su lado largo en X: hueco a 22 mm en X y 9.842 mm en Y
	OffsetX = 22.0
	OffsetY = -9.842

	ZBase(0) = -9.5       ' Tool 3 (88.827 mm). Ensayo 20/12: el nozzle quedaba 2-3 mm alto con -7.0
	ZBase(1) = -11.3      ' Tool 3. Ensayo 20/12: el nozzle quedaba 5 mm bajo con -16.3
	AjusteArribaX(0) = 4  ' mm extra en X al bajar con el nozzle vertical en la torre A (ensayo 20/12: quedaba 4 mm hacia el robot)
	AjusteArribaY(0) = -2 ' mm extra en Y al bajar con el nozzle vertical en la torre A (ensayo 20/12: quedaba 2 mm hacia +Y)
	AjusteArribaY(1) = -1 ' torre B (ensayo 20/12: centro 1 mm hacia -Y)
	AjusteArribaX(1) = 2  ' torre B (ensayo 20/12: centro 2 mm hacia +X)

	LocalT(0) = 1
	LocalT(1) = 2
	EspesorBase = 0

	' Medido en el robot real: el nozzle horizontal baja hasta ~34.5 mm.
	' 47 deja sacar hasta el piso 4 con margen. 35 permite el piso 3 (muy justo)
	AlturaMinMesa = 47

	SalidaVacio = 8
	TiempoVacio = 0.8
	TiempoSoltar = 0.5

	PlaceGap = 1.0
	PickPresion = 0
	MargenSeguro = 30
	Aprox = 30
	PresionLateral = 4         ' Tool 3: el nozzle entra 4 mm en la pieza (lo mismo que hacia -10 con Tool 1, que agarraba bien)
	AlejarSoltar = 50         ' mm que retrocede despues de sacar la pieza (si no alcanza, baja de 25 en 25)
	SepEntrada = 80
	VelLenta = 50
	VelVertical = 100
	VelSacar = 60             ' mm/s al sacar la pieza (antes 30)
	VelRapida = 500
Fend


Function Preparar_Robot
	Motor On
	If PotenciaAlta = True Then
		Power High
	Else
		Power Low
	EndIf
	Speed 20
	Accel 20, 20
	SpeedS VelRapida
	AccelS 3000
	Tool 3
Fend


' ---------------------------------------------------------------------
' Torre A completa con n pisos, torre B solo con el piso 1
' dirUlt = direccion del ultimo piso (0 = X, 1 = Y)
' ---------------------------------------------------------------------
Function Cargar_Torre(n As Integer, dirUlt As Integer)
	Integer i
	Integer j
	gAltura(0) = n
	gAltura(1) = 1
	gDir1 = (dirUlt + (n - 1)) Mod 2
	For i = 0 To 18
		For j = 0 To 2
			gHay(0, i, j) = 0
			gHay(1, i, j) = 0
			If i >= 1 And i <= n Then gHay(0, i, j) = 1
			If i = 1 Then gHay(1, i, j) = 1
		Next j
	Next i
Fend


' True si el Local de esa torre existe y tiene la Z hacia arriba
Function Local_OK(t As Integer) As Boolean
	Local_OK = False
	OnErr GoTo LocalMal
	P103 = Local(LocalT(t))
	If Abs(CV(P103)) < 5 And Abs(CW(P103)) < 5 Then
		Local_OK = True
		Exit Function
	EndIf
LocalMal:
	gMsg$ = "Check Local " + Str$(LocalT(t)) + ": missing or Z not up"
Fend


Function Dir_Piso(piso As Integer) As Integer
	Dir_Piso = (gDir1 + (piso - 1)) Mod 2
Fend


' Centro de la pieza respecto a la esquina del hueco
Function Calcular_Pos(dirPiso As Integer, iPos As Integer)
	Double paso
	paso = AnchoPieza + Holgura
	If dirPiso = 0 Then
		PosX = LargoPieza /2
		PosY = -(AnchoPieza / 2 + iPos * paso)
		PosU = 0
	Else
		PosX = AnchoPieza /2 + iPos * paso
		PosY = -(LargoPieza / 2)
		PosU = GiroY
	EndIf
Fend


Function Calcular_ZViaje
	Integer n
	n = gAltura(0)
	If gAltura(1) > n Then n = gAltura(1)
	ZViaje = n * AltoPieza + MargenSeguro + 20
	If ZViaje < CZ(Retract_Safe) Then ZViaje = CZ(Retract_Safe)
	If TargetOK(Retract_Safe :Z(ZViaje)) = False Then ZViaje = CZ(Retract_Safe)
Fend


' =====================================================================
'  QUITAR UNA PIEZA
' =====================================================================

' P102 = nozzle horizontal frente a la punta de la pieza.
' sep > 0 separado de la pieza, sep < 0 empujando
Function Punto_Lateral(t As Integer, d As Integer, iPos As Integer, zc As Double, sep As Double)
	Calcular_Pos(d, iPos)
	If d = 0 Then
		P102 = XY(OffsetX - sep, OffsetY + PosY, zc, OriU, OriV, 90)
	Else
		P102 = XY(OffsetX + PosX, OffsetY - LargoPieza - sep, zc, OriU, OriV, 90)
	EndIf
	PLocal(102) = LocalT(t)
	Hand P102, Righty
	Elbow P102, Above
	If OriFlip = 1 Then
		Wrist P102, Flip
	Else
		Wrist P102, NoFlip
	EndIf
	J4Flag P102, OriJ4
	J6Flag P102, OriJ6
Fend




' Altura a la que se suelta la pieza: la mas baja sin chocar con la mesa
Function Z_Soltar(t As Integer) As Double
	Z_Soltar = ZBase(t) + AlturaMinMesa - EspesorBase
Fend


' Orientacion de Retract_Safe (nozzle vertical) y su posicion, ambas
' expresadas en el Local de la torre t
Function Preparar_Vertical(t As Integer)
	Double u
	Double dx
	Double dy
	P103 = Local(LocalT(t))
	u = DegToRad(CU(P103))
	VertU = CU(Retract_Safe) - CU(P103)
	VertV = CV(Retract_Safe)
	VertW = CW(Retract_Safe)
	dx = CX(Retract_Safe) - CX(P103)
	dy = CY(Retract_Safe) - CY(P103)
	RLx = dx * Cos(u) + dy * Sin(u)
	RLy = -dx * Sin(u) + dy * Cos(u)
	RLz = CZ(Retract_Safe) - CZ(P103)
Fend


' P104 = nozzle vertical (como en Retract_Safe) en x, y, z del Local de la torre t
Function Vertical(t As Integer, x As Double, y As Double, z As Double)
	P104 = XY(x, y, z, VertU, VertV, VertW)
	PLocal(104) = LocalT(t)
	Hand P104, Righty
	Elbow P104, Above
	Wrist P104, NoFlip
	J4Flag P104, 0
	J6Flag P104, 0
Fend


' True si el robot llega a todo el tramo recto, con el nozzle vertical, entre
' Retract_Safe y (x, y, z). Revisa 11 puntos del tramo, no solo las puntas
Function Vertical_Linea_OK(t As Integer, x As Double, y As Double, z As Double) As Boolean
	Integer k
	Double f
	Vertical_Linea_OK = False
	For k = 0 To 10
		f = k / 10.0
		Vertical(t, RLx + (x - RLx) * f, RLy + (y - RLy) * f, RLz + (z - RLz) * f)
		If TargetOK(P104) = False Then Exit Function
	Next k
	Vertical_Linea_OK = True
Fend


' True si el robot llega a todo el tramo recto, con el nozzle horizontal, entre
' (separacion sA, altura zA) y (sB, zB) frente a esa pieza. Revisa 11 puntos
Function Lateral_Linea_OK(t As Integer, d As Integer, iPos As Integer, zc As Double, sA As Double, zA As Double, sB As Double, zB As Double) As Boolean
	Integer k
	Double f
	Lateral_Linea_OK = False
	For k = 0 To 10
		f = k / 10.0
		Punto_Lateral(t, d, iPos, zc, sA + (sB - sA) * f)
		If TargetOK(P102 :Z(zA + (zB - zA) * f)) = False Then Exit Function
	Next k
	Lateral_Linea_OK = True
Fend


' Prueba el recorrido completo con la postura actual (OriU, OriV, OriFlip,
' OriJ4, OriJ6). Devuelve 0 si llega a todo, o el primer paso que falla:
' 1 entrada  2 acercarse  3 tocar  4 sacar  5 bajar a soltar  6 subir
' 7 ir y volver con el nozzle vertical entre Retract_Safe y la torre
' Cada tramo recto se revisa en 11 puntos (no solo en sus puntas)
Function Probar_Recorrido(t As Integer, d As Integer, iPos As Integer, zc As Double) As Integer
	Double sS
	Double a
	Integer paso
	Probar_Recorrido = 0
	Preparar_Vertical(t)
	' Entrada: nozzle horizontal a 11 cm de la pieza, lo mas alto que alcance
	Punto_Lateral(t, d, iPos, zc, Aprox + SepEntrada)
	ZEntrada = Buscar_Z(ZViaje, zc)
	If ZEntrada < -9000 Then
		Probar_Recorrido = 1
		Exit Function
	EndIf
	' Ida con el nozzle vertical desde Retract_Safe hasta la entrada
	If Vertical_Linea_OK(t, CX(P102), CY(P102), ZEntrada) = False Then
		Probar_Recorrido = 7
		Exit Function
	EndIf
	If Lateral_Linea_OK(t, d, iPos, zc, Aprox + SepEntrada, ZEntrada, Aprox, zc) = False Then
		Probar_Recorrido = 2
		Exit Function
	EndIf
	If Lateral_Linea_OK(t, d, iPos, zc, Aprox, zc, -PresionLateral, zc) = False Then
		Probar_Recorrido = 3
		Exit Function
	EndIf
	' Retroceder lo mas posible: desde AlejarSoltar, bajando de 25 en 25 mm
	a = AlejarSoltar
	paso = 4
	Do While a >= 0
		sS = LargoPieza + Aprox + a
		paso = Probar_Salida(t, d, iPos, zc, sS)
		If paso = 0 Then
			SepSoltar = sS
			Probar_Recorrido = 0
			Exit Function
		EndIf
		a = a - 25
	Loop
	Probar_Recorrido = paso
Fend


' Parte final del recorrido (sacar, bajar, soltar, subir y volver) soltando
' la pieza a sS mm de la torre. Devuelve 0 si llega a todo o el paso que falla
Function Probar_Salida(t As Integer, d As Integer, iPos As Integer, zc As Double, sS As Double) As Integer
	Probar_Salida = 0
	If Lateral_Linea_OK(t, d, iPos, zc, -PresionLateral, zc, sS, zc) = False Then
		Probar_Salida = 4
		Exit Function
	EndIf
	' Salida: suelta ahi mismo (sin bajar) y sube lo mas alto que alcance
	Punto_Lateral(t, d, iPos, zc, sS)
	ZSalida = Buscar_Z(ZViaje, zc)
	If ZSalida < -9000 Then
		Probar_Salida = 6
		Exit Function
	EndIf
	If Lateral_Linea_OK(t, d, iPos, zc, sS, zc, sS, ZSalida) = False Then
		Probar_Salida = 6
		Exit Function
	EndIf
	' Vuelta con el nozzle vertical hasta Retract_Safe
	Punto_Lateral(t, d, iPos, zc, sS)
	If Vertical_Linea_OK(t, CX(P102), CY(P102), ZSalida) = False Then
		Probar_Salida = 7
	EndIf
Fend


' Z mas alta (entre zMin y zMax) a la que llega P102. -9999 si no llega a ninguna
Function Buscar_Z(zMax As Double, zMin As Double) As Double
	Double z
	Buscar_Z = -9999
	z = zMax
	Do While z >= zMin
		If TargetOK(P102 :Z(z)) = True Then
			Buscar_Z = z
			Exit Function
		EndIf
		z = z - 10
	Loop
	If TargetOK(P102 :Z(zMin)) = True Then Buscar_Z = zMin
Fend


' True si el robot llega a TODOS los puntos del recorrido de esa pieza.
' Prueba varias posturas de muneca y deja la buena en OriU, OriV, OriFlip,
' OriJ4 y OriJ6. Si no llega, deja en gDiag$ cuantas veces fallo cada paso
Function Alcanza(t As Integer, piso As Integer, iPos As Integer) As Boolean
	Integer d
	Integer k
	Integer m
	Integer a
	Integer b
	Integer paso
	Integer f1
	Integer f2
	Integer f3
	Integer f4
	Integer f5
	Integer f6
	Integer f7
	Double zc

	Alcanza = False
	f1 = 0
	f2 = 0
	f3 = 0
	f4 = 0
	f5 = 0
	f6 = 0
	f7 = 0
	d = Dir_Piso(piso)
	zc = ZBase(t) + (piso - 1) * AltoPieza + AltoPieza / 2
	If d = 0 Then
		OriU = 90
	Else
		OriU = 180
	EndIf

	For k = 0 To 4
		Select k
			Case 0
				OriV = -60
			Case 1
				OriV = 0
			Case 2
				OriV = -30
			Case 3
				OriV = 30
			Case 4
				OriV = 60
		Send
		For m = 1 To 0 Step -1
			For a = 0 To 1
				For b = 0 To 1
					OriFlip = m
					OriJ4 = a
					OriJ6 = b
					paso = Probar_Recorrido(t, d, iPos, zc)
					If paso = 0 Then
						Alcanza = True
						Exit Function
					EndIf
					Select paso
						Case 1
							f1 = f1 + 1
						Case 2
							f2 = f2 + 1
						Case 3
							f3 = f3 + 1
						Case 4
							f4 = f4 + 1
						Case 5
							f5 = f5 + 1
						Case 6
							f6 = f6 + 1
						Case 7
							f7 = f7 + 1
					Send
				Next b
			Next a
		Next m
	Next k
	gDiag$ = "Fallos por paso (de 40 posturas): 1 entrada=" + Str$(f1) + " 2 frente=" + Str$(f2) + " 3 tocar=" + Str$(f3) + " 4 afuera=" + Str$(f4) + " 5 (no se usa)=" + Str$(f5) + " 6 salida=" + Str$(f6) + " 7 vertical=" + Str$(f7)
Fend


' Revisa si se puede quitar la pieza. Deja el motivo en gMsg$
Function Se_Puede_Quitar(t As Integer, piso As Integer, iPos As Integer) As Boolean
	Integer a
	Integer b
	Integer c

	Se_Puede_Quitar = False
	If piso < 1 Or piso > gAltura(t) Then
		gMsg$ = "The tower has no floor " + Str$(piso)
		Exit Function
	EndIf
	If gHay(t, piso, iPos) = 0 Then
		gMsg$ = "That piece is already gone"
		Exit Function
	EndIf
	If piso >= gAltura(t) Then
		gMsg$ = "Top floor cannot be pulled out"
		Exit Function
	EndIf
	If EspesorBase + (piso - 1) * AltoPieza + AltoPieza / 2 < AlturaMinMesa Then
		gMsg$ = "Floor too low: arm would hit table"
		Exit Function
	EndIf

	' Estabilidad: tiene que quedar el centro, o los dos bordes
	a = gHay(t, piso, 0)
	b = gHay(t, piso, 1)
	C = gHay(t, piso, 2)
	If iPos = 0 Then a = 0
	If iPos = 1 Then b = 0
	If iPos = 2 Then c = 0
	If b = 0 And (a = 0 Or c = 0) Then
		gMsg$ = "Tower would fall: no support left"
		Exit Function
	EndIf

	If Local_OK(t) = False Then Exit Function
	Calcular_ZViaje()
	Tool 3
	If Alcanza(t, piso, iPos) = False Then
		gMsg$ = "Out of the robot reach"
		Print gDiag$
		Exit Function
	EndIf
	gMsg$ = "This piece can be removed"
	Se_Puede_Quitar = True
Fend


Function Tarea_Quitar
	Integer d
	Double zc

	OnErr GoTo ErrQuitar
	If Se_Puede_Quitar(gTorre, gPiso, gPos) = False Then GoTo FinQuitar

	Avisar("Removing floor " + Str$(gPiso) + " piece " + Str$(gPos + 1))
	D = Dir_Piso(gPiso)
	zc = ZBase(gTorre) + (gPiso - 1) * AltoPieza + AltoPieza / 2

	Preparar_Robot()
	Off SalidaVacio
	Go Retract_Safe

	' RECORRIDO SEGURO: todo en linea recta y por delante de la cara de la
	' torre. El nozzle gira entre vertical y horizontal sin mover la punta,
	' a 11 cm de la pieza (la punta nunca va hacia la torre al girar).
	Preparar_Vertical(gTorre)
	Punto_Lateral(gTorre, d, gPos, zc, Aprox + SepEntrada)
	Vertical(gTorre, CX(P102), CY(P102), ZEntrada)
	SpeedS VelRapida          ' tramo largo desde Retract_Safe hasta la entrada
	Move P104
	Go P102 :Z(ZEntrada)
	Punto_Lateral(gTorre, d, gPos, zc, Aprox)
	SpeedS VelVertical
	Move P102
	If Ensayo = True Then
		SpeedS VelLenta
		Punto_Lateral(gTorre, d, gPos, zc, SepEnsayo)
		Move P102
		Avisar("TEST: is the nozzle on the center?")
		Wait 5
		' Mismo camino de salida que al sacar la pieza, pero sin vacio
		Avisar("TEST: moving back to drop point")
		Punto_Lateral(gTorre, d, gPos, zc, SepSoltar)
		Move P102
		Wait 1
		SpeedS VelVertical
		Move P102 :Z(ZSalida)
		Vertical(gTorre, CX(P102), CY(P102), ZSalida)
		Go P104
		SpeedS VelRapida
		Move Retract_Safe
		gMsg$ = "Test done: no piece was touched"
		GoTo FinQuitar
	EndIf
	' Prender el vacio a 3 cm de la pieza y acercarse ya succionando
	On SalidaVacio
	SpeedS VelLenta
	Punto_Lateral(gTorre, d, gPos, zc, -PresionLateral)
	Move P102
	Wait TiempoVacio
	' Tirar en linea recta hasta que salga completa y alejarse
	SpeedS VelSacar
	Punto_Lateral(gTorre, d, gPos, zc, LargoPieza + Aprox)
	Move P102
	gHay(gTorre, gPiso, gPos) = 0
	' La pieza ya salio de la torre: retroceder a la velocidad de sacar
	Punto_Lateral(gTorre, d, gPos, zc, SepSoltar)
	Move P102
	Off SalidaVacio
	Wait TiempoSoltar
	SpeedS VelVertical
	Move P102 :Z(ZSalida)
	Vertical(gTorre, CX(P102), CY(P102), ZSalida)
	Go P104
	SpeedS VelRapida
	Move Retract_Safe
	gMsg$ = "Piece removed. Take it away first"

FinQuitar:
	gOcupado = False
	Refrescar()
	Exit Function

ErrQuitar:
	gMsg$ = "ERROR " + Str$(Err) + ": jog robot away, restart"
	gBloqueado = True
	gOcupado = False
	Refrescar()
Fend


' =====================================================================
'  ARMAR: pasa la torre A a la base B
' =====================================================================
Function Se_Puede_Armar As Boolean
	Integer i
	Integer j
	Se_Puede_Armar = False
	If gAltura(0) < 2 Then
		gMsg$ = "Tower A is empty: press Load Tower"
		Exit Function
	EndIf
	If gAltura(1) <> 1 Then
		gMsg$ = "Base B must have only floor 1"
		Exit Function
	EndIf
	For i = 1 To gAltura(0)
		For j = 0 To 2
			If gHay(0, i, j) = 0 Then
				gMsg$ = "Tower A incomplete: fix, Load Tower"
				Exit Function
			EndIf
		Next j
	Next i
	Se_Puede_Armar = True
Fend


' P101 = nozzle hacia abajo, sobre la cara de arriba de la pieza
Function Punto_Arriba(t As Integer, piso As Integer, iPos As Integer)
	Calcular_Pos(Dir_Piso(piso), iPos)
	P101 = Retract_Safe :X(OffsetX + PosX + AjusteArribaX(t)) :Y(OffsetY + PosY + AjusteArribaY(t)) :Z(ZBase(t) + piso * AltoPieza) +U(GiroBase + PosU)
	PLocal(101) = LocalT(t)
Fend


Function Tarea_Armar
	Integer n
	Integer piso
	Integer pisoA
	Integer iPos
	Integer t

	OnErr GoTo ErrArmar
	Calcular_ZViaje()
	Tool 3
	If Se_Puede_Armar() = False Then GoTo FinArmar
	' Si el robot no llega a la altura de viaje necesaria, no arma (C7)
	If ZViaje < gAltura(0) * AltoPieza + MargenSeguro + 20 Then
		gMsg$ = "Tower too tall to travel above it"
		GoTo FinArmar
			EndIf
	If Local_OK(0) = False Then GoTo FinArmar
	If Local_OK(1) = False Then GoTo FinArmar
	n = gAltura(0)

	' Comprobar el alcance de todo el recorrido antes de mover nada
	Avisar("Checking reach...")
	For t = 0 To 1
		For piso = 2 To n
			For iPos = 0 To 2
				Punto_Arriba(t, piso, iPos)
				If TargetOK(P101) = False Or TargetOK(P101 :Z(ZViaje)) = False Then
					gMsg$ = "No reach: tower " + Chr$(65 + t) + " floor " + Str$(piso) + " piece " + Str$(iPos + 1)
					GoTo FinArmar
				EndIf
			Next iPos
		Next piso
	Next t

	Preparar_Robot()
	Off SalidaVacio
	Go Retract_Safe
	Move Retract_Safe :Z(ZViaje)

	If Ensayo = True Then
		' Solo el ultimo piso de A y el piso 2 de B, sin tocar
		For iPos = 0 To 2
			Avisar("TEST: over piece " + Str$(iPos + 1) + ", top floor of A")
			Sobrevolar(0, n, iPos)
			Avisar("TEST: over slot " + Str$(iPos + 1) + ", floor 2 of B")
			Sobrevolar(1, 2, iPos)
			If gParar = True Then GoTo FinEnsayo
		Next iPos
FinEnsayo:
		gMsg$ = "Test done: no piece was touched"
		GoTo VolverArmar
	EndIf

	For piso = 2 To n
		pisoA = n + 2 - piso
		For iPos = 0 To 2
			Avisar("Building floor " + Str$(piso) + "/" + Str$(n) + " piece " + Str$(iPos + 1))
			Tomar_Arriba(0, pisoA, iPos)
			Colocar_Arriba(1, piso, iPos)
			If gParar = True Then
				gMsg$ = "Stopped. Reset towers, Load Tower"
				GoTo VolverArmar
			EndIf
		Next iPos
	Next piso
	gMsg$ = "Tower B built: " + Str$(n) + " floors"

VolverArmar:
	Go Retract_Safe :Z(ZViaje)
	Go Retract_Safe

FinArmar:
	gParar = False
	gOcupado = False
	Refrescar()
	Exit Function

ErrArmar:
	gMsg$ = "ERROR " + Str$(Err) + ": jog robot away, restart"
	gBloqueado = True
	gOcupado = False
	Refrescar()
Fend


' Ensayo: baja hasta SepEnsayo mm por encima y vuelve a subir
Function Sobrevolar(t As Integer, piso As Integer, iPos As Integer)
	Punto_Arriba(t, piso, iPos)
	Go P101 :Z(ZViaje)
	SpeedS VelVertical
	Move P101 +Z(SepEnsayo)
	Wait 3
	Move P101 :Z(ZViaje)
Fend


Function Tomar_Arriba(t As Integer, piso As Integer, iPos As Integer)
	Double zTop
	zTop = ZBase(t) + piso * AltoPieza
	Punto_Arriba(t, piso, iPos)
	Go P101 :Z(ZViaje)
	Move P101 :Z(zTop + MargenSeguro)
	SpeedS VelVertical
	Move P101 +Z(2.7)       ' Tool 3: misma altura real que +Z(18) con Tool 1
	On SalidaVacio
	Wait TiempoVacio
	Move P101 :Z(zTop + MargenSeguro)
	SpeedS VelRapida
	Move P101 :Z(ZViaje)
	gHay(t, piso, iPos) = 0
	If iPos = 2 Then gAltura(t) = piso - 1
Fend


Function Colocar_Arriba(t As Integer, piso As Integer, iPos As Integer)
	Double zTop
	zTop = ZBase(t) + piso * AltoPieza
	Punto_Arriba(t, piso, iPos)
	Go P101 :Z(ZViaje)
	Move P101 :Z(zTop + MargenSeguro)
	SpeedS VelVertical
	Move P101 +Z(2)         ' suelta la pieza 2 mm sobre su lugar
	Off SalidaVacio
	Wait TiempoSoltar
	Move P101 :Z(zTop + MargenSeguro)
	SpeedS VelRapida
	Move P101 :Z(ZViaje)
	gHay(t, piso, iPos) = 1
	gAltura(t) = piso
Fend


' =====================================================================
'  HMI POR ETHERNET
' =====================================================================
Function Avisar(texto$ As String)
	gMsg$ = texto$
	Print gMsg$
Fend


Function Refrescar
	Print gMsg$
Fend


' True si se puede aceptar una orden nueva
Function Libre As Boolean
	Libre = False
	If gBloqueado = True Then
		gMsg$ = "Locked: jog robot away, restart"
	ElseIf gOcupado = True Or gPedido <> 0 Then
		gMsg$ = "The robot is busy"
	Else
		Libre = True
	EndIf
Fend


' Valida "REVISAR p q" o "QUITAR p q" y copia piso y pieza
Function Pedir_Pieza_Red As Boolean
	Integer a
	Integer b
	Pedir_Pieza_Red = False
	If Libre() = False Then Exit Function
	If UBound(gP$) < 2 Then
		gMsg$ = "Floor and piece are missing"
		Exit Function
	EndIf
	a = Val(gP$(1))
	b = Val(gP$(2))
	If a < 1 Or a > 18 Or b < 1 Or b > 3 Then
		gMsg$ = "Invalid floor or piece"
		Exit Function
	EndIf
	gTorre = 0
	gPiso = a
	gPos = b - 1
	Pedir_Pieza_Red = True
Fend


' Recibe las ordenes del HMI por el puerto #201
Function RedEntrada
	String cmd$
	Integer a
	Integer b
	Do
		If MemSw(201) = Off Then
			OpenNet #201 As Server
			Print "Esperando al HMI en #201..."
			WaitNet #201
			Print "HMI conectado en #201"
			MemOn 201
		EndIf
		If ChkNet(201) < 0 Then
			MemOff 201
			CloseNet #201
		ElseIf ChkNet(201) > 0 Then
			Input #201, cmd$
			cmd$ = UCase$(LTrim$(RTrim$(cmd$)))
			' Linea vacia = latido del HMI para mantener abierta la conexion: se ignora
			If cmd$ <> "" Then
			Redim gP$(0)
			ParseStr cmd$, gP$(), " "
			Print "HMI: ", cmd$
			Select gP$(0)
				Case "PAUSA"
					' Cont solo se puede usar desde GUI Builder (error 2337): se usa Halt/Resume
					If gOcupado = True And gPausado = False Then
						Halt main
						gPausado = True
						gMsg$ = "Paused: press Continue"
					EndIf
				Case "SEGUIR"
					If gPausado = True Then
						gPausado = False
						gMsg$ = "Continuing..."
						Resume main
					EndIf
				Case "ENSAYO"
					If Libre() = True Then
						If UBound(gP$) >= 1 Then
							If Val(gP$(1)) = 1 Then
								Ensayo = True
								gMsg$ = "Test mode: pieces are not touched"
							Else
								Ensayo = False
								gMsg$ = "Real mode: pieces are removed"
							EndIf
						EndIf
					EndIf
				Case "CARGAR"
					If Libre() = True And UBound(gP$) >= 2 Then
						a = Val(gP$(1))
						b = Val(gP$(2))
						If a < 2 Or a > 18 Or b < 0 Or b > 1 Then
							gMsg$ = "Invalid tower data"
						Else
							gPedN = a
							gPedD = b
							gPedido = 1
						EndIf
					EndIf
				Case "REVISAR"
					If Pedir_Pieza_Red() = True Then
						gPedido = 2
					EndIf
				Case "QUITAR"
					If Pedir_Pieza_Red() = True Then
						gPedido = 3
					EndIf
				Case "ARMAR"
					If Libre() = True Then
						gPedido = 4
					EndIf
				Default
					gMsg$ = "Unknown command: " + Left$(cmd$, 16)
			Send
			EndIf
		Else
			Wait 0.05
		EndIf
	Loop
Fend


' Arma la linea de estado (ver formato al principio del archivo)
Function Armar_Linea
	Integer i
	Integer c
	String s$
	If gBloqueado = True Then
		s$ = "2"
	ElseIf gOcupado = True Or gPedido <> 0 Then
		s$ = "1"
	Else
		s$ = "0"
	EndIf
	If Ensayo = True Then
		s$ = s$ + "1"
	Else
		s$ = s$ + "0"
	EndIf
	s$ = s$ + Right$("0" + Str$(gAltura(0)), 2) + Str$(gDir1)
	For i = 1 To 18
		c = 0
		If i <= gAltura(0) Then c = gHay(0, i, 0) + 2 * gHay(0, i, 1) + 4 * gHay(0, i, 2)
		s$ = s$ + Str$(c)
	Next i
	gLinea$ = s$ + Left$(gMsg$ + Space$(36), 36)
Fend


' Envia el estado al HMI por el puerto #202 cada 0.2 s
Function RedSalida
	' Manda la linea de estado al HMI cada 0.3 s (el HMI la lee con INPORT2)
	Do
		If MemSw(202) = Off Then
			OpenNet #202 As Server
			Print "Esperando al HMI en #202..."
			WaitNet #202
			Print "HMI conectado en #202"
			MemOn 202
		EndIf
		If ChkNet(202) < 0 Then
			MemOff 202
			CloseNet #202
		Else
			Armar_Linea()
			Print #202, gLinea$
			Wait 0.3
		EndIf
	Loop
Fend

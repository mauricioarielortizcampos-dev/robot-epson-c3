' =====================================================================
'  JengaTower - Main.prg   (Epson RC+ 7 / SPEL+)
'  El robot toma piezas de Jenga una por una (siempre igual, desde
'  arriba con nozzle de vacio) y arma la torre desde cero, girando
'  la pieza 90 grados en cada nivel, como en el juego.
'
'  Pieza Jenga estandar: 75 x 25 x 15 mm  (largo x ancho x alto)
'  3 piezas por nivel, niveles alternados a 0 / 90 grados.
'
'  MODOS DE PICK (variable ModoPick):
'    1 = Manual en el aire: el robot va a Jenga_Pick, prende el vacio
'        y espera a que el operador le ponga la pieza en el nozzle.
'    2 = Tres piezas juntas: el robot toma las 3 piezas en orden
'        (Jenga_Pick, +1 paso, +2 pasos) y pide rellenar al terminar.
'
'  BASE DE LA TORRE (Local):
'    Se define un Local (LocalTorre) con origen en la ESQUINA INFERIOR
'    IZQUIERDA de la torre, sobre la mesa. La torre se forma hacia
'    +X, -Y y +Z de ese Local.
'
'  PUNTOS QUE HAY QUE ENSENAR (Points.pts):
'    Retract_Safe : posicion segura (Local 0)
'    Jenga_Pick   : Local 0.
'                   Modo 1: posicion en el aire donde se pone la pieza.
'                   Modo 2: nozzle tocando la cara superior de la
'                           pieza 1 de las 3.
'    Jenga_Base   : en el Local de la torre, X=0 Y=0 Z=0 (la esquina),
'                   con la orientacion (U,V,W) en la que la pieza
'                   sostenida queda con su lado LARGO paralelo a X del Local.
' =====================================================================

' ---------------- Parametros de la torre ----------------
Integer NumNiveles        ' <<< ALTURA DE LA TORRE (niveles de 3 piezas)
Integer PiezasPorNivel
Double LargoPieza
Double AnchoPieza
Double AltoPieza
Double Holgura            ' separacion lateral entre piezas del mismo nivel
Double GiroNivelImpar     ' giro de la pieza en niveles impares (90 o -90)
Integer LocalTorre        ' numero del Local de la esquina de la torre (referencia)

' ---------------- Pick ----------------
Integer ModoPick          ' 1 = manual en el aire, 2 = tres piezas juntas
Integer PiezasEnGrupo     ' modo 2: piezas que se colocan juntas (3)
Double PasoPickX          ' modo 2: desplazamiento entre piezas en X (Local 0)
Double PasoPickY          ' modo 2: desplazamiento entre piezas en Y (Local 0)
Integer PiezasTomadas
Double SubidaPick         ' mm de subida/aproximacion en el pick

' ---------------- Vacio ----------------
Integer SalidaVacio       ' salida digital del nozzle de vacio
Integer SalidaSoplo       ' salida de soplado para soltar (-1 = no hay)
Integer EntradaVacio      ' sensor de vacio (-1 = no hay)
Double TiempoVacio
Double TiempoSoltar

' ---------------- Movimiento ----------------
Double PlaceGap           ' mm por encima de su sitio en que se suelta la pieza
Double MargenSeguro       ' mm por encima de la torre para llegar/salir
Double ZViaje             ' Z (Local 0) para viajar entre pick y torre: debe quedar
                          ' por encima de la torre TERMINADA
Integer VelLenta          ' SpeedS para bajar a tomar / colocar
Integer VelRapida         ' SpeedS normal

' ---------------- Reanudar ----------------
Integer NivelInicial      ' para continuar una torre a medias (0 = desde cero)
Integer PosInicial        ' posicion inicial dentro del nivel (0, 1, 2)

' ---------------- Internas ----------------
Double ZSeguroTorre       ' Z en el Local de la torre para llegar por arriba

Function main
	Integer nivel
	Integer iPos
	Integer iIni

	' ===== CONFIGURACION =====
	NumNiveles = 18          ' torre estandar de Jenga = 18 niveles (54 piezas)
	PiezasPorNivel = 3
	LargoPieza = 75.0
	AnchoPieza = 25.0
	AltoPieza = 15.0
	Holgura = 0.5
	GiroNivelImpar = 90
	LocalTorre = 4

	ModoPick = 1
	PiezasEnGrupo = 3
	PasoPickX = 0
	PasoPickY = -(AnchoPieza + Holgura)
	PiezasTomadas = 0
	SubidaPick = 50

	SalidaVacio = 8
	SalidaSoplo = -1
	EntradaVacio = -1
	TiempoVacio = 0.5
	TiempoSoltar = 0.5

	PlaceGap = 1.0
	MargenSeguro = 40
	ZViaje = CZ(Retract_Safe)   ' cambialo si la torre terminada queda mas alta
	VelLenta = 100
	VelRapida = 500

	NivelInicial = 0
	PosInicial = 0
	' ==========================

	Motor On
	Power High
	Speed 30
	Accel 30, 30
	SpeedS VelRapida
	AccelS 5000
	Tool 8

	Off SalidaVacio
	If SalidaSoplo >= 0 Then Off SalidaSoplo

	If NumNiveles < 1 Then
		Print "NumNiveles debe ser 1 o mas"
		Exit Function
	EndIf

	Print "Torre Jenga: ", NumNiveles, " niveles, ", NumNiveles * PiezasPorNivel, " piezas, altura ", NumNiveles * AltoPieza, " mm"
	Print "Modo de pick: ", ModoPick, "   Local de la torre: ", LocalTorre

	Go Retract_Safe

	For nivel = NivelInicial To NumNiveles - 1
		If nivel = NivelInicial Then
			iIni = PosInicial
		Else
			iIni = 0
		EndIf
		For iPos = iIni To PiezasPorNivel - 1
			If ModoPick = 1 Then
				Tomar_Manual()
			Else
				Tomar_Grupo()
			EndIf
			Colocar_Pieza(nivel, iPos)
		Next iPos
		Print "Nivel ", nivel + 1, " de ", NumNiveles, " terminado"
	Next nivel

	Go Retract_Safe :Z(ZViaje)
	Go Retract_Safe
	Print "Torre terminada: ", NumNiveles, " niveles."
Fend


' ---------------------------------------------------------------------
' MODO 1: el operador pone la pieza en el nozzle en el aire
' ---------------------------------------------------------------------
Function Tomar_Manual
	Boolean tomada

	Go Jenga_Pick :Z(ZViaje)
	Go Jenga_Pick
	On SalidaVacio

	tomada = False
	Do While tomada = False
		Print "Coloca la pieza en el nozzle (lado largo como siempre) y pulsa Continue."
		Pause
		Wait TiempoVacio
		tomada = True
		If EntradaVacio >= 0 Then
			If Sw(EntradaVacio) = Off Then
				tomada = False
				Print "No se detecto vacio."
			EndIf
		EndIf
	Loop

	Go Jenga_Pick :Z(ZViaje)
Fend


' ---------------------------------------------------------------------
' MODO 2: tres piezas juntas, el robot las toma en orden
' ---------------------------------------------------------------------
Function Tomar_Grupo
	Double desX
	Double desY
	Boolean tomada

	If PiezasTomadas >= PiezasEnGrupo Then
		Go Retract_Safe :Z(ZViaje)
		Go Retract_Safe
		Print "Grupo terminado. Coloca ", PiezasEnGrupo, " piezas nuevas y pulsa Continue."
		Pause
		PiezasTomadas = 0
	EndIf

	desX = PiezasTomadas * PasoPickX
	desY = PiezasTomadas * PasoPickY
	P101 = Jenga_Pick +X(desX) +Y(desY)
	Print "Tomando pieza ", PiezasTomadas + 1, " de ", PiezasEnGrupo

	tomada = False
	Do While tomada = False
		Go P101 :Z(ZViaje)
		Go P101 +Z(SubidaPick)
		SpeedS VelLenta
		Move P101
		On SalidaVacio
		Wait TiempoVacio
		tomada = True
		If EntradaVacio >= 0 Then
			Wait Sw(EntradaVacio) = On, 2
			If TW = True Then
				tomada = False
				Off SalidaVacio
			EndIf
		EndIf
		Move P101 +Z(SubidaPick)
		SpeedS VelRapida
		Move P101 :Z(ZViaje)
		If tomada = False Then
			Print "No se detecto vacio: revisa la pieza y pulsa Continue para reintentar."
			Pause
		EndIf
	Loop

	PiezasTomadas = PiezasTomadas + 1
Fend


' ---------------------------------------------------------------------
' Colocar la pieza en la torre (Local con origen en la esquina inf. izq.)
'   Nivel par  : piezas a lo largo de +X, una junto a otra hacia -Y
'   Nivel impar: piezas giradas 90 grados (a lo largo de -Y),
'                una junto a otra hacia +X
' ---------------------------------------------------------------------
Function Colocar_Pieza(nivel As Integer, iPos As Integer)
	Double paso
	Double centroX
	Double centroY
	Double giro
	Double zPlace

	paso = AnchoPieza + Holgura

	If (nivel Mod 2) = 0 Then
		centroX = LargoPieza /2
		centroY = -(AnchoPieza / 2 + iPos * paso)
		giro = 0
	Else
		centroX = AnchoPieza /2 + iPos * paso
		centroY = -(LargoPieza / 2)
		giro = GiroNivelImpar
	EndIf

	' Z de la cara superior de la pieza (el nozzle la toma por arriba)
	zPlace = (nivel + 1) * AltoPieza
	ZSeguroTorre = zPlace + MargenSeguro

	' Jenga_Base esta en el Local de la torre: los +X/+Y/+Z son de ese Local
	P100 = Jenga_Base +X(centroX) +Y(centroY) +Z(zPlace) +U(giro)

	Print "Colocando nivel ", nivel + 1, " posicion ", iPos + 1, "  (X=", centroX, " Y=", centroY, " Z=", zPlace, ")"

	Go P100 :Z(ZSeguroTorre)
	SpeedS VelLenta
	Move P100 +Z(PlaceGap)
	Off SalidaVacio
	If SalidaSoplo >= 0 Then
		On SalidaSoplo
		Wait 0.1
		Off SalidaSoplo
	EndIf
	Wait TiempoSoltar
	Move P100 :Z(ZSeguroTorre)
	SpeedS VelRapida
Fend


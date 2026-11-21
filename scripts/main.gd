extends Node
## Prólogo: Yosef ben Yaakov en Natzrat. Se entera de lo que Miriam le tiene que contar
## y esa noche Gavriel se le aparece en sueños. Los textos son una versión propia (no una cita)
## de lo que cuentan los relatos de Matityahu (Mateo) y Lucas.

var ui: Interfaz
var mando: Mando
var capa_mando: CanvasLayer
var mundo: Natzrat
var jugador: Jugador
var baliza: Node3D
var subs: Subtitulos
var mapa: Minimapa
var capa_mapa: CanvasLayer
var gente: Array = []


func _ready() -> void:
	ui = Interfaz.new()
	add_child(ui)
	subs = Subtitulos.new()
	add_child(subs)
	capa_mapa = CanvasLayer.new()
	capa_mapa.layer = 6
	add_child(capa_mapa)
	mapa = Minimapa.new()
	capa_mapa.add_child(mapa)
	capa_mando = CanvasLayer.new()
	capa_mando.layer = 5
	add_child(capa_mando)
	mando = Mando.new()
	capa_mando.add_child(mando)
	await get_tree().process_frame
	_bucle()


func _bucle() -> void:
	while true:
		var op: int = await ui.preguntar("Yahushua HaMashiaj",
			"Prólogo · Natzrat, HaGalil\n\nUn juego de aventura y parkour sobre la vida de Yahushua, contado desde el mundo judío del primer siglo.",
			["Comenzar el prólogo", "Cómo se juega", "Créditos"], false)
		if op == 2:
			await ui.creditos()
			continue
		if op == 1:
			await ui.preguntar("Cómo se juega",
				"Palanca izquierda: caminar y correr.\nArrastrar a la derecha: mover la cámara.\nSALTAR: salta; junto a un muro o una azotea, trepa.\nCORRER: mantenlo apretado para ir más rápido.\n\nLos techos de Natzrat se pueden recorrer saltando de uno a otro.",
				["Volver"], false)
			continue
		await _prologo()


func _prologo() -> void:
	await ui.preguntar("Natzrat, HaGalil",
		"Edom, el imperio, gobierna la tierra con sus soldados. Pero el pueblo de Yisrael recuerda la promesa que HaElohim le hizo a Avraham y a David, y espera al Mashíaj.\n\nTú eres Yosef ben Yaakov, najar (carpintero) de Natzrat, de la casa de David. Estás comprometido con Miriam.",
		["Continuar"], false)
	await ui.preguntar("Esta mañana",
		"Miriam te mandó avisar que quiere hablar contigo, a solas, en la casa de su familia. Está al otro lado de la aldea.\n\nPuedes ir por las calles o por las azoteas.",
		["Salir a buscarla"], false)

	_crear_mundo(false)
	ui.set_objetivo("Llega a la casa de Miriam")
	await ui.fundir(0.0, 0.01)
	jugador.control = true
	mando.activo = true
	mando.queue_redraw()
	var llego := false
	var t := 0.0
	while not llego:
		await get_tree().process_frame
		t += get_process_delta_time()
		var d: float = Vector2(jugador.global_position.x - mundo.puerta_miriam.x, jugador.global_position.z - mundo.puerta_miriam.z).length()
		ui.set_objetivo("Llega a la casa de Miriam · %d m" % int(d))
		if baliza != null:
			baliza.visible = true
		if d < 3.2:
			llego = true
	jugador.control = false
	mando.activo = false
	mando.soltar()
	jugador.move_input = Vector2.ZERO
	ui.set_objetivo("")
	await _conversacion()
	await ui.fundir(1.0, 0.8)
	_limpiar_mundo()
	await _casa()
	await _final()
	await ui.fundir(0.0, 0.01)


func _crear_mundo(noche: bool) -> void:
	mundo = Natzrat.new()
	add_child(mundo)
	mundo.construir(noche)
	jugador = Jugador.new()
	jugador.rol = "Yosef"
	mundo.add_child(jugador)
	jugador.global_position = mundo.spawn
	jugador.yaw = 0.0
	mando.jugador = jugador
	# Baliza de luz sobre la casa de Miriam
	baliza = Node3D.new()
	mundo.add_child(baliza)
	baliza.position = mundo.puerta_miriam
	var pil := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.6
	cm.bottom_radius = 0.6
	cm.height = 40.0
	pil.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(1.0, 0.85, 0.3, 0.28)
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pil.material_override = pm
	pil.position = Vector3(0, 20.0, 0)
	baliza.add_child(pil)
	var etiqueta := Label3D.new()
	etiqueta.text = "Miriam"
	etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiqueta.font_size = 56
	etiqueta.pixel_size = 0.01
	etiqueta.outline_size = 14
	etiqueta.modulate = Color(1.0, 0.85, 0.4)
	etiqueta.no_depth_test = true
	etiqueta.position = Vector3(0, 3.6, 0)
	baliza.add_child(etiqueta)
	# Miriam espera en la puerta, y unos aldeanos en la plaza
	mundo.persona("Miriam", mundo.puerta_miriam + Vector3(0.6, 0.0, 0.0), 5, ["Idle", "Idle_Loop"], jugador.global_position)
	mundo.persona("Aldeano", Vector3(3.5, 0.0, 2.0), 11, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(2.0, 0.0, 0.0))
	mundo.persona("Aldeana", Vector3(2.0, 0.0, 2.2), 12, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(3.5, 0.0, 2.0))
	mundo.persona("Aldeano", Vector3(-4.5, 0.0, -3.0), 14, ["Idle"], Vector3(-4.5, 0.0, 3.0))
	mapa.jugador = jugador
	mapa.mundo = mundo
	mapa.leyenda = "★ Casa de Miriam"
	mapa.marcas = [
		{"pos": mundo.puerta_miriam, "color": Color(1.0, 0.85, 0.2), "estrella": true, "nombre": "Miriam"},
		{"pos": Vector3(3.5, 0.0, 2.0), "color": Color(0.7, 0.8, 0.9), "estrella": false, "nombre": "Aldeano"},
		{"pos": Vector3(2.0, 0.0, 2.2), "color": Color(0.7, 0.8, 0.9), "estrella": false, "nombre": "Aldeana"},
		{"pos": Vector3(-4.5, 0.0, -3.0), "color": Color(0.7, 0.8, 0.9), "estrella": false, "nombre": "Aldeano"}]


func _limpiar_mundo() -> void:
	if mundo != null:
		mundo.queue_free()
	mundo = null
	jugador = null
	baliza = null
	mando.jugador = null
	mapa.jugador = null
	mapa.mundo = null


func _conversacion() -> void:
	await Dialogos.decir(self, subs, "miriam_1")
	await Dialogos.decir(self, subs, "miriam_2")
	await Dialogos.decir(self, subs, "miriam_3")
	var r: int = await ui.preguntar("Yosef",
		"Miriam te mira con calma. No parece asustada, y tampoco parece estar inventando nada. Pero tú sabes lo que esto significa en Natzrat.\n\n¿Qué le dices?",
		["Confío en ti, Miriam.", "Dame tiempo.", "No sé qué decir."], true)
	match r:
		0:
			await Dialogos.decir(self, subs, "yosef_cree")
		1:
			await Dialogos.decir(self, subs, "yosef_tiempo")
		_:
			await Dialogos.decir(self, subs, "yosef_duda")
	await ui.preguntar("Natzrat",
		"Miriam te pide que hables con HaElohim antes de decidir. Te vas a tu casa con el corazón dividido. Esa noche piensas dejarla en secreto, para no exponerla.",
		["Ir a casa"], true)


## Escena animada en la casa de Yosef: oración, comida, sueño y la visita de Gavriel.
func _casa() -> void:
	var escena := CasaYosef.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()


func _final() -> void:
	await ui.preguntar("Al amanecer",
		"Te despiertas. Ya no tienes duda. Te levantas, te lavas las manos, y sales a buscar a Miriam para decirle que te quedas a su lado.\n\nFin del prólogo.\n\nSiguiente: Beit Lejem.",
		["Ver los créditos"], false)
	await ui.creditos()

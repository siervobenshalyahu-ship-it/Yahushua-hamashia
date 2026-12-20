class_name Aldea
extends Travesia
## Aldea de Beit Lejem: zona libre para explorar con misiones de bondad y de la Torá:
## conseguir una oveja, ayudar a la viuda, dar de comer al hambriento y cumplir mitzvot.

const O := Vector3(300, 0, 300)
const CORRAL := Vector3(-26, 0, -30)

var est := {"oveja": 0, "viuda": 0, "hambre": 0, "tora": 0}
var tora_manto := false
var tora_campo := false
var tora_anciano := false
var lleva := ""
var oveja: Node3D
var oveja_sigue := false
var seguidores: Array = []
var manto_nodo: MeshInstance3D
var puntos: Array = []
var adentro := {}
var ocupado := false
var salir := false
var vacio_cuerpo: Array = []


func _casa(pos: Vector3, tam: Vector3, piedra: Material, madera: Material) -> void:
	_solido(tam, pos + Vector3(0, tam.y * 0.5, 0), piedra)
	_caja(Vector3(tam.x + 0.9, 0.4, tam.z + 0.9), pos + Vector3(0, tam.y + 0.2, 0), madera)
	_caja(Vector3(1.3, 2.3, 0.12), pos + Vector3(0, 1.15, tam.z * 0.5 + 0.02), _mat(Color(0.12, 0.08, 0.05)))
	_caja(Vector3(tam.x * 0.8, 0.3, 0.3), pos + Vector3(0, tam.y + 0.55, tam.z * 0.5), piedra)


func _persona(rol: String, pos: Vector3, sem: int, anim: Array, mira: Vector3) -> Node3D:
	return _p(rol, O + pos, sem, anim, O + mira)


func _armar_aldea() -> void:
	var piedra: Material = Sombreadores.piedra(Color(0.74, 0.66, 0.5))
	var madera: Material = _mat(Color(0.36, 0.23, 0.12))
	_solido(Vector3(104.0, 2.0, 104.0), O + Vector3(0, -1.0, 0), Sombreadores.tierra())
	for l in [Vector3(0, 4, 52), Vector3(0, 4, -52)]:
		_muro_invisible(Vector3(104.0, 8.0, 1.0), O + (l as Vector3))
	for l in [Vector3(52, 4, 0), Vector3(-52, 4, 0)]:
		_muro_invisible(Vector3(1.0, 8.0, 104.0), O + (l as Vector3))
	# Luz, cielo y cámara
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	sol.light_color = Color(1.0, 0.93, 0.8)
	sol.light_energy = 1.1
	sol.shadow_enabled = true
	add_child(sol)
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.25, 0.45, 0.8)
	sky_mat.sky_horizon_color = Color(0.7, 0.8, 0.9)
	sky_mat.ground_horizon_color = Color(0.7, 0.7, 0.65)
	sky_mat.ground_bottom_color = Color(0.4, 0.38, 0.32)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	entorno = Environment.new()
	entorno.background_mode = Environment.BG_SKY
	entorno.sky = sky
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = Color(0.7, 0.72, 0.8)
	entorno.ambient_light_energy = 0.7
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = entorno
	add_child(we)
	camara = Camera3D.new()
	camara.fov = 62.0
	add_child(camara)
	camara.current = true
	camara.position = O + Vector3(0, 10, 40)
	foco = O
	# Casas con techo
	_casa(O + Vector3(-24, 0, -12), Vector3(7, 3.2, 5), piedra, madera)
	_casa(O + Vector3(30, 0, -32), Vector3(7, 3.2, 5), piedra, madera)
	_casa(O + Vector3(-36, 0, 14), Vector3(6, 3.0, 5), piedra, madera)
	_casa(O + Vector3(38, 0, 10), Vector3(6, 3.0, 5), piedra, madera)
	# Templo al fondo
	var templo: Node3D = Modelos.cargar("res://assets/animales3d/templo_columnas.glb")
	if templo != null:
		add_child(templo)
		templo.position = O + Vector3(0, 0, -40)
		templo.scale = Vector3.ONE * 0.7
	# Muro donde se sienta el hambriento
	_solido(Vector3(8, 1.2, 0.6), O + Vector3(22, 0.6, -9.5), piedra)
	# Corral
	for k in 12:
		var a: float = float(k) / 12.0 * TAU
		var pp: Vector3 = O + CORRAL + Vector3(cos(a) * 7.0, 0.0, sin(a) * 7.0)
		_caja(Vector3(0.18, 1.2, 0.18), pp + Vector3(0, 0.6, 0), madera)
		var b: float = (float(k) + 0.5) / 12.0 * TAU
		var pq: Vector3 = O + CORRAL + Vector3(cos(b) * 7.0, 0.0, sin(b) * 7.0)
		var riel: MeshInstance3D = _caja(Vector3(3.7, 0.12, 0.12), pq + Vector3(0, 0.9, 0), madera)
		riel.rotation.y = -b - PI * 0.5
	# Campo de trigo y espigas en el rincón
	_caja(Vector3(14, 0.6, 10), O + Vector3(-22, 0.3, 27), _mat(Color(0.82, 0.66, 0.22)))
	for k in 6:
		_caja(Vector3(0.1, 1.0, 0.1), O + Vector3(-28.4 + float(k % 3) * 0.4, 1.0, 22.2 + float(k / 3) * 0.4), _mat(Color(0.92, 0.78, 0.3)))
	# Manto perdido en el camino
	manto_nodo = _caja(Vector3(1.0, 0.08, 0.8), O + Vector3(14, 0.05, 22), _mat(Color(0.55, 0.22, 0.15)))
	# Salida de la aldea
	_caja(Vector3(1.2, 5.0, 1.2), O + Vector3(-3, 2.5, 44), piedra)
	_caja(Vector3(1.2, 5.0, 1.2), O + Vector3(3, 2.5, 44), piedra)
	_caja(Vector3(8.0, 0.8, 1.4), O + Vector3(0, 5.2, 44), piedra)
	# Pozos (2 con agua y 1 seco) y árboles frutales
	frutales.clear()
	pozos.clear()
	_pozo(O + Vector3(-12, 0, 4), true, 0.3)
	_pozo(O + Vector3(14, 0, 8), true, 1.1)
	_pozo(O + Vector3(-4, 0, -26), false, 2.0)
	var arboles: Array = [[Vector3(8, 0, 26), "olivos"], [Vector3(-6, 0, -14), "rocas"], [Vector3(36, 0, -2), "palmas"],
		[Vector3(-34, 0, -2), "olivos"], [Vector3(18, 0, -18), "rocas"], [Vector3(-12, 0, -38), "palmas"], [Vector3(-2, 0, 14), "rocas"]]
	var k2 := 0
	for a in arboles:
		_arbol_frutal(O + ((a as Array)[0] as Vector3), str((a as Array)[1]), k2, float(k2) * 1.7)
		k2 += 1
	# Personas y animales
	_persona("Aldeana", Vector3(-24, 0, -7.2), 3, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], Vector3(-24, 0, 4))
	_persona("Aldeano", Vector3(22, 0, -7.4), 9, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], Vector3(22, 0, 4))
	_persona("Aldeano", Vector3(0, 0, -8), 11, ["Idle", "Idle_Loop"], Vector3(0, 0, 10))
	_persona("Aldeano", Vector3(CORRAL.x + 3.0, 0, CORRAL.z + 2.0), 2, ["Idle", "Idle_Loop"], Vector3(CORRAL.x, 0, CORRAL.z + 8.0))
	_persona("Aldeano", Vector3(30, 0, -27.4), 8, ["Idle", "Idle_Loop"], Vector3(30, 0, -10))
	for k in 4:
		var os: Node3D = Animales.oveja(k == 3)
		add_child(os)
		os.position = O + CORRAL + Vector3(-3.0 + float(k) * 1.8, 0, -2.0 + float(k % 2) * 2.5)
	oveja = Animales.oveja(false)
	add_child(oveja)
	oveja.position = O + Vector3(32, 0, 16)
	oveja.rotation.y = 2.0
	# Puntos de encuentro
	puntos = [
		{"id": "pastor", "pos": O + Vector3(CORRAL.x + 3.0, 0, CORRAL.z + 2.0), "r": 3.6},
		{"id": "viuda", "pos": O + Vector3(-24, 0, -7.2), "r": 3.4},
		{"id": "pobre", "pos": O + Vector3(22, 0, -7.4), "r": 3.4},
		{"id": "anciano", "pos": O + Vector3(0, 0, -8), "r": 3.4},
		{"id": "dueno", "pos": O + Vector3(30, 0, -27.4), "r": 3.4},
		{"id": "manto", "pos": O + Vector3(14, 0, 22), "r": 2.2},
		{"id": "campo", "pos": O + Vector3(-27, 0, 22), "r": 4.2},
		{"id": "salida", "pos": O + Vector3(0, 0, 43), "r": 3.2},
	]


func _dialogo(titulo: String, texto: String, opciones: Array) -> int:
	ocupado = true
	jug.control = false
	jug.move_input = Vector2.ZERO
	var m: Mando = _mando()
	if m != null:
		m.soltar()
	var r: int = await ui.preguntar(titulo, texto, opciones, true)
	if jug != null and is_instance_valid(jug):
		jug.control = true
	ocupado = false
	return r


func _objetivo() -> void:
	var t := "Misiones %d/4" % Mundo.misiones_hechas()
	if lleva != "":
		t += " · Llevas: " + str({"agua": "un cántaro con agua", "fruta": "una fruta", "manto": "el manto perdido"}.get(lleva, lleva))
	elif est["viuda"] == 1:
		t += " · Viuda: llena agua en un pozo"
	elif est["hambre"] == 1:
		t += " · Hambriento: golpea un árbol con el cayado"
	elif est["oveja"] == 1:
		t += " · Busca la oveja perdida (al este)"
	elif est["tora"] == 1:
		t += " · Torá: manto, espigas, anciano"
	ui.set_objetivo(t)


func _mision_cumplida(id: String, texto: String) -> void:
	est[id] = 2
	if not Mundo.mision_hecha(id):
		Mundo.marcar_mision(id)
	_sumar_fe(25.0)
	ui.aviso("Misión cumplida: %s · Poder de fe +25%%" % texto)
	_objetivo()


func _fruta_recogida(datos: Dictionary) -> bool:
	if est["hambre"] == 1 and lleva == "":
		lleva = "fruta"
		ui.aviso("Yosef recoge %s para el hambriento. Llévasela." % str(datos["nombre"]))
		_objetivo()
		return true
	return false


func _manejar(id: String) -> void:
	match id:
		"pastor":
			if est["oveja"] == 0:
				var op: int = await _dialogo("Pastor", "Shalom, Yosef. Se me perdió una oveja de la manada y el sol ya está alto. Está hacia el este, cerca de las casas. Hay que recoger lo que se pierde y devolverlo (Devarim 22:1). ¿Me ayudas a traerla?", ["Sí, la traeré", "Ahora no"])
				if op == 0:
					est["oveja"] = 1
					ui.aviso("Misión: trae la oveja perdida al corral")
					_objetivo()
			elif est["oveja"] == 1 and oveja_sigue:
				pass
			elif est["oveja"] == 2:
				await _dialogo("Pastor", "Que Yahweh te bendiga, Yosef. La oveja es tuya: ya te sigue.", ["Gracias"])
		"viuda":
			if est["viuda"] == 0:
				var op2: int = await _dialogo("Viuda", "Shalom, hijo. Mi esposo murió y no tengo quien me acarree agua. La Torá manda cuidar de la viuda (Shemot 22:21). ¿Me traes agua del pozo?", ["Sí, te la traeré", "Ahora no"])
				if op2 == 0:
					est["viuda"] = 1
					ui.aviso("Misión: llena un cántaro en un pozo con agua y llévaselo a la viuda")
					_objetivo()
			elif est["viuda"] == 1 and lleva == "agua":
				lleva = ""
				await _dialogo("Viuda", "Baruj Yahweh. Eres un hijo de Israel justo. Que el Altísimo cuide de ti y de tu familia.", ["Que Yahweh te guarde"])
				_mision_cumplida("viuda", "ayudaste a la viuda")
			elif est["viuda"] == 2:
				await _dialogo("Viuda", "Que Yahweh te bendiga, Yosef.", ["Shalom"])
		"pobre":
			if est["hambre"] == 0:
				var op3: int = await _dialogo("Hombre de la calle", "Hace dos días que no como. ¿Tienes algo para mí? Dice la Torá: «Abrirás tu mano al pobre» (Devarim 15:11).", ["Te traeré comida", "Ahora no"])
				if op3 == 0:
					est["hambre"] = 1
					ui.aviso("Misión: golpea un árbol con el cayado y llévale la fruta")
					_objetivo()
			elif est["hambre"] == 1 and lleva == "fruta":
				lleva = ""
				await _dialogo("Hombre de la calle", "Gracias… que Yahweh te lo pague. Hace mucho que nadie se acordaba de mí.", ["Que Yahweh te bendiga"])
				_mision_cumplida("hambre", "diste de comer al hambriento")
			elif est["hambre"] == 2:
				await _dialogo("Hombre de la calle", "Ya no tengo hambre, Yosef. Gracias.", ["Shalom"])
		"anciano":
			if est["tora"] == 0:
				var op4: int = await _dialogo("Anciano del pueblo", "Shalom, Yosef. Agradar a Yahweh es guardar su Torá. Tengo tres mitzvot para ti: devolver lo que otro perdió (Devarim 22:1-3), dejar el rincón del campo para el pobre y el extranjero (Vayikrá 19:9-10) y honrar al anciano (Vayikrá 19:32). ¿Las cumplirás?", ["Las cumpliré", "Ahora no"])
				if op4 == 0:
					est["tora"] = 1
					ui.aviso("Misión de la Torá: el manto perdido, el rincón del campo y el anciano")
					_objetivo()
			elif est["tora"] == 1 and not tora_anciano:
				var op5: int = await _dialogo("Anciano del pueblo", "Yosef, aquí estoy. ¿Cómo saludas a un anciano?", ["Me pongo de pie, lo saludo con respeto y lo escucho", "Paso de largo, tengo prisa"])
				if op5 == 0:
					tora_anciano = true
					Mundo.sumar_mitzva()
					ui.aviso("Mitzvá cumplida: honrar al anciano")
					await _revisar_tora()
				else:
					ui.aviso("El anciano espera: la Torá pide levantarse ante las canas")
			elif est["tora"] == 2:
				await _dialogo("Anciano del pueblo", "Tu corazón agrada a Yahweh, hijo. Sigue por ese camino.", ["Amén"])
		"manto":
			if est["tora"] == 1 and not tora_manto and lleva == "":
				lleva = "manto"
				manto_nodo.visible = false
				ui.aviso("Yosef toma el manto perdido. Busca a su dueño (casa del este)")
				_objetivo()
		"dueno":
			if est["tora"] == 1 and lleva == "manto":
				lleva = ""
				tora_manto = true
				Mundo.sumar_mitzva()
				await _dialogo("Dueño del manto", "¡Mi manto! Lo di por perdido. Que Yahweh te bendiga, no lo guardaste para ti.", ["Es lo que manda la Torá"])
				ui.aviso("Mitzvá cumplida: devolver lo perdido")
				await _revisar_tora()
		"campo":
			if est["tora"] == 1 and not tora_campo:
				var op6: int = await _dialogo("El campo de trigo", "Ya segaste el campo. Queda una esquina con espigas. ¿Qué haces con ellas?", ["Las dejo para el pobre y el extranjero", "Las recojo para mí"])
				if op6 == 0:
					tora_campo = true
					Mundo.sumar_mitzva()
					ui.aviso("Mitzvá cumplida: el rincón del campo (peá)")
					await _revisar_tora()
				else:
					ui.aviso("La Torá manda dejar el rincón del campo (Vayikrá 19:9)")
		"salida":
			var op7: int = await _dialogo("Salida de la aldea", "¿Quieres volver al mapa?", ["Volver al mapa", "Seguir explorando"])
			if op7 == 0:
				salir = true


func _revisar_tora() -> void:
	if tora_manto and tora_campo and tora_anciano and est["tora"] == 1:
		await _dialogo("Mitzvot cumplidas", "Devolviste lo perdido, dejaste el rincón para el pobre y honraste al anciano. Esto es amar a tu prójimo, y así se agrada a Yahweh.", ["Baruj Yahweh"])
		_mision_cumplida("tora", "cumpliste la Torá")
		_alabar("Mitzvot cumplidas")
	else:
		_objetivo()


func _mover_seguidores(dt: float) -> void:
	var k := 0
	for s in seguidores:
		if not is_instance_valid(s):
			continue
		var n: Node3D = s as Node3D
		var meta: Vector3 = jug.global_position + Vector3(1.4 + float(k) * 1.2, 0.0, 1.8)
		meta.y = 0.0
		var v: Vector3 = meta - n.global_position
		v.y = 0.0
		var anda: bool = v.length() > 1.6
		if "caminando" in n:
			n.set("caminando", anda)
		if anda:
			var dir: Vector3 = v.normalized()
			n.global_position += dir * minf(6.0 * dt, v.length())
			n.rotation.y = atan2(-dir.x, -dir.z)
		k += 1


func reproducir() -> void:
	en_aldea = true
	rol_jugador = "Yosef"
	Mundo.descubrir("aldea")
	for id in est.keys():
		if Mundo.mision_hecha(str(id)):
			est[id] = 2
	tora_manto = est["tora"] == 2
	tora_campo = est["tora"] == 2
	tora_anciano = est["tora"] == 2
	await ui.fundir(1.0, 0.3)
	var antes: Array = get_children()
	_armar_aldea()
	for nd in get_children():
		if not antes.has(nd):
			curso.append(nd)
	if est["oveja"] == 2:
		seguidores.append(oveja)
		oveja.position = O + Vector3(2.0, 0, 38)
	_poner_jugador(O + Vector3(0, 0.3, 36), 0.0)
	_dar_cayado()
	_mando().ataque_visible = true
	_crear_barras()
	_hud()
	_objetivo()
	await ui.fundir(0.0, 0.6)
	ui.aviso("Aldea de Beit Lejem · Explora y ayuda a la gente")
	while not salir:
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		t_golpe = maxf(t_golpe - dt, 0.0)
		if t_anim > 0.0:
			t_anim -= dt
			if t_anim <= 0.0 and jug != null:
				jug.escena = false
		if jug.ataque_pedido:
			jug.ataque_pedido = false
			if t_golpe <= 0.0:
				_atacar()
		_mover_seguidores(dt)
		_revisar_comida(dt)
		if est["oveja"] == 1 and not oveja_sigue and oveja.global_position.distance_to(jug.global_position) < 3.6:
			oveja_sigue = true
			seguidores.append(oveja)
			ui.aviso("La oveja te sigue. Llévala al corral del pastor (al oeste)")
		if oveja_sigue and est["oveja"] == 1 and oveja.global_position.distance_to(O + CORRAL) < 5.5:
			oveja_sigue = false
			_dialogo_oveja()
		if ocupado:
			continue
		var p: Vector3 = jug.global_position
		for pt in puntos:
			var d: Dictionary = pt
			var id: String = str(d["id"])
			var q: Vector3 = d["pos"]
			var cerca: bool = Vector2(p.x - q.x, p.z - q.z).length() < float(d["r"])
			var libre: bool = id == "manto" or id == "dueno"
			if cerca and (libre or not bool(adentro.get(id, false))):
				if not libre:
					adentro[id] = true
				await _manejar(id)
				break
			elif not cerca and Vector2(p.x - q.x, p.z - q.z).length() > float(d["r"]) + 2.5:
				adentro[id] = false
	_limpiar_viaje()
	en_aldea = false
	await ui.fundir(1.0, 0.4)


func _dialogo_oveja() -> void:
	await _dialogo("Pastor", "¡Gracias, Yosef! La encontraste. Que Yahweh te bendiga: llévatela, es tuya. Te seguirá.", ["Baruj Yahweh"])
	_mision_cumplida("oveja", "conseguiste una oveja")


## Con la misión de la viuda, los pozos con agua llenan el cántaro; si no, se bebe.
func _beber_pozo(d: Dictionary) -> void:
	if bool(d["agua"]) and est["viuda"] == 1:
		if lleva == "":
			Modelos.anim(jug.modelo, ["Interact", "Pickup", "Push"], 0.05)
			t_anim = 0.8
			jug.escena = true
			lleva = "agua"
			ui.aviso("Yosef llena un cántaro con agua del pozo. Llévaselo a la viuda")
			_objetivo()
		return
	await super(d)

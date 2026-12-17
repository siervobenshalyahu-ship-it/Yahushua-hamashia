class_name BeitLejem
extends CasaYosef
## Capítulo 2: Beit Lejem. El empadronamiento, la habitación de huéspedes llena, el nacimiento
## en el lugar de los animales y el aviso del mensajero de Elohim a los pastores (Lucas 2).

const CAMINO := Vector3(0, 0, 0)
const POSADA := Vector3(30, 0, 0)
const CUEVA := Vector3(60, 0, 0)
const CAMPO := Vector3(100, 0, 0)

var yos: Node3D
var rol_jugador := "Aldeano"
var partera: Node3D
var mir: Node3D
var burro: Node3D
var bebe: Node3D
var pastores: Array = []
var mensajero: Node3D
var luz_gloria: OmniLight3D
var estrella: MeshInstance3D
var luz_estrella: SpotLight3D
var luz_fuego: OmniLight3D
var ovejas: Array = []
var lobos: Array = []
var jug: Jugador
var muros_campo: Array = []
var perdidas := 0
var vida_pj := 5
var ola_n := 0
var capa_rojo: CanvasLayer
var rojo: ColorRect
var cayado_mano: Node3D
var t_golpe := 0.0
var t_anim := 0.0
var fin_carrera := false
var buey_c: Node3D
var oveja_c: Node3D
var bebe_cuerpo: MeshInstance3D
var bebe_cabeza: MeshInstance3D
var bebe_envuelto: Node3D
## Giro del modelo del niño envuelto (assets/bebe.glb) para que la cabeza quede hacia -Z
const GIRO_BEBE := Vector3.ZERO
var ayudantes: Array = []
var cayados_suelo: Array = []

## Cuánto se hunde cada animal en el suelo para verse echado (las patas quedan bajo la paja)
const HUNDE_ASNO := 0.5
const HUNDE_BUEY := 0.55
const HUNDE_OVEJA := 0.3

const OLAS := [{"n": 2, "alfa": false}, {"n": 3, "alfa": false}, {"n": 3, "alfa": true}]
const FIN_CARRERA := Vector3(66.0, 0.0, 1.0)
## Camino de los pastores hacia Beit Lejem: punto y altura del salto
const RUTA := [[Vector3(96.0, 0.0, 1.0), 0.0], [Vector3(93.0, 1.4, 1.0), 0.6], [Vector3(91.4, 0.0, 1.0), 0.6],
	[Vector3(88.6, 0.0, 1.0), 0.0], [Vector3(82.6, 0.0, 1.0), 1.7], [Vector3(79.0, 1.4, 1.0), 0.6],
	[Vector3(76.4, 2.8, 1.0), 0.6], [Vector3(73.2, 0.0, 1.0), 0.9], [Vector3(70.5, 1.4, 1.0), 0.6],
	[Vector3(68.6, 0.0, 1.0), 0.6], [Vector3(66.0, 0.0, 1.0), 0.0]]


func _p(rol: String, pos: Vector3, semilla: int, anim: Array, mira: Vector3) -> Node3D:
	var n: Node3D = Modelos.persona(rol, semilla)
	if n == null:
		var vacio := Node3D.new()
		add_child(vacio)
		vacio.position = pos
		return vacio
	add_child(n)
	n.position = pos
	n.look_at(Vector3(mira.x, pos.y, mira.z), Vector3.UP)
	Modelos.anim(n, anim, 0.0)
	return n


## Detiene las animaciones de un personaje o animal (el mundo detenido del Protoevangelio).
func _congelar(n: Node) -> void:
	for ap in n.find_children("*", "AnimationPlayer", true, false):
		(ap as AnimationPlayer).speed_scale = 0.0


func _ir(n: Node3D, destino: Vector3, secs: float, anim: Array) -> void:
	var d: Vector3 = destino - n.position
	d.y = 0.0
	if d.length() > 0.05:
		n.look_at(Vector3(destino.x, n.position.y, destino.z), Vector3.UP)
	if anim.size() > 0:
		Modelos.anim(n, anim, 0.15)
	var tw := create_tween()
	tw.tween_property(n, "position", destino, secs)
	await tw.finished


func _poner(n: Node3D, pos: Vector3, yaw_grados: float) -> Node3D:
	add_child(n)
	n.position = pos
	n.rotation_degrees.y = yaw_grados
	Animales.vida(n)
	return n


## Gira a un animal o personaje hacia un punto (solo en el plano).
func _girar_a(n: Node3D, destino: Vector3, secs: float) -> void:
	if not is_instance_valid(n):
		return
	var d: Vector3 = destino - n.global_position
	d.y = 0.0
	if d.length() < 0.05:
		return
	var meta: float = lerp_angle(n.rotation.y, atan2(-d.x, -d.z), 1.0)
	if secs <= 0.0:
		n.rotation.y = meta
		return
	var tw := create_tween()
	tw.tween_property(n, "rotation:y", meta, secs).set_trans(Tween.TRANS_SINE)
	await tw.finished


## El animal se echa: se hunde hasta que el vientre toca el suelo (las patas quedan bajo la paja).
func _echar(n: Node3D, hundir: float, secs: float) -> void:
	if not is_instance_valid(n):
		return
	var tw := create_tween()
	tw.tween_property(n, "position:y", -hundir, secs).set_trans(Tween.TRANS_SINE)
	await tw.finished


## El animal se levanta, se vuelve hacia el pesebre y se postra ante el niño.
func _adorar(n: Node3D, hundir: float, retraso: float) -> void:
	if not is_instance_valid(n):
		return
	await _esperar(retraso)
	var tw := create_tween()
	tw.tween_property(n, "position:y", 0.0, 1.6).set_trans(Tween.TRANS_SINE)
	await tw.finished
	await _girar_a(n, CUEVA + Vector3(1.6, 0.0, -2.2), 0.9)
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(n, "position:y", -hundir * 0.3, 1.4).set_trans(Tween.TRANS_SINE)
	tw2.tween_property(n, "rotation:x", -0.26, 1.4).set_trans(Tween.TRANS_SINE)
	if n is Burro3D:
		tw2.tween_property(n, "postrado", 1.0, 1.4)
	await tw2.finished


func _adorar_animales() -> void:
	_adorar(burro, HUNDE_ASNO, 0.0)
	_adorar(buey_c, HUNDE_BUEY, 0.5)
	await _adorar(oveja_c, HUNDE_OVEJA, 1.0)


## Cayado de pastor clavado junto a un pastor.
func _cayado(pos: Vector3) -> void:
	var madera := _mat(Color(0.35, 0.22, 0.1))
	var vara: MeshInstance3D = _cilindro(0.025, 1.7, pos + Vector3(0, 0.85, 0), madera)
	vara.rotation_degrees.z = 4.0
	var gancho: MeshInstance3D = _cilindro(0.022, 0.3, pos + Vector3(-0.1, 1.72, 0), madera)
	gancho.rotation_degrees.z = 70.0
	cayados_suelo.append(vara)
	cayados_suelo.append(gancho)


func armar() -> void:
	for k in 4:
		Perro3D.suelto(self, POSADA + Vector3(-6.0 + float(k) * 4.0, 0.0, 6.0 + float(k % 2) * 2.0), k + 1, 2.5)
	var piedra: Material = Sombreadores.piedra(Color(0.62, 0.56, 0.45))
	var madera: Material = _mat(Color(0.32, 0.2, 0.1))
	# Suelo en dos mitades con un barranco de 4 m en medio (la carrera de los pastores lo salta)
	var suelo_m: Material = Sombreadores.tierra()
	_solido(Vector3(223.5, 14.0, 120.0), Vector3(-28.25, -7.0, 0), suelo_m)
	_solido(Vector3(172.5, 14.0, 120.0), Vector3(173.75, -7.0, 0), suelo_m)
	_caja(Vector3(40.0, 0.2, 120.0), Vector3(85.5, -14.0, 0), _mat(Color(0.02, 0.02, 0.03)))
	# Camino: puerta de la ciudad de David al fondo
	_caja(Vector3(1.4, 5.0, 1.4), CAMINO + Vector3(16, 2.5, -2.5), piedra)
	_caja(Vector3(1.4, 5.0, 1.4), CAMINO + Vector3(16, 2.5, 2.5), piedra)
	_caja(Vector3(1.6, 1.0, 6.6), CAMINO + Vector3(16, 5.3, 0), piedra)
	for k in 6:
		_caja(Vector3(5.0, 3.0 + float(k % 3), 4.0), CAMINO + Vector3(24.0 + float(k) * 0.01, 1.5, -14.0 + float(k) * 5.5), piedra)
	# Posada: casa con cuarto de huéspedes arriba (luz en la ventana) y establo debajo
	_caja(Vector3(9.0, 5.0, 5.0), POSADA + Vector3(3, 2.5, -4), piedra)
	_caja(Vector3(1.2, 2.2, 0.15), POSADA + Vector3(3, 1.1, -1.45), madera)
	_caja(Vector3(1.0, 0.8, 0.12), POSADA + Vector3(1, 3.6, -1.45), _mat(Color(1.0, 0.75, 0.35), 2.5))
	var luz_p := OmniLight3D.new()
	luz_p.light_color = Color(1.0, 0.7, 0.35)
	luz_p.light_energy = 2.2
	luz_p.omni_range = 9.0
	luz_p.position = POSADA + Vector3(3, 2.5, -0.5)
	add_child(luz_p)
	# Cueva-establo
	_caja(Vector3(9.0, 4.0, 1.0), CUEVA + Vector3(0, 2.0, -3.4), piedra)
	_caja(Vector3(1.0, 4.0, 5.0), CUEVA + Vector3(-4.5, 2.0, -1.0), piedra)
	_caja(Vector3(1.0, 4.0, 5.0), CUEVA + Vector3(4.5, 2.0, -1.0), piedra)
	_caja(Vector3(10.0, 0.8, 6.0), CUEVA + Vector3(0, 4.2, -1.0), piedra)
	_caja(Vector3(8.0, 0.05, 5.0), CUEVA + Vector3(0, 0.03, -1.0), _mat(Color(0.7, 0.58, 0.25)))
	_ambientar_cueva(piedra)
	# Pesebre (evús) con paja
	_objeto("pesebre", CUEVA + Vector3(1.6, 0.0, -2.2))
	_objeto("mantas", CUEVA + Vector3(2.75, 0.06, -2.55))
	# El niño envuelto en pañales (vive escondido hasta que nace)
	bebe = Node3D.new()
	add_child(bebe)
	bebe.position = CUEVA + Vector3(1.6, 0.5, -2.2)
	var cuerpo: MeshInstance3D = _caja(Vector3(0.18, 0.12, 0.5), Vector3.ZERO, _mat(Color(0.93, 0.9, 0.82)))
	cuerpo.reparent(bebe, false)
	bebe_cuerpo = cuerpo
	var cab := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.18
	cab.mesh = sm
	cab.material_override = _mat(Color(0.72, 0.52, 0.36))
	bebe.add_child(cab)
	cab.position = Vector3(0, 0.03, -0.27)
	bebe_cabeza = cab
	# Ya envuelto se ve como el niño de papel doblado (hecho de la imagen de referencia)
	bebe_envuelto = Modelos.cargar("res://assets/bebe.glb")
	if bebe_envuelto != null:
		bebe_envuelto.rotation_degrees = GIRO_BEBE
		bebe_envuelto.visible = false
		bebe.add_child(bebe_envuelto)
	bebe.visible = false
	# Luz del niño (suave)
	luz_gloria = OmniLight3D.new()
	luz_gloria.light_color = Color(1.0, 0.9, 0.6)
	luz_gloria.light_energy = 0.0
	luz_gloria.omni_range = 12.0
	luz_gloria.position = CUEVA + Vector3(1.6, 1.6, -1.6)
	add_child(luz_gloria)
	# Fuego de los pastores
	_caja(Vector3(0.5, 0.35, 0.5), CAMPO + Vector3(0, 0.18, 0), _mat(Color(1.0, 0.5, 0.15), 3.0))
	var fuego := OmniLight3D.new()
	luz_fuego = fuego
	fuego.light_color = Color(1.0, 0.6, 0.25)
	fuego.light_energy = 2.0
	fuego.omni_range = 10.0
	fuego.position = CAMPO + Vector3(0, 1.0, 0)
	add_child(fuego)
	# Estrella sobre la cueva
	estrella = _caja(Vector3(0.5, 0.5, 0.5), CUEVA + Vector3(1.0, 14.0, -6.0), _mat(Color(1.0, 0.95, 0.7), 6.0))
	estrella.rotation_degrees = Vector3(45, 45, 0)
	luz_estrella = SpotLight3D.new()
	luz_estrella.light_color = Color(1.0, 0.95, 0.75)
	luz_estrella.light_energy = 0.0
	luz_estrella.spot_range = 22.0
	luz_estrella.spot_angle = 28.0
	luz_estrella.position = estrella.position
	add_child(luz_estrella)
	luz_estrella.look_at(CUEVA + Vector3(1.6, 0.5, -2.0), Vector3.UP)
	# Noche
	var luna := DirectionalLight3D.new()
	luna.rotation_degrees = Vector3(-38.0, 30.0, 0.0)
	luna.light_color = Color(0.55, 0.65, 1.0)
	luna.light_energy = 0.35
	luna.shadow_enabled = true
	add_child(luna)
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.01, 0.02, 0.08)
	sky_mat.sky_horizon_color = Color(0.06, 0.08, 0.18)
	sky_mat.ground_horizon_color = Color(0.06, 0.06, 0.1)
	sky_mat.ground_bottom_color = Color(0.02, 0.02, 0.04)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	entorno = Environment.new()
	entorno.background_mode = Environment.BG_SKY
	entorno.sky = sky
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = Color(0.3, 0.35, 0.55)
	entorno.ambient_light_energy = 0.55
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = entorno
	add_child(we)
	camara = Camera3D.new()
	camara.fov = 62.0
	add_child(camara)
	camara.current = true
	camara.position = CAMINO + Vector3(0, 1.6, 6)
	foco = CAMINO + Vector3(0, 1.2, 0)


func reproducir() -> void:
	armar()
	await Dialogos.cuento(host, ui, "b_narr_1", "Beit Lejem, la ciudad de David")
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 2 · Beit Lejem")
	# 1. En el camino, al caer la noche: Miriam va montada en el asno y Yosef lo guía
	yos = _p("Yosef", CAMINO + Vector3(-8, 0, 0), 1, ["Walk", "Walk_Loop"], CAMINO + Vector3(16, 0, 0))
	var b3: Burro3D = Burro3D.crear(2)
	burro = _poner(b3 if b3 != null else Animales.burro(true), CAMINO + Vector3(-10.5, 0, -0.6), -90.0)
	if b3 != null:
		b3.caminando = true
	mir = _p("Miriam", Vector3.ZERO, 5, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], Vector3(0, 0, -5))
	mir.reparent(burro, false)
	# Sentada de lado, a mujeriegas: las dos piernas caen por el mismo costado
	mir.position = Vector3(0.2, 0.52, 0.05)
	mir.rotation = Vector3(0, -PI / 2.0, 0)
	_camara_a(CAMINO + Vector3(2, 1.7, 6.5), CAMINO + Vector3(-2, 1.2, 0), 0.1)
	_ir(burro, CAMINO + Vector3(3.5, 0, -0.6), 6.0, [])
	_ir(yos, CAMINO + Vector3(6.5, 0, 0), 6.0, ["Walk", "Walk_Loop"])
	await _esperar(2.4)
	await Dialogos.decir(host, subs, "b_yosef_1")
	await Dialogos.decir(host, subs, "b_miriam_1")
	await Dialogos.decir(host, subs, "r_miriam_2")
	await Dialogos.decir(host, subs, "r_miriam_3")
	await _esperar(1.0)
	await ui.fundir(1.0, 0.6)
	# 2. La cueva fuera de la ciudad (Protoevangelio 17-18): el buey y la oveja ya están echados; llega el asno con Miriam
	var centro: Vector3 = CUEVA + Vector3(0.2, 0, -1.2)
	buey_c = _poner(Animales.buey(), CUEVA + Vector3(3.3, 0, -1.0), 0.0)
	oveja_c = _poner(Animales.oveja(false), CUEVA + Vector3(-1.5, 0, -2.6), 0.0)
	buey_c.look_at(Vector3(centro.x, 0.0, centro.z), Vector3.UP)
	oveja_c.look_at(Vector3(centro.x, 0.0, centro.z), Vector3.UP)
	buey_c.position.y = -HUNDE_BUEY
	oveja_c.position.y = -HUNDE_OVEJA
	yos.position = CUEVA + Vector3(-10.5, 0, 1.2)
	burro.position = CUEVA + Vector3(-13.0, 0, 2.2)
	Modelos.anim(yos, ["Walk", "Walk_Loop"], 0.0)
	if b3 != null:
		b3.caminando = true
	_camara_a(CUEVA + Vector3(1.5, 1.7, 5.6), CUEVA + Vector3(-1.0, 0.9, -1.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Me'ara · La cueva a las afueras de Beit Lejem")
	_ir(yos, CUEVA + Vector3(-3.8, 0, 0.6), 4.0, ["Walk", "Walk_Loop"])
	await _ir(burro, CUEVA + Vector3(-2.7, 0, -1.7), 4.0, [])
	if b3 != null:
		b3.caminando = false
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.2)
	await _esperar(0.6)
	# Miriam baja del asno y se sienta sobre la paja; el asno se echa con los demás animales
	mir.reparent(self, true)
	await _ir(mir, centro, 1.8, ["Walk", "Walk_Loop"])
	mir.look_at(CUEVA + Vector3(2.0, 0, 0.5), Vector3.UP)
	Modelos.anim(mir, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], 0.2)
	_paca_bajo(mir)
	_girar_a(burro, centro, 0.8)
	await _echar(burro, HUNDE_ASNO, 1.6)
	await _ir(yos, CUEVA + Vector3(3.0, 0, 1.6), 3.0, ["Walk", "Walk_Loop"])
	yos.look_at(centro, Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.2)
	await Dialogos.decir(host, subs, "r_yosef_1")
	await _ir(yos, CUEVA + Vector3(-14.0, 0, 5.0), 3.0, ["Walk", "Walk_Loop"])
	await ui.fundir(1.0, 0.5)
	# 3. El mundo detenido (Protoevangelio 18) y la partera
	var quietos: Array = []
	for k in 4:
		quietos.append(_p("Aldeano", CUEVA + Vector3(-18.0 - float(k) * 2.2, 0, 4.0 + float(k % 2) * 3.0), 50 + k, ["Walk", "Walk_Loop"], CUEVA + Vector3(-40.0, 0, 5.0)))
	for k in 3:
		quietos.append(_poner(Animales.oveja(k == 1), CUEVA + Vector3(-20.0 - float(k) * 2.4, 0, 9.6), 90.0))
	partera = _p("Aldeana", CUEVA + Vector3(-22.0, 0, 5.6), 2, ["Idle", "Idle_Loop"], CUEVA + Vector3(-12.0, 0, 5.6))
	yos.position = CUEVA + Vector3(-16.0, 0, 5.6)
	yos.look_at(CUEVA + Vector3(-22.0, 0, 5.6), Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
	_camara_a(CUEVA + Vector3(-17.0, 1.7, 12.5), CUEVA + Vector3(-20.0, 1.2, 5.6), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("El mundo se detuvo")
	for q in quietos:
		_congelar(q)
	await Dialogos.decir(host, subs, "r_yosef_vision")
	for q2 in quietos:
		(q2 as Node3D).queue_free()
	Modelos.anim(partera, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "r_partera_1")
	await Dialogos.decir(host, subs, "r_yosef_2")
	await ui.fundir(1.0, 0.7)
	# 4. La nube de luz y el nacimiento (Protoevangelio 19): la partera asiste, recibe al niño y lo acuesta en el pesebre
	yos.position = CUEVA + Vector3(3.0, 0, 1.4)
	yos.look_at(centro, Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
	partera.position = CUEVA + Vector3(-0.8, 0, -0.3)
	partera.look_at(centro, Vector3.UP)
	Modelos.anim(partera, ["Crouch_Idle_Loop", "Crouch_Idle", "Idle"], 0.0)
	Modelos.anim(mir, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], 0.0)
	_camara_a(CUEVA + Vector3(0.4, 1.6, 4.4), CUEVA + Vector3(0.6, 0.8, -1.2), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Ananá d'nuhrá · Una nube de luz cubre la cueva")
	var tw0 := create_tween().set_parallel(true)
	tw0.tween_property(luz_gloria, "light_energy", 4.0, 2.5)
	await _esperar(1.8)
	await _nacimiento()
	# El asno, el buey y la oveja se levantan y se postran ante el niño
	_adorar_animales()
	_camara_a(CUEVA + Vector3(0.8, 1.6, 4.2), CUEVA + Vector3(0.8, 0.7, -1.8), 1.5)
	await _esperar(2.4)
	await Dialogos.decir(host, subs, "r_partera_2")
	await Dialogos.cuento(host, ui, "b_narr_2", "Beit Lejem")
	await Dialogos.decir(host, subs, "b_yosef_3")
	await Dialogos.cuento(host, ui, "r_narr_buey", "El buey y el asno", "Continuar")
	# 5. Shlomit duda y su mano se seca (Protoevangelio 20)
	var salome: Node3D = _p("Aldeana", CUEVA + Vector3(3.6, 0, 3.0), 9, ["Idle", "Idle_Loop"], CUEVA + Vector3(0.2, 0, -1.2))
	ui.aviso("Shlomit · La que dudó")
	await Dialogos.decir(host, subs, "r_salome_1")
	Modelos.anim(salome, ["Hit_Chest", "Hit_Head", "Idle"], 0.1)
	await Dialogos.decir(host, subs, "r_salome_2")
	mensajero = Modelos.persona("Gavriel", 3)
	if mensajero != null:
		add_child(mensajero)
		mensajero.position = CUEVA + Vector3(5.0, 0.6, 1.0)
		mensajero.look_at(CUEVA + Vector3(3.6, 0.6, 3.0), Vector3.UP)
		Modelos.anim(mensajero, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.0)
		Modelos.alas_cara(mensajero, true, 0.0)
	await Dialogos.decir(host, subs, "r_malaj_s")
	if mensajero != null:
		mensajero.queue_free()
		mensajero = null
	salome.queue_free()
	await _esperar(1.0)
	await ui.fundir(1.0, 0.8)
	partera.queue_free()
	# 4. El campo: el mensajero de Elohim y los pastores
	for k in 3:
		var pa: Node3D = _p("Aldeano", CAMPO + Vector3(-1.8 + float(k) * 1.8, 0, 1.6), 30 + k, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], CAMPO)
		pastores.append(pa)
		_paca_bajo(pa)
	for k in 8:
		ovejas.append(_poner(Animales.carnero() if k == 5 else Animales.oveja(k % 3 == 2), CAMPO + Vector3(-7.0 + float(k) * 1.9, 0, -5.5 + float(k % 2) * 1.6), 40.0 * float(k)))
	for k in 3:
		_cayado(CAMPO + Vector3(-2.4 + float(k) * 1.8, 0, 2.4))
	_camara_a(CAMPO + Vector3(0, 1.8, 7.5), CAMPO + Vector3(0, 1.4, -2.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Ro'ei tzon · Pastores que velan su rebaño de noche")
	await _esperar(2.8)
	await _defensa()
	_camara_a(CAMPO + Vector3(0, 1.8, 7.5), CAMPO + Vector3(0, 1.4, -2.0), 0.1)
	await _esperar(0.6)
	mensajero = Modelos.persona("Gavriel", 3)
	if mensajero != null:
		add_child(mensajero)
		mensajero.position = CAMPO + Vector3(0, 1.0, -3.0)
		mensajero.look_at(CAMPO + Vector3(0, 1.0, 6.0), Vector3.UP)
		Modelos.anim(mensajero, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.0)
	var gl := OmniLight3D.new()
	gl.light_color = Color(1.0, 0.95, 0.8)
	gl.light_energy = 7.0
	gl.omni_range = 20.0
	gl.position = CAMPO + Vector3(0, 2.5, -2.0)
	add_child(gl)
	entorno.ambient_light_energy = 2.5
	create_tween().tween_property(entorno, "ambient_light_energy", 0.9, 1.6)
	Modelos.alas_cara(mensajero, true, 0.0)
	await _esperar(1.8)
	Modelos.alas_cara(mensajero, false, 1.2)
	await _esperar(1.0)
	await Dialogos.decir(host, subs, "b_malaj_1")
	await Dialogos.decir(host, subs, "b_malaj_2")
	await Dialogos.decir(host, subs, "b_malaj_3")
	await Dialogos.decir(host, subs, "b_malaj_4")
	Modelos.alas_cara(mensajero, true, 1.0)
	await _esperar(1.2)
	if mensajero != null:
		mensajero.queue_free()
	gl.queue_free()
	for pa2 in pastores:
		Modelos.anim(pa2, ["Idle", "Idle_Loop"], 0.2)
	await Dialogos.decir(host, subs, "b_ro_1")
	await _carrera()
	await ui.fundir(1.0, 0.8)
	# 5. Los pastores llegan al establo
	for pa3 in pastores:
		(pa3 as Node3D).queue_free()
	pastores.clear()
	for k in 3:
		var pb: Node3D = _p("Aldeano", CUEVA + Vector3(-1.0 + float(k) * 1.4, 0, 3.4), 40 + k, ["Idle"], CUEVA + Vector3(1.6, 0, -2.2))
		pastores.append(pb)
	_camara_a(CUEVA + Vector3(0.5, 1.6, 7.0), CUEVA + Vector3(1.0, 0.9, -0.5), 0.1)
	await ui.fundir(0.0, 0.8)
	for k in 3:
		_cayado(CUEVA + Vector3(-1.9 + float(k) * 1.4, 0, 3.9))
	await _esperar(3.5)
	await Dialogos.cuento(host, ui, "b_narr_3", "Miriam", "Continuar")
	await ui.fundir(1.0, 1.0)


# ───────────────────────── Noche de los pastores: jugable ─────────────────────────

func _solido(tam: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = _caja(tam, pos, mat)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = tam
	cs.shape = bs
	sb.add_child(cs)
	mi.add_child(sb)
	return mi


func _muro_invisible(tam: Vector3, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = tam
	cs.shape = bs
	sb.add_child(cs)
	add_child(sb)
	sb.position = pos
	muros_campo.append(sb)


func _mando() -> Mando:
	return host.get("mando") as Mando


func _poner_jugador(pos: Vector3, yaw: float) -> void:
	jug = Jugador.new()
	jug.rol = rol_jugador
	add_child(jug)
	jug.global_position = pos
	jug.yaw = yaw
	var m: Mando = _mando()
	if m != null:
		m.jugador = jug
		m.activo = true
		m.queue_redraw()
	jug.control = true


func _quitar_jugador() -> void:
	var m: Mando = _mando()
	if m != null:
		m.activo = false
		m.ataque_visible = false
		m.soltar()
		m.jugador = null
		m.queue_redraw()
	if jug != null:
		jug.control = false
		jug.queue_free()
		jug = null
	cayado_mano = null
	camara.current = true


## Cayado en la mano de un pastor (el jugador o uno de sus compañeros).
func _cayado_en(padre: Node3D) -> Node3D:
	var madera := _mat(Color(0.35, 0.22, 0.1))
	var c := Node3D.new()
	padre.add_child(c)
	c.position = Vector3(0.42, 0.9, -0.1)
	var vara := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.025
	cm.bottom_radius = 0.025
	cm.height = 1.9
	vara.mesh = cm
	vara.material_override = madera
	vara.position = Vector3(0, 0.05, 0)
	c.add_child(vara)
	var gancho := MeshInstance3D.new()
	var cg := CylinderMesh.new()
	cg.top_radius = 0.022
	cg.bottom_radius = 0.022
	cg.height = 0.3
	gancho.mesh = cg
	gancho.material_override = madera
	gancho.position = Vector3(-0.1, 1.0, 0)
	gancho.rotation_degrees.z = 70.0
	c.add_child(gancho)
	return c


func _dar_cayado() -> void:
	cayado_mano = _cayado_en(jug.cuerpo)


func _ovejas_vivas() -> int:
	var n := 0
	for o in ovejas:
		if is_instance_valid(o) and (o as Node3D).visible:
			n += 1
	return n


func _hud() -> void:
	ui.set_objetivo("Defiende el rebaño · Ola %d/3 · Ovejas %d/8 · Vida %d/%d" % [ola_n, _ovejas_vivas(), vida_pj, Dificultad.vida()])


func _destello() -> void:
	if rojo == null:
		capa_rojo = CanvasLayer.new()
		capa_rojo.layer = 8
		add_child(capa_rojo)
		rojo = ColorRect.new()
		rojo.color = Color(0.8, 0.05, 0.03, 0.0)
		rojo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rojo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		capa_rojo.add_child(rojo)
	rojo.color.a = 0.45
	create_tween().tween_property(rojo, "color:a", 0.0, 0.5)


func _lobo(alfa: bool, retraso: float) -> void:
	var l := Lobo.new()
	add_child(l)
	l.iniciar(Animales.lobo(), 1.3 if alfa else 1.0)
	l.hp = 4 if alfa else 2
	l.vel = (5.9 if alfa else 5.4) * Dificultad.rapidez_lobos()
	l.ovejas = ovejas
	l.jugador = jug
	l.fuego = CAMPO
	var ang: float = randf_range(-2.0, 2.0)
	var dir := Vector3(cos(ang), 0.0, sin(ang))
	l.position = CAMPO + dir * randf_range(22.0, 27.0)
	l.salida = CAMPO + dir * 40.0
	l.espera = retraso
	l.oveja_perdida.connect(_al_perder_oveja)
	l.mordio_jugador.connect(_al_morder)
	lobos.append(l)


func _al_perder_oveja(o: Node3D) -> void:
	if not is_instance_valid(o):
		return
	perdidas += 1
	var tw := create_tween()
	tw.tween_property(o, "scale", Vector3.ONE * 0.01, 0.4)
	tw.tween_callback(_ocultar.bind(o))
	ui.aviso("¡El lobo se llevó una oveja!")
	_hud()


func _ocultar(o: Node3D) -> void:
	if is_instance_valid(o):
		o.visible = false


func _al_morder() -> void:
	if jug == null:
		return
	vida_pj -= 1
	_destello()
	_hud()


func _oveja_corre(o: Node3D, dst: Vector3) -> void:
	if o is Burro3D:
		(o as Burro3D).caminando = true
	await _ir(o, dst, 1.8, [])
	if is_instance_valid(o) and o is Burro3D:
		(o as Burro3D).caminando = false


func _asustar_ovejas() -> void:
	for o in ovejas:
		if is_instance_valid(o) and (o as Node3D).visible:
			var casa: Vector3 = (o as Node3D).get_meta("casa")
			_oveja_corre(o as Node3D, casa + Vector3(randf_range(-2.5, 2.5), 0.0, randf_range(-2.0, 1.5)))


func _atacar() -> void:
	t_golpe = 0.55
	t_anim = 0.45
	jug.escena = true
	Modelos.anim(jug.modelo, ["Sword_Attack", "Punch_Jab", "Interact", "Push"], 0.05)
	if cayado_mano != null:
		var tw := create_tween()
		tw.tween_property(cayado_mano, "rotation:x", -1.7, 0.12)
		tw.tween_property(cayado_mano, "rotation:x", 0.0, 0.3)
	var f: Vector3 = -jug.cuerpo.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	for l in lobos:
		if is_instance_valid(l):
			var v: Vector3 = (l as Node3D).global_position - jug.global_position
			v.y = 0.0
			if v.length() < 3.3 and (v.length() < 1.0 or f.dot(v.normalized()) > -0.3):
				(l as Lobo).golpe(jug.global_position)


## 0 = ola superada, 1 = se perdieron demasiadas ovejas, 2 = derribaron al pastor
func _pelea() -> int:
	var t_pan := 0.0
	while true:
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
		_ayudantes_paso(dt)
		t_pan -= dt
		if t_pan <= 0.0:
			t_pan = 3.0
			_asustar_ovejas()
		var vivos: Array = []
		for l in lobos:
			if is_instance_valid(l):
				vivos.append(l)
		lobos = vivos
		if perdidas >= Dificultad.ovejas_perdibles():
			return 1
		if vida_pj <= 0:
			return 2
		if lobos.is_empty():
			return 0
	return 0


func _plano_v(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## Los otros dos pastores ayudan: corren al lobo más cercano y lo golpean con el cayado.
func _ayudantes_paso(dt: float) -> void:
	for h in ayudantes:
		if not is_instance_valid(h):
			continue
		var n: Node3D = h as Node3D
		var cd: float = maxf(float(n.get_meta("cd", 0.0)) - dt, 0.0)
		var mejor: Lobo = null
		var dm := 1.0e9
		for l in lobos:
			if is_instance_valid(l) and (l as Lobo).estado != "espera" and (l as Lobo).estado != "huye":
				var dl: float = _plano_v((l as Node3D).global_position - n.global_position).length()
				if dl < dm:
					dm = dl
					mejor = l as Lobo
		var meta: Vector3 = n.get_meta("casa")
		if mejor != null:
			meta = mejor.global_position
		var v: Vector3 = _plano_v(meta - n.position)
		var dist: float = v.length()
		var alcance: float = 1.9 if mejor != null else 0.5
		if dist > alcance:
			n.position += v / dist * minf(5.0 * dt, dist - alcance)
			n.position.x = clampf(n.position.x, CAMPO.x - 12.0, CAMPO.x + 12.0)
			n.position.z = clampf(n.position.z, CAMPO.z - 13.0, CAMPO.z + 13.0)
			n.position.y = 0.0
			n.look_at(Vector3(meta.x, 0.0, meta.z), Vector3.UP)
			Modelos.anim(n, ["Jog_Fwd", "Jog_Fwd_Loop", "Walk", "Walk_Loop"], 0.15)
		elif mejor != null:
			n.look_at(Vector3(mejor.global_position.x, 0.0, mejor.global_position.z), Vector3.UP)
			if cd <= 0.0:
				cd = 1.5
				Modelos.anim(n, ["Sword_Attack", "Punch_Jab", "Interact"], 0.05)
				var cay: Node3D = n.get_meta("cayado", null) as Node3D
				if cay != null and is_instance_valid(cay):
					var twh := create_tween()
					twh.tween_property(cay, "rotation:x", -1.7, 0.12)
					twh.tween_property(cay, "rotation:x", 0.0, 0.3)
				for l2 in lobos:
					if is_instance_valid(l2) and _plano_v((l2 as Node3D).global_position - n.global_position).length() < 3.0:
						(l2 as Lobo).golpe(n.global_position)
		else:
			Modelos.anim(n, ["Idle", "Idle_Loop"], 0.2)
		n.set_meta("cd", cd)


func _intento_defensa() -> bool:
	perdidas = 0
	vida_pj = Dificultad.vida()
	for o in ovejas:
		var n: Node3D = o as Node3D
		n.visible = true
		n.scale = n.get_meta("esc")
		n.position = n.get_meta("casa")
	for h in ayudantes:
		if is_instance_valid(h):
			(h as Node3D).position = (h as Node3D).get_meta("casa")
			(h as Node3D).set_meta("cd", 0.0)
	jug.global_position = CAMPO + Vector3(0, 0.2, 3.5)
	jug.velocity = Vector3.ZERO
	jug.yaw = 0.0
	for k in OLAS.size():
		ola_n = k + 1
		_hud()
		ui.aviso("Ola %d de %d · ¡Lobos!" % [ola_n, OLAS.size()])
		await _esperar(2.5)
		var cfg: Dictionary = OLAS[k]
		for j in maxi(1, int(cfg["n"]) + Dificultad.lobos_extra()):
			_lobo(false, 0.5 + float(j) * 2.4)
		if bool(cfg["alfa"]):
			_lobo(true, 4.5)
		var res: int = await _pelea()
		if res != 0:
			for l in lobos:
				if is_instance_valid(l):
					(l as Node3D).queue_free()
			lobos.clear()
			return false
		if k < OLAS.size() - 1:
			ui.aviso("Los lobos huyeron... pero volverán")
			await _esperar(3.0)
	return true


func _defensa() -> void:
	for o in ovejas:
		var n: Node3D = o as Node3D
		n.set_meta("casa", n.position)
		n.set_meta("esc", n.scale)
	# El tercer pastor es el jugador
	if pastores.size() > 2:
		(pastores[2] as Node3D).visible = false
	for pa in pastores:
		Modelos.anim(pa, ["Idle", "Idle_Loop"], 0.2)
	# Los tres pastores defienden el rebaño: tú manejas a uno y los otros dos pelean solos
	for cs in cayados_suelo:
		if is_instance_valid(cs):
			(cs as Node3D).visible = false
	ayudantes.clear()
	for k in 2:
		if k < pastores.size():
			var hp_: Node3D = pastores[k] as Node3D
			hp_.set_meta("casa", hp_.position)
			hp_.set_meta("cd", 0.0)
			hp_.set_meta("cayado", _cayado_en(hp_))
			ayudantes.append(hp_)
	var tf := create_tween().set_loops()
	tf.tween_property(luz_fuego, "light_energy", 2.8, 0.18)
	tf.tween_property(luz_fuego, "light_energy", 1.7, 0.22)
	await Dialogos.decir(host, subs, "b_ro_lobo1")
	# Muros invisibles que mantienen al pastor junto al rebaño
	_muro_invisible(Vector3(1.0, 6.0, 30.0), CAMPO + Vector3(13.0, 3.0, 0))
	_muro_invisible(Vector3(1.0, 6.0, 30.0), CAMPO + Vector3(-13.0, 3.0, 0))
	_muro_invisible(Vector3(30.0, 6.0, 1.0), CAMPO + Vector3(0, 3.0, 15.0))
	_muro_invisible(Vector3(30.0, 6.0, 1.0), CAMPO + Vector3(0, 3.0, -15.0))
	_poner_jugador(CAMPO + Vector3(0, 0.2, 3.5), 0.0)
	_dar_cayado()
	_mando().ataque_visible = true
	ui.aviso("Los tres pastores defienden el rebaño · tú manejas a uno · GOLPE para espantar a los lobos")
	var gano := false
	while not gano:
		gano = await _intento_defensa()
		if not gano:
			var m: Mando = _mando()
			m.activo = false
			m.soltar()
			jug.control = false
			await ui.fundir(1.0, 0.6)
			await ui.preguntar("El rebaño se dispersó",
				"Los lobos pudieron más esta vez. En Beit Lejem, los pastores cuidaban su rebaño por turnos, de noche: una oveja perdida era trabajo de todo el año.\n\nVuelve a defenderlo.",
				["Intentar otra vez"], false)
			await ui.fundir(0.0, 0.6)
			m.activo = true
			m.queue_redraw()
			jug.control = true
	tf.kill()
	luz_fuego.light_energy = 2.0
	_quitar_jugador()
	ui.set_objetivo("")
	for mu in muros_campo:
		if is_instance_valid(mu):
			(mu as Node).queue_free()
	muros_campo.clear()
	if pastores.size() > 2:
		(pastores[2] as Node3D).visible = true
	for h2 in ayudantes:
		if is_instance_valid(h2):
			var nh: Node3D = h2 as Node3D
			var cay2: Node3D = nh.get_meta("cayado", null) as Node3D
			if cay2 != null and is_instance_valid(cay2):
				cay2.queue_free()
			nh.position = nh.get_meta("casa")
			nh.look_at(Vector3(CAMPO.x, 0.0, CAMPO.z), Vector3.UP)
			Modelos.anim(nh, ["Idle", "Idle_Loop"], 0.2)
	ayudantes.clear()
	for cs2 in cayados_suelo:
		if is_instance_valid(cs2):
			(cs2 as Node3D).visible = true
	for o in ovejas:
		var n2: Node3D = o as Node3D
		n2.visible = true
		n2.scale = n2.get_meta("esc")
		n2.position = n2.get_meta("casa")
	_camara_a(CAMPO + Vector3(0, 1.8, 7.5), CAMPO + Vector3(0, 1.4, -2.0), 0.1)
	await _esperar(1.0)
	await Dialogos.decir(host, subs, "b_ro_lobo2")


# ───────────────────── La carrera de los pastores hacia Beit Lejem ─────────────────────

func _olivo(pos: Vector3) -> void:
	_cilindro(0.22, 2.2, pos + Vector3(0, 1.1, 0), _mat(Color(0.28, 0.2, 0.12)))
	var copa := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.5
	sm.height = 2.4
	copa.mesh = sm
	copa.material_override = _mat(Color(0.17, 0.26, 0.15))
	copa.position = pos + Vector3(0, 3.0, 0)
	add_child(copa)


func _antorcha(pos: Vector3) -> void:
	_cilindro(0.05, 1.8, pos + Vector3(0, 0.9, 0), _mat(Color(0.3, 0.2, 0.1)))
	_caja(Vector3(0.22, 0.22, 0.22), pos + Vector3(0, 1.9, 0), _mat(Color(1.0, 0.55, 0.15), 3.0))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.65, 0.3)
	l.light_energy = 1.8
	l.omni_range = 10.0
	l.position = pos + Vector3(0, 2.1, 0)
	add_child(l)


func _armar_carrera() -> void:
	var piedra: Material = Sombreadores.piedra(Color(0.58, 0.52, 0.42))
	_solido(Vector3(1.0, 1.4, 16.0), Vector3(93.0, 0.7, 0.0), piedra)       # muro bajo
	_solido(Vector3(2.6, 1.4, 16.0), Vector3(79.0, 0.7, 0.0), piedra)       # primera terraza
	_solido(Vector3(2.6, 2.8, 16.0), Vector3(76.4, 1.4, 0.0), piedra)       # segunda terraza
	_solido(Vector3(1.0, 1.4, 40.0), Vector3(70.5, 0.7, 0.0), piedra)       # muro del pueblo
	for k in 12:
		var lado: float = -1.0 if k % 2 == 0 else 1.0
		_olivo(Vector3(68.0 + float(k) * 2.6, 0.0, lado * (11.0 + float(k % 3) * 3.0)))
	_antorcha(Vector3(93.0, 0.0, 3.0))
	_antorcha(Vector3(89.2, 0.0, 3.0))
	_antorcha(Vector3(81.8, 0.0, 3.0))
	_antorcha(Vector3(77.0, 2.8, 3.0))
	_antorcha(Vector3(72.0, 0.0, 3.0))
	_antorcha(Vector3(67.5, 0.0, 3.0))


func _mover_arco(n: Node3D, destino: Vector3, secs: float, arco: float) -> void:
	if not is_instance_valid(n):
		return
	var ini: Vector3 = n.position
	var mira := Vector3(destino.x, ini.y, destino.z)
	if ini.distance_to(mira) > 0.3:
		n.look_at(mira, Vector3.UP)
	var tw := create_tween()
	tw.tween_method(_arco_paso.bind(n, ini, destino, arco), 0.0, 1.0, secs)
	await tw.finished


func _arco_paso(k: float, n: Node3D, ini: Vector3, destino: Vector3, arco: float) -> void:
	if is_instance_valid(n):
		n.position = ini.lerp(destino, k) + Vector3(0.0, sin(k * PI) * arco, 0.0)


## Los pastores corren por delante; se detienen a esperar si el jugador se queda atrás.
func _correr_pastores() -> void:
	var corredores: Array = []
	for k in 2:
		if k < pastores.size():
			corredores.append(pastores[k])
			Modelos.anim(pastores[k], ["Sprint", "Sprint_Loop", "Jog_Fwd", "Jog_Fwd_Loop"], 0.15)
	var dz: Array = [-0.7, 0.9]
	var actual: Vector3 = CAMPO
	for punto in RUTA:
		var p: Vector3 = (punto as Array)[0]
		var arco: float = float((punto as Array)[1])
		var espera_t := 0.0
		while not fin_carrera and is_instance_valid(jug) and jug.global_position.distance_to(actual) > 11.0:
			for c in corredores:
				if is_instance_valid(c):
					Modelos.anim(c, ["Idle", "Idle_Loop"], 0.2)
			await get_tree().process_frame
			espera_t += get_process_delta_time()
		if fin_carrera or not is_instance_valid(jug):
			return
		var secs: float = maxf(actual.distance_to(p) / 7.0, 0.3)
		var movs: Array = []
		for k2 in corredores.size():
			var c2: Node3D = corredores[k2] as Node3D
			Modelos.anim(c2, ["Sprint", "Sprint_Loop", "Jog_Fwd", "Jog_Fwd_Loop"], 0.15)
			var destino: Vector3 = p + Vector3(0, 0, float(dz[k2]))
			if arco > 0.0:
				Modelos.anim(c2, ["Jump", "Jump_Loop", "Sprint"], 0.05)
			_mover_arco(c2, destino, secs, arco)
		await _esperar(secs)
		actual = p
	for c3 in corredores:
		if is_instance_valid(c3):
			Modelos.anim(c3, ["Idle", "Idle_Loop"], 0.2)


func _carrera() -> void:
	await ui.fundir(1.0, 0.5)
	fin_carrera = false
	_armar_carrera()
	if pastores.size() > 2:
		(pastores[2] as Node3D).visible = false
	for k in 2:
		if k < pastores.size():
			var pa: Node3D = pastores[k] as Node3D
			pa.position = CAMPO + Vector3(-1.0 - float(k), 0.0, 1.6)
			pa.look_at(Vector3(CAMPO.x - 20.0, pa.position.y, pa.position.z), Vector3.UP)
	_poner_jugador(CAMPO + Vector3(2.0, 0.2, 3.0), PI * 0.5)
	ui.set_objetivo("Sigue a los pastores a Beit Lejem")
	await ui.fundir(0.0, 0.6)
	await Dialogos.decir(host, subs, "b_ro_corre")
	ui.aviso("Mantén CORRER y salta el barranco")
	_correr_pastores()
	while true:
		await get_tree().process_frame
		if jug != null and jug.global_position.distance_to(FIN_CARRERA) < 3.5:
			break
	fin_carrera = true
	_quitar_jugador()
	ui.set_objetivo("")


# ───────────────────────── La cueva y el nacimiento ─────────────────────────

## Tierra roja en el suelo, paja suelta, pacas y piedras.
func _ambientar_cueva(piedra: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	_caja(Vector3(15.0, 0.04, 11.0), CUEVA + Vector3(0, 0.02, 0.6), _mat(Color(0.55, 0.19, 0.09)))
	for k in 26:
		var r: float = rng.randf_range(0.2, 0.55)
		var mancha: MeshInstance3D = _cilindro(r, 0.012, CUEVA + Vector3(rng.randf_range(-7.0, 7.0), 0.046, rng.randf_range(2.0, 5.8)), _mat(Color(rng.randf_range(0.42, 0.66), rng.randf_range(0.13, 0.25), 0.07)))
		mancha.scale.z = rng.randf_range(0.5, 1.2)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var brizna := BoxMesh.new()
	brizna.size = Vector3(0.012, 0.008, 0.26)
	brizna.material = _mat(Color(0.88, 0.73, 0.32))
	mm.mesh = brizna
	mm.instance_count = 1800
	for k in 1800:
		var bs := Basis.from_euler(Vector3(rng.randf_range(-0.25, 0.25), rng.randf() * TAU, 0.0))
		mm.set_instance_transform(k, Transform3D(bs, CUEVA + Vector3(rng.randf_range(-3.9, 3.9), rng.randf_range(0.065, 0.13), rng.randf_range(-2.85, 1.45))))
	var paja := MultiMeshInstance3D.new()
	paja.multimesh = mm
	add_child(paja)
	for d in [[-3.6, 0.22, -2.5, 0.0], [-3.6, 0.66, -2.5, 8.0], [-2.6, 0.22, -2.75, -6.0], [3.7, 0.22, -2.6, 12.0]]:
		_paca(CUEVA + Vector3(d[0], d[1] - 0.22, d[2]), d[3])
	for k in 34:
		var roca := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = rng.randf_range(0.12, 0.42)
		sm.height = sm.radius * 2.0
		sm.radial_segments = 7
		sm.rings = 4
		roca.mesh = sm
		roca.material_override = piedra
		var x: float = rng.randf_range(-7.0, 7.0)
		var z: float = rng.randf_range(2.6, 5.8)
		if k < 16:
			x = (-3.9 if k % 2 == 0 else 3.9) + rng.randf_range(-0.25, 0.25)
			z = rng.randf_range(-2.7, 1.3)
		elif absf(x) < 2.8:
			x += 3.6 * (1.0 if x >= 0.0 else -1.0)
		roca.position = CUEVA + Vector3(x, sm.radius * 0.35, z)
		roca.scale = Vector3(1.0, rng.randf_range(0.5, 0.8), rng.randf_range(0.7, 1.2))
		roca.rotation.y = rng.randf() * TAU
		add_child(roca)


func _hueso_pos(skel: Skeleton3D, nombre: String) -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(skel.find_bone(nombre)).origin


## Brazos de la partera. f = 0: manos abajo y al frente, para recibir. f = 1: el niño acunado contra el pecho.
func _brazos(skel: Skeleton3D, f: float) -> void:
	var sx: float = signf(skel.get_bone_global_rest(skel.find_bone("upperarm_l")).origin.x)
	for lado in ["l", "r"]:
		var lr: float = sx if lado == "l" else -sx
		var alto: Vector3 = Vector3(0.05 * lr, -0.55, 0.83).lerp(Vector3(0.14 * lr, -0.9, 0.3), f)
		var ante: Vector3 = Vector3(-0.22 * lr, -0.3, 0.93).lerp(Vector3(-0.72 * lr, 0.12, 0.68), f)
		Modelos._apuntar(skel, "upperarm_" + lado, "lowerarm_" + lado, alto)
		Modelos._apuntar(skel, "lowerarm_" + lado, "hand_" + lado, ante)


## Dónde descansa el niño: sobre las dos manos y los antebrazos.
func _cuna(skel: Skeleton3D) -> Vector3:
	var manos: Vector3 = (_hueso_pos(skel, "hand_l") + _hueso_pos(skel, "hand_r")) * 0.5
	var codos: Vector3 = (_hueso_pos(skel, "lowerarm_l") + _hueso_pos(skel, "lowerarm_r")) * 0.5
	return manos.lerp(codos, 0.3) + Vector3(0, 0.075, 0)


func _mover_brazos(f: float, skel: Skeleton3D, con_nino: bool) -> void:
	_brazos(skel, f)
	if con_nino:
		bebe.global_position = _cuna(skel)


func _nacimiento() -> void:
	var centro: Vector3 = CUEVA + Vector3(0.2, 0, -1.2)
	var frente: Vector3 = -mir.global_transform.basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var costado: Vector3 = frente.cross(Vector3.UP).normalized()
	await ui.fundir(1.0, 0.4)
	var rodillas: Vector3 = await _acostar(centro, frente, costado)
	# Manta café sobre muslos y rodillas
	var manta := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.5
	bm.height = 1.0
	manta.mesh = bm
	manta.material_override = _mat(Color(0.5, 0.22, 0.08))
	add_child(manta)
	manta.global_position = (rodillas + centro + Vector3(0, 0.42, 0)) * 0.5 + Vector3(0, 0.06, 0)
	manta.look_at(manta.global_position + frente, Vector3.UP)
	manta.scale = Vector3(0.88, 0.46, 0.8)
	var panos: Node3D = _objeto("panos", centro + frente * 1.05 + costado * 0.55 + Vector3(0, 0.07, 0))
	# La partera se agacha frente a ella
	partera.position = centro + frente * 1.22
	partera.look_at(centro, Vector3.UP)
	Modelos.anim(partera, ["Crouch_Idle_Loop", "Idle_Loop"], 0.0)
	var objetivo: Vector3 = centro + frente * 0.45 + Vector3(0, 0.55, 0)
	_camara_a(objetivo + costado * 2.05 + frente * 0.25 + Vector3(0, 0.5, 0), objetivo, 0.1)
	await ui.fundir(0.0, 0.4)
	ui.aviso("La partera asiste a Miriam en el parto")
	await _esperar(1.4)
	var skel := partera.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return
	var ap := partera.get_meta("anim") as AnimationPlayer
	if ap != null:
		ap.pause()
	_brazos(skel, 0.0)
	await _esperar(1.6)
	# Sale primero la cabeza, sostenida hacia las manos, y luego el cuerpo
	bebe_cuerpo.material_override = _mat(Color(0.8, 0.55, 0.45))
	bebe.global_basis = Basis.looking_at(frente, Vector3.UP)
	var destino: Vector3 = _cuna(skel)
	bebe.global_position = destino - frente * 0.55
	bebe.visible = true
	ui.aviso("Sale la cabeza… la partera la sostiene")
	var t1 := create_tween()
	t1.tween_property(bebe, "global_position", destino - frente * 0.3, 2.8).set_trans(Tween.TRANS_SINE)
	t1.tween_interval(0.8)
	await t1.finished
	ui.aviso("La partera recibe al niño en sus manos")
	create_tween().tween_property(luz_gloria, "light_energy", 2.4, 3.0).from(9.0)
	create_tween().tween_property(luz_estrella, "light_energy", 6.0, 3.0)
	var t2 := create_tween()
	t2.tween_property(bebe, "global_position", destino, 1.8).set_trans(Tween.TRANS_SINE)
	await t2.finished
	# Lo levanta: el niño va sobre sus brazos
	bebe.global_basis = Basis.looking_at(costado, Vector3.UP)
	var t3 := create_tween()
	t3.tween_method(_mover_brazos.bind(skel, true), 0.0, 1.0, 2.0).set_trans(Tween.TRANS_SINE)
	await t3.finished
	await _esperar(1.0)
	# Le corta el cordón
	ui.aviso("Le corta el cordón del ombligo")
	var cordon := MeshInstance3D.new()
	var cmm := CylinderMesh.new()
	cmm.top_radius = 0.012
	cmm.bottom_radius = 0.012
	cmm.height = 0.18
	cordon.mesh = cmm
	cordon.material_override = _mat(Color(0.85, 0.7, 0.7))
	bebe.add_child(cordon)
	cordon.position = Vector3(0, 0.14, 0.0)
	await _esperar(1.6)
	cmm.height = 0.05
	cordon.position = Vector3(0, 0.08, 0.0)
	await _esperar(1.0)
	# Lo limpia: el paño está en su mano y la mano va sobre el niño
	ui.aviso("Lo limpia con un paño tibio")
	var sujeta := BoneAttachment3D.new()
	sujeta.bone_name = "hand_r"
	skel.add_child(sujeta)
	var lienzo := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.17, 0.035, 0.14)
	lienzo.mesh = lm
	lienzo.material_override = _mat(Color(0.95, 0.94, 0.9))
	sujeta.add_child(lienzo)
	await get_tree().process_frame
	lienzo.global_transform = Transform3D(Basis.IDENTITY, _hueso_pos(skel, "hand_r").lerp(_hueso_pos(skel, "middle_02_r"), 0.8))
	var largo_nino: Vector3 = -bebe.global_basis.z
	var sobre: Vector3 = bebe.global_position + Vector3(0, 0.1, 0)
	var t4 := create_tween()
	t4.tween_method(_limpiar.bind(skel, sobre, largo_nino), 0.0, 1.0, 6.0)
	await t4.finished
	sujeta.queue_free()
	cordon.queue_free()
	_brazos(skel, 1.0)
	ui.aviso("Lo envuelve en pañales")
	if bebe_envuelto != null:
		bebe_cuerpo.visible = false
		bebe_cabeza.visible = false
		bebe_envuelto.visible = true
	else:
		bebe_cuerpo.material_override = _mat(Color(0.93, 0.9, 0.82))
	await _esperar(2.2)
	# Lo lleva al pesebre, siempre en brazos, y lo acuesta
	await ui.fundir(1.0, 0.5)
	var pesebre: Vector3 = CUEVA + Vector3(1.6, 0.5, -2.2)
	if ap != null:
		ap.play()
	partera.position = CUEVA + Vector3(1.6, 0, -1.5)
	partera.look_at(CUEVA + Vector3(1.6, 0, -2.2), Vector3.UP)
	Modelos.anim(partera, ["Idle_Loop", "Idle"], 0.0)
	await _esperar(0.3)
	if ap != null:
		ap.pause()
	_brazos(skel, 1.0)
	bebe.global_basis = Basis.IDENTITY
	bebe.global_basis = Basis(Vector3.UP, PI / 2.0)
	bebe.global_position = _cuna(skel)
	_camara_a(CUEVA + Vector3(3.6, 1.6, 0.6), CUEVA + Vector3(1.6, 0.9, -1.8), 0.1)
	await ui.fundir(0.0, 0.5)
	ui.aviso("Y lo acuesta en un pesebre")
	await _esperar(1.6)
	var t5 := create_tween().set_parallel(true)
	t5.tween_method(_mover_brazos.bind(skel, false), 1.0, 0.0, 1.8).set_trans(Tween.TRANS_SINE)
	t5.tween_property(bebe, "global_position", pesebre, 1.8).set_trans(Tween.TRANS_SINE)
	t5.tween_property(bebe, "rotation", Vector3(0, PI / 2.0, 0), 1.8)
	await t5.finished
	await _esperar(0.8)
	if ap != null:
		ap.play()
	Modelos.anim(partera, ["Idle_Loop", "Idle"], 0.3)


## La mano derecha (con el paño) va y viene sobre el niño: se doblan hombro y codo hasta que la mano llega.
func _limpiar(f: float, skel: Skeleton3D, sobre: Vector3, largo: Vector3) -> void:
	var punto: Vector3 = sobre + largo * (-0.04 + 0.14 * sin(f * TAU * 3.0))
	var meta: Vector3 = skel.global_transform.affine_inverse() * punto
	for vuelta in 6:
		for hueso in ["lowerarm_r", "upperarm_r"]:
			var o: Vector3 = skel.get_bone_global_pose(skel.find_bone(hueso)).origin
			var ahora: Vector3 = skel.get_bone_global_pose(skel.find_bone("hand_r")).origin - o
			var quiero: Vector3 = meta - o
			if ahora.length() < 0.001 or quiero.length() < 0.001:
				continue
			Modelos._girar_global(skel, hueso, Basis(Quaternion(ahora.normalized(), quiero.normalized())))


## Bulto de paja amarrado (assets/paca.glb, modelado en Blender con tools/camello3d/paca.py).
func _paca(pos: Vector3, yaw_grados: float) -> Node3D:
	var n: Node3D = Modelos.cargar("res://assets/paca.glb")
	if n == null:
		return null
	add_child(n)
	n.position = pos
	n.rotation_degrees.y = yaw_grados
	return n


## Pone un bulto de paja debajo de alguien sentado. La altura se mide desde su cadera, así no queda en el aire.
func _paca_bajo(quien: Node3D) -> void:
	await _esperar(0.45)
	if not is_instance_valid(quien):
		return
	var skel := quien.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null or skel.find_bone("pelvis") < 0:
		return
	var cadera: Vector3 = _hueso_pos(skel, "pelvis")
	var piso: float = quien.global_position.y
	var alto: float = maxf(cadera.y - piso - 0.1, 0.15)
	var frente: Vector3 = -quien.global_transform.basis.z
	var n: Node3D = _paca(Vector3(cadera.x, piso, cadera.z) - frente * 0.06, rad_to_deg(quien.global_rotation.y))
	if n != null:
		n.scale = Vector3(0.9, alto / 0.46, 0.95)


## Objetos de la cueva modelados en Blender (tools/camello3d/pesebre.py): pesebre, mantas y panos.
func _objeto(nombre: String, pos: Vector3) -> Node3D:
	var n: Node3D = Modelos.cargar("res://assets/%s.glb" % nombre)
	if n == null:
		return null
	add_child(n)
	n.position = pos
	return n


## Miriam recostada sobre un montón de paja, con la espalda en alto y las rodillas dobladas. Devuelve el punto entre las rodillas.
func _acostar(centro: Vector3, frente: Vector3, costado: Vector3) -> Vector3:
	var paja: Material = _mat(Color(0.86, 0.68, 0.27))
	for d in [[-0.55, 0.16, 1.15, 0.62, 1.25], [0.05, 0.08, 1.2, 0.5, 1.3], [-0.95, 0.28, 1.0, 0.95, 0.9]]:
		var m := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 11
		sm.rings = 6
		m.mesh = sm
		m.material_override = paja
		add_child(m)
		m.global_position = centro + frente * float(d[0]) + Vector3(0, float(d[1]), 0)
		m.look_at(m.global_position + frente, Vector3.UP)
		m.scale = Vector3(float(d[2]), float(d[3]), float(d[4]))
	var skel := mir.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return centro + frente * 0.45 + Vector3(0, 0.75, 0)
	Modelos.anim(mir, ["Idle_Loop", "Idle"], 0.0)
	await _esperar(0.3)
	var ap := mir.get_meta("anim") as AnimationPlayer
	if ap != null:
		ap.pause()
	mir.rotate_object_local(Vector3.RIGHT, 1.0)
	mir.global_position += centro + Vector3(0, 0.45, 0) - _hueso_pos(skel, "pelvis")
	var a_skel: Basis = skel.global_transform.basis.orthonormalized().inverse()
	var sx: float = signf(skel.get_bone_global_rest(skel.find_bone("thigh_l")).origin.x)
	for lado in ["l", "r"]:
		var s: float = sx if lado == "l" else -sx
		var fuera: Vector3 = skel.global_transform.basis.orthonormalized() * Vector3(s, 0, 0)
		fuera.y = 0.0
		fuera = fuera.normalized()
		Modelos._apuntar(skel, "thigh_" + lado, "calf_" + lado, a_skel * (frente * 0.62 + Vector3.UP * 0.72 + fuera * 0.36))
		Modelos._apuntar(skel, "calf_" + lado, "foot_" + lado, a_skel * (frente * 0.42 - Vector3.UP * 0.9 + fuera * 0.08))
		Modelos._apuntar(skel, "upperarm_" + lado, "lowerarm_" + lado, a_skel * (frente * 0.15 - Vector3.UP * 0.85 + fuera * 0.5))
		Modelos._apuntar(skel, "lowerarm_" + lado, "hand_" + lado, a_skel * (frente * 0.7 - Vector3.UP * 0.6 + fuera * 0.3))
	_pujar(skel)
	return (_hueso_pos(skel, "calf_l") + _hueso_pos(skel, "calf_r")) * 0.5


## Se incorpora un poco al pujar, tres veces, y luego descansa.
func _pujar(skel: Skeleton3D) -> void:
	var i: int = skel.find_bone("spine_02")
	if i < 0:
		return
	var base: Quaternion = skel.get_bone_pose_rotation(i)
	var tw := create_tween()
	tw.tween_interval(1.5)
	for k in 3:
		tw.tween_method(func(f: float) -> void: skel.set_bone_pose_rotation(i, base * Quaternion(Vector3.RIGHT, f)), 0.0, 0.32, 0.9).set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(f: float) -> void: skel.set_bone_pose_rotation(i, base * Quaternion(Vector3.RIGHT, f)), 0.32, 0.0, 0.8).set_trans(Tween.TRANS_SINE)

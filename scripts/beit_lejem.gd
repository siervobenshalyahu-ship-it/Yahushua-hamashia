class_name BeitLejem
extends CasaYosef
## Capítulo 2: Beit Lejem. El empadronamiento, la habitación de huéspedes llena, el nacimiento
## en el lugar de los animales y el aviso del mensajero de Elohim a los pastores (Lucas 2).

const CAMINO := Vector3(0, 0, 0)
const POSADA := Vector3(30, 0, 0)
const CUEVA := Vector3(60, 0, 0)
const CAMPO := Vector3(100, 0, 0)

var yos: Node3D
var mir: Node3D
var burro: Node3D
var bebe: Node3D
var pastores: Array = []
var mensajero: Node3D
var luz_gloria: OmniLight3D
var estrella: MeshInstance3D
var luz_estrella: SpotLight3D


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


## Cayado de pastor clavado junto a un pastor.
func _cayado(pos: Vector3) -> void:
	var madera := _mat(Color(0.35, 0.22, 0.1))
	var vara: MeshInstance3D = _cilindro(0.025, 1.7, pos + Vector3(0, 0.85, 0), madera)
	vara.rotation_degrees.z = 4.0
	var gancho: MeshInstance3D = _cilindro(0.022, 0.3, pos + Vector3(-0.1, 1.72, 0), madera)
	gancho.rotation_degrees.z = 70.0


func armar() -> void:
	var piedra: Material = Sombreadores.piedra(Color(0.62, 0.56, 0.45))
	var madera: Material = _mat(Color(0.32, 0.2, 0.1))
	_caja(Vector3(400, 1.0, 120), Vector3(60, -0.5, 0), Sombreadores.tierra())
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
	# Pesebre (evús) con paja
	_caja(Vector3(1.3, 0.5, 0.6), CUEVA + Vector3(1.6, 0.25, -2.2), madera)
	_caja(Vector3(1.1, 0.08, 0.45), CUEVA + Vector3(1.6, 0.52, -2.2), _mat(Color(0.85, 0.72, 0.3)))
	# El niño envuelto en pañales (vive escondido hasta que nace)
	bebe = Node3D.new()
	add_child(bebe)
	bebe.position = CUEVA + Vector3(1.6, 0.6, -2.2)
	var cuerpo: MeshInstance3D = _caja(Vector3(0.18, 0.12, 0.5), Vector3.ZERO, _mat(Color(0.93, 0.9, 0.82)))
	cuerpo.reparent(bebe, false)
	var cab := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.18
	cab.mesh = sm
	cab.material_override = _mat(Color(0.72, 0.52, 0.36))
	bebe.add_child(cab)
	cab.position = Vector3(0, 0.03, -0.27)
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
	# 1. En el camino, al caer la noche
	yos = _p("Yosef", CAMINO + Vector3(-8, 0, 0), 1, ["Walk", "Walk_Loop"], CAMINO + Vector3(16, 0, 0))
	mir = _p("Miriam", CAMINO + Vector3(-9.5, 0, 0.8), 5, ["Walk", "Walk_Loop"], CAMINO + Vector3(16, 0, 0))
	var b3: Burro3D = Burro3D.crear(2)
	burro = _poner(b3 if b3 != null else Animales.burro(true), CAMINO + Vector3(-10.5, 0, -0.6), -90.0)
	if b3 != null:
		b3.caminando = true
	_camara_a(CAMINO + Vector3(2, 1.7, 6.5), CAMINO + Vector3(-2, 1.2, 0), 0.1)
	_ir(mir, CAMINO + Vector3(5, 0, 0.8), 6.0, ["Walk", "Walk_Loop"])
	_ir(burro, CAMINO + Vector3(3.5, 0, -0.6), 6.0, [])
	_ir(yos, CAMINO + Vector3(6.5, 0, 0), 6.0, ["Walk", "Walk_Loop"])
	await _esperar(2.4)
	await Dialogos.decir(host, subs, "b_yosef_1")
	await Dialogos.decir(host, subs, "b_miriam_1")
	await _esperar(1.6)
	await ui.fundir(1.0, 0.6)
	# 2. La posada
	yos.position = POSADA + Vector3(0, 0, 4)
	mir.position = POSADA + Vector3(-1.4, 0, 4.4)
	burro.position = POSADA + Vector3(-2.6, 0, 4.0)
	yos.look_at(POSADA + Vector3(3, 0, -1.4), Vector3.UP)
	mir.look_at(POSADA + Vector3(3, 0, -1.4), Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
	Modelos.anim(mir, ["Idle", "Idle_Loop"], 0.0)
	var posadero: Node3D = _p("Aldeano", POSADA + Vector3(3, 0, -0.2), 21, ["Idle_Talking", "Idle_Talking_Loop"], POSADA + Vector3(0, 0, 4))
	_camara_a(POSADA + Vector3(-2.5, 1.6, 8.0), POSADA + Vector3(1.0, 1.3, 1.5), 0.1)
	await ui.fundir(0.0, 0.6)
	ui.aviso("Aliyta · La habitación de huéspedes")
	await Dialogos.decir(host, subs, "b_yosef_2")
	await Dialogos.decir(host, subs, "b_posadero_1")
	await Dialogos.decir(host, subs, "b_posadero_2")
	posadero.queue_free()
	await ui.fundir(1.0, 0.7)
	# 3. El establo y el nacimiento
	yos.position = CUEVA + Vector3(3.0, 0, 0.4)
	mir.position = CUEVA + Vector3(0.2, 0, -1.2)
	burro.queue_free()
	var b4: Burro3D = Burro3D.crear(1)
	burro = _poner(b4 if b4 != null else Animales.burro(false), CUEVA + Vector3(-2.6, 0, -1.8), -70.0)
	_poner(Animales.buey(), CUEVA + Vector3(3.2, 0, -2.0), 75.0)
	_poner(Animales.oveja(false), CUEVA + Vector3(-1.2, 0, -2.4), 20.0)
	_poner(Animales.oveja(true), CUEVA + Vector3(-0.5, 0, -1.8), 200.0)
	yos.look_at(CUEVA + Vector3(0.2, 0, -1.2), Vector3.UP)
	mir.look_at(CUEVA + Vector3(2.0, 0, 0.5), Vector3.UP)
	Modelos.anim(mir, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], 0.0)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
	_camara_a(CUEVA + Vector3(0.5, 1.7, 5.0), CUEVA + Vector3(1.0, 0.9, -1.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Dira d'be'ira · Donde duermen los animales")
	await _esperar(3.0)
	await ui.fundir(1.0, 1.2)
	bebe.visible = true
	Modelos.anim(mir, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], 0.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(luz_gloria, "light_energy", 2.4, 3.0)
	tw.tween_property(luz_estrella, "light_energy", 6.0, 3.0)
	_camara_a(CUEVA + Vector3(0.6, 1.5, 3.4), CUEVA + Vector3(1.6, 0.6, -2.2), 0.1)
	await ui.fundir(0.0, 1.2)
	await Dialogos.cuento(host, ui, "b_narr_2", "Beit Lejem")
	await Dialogos.decir(host, subs, "b_yosef_3")
	await _esperar(1.0)
	await ui.fundir(1.0, 0.8)
	# 4. El campo: el mensajero de Elohim y los pastores
	for k in 3:
		var pa: Node3D = _p("Aldeano", CAMPO + Vector3(-1.8 + float(k) * 1.8, 0, 1.6), 30 + k, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], CAMPO)
		pastores.append(pa)
	for k in 8:
		_poner(Animales.carnero() if k == 5 else Animales.oveja(k % 3 == 2), CAMPO + Vector3(-7.0 + float(k) * 1.9, 0, -5.5 + float(k % 2) * 1.6), 40.0 * float(k))
	for k in 3:
		_cayado(CAMPO + Vector3(-2.4 + float(k) * 1.8, 0, 2.4))
	_camara_a(CAMPO + Vector3(0, 1.8, 7.5), CAMPO + Vector3(0, 1.4, -2.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Ro'ei tzon · Pastores que velan su rebaño de noche")
	await _esperar(2.8)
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

class_name Presentacion
extends Travesia
## Capítulo 3: Yahushua es circuncidado al octavo día y recibe su nombre (Lucas 2:21; el Evangelio árabe
## de la infancia añade a la anciana con el frasco de nardo). A los cuarenta días lo presentan en el Templo:
## el rescate del primogénito, Shimon y Janá bat Penuel (Lucas 2:22-39).
## Los magos, Herodes y la huida a Egipto vienen en el capítulo siguiente.

const CASA := Vector3(0, 0, 0)
const PATIO := Vector3(80, 0, 0)

## Caminos de Beit Lejem a Yerushalayim (Lucas 2:22): cada uno con su largo y sus peligros.
const RUTAS_TEMPLO := [
	{"nombre": "Camino real de los peregrinos", "desc": "el más largo y con pocas rocas; perros sueltos en las aldeas y un ladrón al final.",
		"largo": 240.0, "suelo": Color(0.62, 0.55, 0.4), "arboles": "olivos", "rocas": 5,
		"mapa": [Vector2(0.62, 0.24), Vector2(0.66, 0.2), Vector2(0.66, 0.16), Vector2(0.64, 0.14)],
		"eventos": [{"x": 70.0, "tipo": "perros", "n": 2}, {"x": 170.0, "tipo": "ladrones", "n": 1}]},
	{"nombre": "Valle de Refaim", "desc": "el más corto, pero hay muchas rocas y dos bandas de ladrones.",
		"largo": 150.0, "suelo": Color(0.55, 0.5, 0.36), "arboles": "rocas", "rocas": 14,
		"mapa": [Vector2(0.62, 0.24), Vector2(0.6, 0.19), Vector2(0.62, 0.15), Vector2(0.64, 0.14)],
		"eventos": [{"x": 45.0, "tipo": "ladrones", "n": 2}, {"x": 105.0, "tipo": "ladrones", "n": 3}]},
	{"nombre": "Senda de los pastores por el monte", "desc": "largo medio, con rocas y subidas; lobos del monte y perros de otro rebaño.",
		"largo": 195.0, "suelo": Color(0.48, 0.52, 0.34), "arboles": "olivos", "rocas": 10,
		"mapa": [Vector2(0.62, 0.24), Vector2(0.57, 0.2), Vector2(0.58, 0.14), Vector2(0.64, 0.14)],
		"eventos": [{"x": 55.0, "tipo": "lobos", "n": 2}, {"x": 110.0, "tipo": "perros", "n": 3}, {"x": 160.0, "tipo": "lobos", "n": 3}]},
]

var kohen: Node3D
var shimon: Node3D
var jana: Node3D
var fuego_altar: OmniLight3D


func armar() -> void:
	var piedra: Material = Sombreadores.piedra(Color(0.78, 0.7, 0.55))
	var clara: Material = Sombreadores.piedra(Color(0.9, 0.85, 0.72))
	var madera: Material = _mat(Color(0.32, 0.2, 0.1))
	# Suelo de tierra en el cuarto de Beit Lejem y de losas claras en el patio del Templo
	_caja(Vector3(40.0, 0.2, 40.0), CASA + Vector3(0, -0.1, 0), Sombreadores.tierra())
	_caja(Vector3(70.0, 0.2, 50.0), PATIO + Vector3(0, -0.1, 0), clara)
	# Cuarto de la casa de Beit Lejem, con techo de vigas y barro
	_caja(Vector3(8.0, 3.2, 0.4), CASA + Vector3(0, 1.6, -3.5), piedra)
	_caja(Vector3(0.4, 3.2, 7.0), CASA + Vector3(-4.0, 1.6, 0), piedra)
	_caja(Vector3(0.4, 3.2, 7.0), CASA + Vector3(4.0, 1.6, 0), piedra)
	_caja(Vector3(2.6, 0.5, 1.2), CASA + Vector3(1.0, 0.25, -2.6), madera)
	_caja(Vector3(9.0, 0.45, 7.8), CASA + Vector3(0, 3.45, -0.1), piedra)
	for k in 6:
		_caja(Vector3(0.3, 0.3, 7.6), CASA + Vector3(-3.5 + float(k) * 1.4, 3.1, -0.1), madera)
	# Frasco de nardo
	_cilindro(0.14, 0.32, CASA + Vector3(-2.6, 0.16, -2.9), _mat(Color(0.6, 0.45, 0.3)))
	# Muros del patio y el Templo al fondo (columnas, escalinata y techo a dos aguas)
	_caja(Vector3(26.0, 6.0, 0.8), PATIO + Vector3(-22.0, 3.0, -24.0), piedra)
	_caja(Vector3(26.0, 6.0, 0.8), PATIO + Vector3(22.0, 3.0, -24.0), piedra)
	var templo: Node3D = Modelos.cargar("res://assets/animales3d/templo_columnas.glb")
	if templo != null:
		add_child(templo)
		templo.position = PATIO + Vector3(0, 0, -31.0)
		templo.scale = Vector3.ONE * 1.4
	else:
		_caja(Vector3(70.0, 6.0, 0.8), PATIO + Vector3(0, 3.0, -24.0), piedra)
	# Altar de piedra con fuego
	_caja(Vector3(5.0, 1.6, 5.0), PATIO + Vector3(0, 0.8, -10.0), piedra)
	_caja(Vector3(0.7, 0.5, 0.7), PATIO + Vector3(0, 1.85, -10.0), _mat(Color(1.0, 0.5, 0.15), 3.0))
	fuego_altar = OmniLight3D.new()
	fuego_altar.light_color = Color(1.0, 0.6, 0.25)
	fuego_altar.light_energy = 1.6
	fuego_altar.omni_range = 9.0
	fuego_altar.position = PATIO + Vector3(0, 2.6, -10.0)
	add_child(fuego_altar)
	# El niño envuelto en pañales
	bebe = Node3D.new()
	add_child(bebe)
	bebe.position = CASA + Vector3(0, -50, 0)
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
	# Luz de la mañana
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
	camara.position = CASA + Vector3(0, 1.7, 5.5)
	foco = CASA + Vector3(0, 1.1, -1.0)


func reproducir() -> void:
	armar()
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "c_narr_1", "Beit Lejem · Octavo día")
	# 1. La circuncisión y el nombre
	yos = _p("Yosef", CASA + Vector3(0.8, 0, -0.6), 1, ["Idle", "Idle_Loop"], CASA + Vector3(-1.2, 0, 0.4))
	mir = _p("Miriam", CASA + Vector3(-1.2, 0, 0.6), 5, ["Idle", "Idle_Loop"], CASA + Vector3(0.8, 0, -0.6))
	partera = _p("Aldeana", CASA + Vector3(-2.6, 0, -1.8), 2, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], CASA + Vector3(-0.6, 0, 0.2))
	bebe.position = CASA + Vector3(-0.5, 1.15, 0.4)
	_camara_a(CASA + Vector3(0.6, 1.7, 4.6), CASA + Vector3(-0.8, 1.0, -0.4), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 3 · Brit Milá y Pidión HaBen")
	await _esperar(2.4)
	await Dialogos.decir(host, subs, "b_yosef_3")
	await Dialogos.decir(host, subs, "c_partera_1")
	await _esperar(1.0)
	await ui.fundir(1.0, 0.8)
	# 2. La subida al Templo, a los cuarenta días
	partera.queue_free()
	bebe.position = PATIO + Vector3(-1.5, 1.2, 2.4)
	yos.position = PATIO + Vector3(-17.0, 0, 6.0)
	mir.position = PATIO + Vector3(-18.2, 0, 6.4)
	yos.look_at(PATIO + Vector3(-5.0, 0, 0.0), Vector3.UP)
	mir.look_at(PATIO + Vector3(-5.0, 0, 0.0), Vector3.UP)
	Modelos.anim(yos, ["Walk", "Walk_Loop"], 0.0)
	Modelos.anim(mir, ["Walk", "Walk_Loop"], 0.0)
	bebe.visible = false
	kohen = _p("Kohen", PATIO + Vector3(0.0, 0, -6.2), 3, ["Idle", "Idle_Loop"], PATIO + Vector3(-5.0, 0, 2.0))
	shimon = _p("Aldeano", PATIO + Vector3(9.0, 0, 3.0), 6, ["Idle", "Idle_Loop"], PATIO + Vector3(-5.0, 0, 2.0))
	jana = _p("Aldeana", PATIO + Vector3(12.0, 0, 5.0), 7, ["Idle", "Idle_Loop"], PATIO + Vector3(-5.0, 0, 2.0))
	_camara_a(PATIO + Vector3(-14.0, 1.8, 14.0), PATIO + Vector3(-6.0, 1.3, 2.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Har HaBayit · El Monte del Templo")
	await Dialogos.decir(host, subs, "c_miriam_1")
	await Dialogos.cuento(host, ui, "c_narr_2", "Yerushalayim")
	await _viaje("Camino a Yerushalayim", RUTAS_TEMPLO, "Yosef")
	camara.current = true
	await ui.fundir(0.0, 0.8)
	_ir(yos, PATIO + Vector3(-4.0, 0, 2.0), 5.0, ["Walk", "Walk_Loop"])
	_ir(mir, PATIO + Vector3(-5.4, 0, 2.6), 5.0, ["Walk", "Walk_Loop"])
	await _esperar(5.2)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.2)
	Modelos.anim(mir, ["Idle", "Idle_Loop"], 0.2)
	bebe.visible = true
	bebe.position = PATIO + Vector3(-5.4, 1.15, 3.0)
	yos.look_at(PATIO + Vector3(0.0, 0, -4.0), Vector3.UP)
	mir.look_at(PATIO + Vector3(0.0, 0, -4.0), Vector3.UP)
	# 3. El kohen y el rescate
	_camara_a(PATIO + Vector3(-9.0, 1.7, 8.0), PATIO + Vector3(-2.0, 1.4, -2.0), 1.2)
	await _esperar(1.2)
	Modelos.anim(kohen, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "c_kohen_1")
	await Dialogos.decir(host, subs, "c_yosef_1")
	Modelos.anim(kohen, ["Idle", "Idle_Loop"], 0.2)
	await _esperar(1.2)
	# 4. Shimon recibe al niño en sus brazos
	_ir(shimon, PATIO + Vector3(-2.6, 0, 2.2), 3.5, ["Walk", "Walk_Loop"])
	_camara_a(PATIO + Vector3(-9.0, 1.6, 7.0), PATIO + Vector3(-3.5, 1.4, 2.4), 1.8)
	await _esperar(3.6)
	Modelos.anim(shimon, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "c_shimon_1")
	bebe.reparent(shimon, true)
	bebe.position = Vector3(0.0, 1.2, 0.35)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.92, 0.65)
	luz.light_energy = 0.0
	luz.omni_range = 9.0
	luz.position = PATIO + Vector3(-3.0, 2.4, 2.8)
	add_child(luz)
	create_tween().tween_property(luz, "light_energy", 2.2, 2.0)
	await Dialogos.decir(host, subs, "c_shimon_2")
	Modelos.anim(shimon, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	_camara_a(PATIO + Vector3(-8.0, 1.6, 6.0), PATIO + Vector3(-5.0, 1.3, 2.4), 1.0)
	await Dialogos.decir(host, subs, "c_shimon_3")
	# 5. Janá bat Penuel
	_ir(jana, PATIO + Vector3(-1.4, 0, 3.6), 3.0, ["Walk", "Walk_Loop"])
	_camara_a(PATIO + Vector3(-6.0, 1.7, 8.5), PATIO + Vector3(-2.5, 1.4, 3.0), 2.0)
	await _esperar(3.1)
	Modelos.anim(jana, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "c_jana_1")
	await _esperar(0.8)
	await ui.fundir(1.0, 1.0)
	luz.queue_free()
	await Dialogos.cuento(host, ui, "c_narr_3", "Natzrat", "Continuar")

class_name Regreso
extends Presentacion
## Capítulo 5: el regreso de Mitsráyim a Natzrat y la infancia en Galilea.
## Fuentes: Mateo 2:19-23 y Lucas 2:39-40 (la vuelta, Arquelao, el sueño, Natzrat);
## Josefo, Antigüedades 17.6-10 (muerte de Herodes, Arquelao, Varo y Séforis: contexto histórico);
## Evangelio de Tomás de la infancia 2 y 13 (gorriones de barro, la tabla corta): relatos legendarios, no del Nuevo Testamento.

const RUTAS_REGRESO := [
	{"nombre": "Vía Maris, por la costa", "desc": "el camino ancho de Roma: patrullas de legionarios, mercaderes y ladrones. Ruta larga pero abierta.",
		"largo": 300.0, "suelo": Color(0.82, 0.72, 0.5), "arboles": "palmas", "rocas": 6, "muertos": 2, "buitres": 2,
		"mapa": [Vector2(0.18, 0.84), Vector2(0.24, 0.6), Vector2(0.36, 0.42), Vector2(0.5, 0.3), Vector2(0.62, 0.24)],
		"eventos": [{"x": 80.0, "tipo": "soldados", "n": 2}, {"x": 150.0, "tipo": "perros", "n": 2}, {"x": 205.0, "tipo": "ladrones", "n": 2}, {"x": 260.0, "tipo": "soldados", "n": 3}]},
	{"nombre": "Camino del Jordán", "desc": "por el valle del río, cerca de Jericó, donde murió Herodes: olivos, perros y bandas de ladrones.",
		"largo": 260.0, "suelo": Color(0.78, 0.68, 0.46), "arboles": "olivos", "rocas": 8, "muertos": 3, "buitres": 3,
		"mapa": [Vector2(0.18, 0.84), Vector2(0.34, 0.62), Vector2(0.5, 0.44), Vector2(0.58, 0.34), Vector2(0.62, 0.24)],
		"eventos": [{"x": 60.0, "tipo": "perros", "n": 3}, {"x": 120.0, "tipo": "ladrones", "n": 3}, {"x": 180.0, "tipo": "soldados", "n": 2}, {"x": 225.0, "tipo": "lobos", "n": 2}]},
	{"nombre": "Sendas del Néguev y los montes", "desc": "el más solitario: cobras, chacales y lobos, pero sin patrullas romanas.",
		"largo": 340.0, "suelo": Color(0.86, 0.74, 0.46), "arboles": "rocas", "rocas": 14, "muertos": 6, "buitres": 5,
		"mapa": [Vector2(0.18, 0.84), Vector2(0.4, 0.7), Vector2(0.56, 0.56), Vector2(0.68, 0.4), Vector2(0.62, 0.24)],
		"eventos": [{"x": 55.0, "tipo": "cobras", "n": 3}, {"x": 120.0, "tipo": "chacales", "n": 3}, {"x": 190.0, "tipo": "lobos", "n": 2}, {"x": 260.0, "tipo": "cobras", "n": 3}]},
]

var gorriones: Array = []
var tabla_corta: MeshInstance3D
var cayado_yosef: Node3D


func armar() -> void:
	super.armar()
	escala_ruta = 0.5
	# Taller de Yosef en Natzrat, ahora con el niño: banco, herramientas y tablas
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	var clara: Material = _mat(Color(0.72, 0.56, 0.34))
	_caja(Vector3(2.4, 0.12, 0.9), CASA + Vector3(0.0, 0.92, -2.3), madera)
	for sx in [-1.0, 1.0]:
		_caja(Vector3(0.12, 0.9, 0.7), CASA + Vector3(sx, 0.45, -2.3), madera)
	_caja(Vector3(0.9, 0.12, 0.05), CASA + Vector3(-1.6, 2.0, -3.28), _mat(Color(0.45, 0.45, 0.48)))
	_caja(Vector3(0.12, 0.45, 0.05), CASA + Vector3(-0.9, 1.9, -3.28), madera)
	tabla_corta = _caja(Vector3(0.22, 0.06, 1.1), CASA + Vector3(2.4, 0.1, 0.6), clara)
	_caja(Vector3(0.22, 0.06, 1.6), CASA + Vector3(2.0, 0.1, 0.6), clara)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "rg_narr_1", "Mitsráyim · Muere Herodes")
	# 1. El sueño en Mitsráyim: el mensajero dice que vuelvan
	yos = _p("Yosef", CASA + Vector3(2.0, 0, 0.6), 1, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 0.6))
	mir = _p("Miriam", CASA + Vector3(-1.4, 0, 0.2), 5, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], CASA + Vector3(2.0, 0, 0.6))
	entorno.ambient_light_energy = 0.25
	mensajero = Modelos.persona("Gavriel", 3)
	if mensajero != null:
		add_child(mensajero)
		mensajero.position = CASA + Vector3(-0.4, 0.8, 0.6)
		mensajero.look_at(CASA + Vector3(2.0, 0.8, 0.6), Vector3.UP)
		Modelos.anim(mensajero, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.0)
		Modelos.alas_cara(mensajero, true, 0.0)
	_camara_a(CASA + Vector3(1.0, 1.6, 4.8), CASA + Vector3(0.8, 1.2, 0.6), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 5 · El regreso")
	await Dialogos.decir(host, subs, "rg_malaj_1")
	if mensajero != null:
		mensajero.queue_free()
		mensajero = null
	entorno.ambient_light_energy = 0.7
	await Dialogos.cuento(host, ui, "rg_narr_2", "Camino a Eretz Yisrael", "Salir de Mitsráyim")
	# 2. El camino de regreso (con patrullas romanas, ladrones y perros)
	var camino: String = await _viaje("El regreso a Eretz Yisrael", RUTAS_REGRESO, "Yosef")
	camara.current = true
	await ui.fundir(1.0, 0.6)
	# 3. En la frontera de Yehudá: Arquelao reina; un sueño los manda a Galilea (Mateo 2:22)
	yos.position = CASA + Vector3(1.0, 0, 1.4)
	yos.look_at(CASA + Vector3(0, 0, 4.0), Vector3.UP)
	mir.position = CASA + Vector3(-0.2, 0, 1.4)
	mir.look_at(CASA + Vector3(0, 0, 4.0), Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
	Modelos.anim(mir, ["Idle", "Idle_Loop"], 0.0)
	_camara_a(CASA + Vector3(0.6, 1.7, 6.2), CASA + Vector3(0.4, 1.3, 1.4), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Frontera de Yehudá · " + camino)
	await Dialogos.cuento(host, ui, "rg_narr_3", "Yehudá · Arquelao", "Continuar")
	await Dialogos.decir(host, subs, "rg_yosef_1")
	entorno.ambient_light_energy = 0.3
	mensajero = Modelos.persona("Gavriel", 3)
	if mensajero != null:
		add_child(mensajero)
		mensajero.position = CASA + Vector3(0.4, 0.8, 2.6)
		mensajero.look_at(CASA + Vector3(1.0, 0.8, 1.4), Vector3.UP)
		Modelos.anim(mensajero, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.0)
		Modelos.alas_cara(mensajero, true, 0.0)
	await Dialogos.decir(host, subs, "rg_malaj_2")
	if mensajero != null:
		mensajero.queue_free()
		mensajero = null
	entorno.ambient_light_energy = 0.7
	ui.aviso("Van hacia el norte, a Galilea · Poder de fe +25%")
	_sumar_fe(25.0)
	await Dialogos.cuento(host, ui, "rg_narr_4", "Galilea · Séforis", "Llegar a Natzrat")
	await ui.fundir(1.0, 0.8)
	# 4. Natzrat: la vida en el taller con el niño (Lucas 2:39-40)
	yos.position = CASA + Vector3(0.6, 0, -1.2)
	yos.look_at(CASA + Vector3(0.6, 0, 0.5), Vector3.UP)
	mir.position = CASA + Vector3(-2.6, 0, -1.8)
	mir.look_at(CASA + Vector3(0, 0, 0), Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
	Modelos.anim(mir, ["Idle", "Idle_Loop"], 0.0)
	var nino: Node3D = _p("Nino", CASA + Vector3(-0.2, 0, 2.2), 2, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 4.0))
	_camara_a(CASA + Vector3(0.8, 1.7, 5.4), CASA + Vector3(0.0, 1.0, 0.4), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Natzrat · El niño crece")
	await Dialogos.cuento(host, ui, "rg_narr_5", "Natzrat · Cinco años", "Continuar")
	# Gorriones de barro (Tomás 2): el niño los forma y echan a volar
	for k in 5:
		var g := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.1
		sm.height = 0.16
		g.mesh = sm
		g.material_override = _mat(Color(0.55, 0.38, 0.22))
		add_child(g)
		g.position = CASA + Vector3(-1.0 + float(k) * 0.35, 0.1, 3.0)
		gorriones.append(g)
	Modelos.anim(nino, ["Interact", "Push", "Idle"], 0.2)
	await _esperar(1.6)
	await Dialogos.decir(host, subs, "rg_yosef_2")
	await Dialogos.decir(host, subs, "rg_nino_1")
	Modelos.anim(nino, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	for g2 in gorriones:
		var pj: Node3D = Paloma3D.poner(self, (g2 as Node3D).position + Vector3(0, 0.08, 0), 1, false, 0.5)
		(g2 as Node3D).queue_free()
		if pj != null:
			var tp := create_tween()
			tp.tween_property(pj, "position", pj.position + Vector3(randf_range(-6.0, 6.0), 7.0, randf_range(-8.0, -2.0)), 2.6).set_trans(Tween.TRANS_SINE)
			tp.tween_callback(pj.queue_free)
	gorriones.clear()
	await _esperar(2.2)
	ui.aviso("Los gorriones de barro vuelan · Poder de fe +15%")
	_sumar_fe(15.0)
	# La tabla corta (Tomás 13): el niño ayuda a su padre en el taller
	Modelos.anim(nino, ["Idle", "Idle_Loop"], 0.2)
	_ir(nino, CASA + Vector3(1.6, 0, 0.9), 1.6, ["Walk", "Walk_Loop"])
	await _ir(yos, CASA + Vector3(2.0, 0, 0.0), 1.8, ["Walk", "Walk_Loop"])
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.2)
	Modelos.anim(nino, ["Idle", "Idle_Loop"], 0.2)
	_camara_a(CASA + Vector3(3.6, 1.7, 3.6), CASA + Vector3(2.2, 0.4, 0.6), 1.2)
	await Dialogos.decir(host, subs, "rg_yosef_3")
	await Dialogos.decir(host, subs, "rg_nino_2")
	if tabla_corta != null:
		var tt := create_tween()
		tt.tween_property(tabla_corta, "scale:z", 1.45, 1.6).set_trans(Tween.TRANS_SINE)
		await tt.finished
	ui.aviso("La tabla queda del largo justo · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.cuento(host, ui, "rg_narr_6", "Natzrat", "Continuar")
	await ui.fundir(1.0, 1.0)

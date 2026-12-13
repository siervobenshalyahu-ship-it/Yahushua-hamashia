class_name Egipto
extends Presentacion
## Capítulo 3: los magos, Herodes y la huida a Mitsráyim.
## Mateo 2; el Protoevangelio de Santiago (21-22), el Evangelio árabe de la infancia (7-10)
## y el Pseudo-Mateo (20-22: la palmera y la caída de los ídolos).

const DESIERTO := Vector3(0, 0, 80)
const IDOLOS := Vector3(60, 0, 80)

## Caminos de la huida a Mitsráyim (Mateo 2:13-14)
const RUTAS_EGIPTO := [
	{"nombre": "Vía Maris, por la costa", "desc": "camino ancho y largo junto al mar: patrullas de soldados de Herodes, ladrones (Titus y Dumaco) y chacales.",
		"largo": 300.0, "suelo": Color(0.82, 0.72, 0.5), "arboles": "palmas", "rocas": 6, "muertos": 3, "buitres": 3,
		"mapa": [Vector2(0.62, 0.24), Vector2(0.5, 0.32), Vector2(0.36, 0.4), Vector2(0.24, 0.55), Vector2(0.18, 0.84)],
		"eventos": [{"x": 80.0, "tipo": "soldados", "n": 2}, {"x": 140.0, "tipo": "chacales", "n": 2}, {"x": 190.0, "tipo": "ladrones", "n": 2}, {"x": 255.0, "tipo": "soldados", "n": 3}]},
	{"nombre": "Camino del Néguev", "desc": "el más largo y solitario, por el corazón del desierto: lobos, chacales, cobras, animales muertos y buitres sobre tu cabeza.",
		"largo": 340.0, "suelo": Color(0.86, 0.74, 0.46), "arboles": "rocas", "rocas": 16, "muertos": 8, "buitres": 6,
		"mapa": [Vector2(0.62, 0.24), Vector2(0.68, 0.4), Vector2(0.56, 0.56), Vector2(0.4, 0.7), Vector2(0.18, 0.84)],
		"eventos": [{"x": 55.0, "tipo": "cobras", "n": 3}, {"x": 110.0, "tipo": "chacales", "n": 3}, {"x": 170.0, "tipo": "lobos", "n": 2}, {"x": 230.0, "tipo": "cobras", "n": 4}, {"x": 285.0, "tipo": "chacales", "n": 3}]},
	{"nombre": "Senda de Hebrón y Be'er Sheva", "desc": "el más corto y con muchos peligros: ladrones, perros, soldados, cobras y lobos.",
		"largo": 260.0, "suelo": Color(0.78, 0.66, 0.44), "arboles": "palmas", "rocas": 9, "muertos": 5, "buitres": 4,
		"mapa": [Vector2(0.62, 0.24), Vector2(0.58, 0.34), Vector2(0.48, 0.44), Vector2(0.34, 0.6), Vector2(0.18, 0.84)],
		"eventos": [{"x": 60.0, "tipo": "ladrones", "n": 3}, {"x": 115.0, "tipo": "cobras", "n": 3}, {"x": 165.0, "tipo": "perros", "n": 2}, {"x": 205.0, "tipo": "soldados", "n": 2}, {"x": 235.0, "tipo": "lobos", "n": 2}]},
]

var palmera: Node3D
var copa: Node3D
var fuente: MeshInstance3D
var idolos: Array = []
var magos: Array = []


func armar() -> void:
	super.armar()
	var arena: Material = _mat(Color(0.86, 0.74, 0.5))
	var piedra: Material = Sombreadores.piedra(Color(0.7, 0.65, 0.55))
	_caja(Vector3(150.0, 0.2, 50.0), Vector3(30.0, -0.1, 80.0), arena)
	# Palmera datilera
	palmera = Node3D.new()
	add_child(palmera)
	palmera.position = DESIERTO + Vector3(8.0, 0, 0)
	var tronco: MeshInstance3D = _cilindro(0.3, 6.0, Vector3(0, 3.0, 0), _mat(Color(0.45, 0.32, 0.18)))
	tronco.reparent(palmera, false)
	copa = Node3D.new()
	palmera.add_child(copa)
	copa.position = Vector3(0, 6.0, 0)
	for k in 7:
		var hoja: MeshInstance3D = _caja(Vector3(3.6, 0.08, 0.5), Vector3(1.6, 0, 0), _mat(Color(0.2, 0.5, 0.2)))
		hoja.reparent(copa, false)
		var eje := Node3D.new()
		copa.add_child(eje)
		hoja.reparent(eje, false)
		eje.rotation_degrees = Vector3(0, float(k) * 51.0, -14.0)
	for k in 5:
		var d: MeshInstance3D = _cilindro(0.13, 0.3, Vector3(0.5 + float(k % 3) * 0.2, -0.4, float(k) * 0.2 - 0.4), _mat(Color(0.5, 0.25, 0.1)))
		d.reparent(copa, false)
	# Fuente que brota cuando se inclina la palmera
	fuente = _cilindro(1.6, 0.05, DESIERTO + Vector3(8.0, 0.03, 1.8), _mat(Color(0.3, 0.6, 0.95), 0.6))
	fuente.visible = false
	for k in 3:
		_buitre(DESIERTO + Vector3(8.0, 0, 0), 16.0 + float(k) * 4.0, 18.0 + float(k) * 2.0, false, k + 4)
	_carrona(DESIERTO + Vector3(-6.0, 0, -6.0), 11)
	_carrona(DESIERTO + Vector3(14.0, 0, 7.0), 12)
	# Templo de los ídolos
	_caja(Vector3(16.0, 0.4, 10.0), IDOLOS + Vector3(0, 0.2, 0), piedra)
	for k in 3:
		var fig := Node3D.new()
		add_child(fig)
		fig.position = IDOLOS + Vector3(-4.5 + float(k) * 4.5, 0.4, -2.0)
		var cuerpo: MeshInstance3D = _caja(Vector3(0.9, 2.2, 0.6), Vector3(0, 1.1, 0), _mat(Color(0.75, 0.6, 0.3)))
		cuerpo.reparent(fig, false)
		var cab := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.4
		sm.height = 0.8
		cab.mesh = sm
		cab.material_override = _mat(Color(0.75, 0.6, 0.3))
		fig.add_child(cab)
		cab.position = Vector3(0, 2.5, 0)
		idolos.append(fig)


func reproducir() -> void:
	armar()
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "d_narr_1", "Yerushalayim · Los magos")
	# 1. Los magos en la casa
	yos = _p("Yosef", CASA + Vector3(2.2, 0, -1.4), 1, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 3.0))
	mir = _p("Miriam", CASA + Vector3(-1.2, 0, -1.8), 5, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], CASA + Vector3(0, 0, 3.0))
	bebe.position = CASA + Vector3(-1.2, 0.95, -1.4)
	bebe.visible = true
	for k in 3:
		var m: Node3D = _p("Kohen", CASA + Vector3(-2.0 + float(k) * 2.0, 0, 3.4), 3 + k, ["Idle", "Idle_Loop"], CASA + Vector3(-1.2, 0, -1.6))
		magos.append(m)
	_camara_a(CASA + Vector3(0.6, 1.7, 8.0), CASA + Vector3(-0.6, 1.2, -0.4), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 3 · Mitsráyim")
	await Dialogos.decir(host, subs, "d_mago_1")
	await Dialogos.decir(host, subs, "d_horodos")
	await _esperar(0.6)
	for m2 in magos:
		_ir(m2, CASA + Vector3((m2 as Node3D).position.x * 0.5, 0, 0.6), 2.4, ["Walk", "Walk_Loop"])
	await _esperar(2.6)
	for m3 in magos:
		Modelos.anim(m3, ["Idle", "Idle_Loop"], 0.2)
		_regalo((m3 as Node3D).position + Vector3(0.0, 0, -0.9))
	_camara_a(CASA + Vector3(0.4, 1.6, 5.2), CASA + Vector3(-0.6, 1.0, -0.8), 1.4)
	await Dialogos.decir(host, subs, "d_mago_2")
	await Dialogos.decir(host, subs, "d_miriam_1")
	await ui.fundir(1.0, 0.8)
	# 2. El sueño de Yosef: el mensajero lo manda huir
	for m4 in magos:
		(m4 as Node3D).queue_free()
	magos.clear()
	yos.position = CASA + Vector3(2.0, 0, 0.6)
	yos.look_at(CASA + Vector3(0, 0, 0.6), Vector3.UP)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.0)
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
	await Dialogos.decir(host, subs, "d_malaj_1")
	if mensajero != null:
		mensajero.queue_free()
		mensajero = null
	await Dialogos.cuento(host, ui, "d_narr_2", "Beit Lejem", "Continuar")
	var camino: String = await _viaje("La huida a Mitsráyim", RUTAS_EGIPTO, "Yosef")
	camara.current = true
	if camino.begins_with("Vía Maris"):
		await Dialogos.cuento(host, ui, "d_narr_ladrones", "Titus y Dumaco", "Continuar")
	await ui.fundir(1.0, 0.6)
	# 3. La huida por el desierto
	entorno.ambient_light_energy = 0.7
	yos.position = DESIERTO + Vector3(-20.0, 0, 0.0)
	mir.position = DESIERTO + Vector3(-21.4, 0, 0.6)
	bebe.reparent(mir, true)
	bebe.position = Vector3(0.1, 1.2, 0.35)
	Modelos.anim(yos, ["Walk", "Walk_Loop"], 0.0)
	Modelos.anim(mir, ["Walk", "Walk_Loop"], 0.0)
	yos.look_at(DESIERTO + Vector3(0, 0, 0), Vector3.UP)
	mir.look_at(DESIERTO + Vector3(0, 0, 0), Vector3.UP)
	_camara_a(DESIERTO + Vector3(-8.0, 1.8, 7.0), DESIERTO + Vector3(-6.0, 1.3, 0.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Midbar · El desierto camino a Mitsráyim")
	_ir(yos, DESIERTO + Vector3(1.0, 0, 0.0), 6.0, ["Walk", "Walk_Loop"])
	_ir(mir, DESIERTO + Vector3(-0.4, 0, 0.6), 6.0, ["Walk", "Walk_Loop"])
	await _esperar(2.0)
	await Dialogos.decir(host, subs, "d_yosef_1")
	await _esperar(3.8)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.2)
	Modelos.anim(mir, ["Idle", "Idle_Loop"], 0.2)
	# 4. La palmera se inclina (Pseudo-Mateo 20)
	_camara_a(DESIERTO + Vector3(-2.0, 2.2, 10.0), DESIERTO + Vector3(5.0, 3.0, 0.0), 1.5)
	await Dialogos.decir(host, subs, "d_miriam_2")
	await Dialogos.decir(host, subs, "d_yosef_2")
	await Dialogos.decir(host, subs, "d_nino_1")
	var tw := create_tween()
	tw.tween_property(palmera, "rotation_degrees:z", -48.0, 3.0).set_trans(Tween.TRANS_SINE)
	await tw.finished
	fuente.visible = true
	await Dialogos.cuento(host, ui, "d_narr_3", "Midbar", "Continuar")
	await ui.fundir(1.0, 0.8)
	# 5. Los ídolos de Mitsráyim caen (Pseudo-Mateo 22)
	yos.position = IDOLOS + Vector3(-9.0, 0, 5.0)
	mir.position = IDOLOS + Vector3(-10.4, 0, 5.6)
	yos.look_at(IDOLOS + Vector3(0, 0, -2.0), Vector3.UP)
	mir.look_at(IDOLOS + Vector3(0, 0, -2.0), Vector3.UP)
	Modelos.anim(yos, ["Walk", "Walk_Loop"], 0.0)
	Modelos.anim(mir, ["Walk", "Walk_Loop"], 0.0)
	_camara_a(IDOLOS + Vector3(-3.0, 2.4, 11.0), IDOLOS + Vector3(0.0, 1.8, -2.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Mitsráyim · El templo de los ídolos")
	_ir(yos, IDOLOS + Vector3(-3.0, 0, 3.0), 4.0, ["Walk", "Walk_Loop"])
	_ir(mir, IDOLOS + Vector3(-4.4, 0, 3.6), 4.0, ["Walk", "Walk_Loop"])
	await _esperar(4.2)
	Modelos.anim(yos, ["Idle", "Idle_Loop"], 0.2)
	Modelos.anim(mir, ["Idle", "Idle_Loop"], 0.2)
	for f in idolos:
		var tc := create_tween()
		tc.tween_property(f, "rotation_degrees:x", 88.0, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		await _esperar(0.5)
	await _esperar(1.2)
	await Dialogos.cuento(host, ui, "d_narr_4", "Mitsráyim", "Continuar")
	await Dialogos.cuento(host, ui, "d_narr_5", "Natzrat", "Continuar")
	await ui.fundir(1.0, 1.0)


## Regalo de los magos: un cofrecito dorado sobre el suelo.
func _regalo(pos: Vector3) -> void:
	_caja(Vector3(0.45, 0.3, 0.3), Vector3(pos.x, 0.15, pos.z), _mat(Color(0.95, 0.75, 0.2), 0.4))

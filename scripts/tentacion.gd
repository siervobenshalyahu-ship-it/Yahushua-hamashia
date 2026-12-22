class_name Tentacion
extends Presentacion
## Capítulo 8: las tentaciones en el desierto.
## Fuentes: Mateo 4:1-11, Marcos 1:12-13, Lucas 4:1-13; Devarim 8:3, 6:16 y 6:13 (las tres respuestas); Salmo 91:11-12;
## Éxodo 34:28 y 1 Reyes 19:8 (los cuarenta días de Moshé y Eliyahu): contexto bíblico.

const RUTAS_DESIERTO := [
	{"nombre": "Hacia el desierto de Yehudá", "desc": "el desierto árido sobre el Mar Muerto: sin agua, con cobras y chacales. Ayuno y soledad.",
		"largo": 260.0, "suelo": Color(0.84, 0.72, 0.48), "arboles": "rocas", "rocas": 14, "muertos": 5, "buitres": 5,
		"mapa": [Vector2(0.5, 0.1), Vector2(0.54, 0.3), Vector2(0.5, 0.5), Vector2(0.46, 0.7), Vector2(0.5, 0.88)],
		"eventos": [{"x": 60.0, "tipo": "cobras", "n": 3}, {"x": 130.0, "tipo": "chacales", "n": 3}, {"x": 200.0, "tipo": "lobos", "n": 2}]},
	{"nombre": "Por las cuevas de Wadi Qelt", "desc": "el cañón entre Jericó y Yerushalayim: grutas de ermitaños, ladrones y fieras.",
		"largo": 220.0, "suelo": Color(0.76, 0.66, 0.46), "arboles": "rocas", "rocas": 12, "muertos": 3, "buitres": 4,
		"mapa": [Vector2(0.5, 0.1), Vector2(0.42, 0.3), Vector2(0.4, 0.5), Vector2(0.45, 0.7), Vector2(0.5, 0.88)],
		"eventos": [{"x": 50.0, "tipo": "ladrones", "n": 2}, {"x": 110.0, "tipo": "lobos", "n": 2}, {"x": 170.0, "tipo": "cobras", "n": 3}]},
]

var DES := Vector3(300.0, 0.0, 300.0)
var tentador: Node3D
var mesias: Node3D
var piedras_t: Array = []


func armar() -> void:
	super.armar()
	escala_ruta = 0.5
	var arena: Material = _mat(Color(0.84, 0.72, 0.48))
	var roca: Material = _mat(Color(0.66, 0.56, 0.4))
	_caja(Vector3(120.0, 0.4, 120.0), DES + Vector3(0, -0.25, 0), arena)
	for k in 18:
		var a: float = float(k) * 2.4
		var r: float = 14.0 + float(k % 5) * 6.0
		var c: MeshInstance3D = _caja(Vector3(1.6 + float(k % 3), 1.0 + float(k % 4) * 0.6, 1.4 + float(k % 2)), DES + Vector3(cos(a) * r, 0.5, sin(a) * r), roca)
		c.rotation.y = a
	# Piedras que parecen panes, delante de Yahushua
	var panes: Material = _mat(Color(0.8, 0.66, 0.4))
	for k2 in 5:
		var p: MeshInstance3D = _caja(Vector3(0.5, 0.25, 0.4), DES + Vector3(-1.2 + float(k2) * 0.6, 0.12, 1.6 + float(k2 % 2) * 0.3), panes)
		piedras_t.append(p)
	# Pináculo del Templo (altura) y monte alto
	var piedra: Material = _mat(Color(0.82, 0.76, 0.62))
	_caja(Vector3(4.0, 16.0, 4.0), DES + Vector3(30.0, 8.0, 0.0), piedra)
	_caja(Vector3(5.0, 0.6, 5.0), DES + Vector3(30.0, 16.3, 0.0), piedra)
	var cm := CylinderMesh.new()
	cm.top_radius = 2.0
	cm.bottom_radius = 28.0
	cm.height = 40.0
	cm.radial_segments = 6
	var mm := MeshInstance3D.new()
	mm.mesh = cm
	mm.material_override = roca
	add_child(mm)
	mm.position = DES + Vector3(-45.0, 20.0, -10.0)


func _tentador_en(pos: Vector3, mira: Vector3) -> void:
	if tentador != null and is_instance_valid(tentador):
		tentador.queue_free()
	tentador = _p("Aldeano", pos, 77, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], mira)
	if tentador != null:
		var capa := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.9, 1.6, 0.5)
		capa.mesh = bm
		capa.material_override = _mat(Color(0.05, 0.04, 0.05))
		tentador.add_child(capa)
		capa.position = Vector3(0, 1.0, 0.1)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.25, 0.1)
		l.light_energy = 1.2
		l.omni_range = 6.0
		tentador.add_child(l)
		l.position = Vector3(0, 1.8, 0.4)


## Cada tentación: el jugador elige cómo responder; solo la respuesta de la Torá vence.
func _responder(clave: String, titulo: String, opciones: Array, correcta: int) -> void:
	await Dialogos.decir(host, subs, clave)
	while true:
		var i: int = await ui.preguntar(titulo, "¿Cómo responde Yahushua?", opciones, true)
		if i == correcta:
			break
		ui.aviso("No es la respuesta de la Torá. Piensa como el Mesías.")
		_sumar_fe(-5.0)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "tn_narr_1", "El Espíritu lo lleva al desierto", "Entrar al desierto")
	await Dialogos.cuento(host, ui, "tn_narr_ctx", "Cuarenta días · Contexto bíblico", "Continuar")
	var camino: String = await _viaje("Hacia el desierto", RUTAS_DESIERTO, "Yosef")
	camara.current = true
	await ui.fundir(1.0, 0.6)
	mesias = _p("Yahushua", DES + Vector3(0, 0, 0), 9, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], DES + Vector3(0, 0, 6.0))
	_camara_a(DES + Vector3(-2.0, 1.6, 6.5), DES + Vector3(0.0, 0.9, 0.5), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 8 · Las tentaciones · " + camino)
	await _esperar(1.5)
	# 1. Las piedras
	_tentador_en(DES + Vector3(3.0, 0, 2.5), DES + Vector3(0, 0, 0))
	Modelos.anim(mesias, ["Idle", "Idle_Loop"], 0.2)
	await _responder("tn_satan_1", "Primera tentación · El pan", ["Convertir las piedras en pan y comer", "«No sólo de pan vivirá el hombre, sino de toda palabra que sale de la boca de Yahweh» (Devarim 8:3)"], 1)
	ui.aviso("Vence con la Palabra · Poder de fe +20%")
	_sumar_fe(20.0)
	# 2. El pináculo del Templo
	await ui.fundir(1.0, 0.6)
	mesias.position = DES + Vector3(30.0, 16.6, 0.0)
	_tentador_en(DES + Vector3(31.5, 16.6, 0.6), DES + Vector3(30.0, 16.6, 0.0))
	_camara_a(DES + Vector3(26.0, 18.0, 6.0), DES + Vector3(30.0, 17.0, 0.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await _responder("tn_satan_2", "Segunda tentación · El pináculo", ["Lanzarse desde lo alto para que los ángeles lo sostengan", "«No tentarás a Yahweh tu Elohim» (Devarim 6:16)"], 1)
	ui.aviso("Vence con la Palabra · Poder de fe +20%")
	_sumar_fe(20.0)
	# 3. El monte alto y los reinos
	await ui.fundir(1.0, 0.6)
	mesias.position = DES + Vector3(-45.0, 40.4, -10.0)
	_tentador_en(DES + Vector3(-43.5, 40.4, -9.0), DES + Vector3(-45.0, 40.4, -10.0))
	_camara_a(DES + Vector3(-38.0, 43.0, 0.0), DES + Vector3(-45.0, 41.0, -10.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await _responder("tn_satan_3", "Tercera tentación · Los reinos", ["Adorar a Satanás y recibir todos los reinos", "«Vete, Satanás, porque escrito está: A Yahweh tu Elohim adorarás, y a él solo servirás» (Devarim 6:13)"], 1)
	if tentador != null:
		tentador.queue_free()
		tentador = null
	ui.aviso("Satanás se va · Poder de fe +25%")
	_sumar_fe(25.0)
	# 4. Los ángeles le sirven (Mateo 4:11)
	await ui.fundir(1.0, 0.6)
	mesias.position = DES + Vector3(0, 0, 0)
	mesias.look_at(DES + Vector3(0, 0, 6.0), Vector3.UP)
	var ang: Node3D = Modelos.persona("Gavriel", 3)
	if ang != null:
		add_child(ang)
		ang.position = DES + Vector3(1.8, 0.8, 2.0)
		ang.look_at(DES + Vector3(0, 0.8, 0), Vector3.UP)
		Modelos.anim(ang, ["Idle", "Idle_Loop"], 0.0)
		Modelos.alas_cara(ang, true, 0.0)
	_camara_a(DES + Vector3(-2.0, 1.6, 6.5), DES + Vector3(0.5, 1.0, 0.8), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tn_narr_2", "Los ángeles le servían", "Continuar")
	await ui.fundir(1.0, 1.0)
